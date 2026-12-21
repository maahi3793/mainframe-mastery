#!/usr/bin/env python3
"""Compile and verify Module 13 in isolated temporary directories."""

import argparse
from collections import Counter, defaultdict
from contextlib import contextmanager
from decimal import Decimal
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
PROGRAMS = ("M13P01_SORT", "M13P02_MERGE", "M13C01_SALES")


def check(condition, message):
    if not condition:
        raise AssertionError(message)


def employee(dept="OPS", ident="10001", name="First employee", cents=10000):
    return f"{dept}{ident}{name:<20}{cents:09d}"


def sale(customer="10001", date="20261201", sequence="001", cents=10000):
    return f"{customer}{date}{sequence}{cents:09d}"


def line_text(records):
    return "\n".join(records) + ("\n" if records else "")


def sort_key(record):
    return record[:3], -int(record[28:37]), int(record[3:8])


def sale_key(record):
    return record[:5], record[5:13], record[13:16]


def summary_count(report, label, expected):
    match = re.search(re.escape(label) + r"\s*(\d+)", report)
    check(match is not None, f"Missing {label!r} in report:\n{report}")
    check(int(match.group(1)) == expected,
          f"{label} expected {expected}, got {match.group(1)}")


def summary_money(report, label, cents):
    match = re.search(re.escape(label) + r"\s*\$?\s*([\d,]+\.\d{2})", report)
    check(match is not None, f"Missing monetary value {label!r}:\n{report}")
    actual = Decimal(match.group(1).replace(",", ""))
    check(actual == Decimal(cents) / 100,
          f"{label} expected {Decimal(cents)/100}, got {actual}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cobc", default="cobc", help="Compiler name or path")
    parser.add_argument("--capture-json", type=Path,
                        help="Write captured sample results after all checks pass")
    args = parser.parse_args()
    compiler = shutil.which(args.cobc)
    if compiler is None:
        print(f"Compiler not found: {args.cobc}", file=sys.stderr)
        return 2
    captured = {}
    passed = 0
    failures = []
    with tempfile.TemporaryDirectory(prefix="cobol-module13-") as temporary:
        temp_root = Path(temporary)
        executables = {}
        for name in PROGRAMS:
            executable = temp_root / name
            result = subprocess.run(
                [compiler, "-x", "-Wall", "-debug", "-o", str(executable),
                 str(ROOT / "programs" / (name + ".cbl"))],
                text=True, capture_output=True, timeout=60)
            check(result.returncode == 0,
                  f"Compilation failed: {name}\n{result.stdout}{result.stderr}")
            if result.stdout or result.stderr:
                print(result.stdout + result.stderr, end="")
            if not executable.exists() and executable.with_suffix(".exe").exists():
                executable = executable.with_suffix(".exe")
            executables[name] = executable
            print(f"COMPILED {name}", flush=True)

        @contextmanager
        def case(name):
            nonlocal passed
            try:
                with tempfile.TemporaryDirectory(prefix="case-", dir=temp_root) as directory:
                    yield Path(directory)
            except (AssertionError, OSError, subprocess.SubprocessError) as error:
                failures.append((name, str(error)))
                print(f"FAIL {name}: {error}", flush=True)
                return
            passed += 1
            print(f"PASS {name}", flush=True)

        def write(folder, name, text):
            (folder / name).write_text(text, encoding="ascii")

        def read(folder, name):
            return (folder / name).read_text(encoding="ascii")

        def run(folder, name, expected=0, arguments=()):
            result = subprocess.run([str(executables[name]), *arguments], cwd=folder,
                                    text=True, capture_output=True, timeout=15)
            check(result.returncode == expected,
                  f"{name}: expected rc {expected}, got {result.returncode}\n"
                  f"stdout:\n{result.stdout}\nstderr:\n{result.stderr}")
            return result.stdout

        def merge_inputs(folder, east=None, west=None):
            write(folder, "branch-east.txt", line_text(east or []))
            write(folder, "branch-west.txt", line_text(west or []))

        # The ordering oracle uses Python tuples and integers independently
        # of the COBOL SD fields and SORT statement.
        with case("SORT supplied fixture, compound directions, stable ties") as folder:
            original = (HERE / "employees-unsorted.txt").read_text(encoding="ascii")
            write(folder, "employees-unsorted.txt", original)
            console = run(folder, PROGRAMS[0])
            output = read(folder, "employees-sorted.txt")
            records = original.splitlines()
            check(output.splitlines() == sorted(records, key=sort_key),
                  "SORT output differs from independently computed order")
            check(read(folder, "employees-unsorted.txt") == original, "SORT changed input")
            captured[PROGRAMS[0]] = {"stdout": console, "returncode": 0,
                                      "files": {"employees-sorted.txt": output}}

        with case("SORT empty source replaces stale output with empty file") as folder:
            write(folder, "employees-unsorted.txt", "")
            write(folder, "employees-sorted.txt", "OLD OUTPUT\n")
            run(folder, PROGRAMS[0])
            check(read(folder, "employees-sorted.txt") == "", "Empty SORT was not empty")

        with case("SORT missing source preserves output") as folder:
            write(folder, "employees-sorted.txt", "KEEP\n")
            run(folder, PROGRAMS[0], 2)
            check(read(folder, "employees-sorted.txt") == "KEEP\n", "Missing source replaced output")

        bad_employees = {
            "short row": employee()[:-1],
            "long row": employee() + "X",
            "nonnumeric employee ID": employee(ident="10A01"),
            "nonnumeric salary": employee()[:-1] + "A",
            "blank name": employee(name=""),
            "blank department": employee(dept="   "),
            "empty line": "",
        }
        for name, bad in bad_employees.items():
            with case("SORT rejects " + name + " before replacing output") as folder:
                write(folder, "employees-unsorted.txt", line_text([employee(), bad]))
                write(folder, "employees-sorted.txt", "KEEP\n")
                run(folder, PROGRAMS[0], 1)
                check(read(folder, "employees-sorted.txt") == "KEEP\n", "Invalid data replaced output")

        with case("SORT output open failure") as folder:
            write(folder, "employees-unsorted.txt", line_text([employee()]))
            (folder / "employees-sorted.txt").mkdir()
            run(folder, PROGRAMS[0], 2)

        with case("SORT unexpected argument preserves output") as folder:
            write(folder, "employees-sorted.txt", "KEEP\n")
            run(folder, PROGRAMS[0], 2, ("unexpected",))
            check(read(folder, "employees-sorted.txt") == "KEEP\n", "CLI failure replaced output")

        # MERGE is checked for sorted keys AND exact record multiplicities.
        # Equal keys from separate files have no portable source precedence.
        with case("MERGE supplied fixtures keep all records and duplicate keys") as folder:
            records = []
            originals = {}
            for filename in ("branch-east.txt", "branch-west.txt"):
                originals[filename] = (HERE / filename).read_text(encoding="ascii")
                write(folder, filename, originals[filename])
                records.extend(originals[filename].splitlines())
            console = run(folder, PROGRAMS[1])
            output = read(folder, "branches-merged.txt")
            merged = output.splitlines()
            check(Counter(merged) == Counter(records), "MERGE lost, duplicated, or changed a row")
            keys = [sale_key(record) for record in merged]
            check(keys == sorted(keys), "MERGE result is out of order")
            for filename, original in originals.items():
                check(read(folder, filename) == original, "MERGE changed an input")
            captured[PROGRAMS[1]] = {"stdout": console, "returncode": 0,
                                      "files": {"branches-merged.txt": output}}

        for side in ("east", "west"):
            with case("MERGE missing " + side + " preserves output") as folder:
                write(folder, "branch-" + ("west" if side == "east" else "east") + ".txt", "")
                write(folder, "branches-merged.txt", "KEEP\n")
                run(folder, PROGRAMS[1], 2)
                check(read(folder, "branches-merged.txt") == "KEEP\n", "Missing input replaced merge output")
            with case("MERGE rejects descending " + side + " input") as folder:
                values = [sale(customer="20002"), sale(customer="10001")]
                merge_inputs(folder, values if side == "east" else [],
                             values if side == "west" else [])
                write(folder, "branches-merged.txt", "KEEP\n")
                run(folder, PROGRAMS[1], 1)
                check(read(folder, "branches-merged.txt") == "KEEP\n", "Unsorted input replaced output")

        for east, west, label in (([], [], "both empty"),
                                  ([sale()], [], "west empty"),
                                  ([], [sale()], "east empty")):
            with case("MERGE handles " + label) as folder:
                merge_inputs(folder, east, west)
                run(folder, PROGRAMS[1])
                check(read(folder, "branches-merged.txt").splitlines() == east + west,
                      "Wrong empty-source MERGE result")

        bad_sales = {
            "short row": sale()[:-1], "long row": sale() + "X",
            "nonnumeric customer": sale(customer="10X01"),
            "nonnumeric date": sale(date="2026A201"),
            "nonnumeric sequence": sale(sequence="A01"),
            "nonnumeric amount": sale()[:-1] + "A", "empty line": "",
        }
        for name, bad in bad_sales.items():
            with case("MERGE rejects " + name) as folder:
                merge_inputs(folder, [bad], [])
                write(folder, "branches-merged.txt", "KEEP\n")
                run(folder, PROGRAMS[1], 1)
                check(read(folder, "branches-merged.txt") == "KEEP\n", "Invalid input replaced output")

        with case("MERGE equal keys and identical rows preserve multiplicity") as folder:
            values = [sale(), sale(), sale(cents=20000)]
            merge_inputs(folder, values, values)
            run(folder, PROGRAMS[1])
            check(Counter(read(folder, "branches-merged.txt").splitlines()) == Counter(values * 2),
                  "Duplicate records were removed")

        for records, label in (
            ([sale(date="20261202"), sale(date="20261201")], "date"),
            ([sale(sequence="002"), sale(sequence="001")], "sequence"),
        ):
            with case("MERGE rejects decreasing secondary " + label + " key") as folder:
                merge_inputs(folder, records, [])
                write(folder, "branches-merged.txt", "KEEP\n")
                run(folder, PROGRAMS[1], 1)
                check(read(folder, "branches-merged.txt") == "KEEP\n", "Secondary-key error replaced output")

        with case("MERGE output open failure") as folder:
            merge_inputs(folder, [sale()], [])
            (folder / "branches-merged.txt").mkdir()
            run(folder, PROGRAMS[1], 2)

        with case("MERGE unexpected argument") as folder:
            run(folder, PROGRAMS[1], 2, ("unexpected",))

        def verify_sales_report(report, records, rejected=0):
            valid = [row for row in records if len(row) == 25 and row.isdigit()]
            accepted = [row for row in valid if int(row[16:]) > 0]
            filtered = len(valid) - len(accepted)
            details = re.findall(
                r"^DETAIL (\d{5}) DATE (\d{8}) SEQ (\d{3}) AMOUNT\s*\$\s*([\d,]+\.\d{2})\s*$",
                report, flags=re.MULTILINE)
            actual_details = [(customer, date, sequence,
                               int(Decimal(amount.replace(",", "")) * 100))
                              for customer, date, sequence, amount in details]
            expected_details = [(row[:5], row[5:13], row[13:16], int(row[16:]))
                                for row in sorted(accepted, key=sale_key)]
            check(actual_details == expected_details,
                  f"Sales DETAIL order/content differs, including stable ties:\n"
                  f"expected {expected_details}\nactual {actual_details}")
            summary_count(report, "READ RECORDS:", len(records))
            summary_count(report, "ACCEPTED RECORDS:", len(accepted))
            summary_count(report, "FILTERED RECORDS:", filtered)
            summary_count(report, "REJECTED RECORDS:", rejected)
            totals = defaultdict(int)
            for row in accepted:
                totals[row[:5]] += int(row[16:])
            for customer, cents in totals.items():
                summary_money(report, "CUSTOMER " + customer + " SUBTOTAL", cents)
            check(len(re.findall(r"CUSTOMER \d{5} SUBTOTAL", report)) == len(totals),
                  "Extra, repeated, or missing customer subtotal")
            summary_money(report, "GRAND TOTAL:", sum(totals.values()))
            if rejected:
                check("VALIDATION FAILED" in report, "Invalid run not marked as failed")
            else:
                check("VALIDATION FAILED" not in report, "Valid run marked as failed")

        with case("SALES supplied fixture: filter, reject, subtotals, grand total") as folder:
            original = (HERE / "sales-unsorted.txt").read_text(encoding="ascii")
            records = original.splitlines()
            write(folder, "sales-unsorted.txt", original)
            console = run(folder, PROGRAMS[2], 1)
            report = read(folder, "sales-report.txt")
            rejects = read(folder, "sales-rejects.txt")
            verify_sales_report(report, records, rejected=1)
            bad = [row for row in records if not (len(row) == 25 and row.isdigit())]
            check(len(bad) == 1 and bad[0] in rejects, "Expected original bad row in rejects")
            check(read(folder, "sales-unsorted.txt") == original, "Sales input changed")
            captured[PROGRAMS[2]] = {"stdout": console, "returncode": 1,
                                      "files": {"sales-report.txt": report,
                                                "sales-rejects.txt": rejects}}

        with case("SALES valid variant and last customer subtotal") as folder:
            records = [sale(customer="20002", cents=2050),
                       sale(customer="10001", cents=10100),
                       sale(customer="20002", sequence="002", cents=3000)]
            write(folder, "sales-unsorted.txt", line_text(records))
            run(folder, PROGRAMS[2])
            verify_sales_report(read(folder, "sales-report.txt"), records)
            check(read(folder, "sales-rejects.txt") == "", "Valid input produced rejects")

        for records, label in (([], "empty file"),
                               ([sale(cents=0), sale(customer="20002", cents=0)], "all filtered")):
            with case("SALES handles " + label + " without fake subtotals") as folder:
                write(folder, "sales-unsorted.txt", line_text(records))
                run(folder, PROGRAMS[2])
                verify_sales_report(read(folder, "sales-report.txt"), records)

        for name, bad in bad_sales.items():
            with case("SALES rejects " + name + " before arithmetic") as folder:
                records = [bad, sale()]
                write(folder, "sales-unsorted.txt", line_text(records))
                run(folder, PROGRAMS[2], 1)
                verify_sales_report(read(folder, "sales-report.txt"), records, rejected=1)
                check("LINE" in read(folder, "sales-rejects.txt"), "No diagnostic line number")

        with case("SALES all rejected has no fake customer subtotal") as folder:
            records = ["BAD", sale()[:-1] + "X"]
            write(folder, "sales-unsorted.txt", line_text(records))
            run(folder, PROGRAMS[2], 1)
            verify_sales_report(read(folder, "sales-report.txt"), records, rejected=2)

        with case("SALES maximum field amounts and stable exact ties") as folder:
            records = [sale(cents=999999999), sale(cents=1025), sale(cents=999999999)]
            write(folder, "sales-unsorted.txt", line_text(records))
            run(folder, PROGRAMS[2])
            verify_sales_report(read(folder, "sales-report.txt"), records)

        with case("SALES missing input preserves both outputs") as folder:
            for name in ("sales-report.txt", "sales-rejects.txt"):
                write(folder, name, "KEEP\n")
            run(folder, PROGRAMS[2], 2)
            for name in ("sales-report.txt", "sales-rejects.txt"):
                check(read(folder, name) == "KEEP\n", "Missing input replaced " + name)

        for output in ("sales-report.txt", "sales-rejects.txt"):
            with case("SALES output open failure: " + output) as folder:
                write(folder, "sales-unsorted.txt", line_text([sale()]))
                (folder / output).mkdir()
                run(folder, PROGRAMS[2], 2)

        with case("SALES unexpected argument preserves output") as folder:
            write(folder, "sales-report.txt", "KEEP\n")
            run(folder, PROGRAMS[2], 2, ("unexpected",))
            check(read(folder, "sales-report.txt") == "KEEP\n", "CLI failure replaced report")

    if failures:
        print(f"{len(failures)} cases failed; {passed} passed.", file=sys.stderr)
        return 1
    if args.capture_json:
        args.capture_json.parent.mkdir(parents=True, exist_ok=True)
        args.capture_json.write_text(json.dumps(captured, indent=2), encoding="utf-8")
    print(f"All {passed} Module 13 regression cases passed.")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (AssertionError, OSError, subprocess.SubprocessError) as error:
        print(f"FAIL: {error}", file=sys.stderr)
        raise SystemExit(1)
