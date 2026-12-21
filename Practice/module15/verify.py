#!/usr/bin/env python3
"""Build Module 15 and verify it with isolated files and an independent ledger."""
import argparse
from collections import Counter
from contextlib import contextmanager
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
PROGRAMS = ("M15P01_CONTROL", "M15P02_LOOKUP", "M15C01_BANK")
OUTPUTS = ("bank-report.txt", "bank-rejects.txt", "bank-audit.txt", "bank-accounts-proposed.txt")
MAX_CENTS = 999999999


def check(condition, message):
    if not condition:
        raise AssertionError(message)


def lines(records):
    return "\n".join(records) + ("\n" if records else "")


def account(ident=10001, name="Sample Customer", cents=100000):
    return f"{ident:05d}{name:<20}{cents:09d}"


def transaction(ident=1, kind="D", source=10001, target=0, cents=10000):
    return f"{ident:08d}{kind}{source:05d}{target:05d}{cents:09d}"


def header(batch="20261212"):
    return "H" + batch


def detail(ident=10001, cents=10000):
    return f"D{ident:05d}{cents:09d}"


def trailer(count=1, cents=10000):
    return f"T{count:05d}{cents:011d}"


def count(report, label, expected):
    match = re.search(re.escape(label) + r"\s*(\d+)", report)
    check(match is not None and int(match.group(1)) == expected,
          f"Wrong/missing {label}, expected {expected}:\n{report}")


def amount(report, label, expected):
    match = re.search(re.escape(label) + r"\s*\$?\s*([\d,]+)\.(\d{2})", report)
    check(match is not None, f"Missing amount {label}:\n{report}")
    actual = int(match.group(1).replace(",", "")) * 100 + int(match.group(2))
    check(actual == expected, f"{label}: expected {expected} cents, got {actual}")


