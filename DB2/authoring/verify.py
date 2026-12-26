"""Verify the generated Db2 course, portable SQL and local COBOL replay."""
import argparse
from collections import Counter
from contextlib import closing
from decimal import Decimal
import re
import shutil
import sqlite3
from urllib.parse import unquote, urlsplit

from build_lessons import ROOT, TRACK, lab_paths, lab_sources, lesson_numbers, load_pack
from capstone_fixture import CAPSTONE, clean_rows, clean_setup_sql, proposal_balances
from db2_workshop import MODULE as INTERVIEW_MODULE, authoring_packs, verify_workshop
from deck_checks import check_decks
from embedded_checks import check_embedded
from fixture import FIXTURE, fixture_rows, setup_sql
from utility_checks import check_utility_labs

from check import Page
from interview_workshop import counts as workshop_counts


CENT = Decimal("0.01")
LEADING_COMMENTS = re.compile(r"\A(?:\s+|--[^\n]*(?:\n|\Z)|/\*.*?\*/)*", re.S)
SELECTS = {"SELECT", "WITH"}
WRITES = {"CREATE TABLE", "CREATE INDEX", "ALTER TABLE", "INSERT", "UPDATE", "DELETE"}
BOUNDARIES = {"COMMIT", "ROLLBACK"}
WRITE_ACTIONS = {sqlite3.SQLITE_CREATE_TABLE, sqlite3.SQLITE_INSERT,
                 sqlite3.SQLITE_UPDATE, sqlite3.SQLITE_DELETE}
LOCKING_GATE = re.compile(r"^--[ \t]+([AB][0-9]+)\b[^\n]*$", re.M)
ZOS_ISOLATION = re.compile(r"\s+WITH\s+(?:UR|CS|RS|RR)(?=\s*;\s*\Z)", re.I)
EXPLAIN = re.compile(r"EXPLAIN\s+PLAN\s+SET\s+QUERYNO\s*=\s*(\d+)\s+FOR\s+(.+)", re.I | re.S)
SQL_TOKEN = re.compile(r"'(?:''|[^'])*'|[A-Z0-9_]+|[^\s]", re.I)


def fixed_money(value):
    decimal = Decimal(str(value))
    rounded = decimal.quantize(CENT)
    # SQLite can return a binary float even for a DECIMAL column.
    assert abs(decimal - rounded) < Decimal("0.000000001"), value
    return format(rounded, ".2f")


def result_text(cursor, decimal_columns):
    header = [column[0].upper() for column in cursor.description]
    assert len(header) == len(set(header)) and set(decimal_columns) <= set(header)
    rows = ["|".join(header)]
    for row in cursor:
        cells = []
        for name, value in zip(header, row):
            if value is None:
                cells.append("NULL")
            elif name in decimal_columns:
                cells.append(fixed_money(value))
            else:
                cells.append(str(value))
        rows.append("|".join(cells))
    return "\n".join(rows) + "\n"


def check_fixture(database):
    setup = (FIXTURE / "setup.sql").read_text(encoding="ascii")
    assert setup == setup_sql(), "The generated seed differs from the COBOL records"
    database.executescript(setup)
    for table, expected in fixture_rows().items():
        actual = database.execute(f"SELECT * FROM {table} ORDER BY 1").fetchall()
        assert len(actual) == len(expected), table
        for row, gold in zip(actual, expected):
            normalized = tuple(Decimal(fixed_money(value)) if isinstance(original, Decimal) else value
                               for value, original in zip(row, gold))
            assert normalized == gold, (table, row, gold)
    database.execute("PRAGMA query_only = ON")
    return setup


def sql_statements(sql):
    """Keep statement boundaries without splitting quoted semicolons."""
    start = 0
    for match in re.finditer(";", sql):
        fragment = sql[start:match.end()]
        if sqlite3.complete_statement(fragment):
            yield fragment
            start = match.end()
    assert not LEADING_COMMENTS.sub("", sql[start:]).strip(), "Unterminated lab SQL"


