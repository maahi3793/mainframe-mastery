"""Replay results of the course's embedded SELECT and cursor queries locally."""
from contextlib import closing
from decimal import Decimal
from itertools import product
from pathlib import Path
import re
import sqlite3
import subprocess
from tempfile import TemporaryDirectory


SQL_BLOCK = re.compile(
    r"^[ \t]*EXEC\s+SQL\b(.*?)\bEND-EXEC([ \t]*\.)?[ \t]*(?=\n|\Z)",
    re.I | re.M | re.S,
)
HOST = r"[A-Z][A-Z0-9-]*"
CURSOR = r"[A-Z][A-Z0-9_]*"
HOST_MARKER = re.compile(r":(" + HOST + r")", re.I)
SQLCA = (
    "01 SQLCODE PIC S9(9) COMP-5 VALUE 0.\n"
    "01 SQLSTATE PIC X(5) VALUE '00000'.\n"
    "01 SQLWARN0 PIC X VALUE SPACE."
)


def free_format(fixed):
    result = []
    for line in fixed.splitlines():
        if not line.strip():
            result.append("")
        elif line[6:7] in ("*", "/"):
            result.append("*> " + line[7:])
        else:
            assert line[6:7] == " " and "\t" not in line and len(line) <= 72, line
            result.append(line[7:])
    return "\n".join(result) + "\n"


def host_targets(target_list):
    targets = []
    for field in target_list.split(","):
        match = re.fullmatch(rf":({HOST})(?:\s+(?:INDICATOR\s+)?:({HOST}))?",
                             field.strip().upper())
        assert match, field
        targets.append(match.groups())
    return targets


def cobol_literal(value):
    if isinstance(value, str):
        return '"' + value.replace('"', '""') + '"'
    return format(Decimal(str(value)), "f")


def status(code, state):
    return [f"MOVE {code} TO SQLCODE", f"MOVE '{state}' TO SQLSTATE",
            "MOVE SPACE TO SQLWARN0"]


def host_moves(targets, row):
    assert len(targets) == len(row)
    moves = status(0, "00000")
    for (host, indicator), value in zip(targets, row):
        if value is None:
            if indicator is None:
                return status(-305, "22002")
            moves.append(f"MOVE -1 TO {indicator}")
        else:
            moves.append(f"MOVE {cobol_literal(value)} TO {host}")
            if indicator is not None:
                moves.append(f"MOVE 0 TO {indicator}")
    return moves


def select_replay(statement, inputs, database):
    parts = re.fullmatch(r"(SELECT\s+.+?)\s+INTO\s+(.+?)\s+(FROM\s+.+)", statement, re.I | re.S)
    assert parts, statement
    select, into, tail = parts.groups()
    targets = host_targets(into)
    query = select + "\n" + tail
    variable_names = HOST_MARKER.findall(query)
    names = list(dict.fromkeys(name.upper() for name in variable_names))
    query = HOST_MARKER.sub("?", query)
    result = []
    if names:
        result.append("EVALUATE " + " ALSO ".join(names))
    for values in product(*(inputs[name] for name in names)):
        values_by_name = dict(zip(names, values))
        rows = database.execute(query, [values_by_name[name.upper()] for name in variable_names]).fetchmany(2)
        if names:
            result.append("WHEN " + " ALSO ".join(map(cobol_literal, values)))
        if not rows:
            result.extend(status(100, "02000"))
        elif len(rows) > 1:
            result.extend(status(-811, "21000"))
        else:
            result.extend(host_moves(targets, rows[0]))
    if names:
        # A fixture must explicitly supply every exercised input.
        result.extend(["WHEN OTHER", *status(-999, "58000"), "END-EVALUATE"])
    return result


def cursor_rows(blocks, database):
    cursors = {}
    for statement in blocks:
        if not statement.upper().startswith("DECLARE "):
            continue
        match = re.fullmatch(rf"DECLARE\s+({CURSOR})\s+CURSOR\s+FOR\s+(SELECT\b.+)",
                             statement, re.I | re.S)
        assert match, statement
        name, query = match.groups()
        key = name.upper()
        assert key not in cursors and not HOST_MARKER.search(query), statement
        rows = database.execute(query).fetchall()
        cursors[key] = (f"VERIFY-CURSOR-{len(cursors) + 1}", rows)
    return cursors


def cursor_replay(statement, cursors):
    match = re.fullmatch(rf"(OPEN|FETCH|CLOSE)\s+({CURSOR})(?:\s+INTO\s+(.+))?",
                         statement, re.I | re.S)
    assert match, statement
    kind, name, into = match.groups()
    counter, rows = cursors[name.upper()]
    kind = kind.upper()
    if kind == "OPEN":
        assert into is None
        return [f"MOVE 0 TO {counter}", *status(0, "00000")]
    if kind == "CLOSE":
        assert into is None
        return [f"MOVE -1 TO {counter}", *status(0, "00000")]
    targets = host_targets(into)
    steps = [f"ADD 1 TO {counter}", f"EVALUATE {counter}"]
    for index, row in enumerate(rows, 1):
        steps.extend([f"WHEN {index}", *host_moves(targets, row)])
    steps.extend(["WHEN 0", *status(-501, "24501"),
                  "WHEN OTHER", *status(100, "02000"), "END-EVALUATE"])
    return steps


def replay_source(fixed, seed, inputs):
    source = free_format(fixed)
    blocks = [match.group(1).strip() for match in SQL_BLOCK.finditer(source)]
    assert blocks.count("INCLUDE SQLCA") == 1
    with closing(sqlite3.connect(":memory:")) as database:
        database.executescript(seed)
        database.execute("PRAGMA query_only = ON")
        cursors = cursor_rows(blocks, database)

        def replace(match):
            statement = match.group(1).strip()
            first = statement.split()[0].upper()
            if first == "INCLUDE":
                return "\n".join([SQLCA, *(
                    f"01 {counter} PIC S9(9) COMP-5 VALUE -1."
                    for counter, _ in cursors.values()
                )])
            if first == "DECLARE":
                return ""
            if first == "SELECT":
                lines = select_replay(statement, inputs, database)
            else:
                lines = cursor_replay(statement, cursors)
            return "\n".join(lines) + ("." if match.group(2) else "")

        generated = SQL_BLOCK.sub(replace, source)
    assert not re.search(r"^\s*EXEC\s+SQL\b", generated, re.I | re.M)
    return generated


def check_embedded(fixed, seed, job, expected, cobc):
    member = job["member"]
    assert re.search(rf"\bPROGRAM-ID\.\s+{re.escape(member)}\.", fixed), member
    generated = replay_source(fixed, seed, job.get("host_inputs", {}))
    if not cobc:
        return
    # Use native temporary files so that no generated program becomes a lab asset.
    with TemporaryDirectory(prefix="db2-cobol-replay-") as directory:
        scratch = Path(directory)
        source = scratch / "replay.cbl"
        binary = scratch / "replay"
        source.write_text(generated, encoding="ascii")
        result = subprocess.run([cobc, "-x", "-free", "-Wall", "-debug", "-o", str(binary), str(source)],
                                cwd=scratch, capture_output=True, text=True, timeout=30)
        assert result.returncode == 0, f"{member} compile:\n{result.stderr}"
        if not binary.exists():
            binary = binary.with_suffix(".exe")
        result = subprocess.run([str(binary)], cwd=scratch, capture_output=True, text=True, timeout=15)
        assert result.returncode == job.get("expected_return_code", 0), (
            member, result.returncode, result.stdout, result.stderr
        )
        assert result.stdout == expected, f"{member}\nObserved:\n{result.stdout}\nExpected:\n{expected}"