def bank_oracle(master, records):
    """Independent integer-cent model: reject every ambiguous duplicate ID."""
    balances = {int(row[:5]): int(row[25:]) for row in master}
    opening = sum(balances.values())
    sortable = [(index, row) for index, row in enumerate(records, 1)
                if len(row) == 28 and row[:8].isdigit() and int(row[:8]) > 0]
    repetitions = Counter(row[:8] for _, row in sortable)
    accepted = []
    rejected = {index for index, row in enumerate(records, 1)
                if not (len(row) == 28 and row[:8].isdigit() and int(row[:8]) > 0)}
    deposits = withdrawals = transfers = 0
    for index, row in sorted(sortable, key=lambda pair: (int(pair[1][:8]), pair[0])):
        if repetitions[row[:8]] > 1 or not row[9:].isdigit():
            rejected.add(index)
            continue
        kind, source, target, cents = row[8], int(row[9:14]), int(row[14:19]), int(row[19:])
        if (kind not in "DWT" or source not in balances or cents <= 0
                or (kind in "DW" and target != 0)
                or (kind == "T" and (target not in balances or target == source))):
            rejected.add(index)
            continue
        if kind == "D":
            if balances[source] + cents > MAX_CENTS:
                rejected.add(index)
                continue
            balances[source] += cents
            deposits += cents
        elif kind == "W":
            if cents > balances[source]:
                rejected.add(index)
                continue
            balances[source] -= cents
            withdrawals += cents
        else:
            if cents > balances[source] or balances[target] + cents > MAX_CENTS:
                rejected.add(index)
                continue
            balances[source] -= cents
            balances[target] += cents
            transfers += cents
        accepted.append((row[:8], kind, f"{source:05d}", f"{target:05d}", cents))
    proposed = [row[:25] + f"{balances[int(row[:5])]:09d}" for row in master]
    return {"balances": balances, "opening": opening, "closing": sum(balances.values()),
            "deposits": deposits, "withdrawals": withdrawals, "transfers": transfers,
            "accepted": accepted, "rejected": rejected, "proposed": proposed}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cobc", default="cobc")
    parser.add_argument("--capture-json", type=Path)
    args = parser.parse_args()
    compiler = shutil.which(args.cobc)
    if compiler is None:
        print(f"Compiler not found: {args.cobc}", file=sys.stderr)
        return 2
    passed, failures, captured = 0, [], {}
    with tempfile.TemporaryDirectory(prefix="cobol-module15-") as temporary:
        build = Path(temporary)
        executables = {}
        for name in PROGRAMS:
            executable = build / name
            result = subprocess.run([compiler, "-x", "-Wall", "-debug", "-I",
                                     str(ROOT / "programs/copybooks"), "-o", str(executable),
                                     str(ROOT / "programs" / (name + ".cbl"))],
                                    text=True, capture_output=True, timeout=90)
            check(result.returncode == 0, f"Compile failed {name}:\n{result.stdout}{result.stderr}")
            if result.stdout or result.stderr:
                print(result.stdout + result.stderr, end="")
            if not executable.exists() and executable.with_suffix(".exe").exists():
                executable = executable.with_suffix(".exe")
            executables[name] = executable
            print("COMPILED", name, flush=True)

        @contextmanager
        def case(name):
            nonlocal passed
            try:
                with tempfile.TemporaryDirectory(prefix="case-", dir=build) as directory:
                    yield Path(directory)
            except (AssertionError, OSError, subprocess.SubprocessError) as error:
                failures.append((name, str(error)))
                print(f"FAIL {name}: {error}", flush=True)
                return
            passed += 1
            print("PASS", name, flush=True)

        def write(folder, name, text):
            (folder / name).write_text(text, encoding="ascii")

        def read(folder, name):
            return (folder / name).read_text(encoding="ascii")

        def run(folder, name, expected=0, arguments=(), batchin=True):
            environment = os.environ.copy()
            environment.pop("BATCHIN", None)
            if batchin:
                environment["BATCHIN"] = str(folder / ("control-batch.txt" if batchin is True else batchin))
            result = subprocess.run([str(executables[name]), *arguments], cwd=folder,
                                    env=environment, text=True, capture_output=True, timeout=20)
            check(result.returncode == expected,
                  f"{name}: expected {expected}, got {result.returncode}\n{result.stdout}\n{result.stderr}")
            return result.stdout

        with case("CONTROL sample, environment binding, and trailer totals") as folder:
            original = (HERE / "control-batch.txt").read_text(encoding="ascii")
            write(folder, "control-batch.txt", original)
            console = run(folder, PROGRAMS[0])
            report = read(folder, "control-report.txt")
            count(report, "DETAIL COUNT:", 3)
            amount(report, "COMPUTED TOTAL:", 300000)
            check("VALIDATED OK" in report, "Control sample missing success")
            check(read(folder, "control-batch.txt") == original, "Control input changed")
            captured[PROGRAMS[0]] = {"stdout": console, "returncode": 0,
                                      "files": {"control-report.txt": report}}

        for records, label in (([], "empty input"),
                               ([detail(), trailer()], "missing header"),
                               ([header(), detail()], "missing trailer"),
                               ([header(), header(), trailer(0, 0)], "duplicate header"),
                               ([detail(), header(), trailer()], "late header"),
                               ([header(), detail(), trailer(), detail()], "data after trailer"),
                               ([header(), detail(), trailer(), trailer()], "duplicate trailer"),
                               ([header(), detail(), trailer(2, 10000)], "count mismatch"),
                               ([header(), detail(), trailer(1, 9999)], "total mismatch"),
                               (["H2026X212", trailer(0, 0)], "nonnumeric header"),
                               ([header(), "D10X01000010000", trailer()], "nonnumeric detail"),
                               ([header(), detail()[:-1], trailer()], "short record"),
                               ([header(), detail() + "X", trailer()], "long record"),
                               ([header(), detail(), "T0000X00000010000"], "nonnumeric trailer")):
            with case("CONTROL rejects " + label) as folder:
                write(folder, "control-batch.txt", lines(records))
                run(folder, PROGRAMS[0], 8)
                check("VALIDATED OK" not in read(folder, "control-report.txt"), "Bad batch marked success")
        with case("CONTROL zero-detail batch") as folder:
            write(folder, "control-batch.txt", lines([header(), trailer(0, 0)]))
            run(folder, PROGRAMS[0])
            count(read(folder, "control-report.txt"), "DETAIL COUNT:", 0)
        with case("CONTROL input path with spaces") as folder:
            write(folder, "feed with spaces.txt", lines([header(), detail(), trailer()]))
            run(folder, PROGRAMS[0], batchin="feed with spaces.txt")
        for present in (False, True):
            with case("CONTROL missing " + ("file" if present else "BATCHIN") + " preserves output") as folder:
                write(folder, "control-report.txt", "KEEP\n")
                run(folder, PROGRAMS[0], 12, batchin=present)
                check(read(folder, "control-report.txt") == "KEEP\n", "Missing input replaced report")
        with case("CONTROL reserved input name preserves source") as folder:
            source = lines([header(), detail(), trailer()])
            write(folder, "control-report.txt", source)
            run(folder, PROGRAMS[0], 12, batchin="control-report.txt")
            check(read(folder, "control-report.txt") == source, "Input/report collision destroyed source")
        with case("CONTROL output open failure") as folder:
            write(folder, "control-batch.txt", lines([header(), detail(), trailer()]))
            (folder / "control-report.txt").mkdir()
            run(folder, PROGRAMS[0], 12)
        with case("CONTROL rejects arguments") as folder:
            run(folder, PROGRAMS[0], 12, ("unexpected",))

        with case("LOOKUP sample found and absent results") as folder:
            for filename in ("lookup-accounts.txt", "lookup-requests.txt"):
                write(folder, filename, (HERE / filename).read_text(encoding="ascii"))
            console = run(folder, PROGRAMS[1], 4)
            report = read(folder, "lookup-report.txt")
            for label, expected in (("REQUESTS:", 3), ("FOUND:", 2), ("NOT FOUND:", 1), ("INVALID:", 0)):
                count(report, label, expected)
            check("REQUEST 99999 STATUS NOT-FOUND" in report, "Missing absent-account result")
            captured[PROGRAMS[1]] = {"stdout": console, "returncode": 4,
                                      "files": {"lookup-report.txt": report}}
        with case("LOOKUP empty request stream") as folder:
            write(folder, "lookup-accounts.txt", lines([account()]))
            write(folder, "lookup-requests.txt", "")
            run(folder, PROGRAMS[1])
            count(read(folder, "lookup-report.txt"), "REQUESTS:", 0)
        for request in ("X0001", "1000", "100010", ""):
            with case("LOOKUP invalid request " + repr(request)) as folder:
                write(folder, "lookup-accounts.txt", lines([account()]))
                write(folder, "lookup-requests.txt", lines(["99999", request]))
                run(folder, PROGRAMS[1], 8)
                count(read(folder, "lookup-report.txt"), "INVALID:", 1)
        for missing in ("lookup-accounts.txt", "lookup-requests.txt"):
            with case("LOOKUP missing input " + missing) as folder:
                write(folder, "lookup-accounts.txt", lines([account()]))
                write(folder, "lookup-requests.txt", "10001\n")
                (folder / missing).unlink()
                write(folder, "lookup-report.txt", "KEEP\n")
                run(folder, PROGRAMS[1], 12)
                check(read(folder, "lookup-report.txt") == "KEEP\n", "Missing input replaced lookup report")
        with case("LOOKUP output open failure") as folder:
            write(folder, "lookup-accounts.txt", lines([account()]))
            write(folder, "lookup-requests.txt", "10001\n")
            (folder / "lookup-report.txt").mkdir()
            run(folder, PROGRAMS[1], 12)
        with case("LOOKUP rejects arguments") as folder:
            run(folder, PROGRAMS[1], 12, ("unexpected",))

        def verify_bank(folder, master, records):
            expected = bank_oracle(master, records)
            proposed = read(folder, "bank-accounts-proposed.txt").splitlines()
            check(proposed == expected["proposed"],
                  f"Wrong proposed account balances/names:\nexpected {expected['proposed']}\nactual {proposed}")
            report = read(folder, "bank-report.txt")
            count(report, "READ RECORDS:", len(records))
            count(report, "ACCEPTED RECORDS:", len(expected["accepted"]))
            count(report, "REJECTED RECORDS:", len(expected["rejected"]))
            for label, key in (("OPENING TOTAL:", "opening"), ("DEPOSIT TOTAL:", "deposits"),
                               ("WITHDRAWAL TOTAL:", "withdrawals"), ("TRANSFER TOTAL:", "transfers"),
                               ("CLOSING TOTAL:", "closing")):
                amount(report, label, expected[key])
            check("RECONCILIATION: OK" in report, "Missing reconciliation evidence")
            check(expected["closing"] == expected["opening"] + expected["deposits"] - expected["withdrawals"],
                  "Independent ledger did not reconcile")
            check(("PROPOSAL WITH REJECTS" in report) == bool(expected["rejected"]), "Wrong proposal outcome")
            rejects = read(folder, "bank-rejects.txt")
            reject_lines = re.findall(r"LINE (\d{7})", rejects)
            check(Counter(map(int, reject_lines)) == Counter(expected["rejected"]),
                  f"Missing/duplicate/wrong reject source lines: {rejects}")
            for index in expected["rejected"]:
                if records[index - 1]:
                    check(records[index - 1] in rejects, "Reject omitted original record")
            audit = read(folder, "bank-audit.txt")
            matches = re.findall(r"TXN=(\d{8}) TYPE=([DWT]) FROM=(\d{5}) TO=(\d{5}) AMOUNT=\s*\$?\s*([\d,]+)\.(\d{2})", audit)
            actual = [(tid, kind, source, target, int(whole.replace(",", "")) * 100 + int(cents))
                      for tid, kind, source, target, whole, cents in matches]
            check(actual == expected["accepted"], f"Audit differs from accepted posting order:\n{actual}\n{expected['accepted']}\n{audit}")
            return expected

        with case("BANK supplied capstone reconciles to independent ledger") as folder:
            master_text = (HERE / "bank-accounts.txt").read_text(encoding="ascii")
            transactions_text = (HERE / "bank-transactions.txt").read_text(encoding="ascii")
            master, records = master_text.splitlines(), transactions_text.splitlines()
            write(folder, "bank-accounts.txt", master_text)
            write(folder, "bank-transactions.txt", transactions_text)
            oracle = bank_oracle(master, records)
            returncode = 4 if oracle["rejected"] else 0
            console = run(folder, PROGRAMS[2], returncode)
            verify_bank(folder, master, records)
            check(read(folder, "bank-accounts.txt") == master_text, "Original master changed")
            check(read(folder, "bank-transactions.txt") == transactions_text, "Transaction input changed")
            captured[PROGRAMS[2]] = {"stdout": console, "returncode": returncode,
                                      "files": {filename: read(folder, filename) for filename in OUTPUTS}}

        base = [account(10001, "First Customer", 100000), account(20002, "Second Customer", 20000)]
        bank_cases = [
            (base, [], "empty transactions"),
            (base, [transaction(3, "T", 10001, 20002, 25000), transaction(1, "D", cents=5000), transaction(2, "W", cents=1000)], "global posting order"),
            ([account(cents=0)], [transaction(2, "W", cents=5000), transaction(1, "D", cents=5000)], "sort deposit before withdrawal"),
            (base, [transaction(1), transaction(1, cents=20000)], "all duplicate IDs rejected"),
            (base, [transaction(1), transaction(1, cents=20000), transaction(1, cents=30000)], "three duplicate IDs rejected"),
            (base, [transaction(1), transaction(1)[:-1] + "X"], "duplicate with malformed payload"),
            (base, [transaction(1, "T", 10001, 20002, 100001)], "insufficient transfer changes neither balance"),
            ([account(10001, cents=10000), account(20002, cents=MAX_CENTS)], [transaction(1, "T", 10001, 20002, 1)], "destination overflow changes neither balance"),
            ([account(cents=MAX_CENTS)], [transaction(cents=1)], "deposit overflow"),
            (base, [transaction(1, "W", cents=100001)], "insufficient withdrawal"),
            (base, [transaction(1, "T", 10001, 10001, 100)], "self transfer"),
            (base, [transaction(1, "T", 10001, 99999, 100)], "missing transfer destination"),
            (base, [transaction(1, "D", 99999, 0, 100)], "missing primary account"),
            (base, [transaction(cents=0)], "zero amount"),
            (base, [transaction(1, "X")], "unknown operation"),
            (base, [transaction(1, "D", target=20002)], "deposit destination must be zero"),
            (base, [transaction(1, "W", target=20002)], "withdrawal destination must be zero"),
            (base, [transaction(0)], "zero transaction ID"),
            (base, ["X" + transaction()[1:]], "nonnumeric transaction ID"),
            (base, [transaction()[:9] + "X" + transaction()[10:]], "nonnumeric primary account"),
            (base, [transaction()[:14] + "X" + transaction()[15:]], "nonnumeric destination"),
            (base, [transaction()[:-1] + "X"], "nonnumeric amount"),
            (base, [transaction()[:-1]], "short transaction"),
            (base, [transaction() + "X"], "long transaction"),
            (base, [""], "blank transaction"),
            ([account(cents=0)], [transaction(cents=MAX_CENTS)], "maximum deposit into zero balance"),
            ([account(10001, cents=MAX_CENTS), account(20002, cents=0)], [transaction(1, "T", 10001, 20002, MAX_CENTS)], "all funds transferred to exact capacity"),
            (base, [transaction(1, "W", cents=100000)], "withdrawal leaves zero balance"),
            ([account(ident, "Capacity Account", 0) for ident in range(1, 101)], [transaction(source=100)], "100-account boundary"),
        ]
        for master, records, label in bank_cases:
            with case("BANK " + label) as folder:
                write(folder, "bank-accounts.txt", lines(master))
                write(folder, "bank-transactions.txt", lines(records))
                expected = bank_oracle(master, records)
                run(folder, PROGRAMS[2], 4 if expected["rejected"] else 0)
                verify_bank(folder, master, records)
                check(read(folder, "bank-accounts.txt") == lines(master), "Bank master mutated")

        bad_masters = {"empty": [], "short": [account()[:-1]], "long": [account() + "X"],
                       "nonnumeric ID": ["X" + account()[1:]], "zero ID": [account(0)],
                       "nonnumeric balance": [account()[:-1] + "X"],
                       "duplicate ID": [account(), account()],
                       "descending ID": [account(20002), account(10001)],
                       "101 accounts": [account(index, "Capacity Account", 0) for index in range(1, 102)]}
        for label, master in bad_masters.items():
            for program, source, request, outputs in (
                (PROGRAMS[1], "lookup-accounts.txt", "lookup-requests.txt", ("lookup-report.txt",)),
                (PROGRAMS[2], "bank-accounts.txt", "bank-transactions.txt", OUTPUTS),
            ):
                with case(program + " rejects master " + label + " before outputs") as folder:
                    write(folder, source, lines(master))
                    write(folder, request, "")
                    for filename in outputs:
                        write(folder, filename, "KEEP\n")
                    run(folder, program, 8)
                    for filename in outputs:
                        check(read(folder, filename) == "KEEP\n", "Bad master replaced " + filename)

        for missing in ("bank-accounts.txt", "bank-transactions.txt"):
            with case("BANK missing " + missing + " preserves outputs") as folder:
                write(folder, "bank-accounts.txt", lines(base))
                write(folder, "bank-transactions.txt", lines([transaction()]))
                (folder / missing).unlink()
                for filename in OUTPUTS:
                    write(folder, filename, "KEEP\n")
                run(folder, PROGRAMS[2], 12)
                for filename in OUTPUTS:
                    check(read(folder, filename) == "KEEP\n", "Missing input replaced " + filename)
        for filename in OUTPUTS:
            with case("BANK output failure " + filename) as folder:
                write(folder, "bank-accounts.txt", lines(base))
                write(folder, "bank-transactions.txt", lines([transaction()]))
                (folder / filename).mkdir()
                run(folder, PROGRAMS[2], 12)
                if (folder / "bank-report.txt").is_file():
                    report = read(folder, "bank-report.txt")
                    check("VALIDATED OK" not in report and "PROPOSAL WITH REJECTS" not in report,
                          "Output I/O failure printed a completed proposal footer")
        with case("BANK rejects arguments") as folder:
            run(folder, PROGRAMS[2], 12, ("unexpected",))

    if failures:
        print(f"{len(failures)} cases failed; {passed} passed.", file=sys.stderr)
        return 1
    if args.capture_json:
        args.capture_json.parent.mkdir(parents=True, exist_ok=True)
        args.capture_json.write_text(json.dumps(captured, indent=2), encoding="utf-8")
    print(f"All {passed} Module 15 regression cases passed.")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (AssertionError, OSError, subprocess.SubprocessError) as error:
        print("FAIL:", error, file=sys.stderr)
        raise SystemExit(1)