def statement_kind(statement):
    clean = LEADING_COMMENTS.sub("", statement)
    match = re.match(r"((?:CREATE|ALTER)\s+TABLE|CREATE\s+(?:UNIQUE\s+)?INDEX|[A-Z]+)\b",
                     clean, re.I)
    assert match, statement
    kind = " ".join(match.group(1).upper().split())
    if kind == "CREATE UNIQUE INDEX":
        kind = "CREATE INDEX"
    if kind == "ALTER TABLE":
        assert re.match(r"ALTER\s+TABLE\s+\w+\s+ADD\s+COLUMN\s+\w+\b", clean, re.I), statement
    return kind


def working_table_authorizer(prefix):
    def authorize(action, name, column, _database, _source):
        if action in (sqlite3.SQLITE_ALTER_TABLE, sqlite3.SQLITE_CREATE_INDEX):
            # SQLite supplies the affected table in the second argument.
            return sqlite3.SQLITE_OK if (column or "").upper().startswith(prefix) else sqlite3.SQLITE_DENY
        if action in WRITE_ACTIONS:
            table = (name or "").upper()
            if table != "SQLITE_MASTER" and not table.startswith(prefix):
                return sqlite3.SQLITE_DENY
        return sqlite3.SQLITE_OK
    return authorize


def execute_statements(database, statements, kinds, single_row_updates=False):
    for statement, kind in zip(statements, kinds):
        cursor = database.execute(statement)
        if single_row_updates and kind == "UPDATE":
            assert cursor.rowcount == 1, (statement, cursor.rowcount)
        if kind in BOUNDARIES:
            database.execute("BEGIN")
    return cursor


def run_lab(sql, number, execution, decimal_columns, seed, single_row_updates=False):
    statements = list(sql_statements(sql))
    kinds = [statement_kind(statement) for statement in statements]
    writable = execution in ("schema", "transaction")
    assert writable or execution == "read-only", execution
    assert kinds and kinds[-1] in SELECTS and all(kind not in SELECTS for kind in kinds[:-1])
    if writable:
        assert {"CREATE TABLE", "INSERT"} <= set(kinds), kinds
        assert set(kinds) <= SELECTS | WRITES | BOUNDARIES, kinds
    if execution == "transaction":
        assert "COMMIT" in kinds and kinds[-2] in BOUNDARIES, kinds

    with closing(sqlite3.connect(":memory:", isolation_level=None)) as database:
        database.execute("PRAGMA foreign_keys = ON")
        database.executescript(seed)
        if writable:
            database.set_authorizer(working_table_authorizer(f"M{number:02}_"))
            database.execute("BEGIN")
        else:
            database.execute("PRAGMA query_only = ON")
        cursor = execute_statements(database, statements, kinds, single_row_updates)
        return result_text(cursor, decimal_columns)


def locking_gates(sources):
    gates = {}
    for session, source in zip("AB", sources):
        chunks = LOCKING_GATE.split(source)
        assert len(chunks) > 1 and not LEADING_COMMENTS.sub("", chunks[0]).strip(), session
        for name, body in zip(chunks[1::2], chunks[2::2]):
            assert name.startswith(session) and name not in gates, name
            statements = list(sql_statements(body))
            assert statements, name
            gates[name] = statements
    return gates


def check_locking(number, sources, job, expected, seed):
    """Check two-session lab data using isolated rollback rehearsals."""
    assert len(sources) == 2, job["id"]
    gates = locking_gates(sources)
    plan = job["local_check"]
    setup = [statement for name in plan["setup"] for statement in gates[name]]
    setup_kinds = [statement_kind(statement) for statement in setup]
    assert setup_kinds[-1] == "COMMIT" and set(setup_kinds[:-1]) == {"CREATE TABLE", "INSERT"}, job["id"]
    final, = gates[plan["final"]]
    assert statement_kind(final) == "SELECT", plan["final"]
    final = ZOS_ISOLATION.sub("", final)
    used = set(plan["setup"])
    decimals = plan["decimal_columns"]
    baseline = run_lab("SELECT ACCOUNT_ID, OPENING_BALANCE AS BALANCE FROM BANK_ACCOUNT ORDER BY ACCOUNT_ID;",
                       number, "read-only", decimals, seed)
    assert baseline.rstrip("\n").splitlines() in (
        section.splitlines() for section in expected.strip().split("\n\n")
    ), job["id"]

    for sequence in plan["rehearsals"]:
        assert sequence and len({name[0] for name in sequence}) == 1, sequence
        changes = [statement for name in sequence for statement in gates[name]]
        kinds = [statement_kind(statement) for statement in changes]
        assert kinds[-1] == "ROLLBACK" and set(kinds[:-1]) == {"UPDATE"}, sequence
        result = run_lab("\n".join(setup + changes + [final]), number, "transaction",
                         decimals, seed, single_row_updates=True)
        assert result == baseline, (job["id"], sequence, result)
        used.update(sequence)

    # Read-only units can end with a cleanup rollback outside the rehearsals.
    for name, statements in gates.items():
        if name not in used:
            kinds = [statement_kind(statement) for statement in statements]
            if kinds[-1] == "ROLLBACK":
                kinds.pop()
            assert all(kind in SELECTS for kind in kinds), name


def query_tokens(sql):
    lines = [line for line in sql.splitlines() if not line.lstrip().startswith("--")]
    tokens = SQL_TOKEN.findall("\n".join(lines).strip().removesuffix(";"))
    return [token if token.startswith("'") else token.upper() for token in tokens]


def check_access_path(number, sources, job, expected, seed):
    assert len(sources) == 2, job["id"]
    source, companion = sources
    result = run_lab(source, number, job["local_execution"], job["decimal_columns"], seed)
    assert result == expected, job["id"]
    statements = list(sql_statements(source))
    reference = query_tokens(statements[-1])
    query_numbers = set()
    plan_queries = []
    indexes = []
    for statement in sql_statements(companion):
        clean = LEADING_COMMENTS.sub("", statement).strip()
        explain = EXPLAIN.fullmatch(clean)
        if explain:
            query_number, query = explain.groups()
            assert query_number not in query_numbers, (job["id"], query_number)
            assert query_tokens(query) == reference, (job["id"], query)
            query_numbers.add(query_number)
        elif re.match(r"SELECT\b", clean, re.I):
            tokens = query_tokens(clean)
            assert {"PLAN_TABLE", "QUERYNO", "ACCESSTYPE", "ACCESSNAME", "MATCHCOLS"} <= set(tokens), clean
            plan_queries.extend(tokens)
        elif re.match(r"CREATE\s+(?:UNIQUE\s+)?INDEX\s+M13_\w+\s+ON\s+M13_\w+\b", clean, re.I):
            indexes.append(statement)
        else:
            assert re.fullmatch(r"COMMIT\s*;", clean, re.I), clean
    assert query_numbers and query_numbers <= set(plan_queries), job["id"]
    if indexes:
        indexed = "\n".join([*statements[:-1], *indexes, "COMMIT;", statements[-1]])
        result = run_lab(indexed, number, job["local_execution"], job["decimal_columns"], seed)
        assert result == expected, job["id"]


def run_capstone_lab(database, source, number, job):
    statements = list(sql_statements(source))
    kinds = [statement_kind(statement) for statement in statements]
    replay = job["id"] == "DB17L03"
    boundary = "ROLLBACK" if replay else "COMMIT"
    assert len(kinds) >= 3 and kinds[-1] in SELECTS and kinds[-2] == boundary, job["id"]
    assert set(kinds[:-1]) <= WRITES | BOUNDARIES, job["id"]
    database.set_authorizer(working_table_authorizer(f"M{number:02}_"))
    before = database.total_changes
    cursor = execute_statements(database, statements, kinds)
    if replay:
        assert database.total_changes == before, "The clean replay changed rows"
    return result_text(cursor, job["decimal_columns"])


def rows_with_money(database, sql, money_columns):
    return [
        tuple(Decimal(fixed_money(value)) if index in money_columns and value is not None else value
              for index, value in enumerate(row))
        for row in database.execute(sql)
    ]


def check_capstone_stage(database):
    fixture = fixture_rows()
    accounts = rows_with_money(
        database, "SELECT ACCOUNT_ID, ACCOUNT_NAME, OPENING_BALANCE FROM M16_ACCOUNT ORDER BY ACCOUNT_ID", {2}
    )
    assert accounts == fixture["BANK_ACCOUNT"], "The opening accounts differ from the source"
    by_line = {row[0]: row for row in fixture["BANK_TXN"]}
    outcomes = {line: (status, reason) for line, status, reason in fixture["BANK_OUTCOME"]}
    lineage = {
        "CLEAN": clean_rows(),
        "HELD": [(line, line, record[-1]) for line, record in by_line.items()],
    }
    expected = []
    for run, rows in lineage.items():
        for feed, held, raw in rows:
            _, ident, op, origin, destination, _, amount, _ = by_line[held]
            status, reason = outcomes[held]
            expected.append((run, feed, held, raw, ident, op, origin, destination, amount, status, reason))
    statement = (
        "SELECT RUN_ID, SOURCE_LINE, HELD_LINE, RAW_RECORD, TXN_ID, OPERATION, "
        "FROM_ACCOUNT, TO_ACCOUNT, AMOUNT, STATUS, REASON FROM M16_STAGE "
        "ORDER BY RUN_ID, SOURCE_LINE"
    )
    assert rows_with_money(database, statement, {8}) == expected, "Staged lineage differs from the source"
    controls = database.execute(
        "SELECT RUN_ID, INPUT_ROWS, ACCEPTED_ROWS, REJECTED_ROWS, DECISION "
        "FROM M16_CONTROL ORDER BY RUN_ID"
    ).fetchall()
    assert controls == [("CLEAN", 4, 4, 0, "CANDIDATE"), ("HELD", 12, 4, 8, "HOLD")]
    proposed = rows_with_money(
        database, "SELECT RUN_ID, ACCOUNT_ID, PROPOSED_BALANCE FROM M16_PROPOSAL ORDER BY RUN_ID, ACCOUNT_ID", {2}
    )
    reference = proposal_balances()
    assert proposed == [(run, account, balance) for run in lineage for account, balance in reference]


def check_capstone_post(database):
    assert database.execute("SELECT RUN_ID, PHASE FROM M17_BATCH").fetchall() == [("CLEAN", "POSTED")]
    eligibility = database.execute("SELECT RUN_ID, ELIGIBLE FROM M17_GATE ORDER BY RUN_ID").fetchall()
    assert eligibility == [("CLEAN", "Y"), ("HELD", "N")]
    receipts = database.execute(
        "SELECT SOURCE_LINE, HELD_LINE, RAW_RECORD FROM M17_RECEIPT ORDER BY SOURCE_LINE"
    ).fetchall()
    assert receipts == clean_rows()
    probes = database.execute("SELECT RUN_ID, PHASE, RECEIPTS, LEGS, BALANCE_DIFFS FROM M17_PROBE").fetchall()
    assert probes == [("CLEAN", "READY", 0, 0, 0)]
    expected_legs = []
    for feed, _, payload in receipts:
        operation, origin, destination = payload[8], payload[9:14], payload[14:19]
        amount = Decimal(payload[19:28]).scaleb(-2)
        expected_legs.append((feed, 1, origin, amount if operation == "D" else -amount))
        if operation == "T":
            expected_legs.append((feed, 2, destination, amount))
    legs = rows_with_money(database, "SELECT SOURCE_LINE, LEG_NO, ACCOUNT_ID, DELTA FROM M17_LEG ORDER BY 1, 2", {3})
    assert legs == expected_legs, "Persisted legs differ from the accepted clean records"
    balances = rows_with_money(database, "SELECT ACCOUNT_ID, BALANCE FROM M17_BALANCE ORDER BY ACCOUNT_ID", {1})
    assert balances == proposal_balances(), "The final balances differ from the COBOL and JCL proposals"


def check_source(path, spec, page):
    source = (TRACK / path).read_text(encoding="ascii")
    physical = source.splitlines()
    assert all(len(line) <= 72 for line in physical), path
    assert [entry["line"] for entry in spec["explanations"]] == list(range(1, len(physical) + 1)), path
    assert all(entry["text"].strip() for entry in spec["explanations"]), path
    assert page.sources[path.name] == source and page.tables[path.name] == len(physical), path
    return source, len(physical)


def check_module(number, seed, cobc, capstone_database=None):
    lesson, bank, exercises = load_pack(number)
    assert lesson["module"] == number and len(lesson["sections"]) == 14, number
    assert len(bank["jobs"]) == 3 and len(exercises) == 14, number
    for exercise in exercises:
        assert all(exercise[key].strip() for key in ("title", "task", "self_check")), exercise
    html = (TRACK / "modules" / lesson["slug"]).read_text(encoding="utf-8")
    page = Page()
    page.feed(html)
    assert page.exercises == 14 and html.count("<summary>Check your work</summary>") == 14, number
    assert {section["id"] for section in lesson["sections"]} <= page.ids, number
    assert set(exercise["id"] for exercise in exercises) <= page.ids, number
    source_count = sum(len(lab_sources(number, job)) for job in bank["jobs"])
    assert len(page.sources) == len(page.tables) == source_count and len(page.expected) == 3, number

    lines = 0
    execution = bank.get("execution", "read-only")
    for job in bank["jobs"]:
        source_file, output_file = lab_paths(number, job)
        inspected = [check_source(path, spec, page) for path, spec in lab_sources(number, job)]
        sources = [source for source, _ in inspected]
        source = sources[0]
        expected = (TRACK / output_file).read_text(encoding="ascii")
        assert page.expected[output_file.name] == expected, output_file
        if execution == "embedded-cobol":
            check_embedded(source, seed, job, expected, cobc)
        elif execution == "locking":
            check_locking(number, sources, job, expected, seed)
        elif execution == "access-path":
            check_access_path(number, sources, job, expected, seed)
        elif execution == "capstone-sql":
            result = run_capstone_lab(capstone_database, source, number, job)
            assert result == expected, f"{source_file}\nObserved:\n{result}\nExpected:\n{expected}"
        elif execution not in ("db2-jcl", "utilities"):
            result = run_lab(source, number, execution, job["decimal_columns"], seed)
            assert result == expected, f"{source_file}\nObserved:\n{result}\nExpected:\n{expected}"
        lines += sum(count for _, count in inspected)
    if execution == "db2-jcl":
        check_decks(number, bank)
    if execution == "utilities":
        check_utility_labs(number, bank)
    return lines, len(exercises), len(bank["jobs"]), execution


def check_markdown():
    for path in TRACK.rglob("*.md"):
        content = path.read_text(encoding="utf-8")
        assert "\ufffd" not in content, path
        for ref in re.findall(r"\[[^\]]+\]\(([^)\s]+)\)", content):
            url = urlsplit(ref)
            if url.scheme or url.netloc:
                continue
            target = (path.parent / unquote(url.path)).resolve() if url.path else path.resolve()
            assert target.is_relative_to(ROOT) and target.is_file(), (path, ref)
            if url.fragment and target.suffix == ".html":
                page = Page()
                page.feed(target.read_text(encoding="utf-8"))
                assert unquote(url.fragment) in page.ids, (path, ref)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--cobc", default="cobc", help="Local GnuCOBOL compiler command or path")
    parser.add_argument("--require-cobc", action="store_true", help="Require the COBOL output replay")
    args = parser.parse_args()
    cobc = shutil.which(args.cobc)
    if args.require_cobc and not cobc:
        parser.error(f"GnuCOBOL compiler is unavailable: {args.cobc}")

    with closing(sqlite3.connect(":memory:")) as database:
        seed = check_fixture(database)
    numbers = lesson_numbers()
    with closing(sqlite3.connect(":memory:", isolation_level=None)) as capstone_database:
        if 16 in numbers:
            clean = (CAPSTONE / "clean-input.sql").read_text(encoding="ascii")
            assert clean == clean_setup_sql(), "The clean setup differs from the original JCL input"
            capstone_database.execute("PRAGMA foreign_keys = ON")
            capstone_database.executescript(seed + "\n" + clean)
            capstone_database.execute("BEGIN")
        checked = [check_module(number, seed, cobc, capstone_database) for number in numbers]
        if 16 in numbers:
            check_capstone_stage(capstone_database)
        if 17 in numbers:
            check_capstone_post(capstone_database)
    modes = Counter()
    for _, _, lab_count, execution in checked:
        modes[execution] += lab_count
    check_markdown()
    print("PASS: COBOL source rows and held-run outcomes match the shared seed.")
    embedded_count = modes.pop("embedded-cobol", 0)
    deck_count = modes.pop("db2-jcl", 0)
    locking_count = modes.pop("locking", 0)
    access_path_count = modes.pop("access-path", 0)
    utility_count = modes.pop("utilities", 0)
    capstone_count = modes.pop("capstone-sql", 0)
    print(f"PASS: {sum(modes.values())} result tables match isolated SQLite runs"
          f" ({', '.join(f'{count} {mode}' for mode, count in modes.items())}).")
    if embedded_count and cobc:
        print(f"PASS: {embedded_count} embedded SQL programs match via SQLite result replay in GnuCOBOL.")
    elif embedded_count:
        print(f"PASS: SQL extraction and fixture queries for {embedded_count} COBOL programs. "
              "GnuCOBOL executable evidence skipped because cobc is unavailable.")
    if deck_count:
        print(f"PASS: {deck_count} JCL decks agree on the member, libraries, bind and run handoff.")
    if locking_count:
        print(f"PASS: {locking_count} two-session SQL labs restore the baseline in isolated SQLite rehearsals.")
    if access_path_count:
        print(f"PASS: {access_path_count} access-path labs match SQLite result rows and their Db2 EXPLAIN queries.")
    if utility_count:
        print(f"PASS: {utility_count} utility labs use consistent private resources and recovery evidence.")
    if capstone_count:
        print(f"PASS: {capstone_count} sequential capstone labs reconcile the original COBOL and JCL evidence.")
    if 17 in numbers:
        print("PASS: Held input is ineligible, the private post matches all three balances, and the replay changes no rows.")
    print(f"PASS: {sum(pack[0] for pack in checked)} annotated source lines and"
          f" {sum(pack[1] for pack in checked)} rendered self-checks across {len(checked)} lessons.")
    if interview := authoring_packs(TRACK):
        html = (TRACK / "modules" / INTERVIEW_MODULE["slug"]).read_text(encoding="utf-8")
        page = Page()
        page.feed(html)
        verify_workshop(TRACK, interview, page, html)
        questions, followups, reported = workshop_counts(interview)
        print(f"PASS: Db2 Interview Workshop has {questions} scenarios, {followups} answered follow-ups and"
              f" {reported} reported-topic cards across three roles.")


if __name__ == "__main__":
    main()
