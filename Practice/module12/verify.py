#!/usr/bin/env python3
"""Compile Module 12 and check behavior in isolated temporary folders.

Run from any directory: python3 Practice/module12/verify.py
Requires an installed GnuCOBOL compiler; no dependencies or installs.
"""

import argparse
from contextlib import contextmanager
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile


HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
PROGRAMS = ("M12P01_SEQFILE", "M12P02_INDEXED", "M12C01_BATCH")


def employee(emp_id="10001", name="Grace Hopper", cents=1250000):
    return f"{emp_id}{name:<20}{cents:09d}"


def header():
    return "H20261211DEC-BATCH "


def detail(customer="12345", cents=1500075):
    return f"D{customer}{cents:09d}"


def trailer(count=1, cents=1500075):
    return f"T{count:05d}{cents:011d}"


def lines(*records):
    return "\n".join(records) + "\n"


def check(condition, message):
    if not condition:
        raise AssertionError(message)


def contains(text, *expected):
    for item in expected:
        check(item in text, f"Missing {item!r} in:\n{text}")


def count_is(text, label, expected):
    match = re.search(re.escape(label) + r"\s*(\d+)", text)
    check(match is not None, f"Missing count {label!r}:\n{text}")
    check(int(match.group(1)) == expected,
          f"Wrong {label}: expected {expected}, got {match.group(1)}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cobc", default="cobc",
                        help="GnuCOBOL compiler name or path")
    args = parser.parse_args()
    compiler = shutil.which(args.cobc)
    if compiler is None:
        print(f"Compiler not found: {args.cobc}. Install/configure "
              "GnuCOBOL first.", file=sys.stderr)
        return 2

    passed = 0
    with tempfile.TemporaryDirectory(prefix="cobol-module12-") as temp:
        temp_root = Path(temp)
        binaries = {}
        for program in PROGRAMS:
            target = temp_root / program
            command = [compiler, "-x", "-Wall", "-debug", "-o",
                       str(target), str(ROOT / "programs" /
                                        (program + ".cbl"))]
            result = subprocess.run(command, capture_output=True,
                                    text=True, timeout=60)
            check(result.returncode == 0,
                  f"Compilation failed: {program}\n{result.stdout}"
                  f"{result.stderr}")
            if result.stdout or result.stderr:
                print(result.stdout + result.stderr, end="")
            binaries[program] = target
            if not target.exists() and target.with_suffix(".exe").exists():
                binaries[program] = target.with_suffix(".exe")
            print(f"COMPILED {program}")

        @contextmanager
        def case(name):
            nonlocal passed
            with tempfile.TemporaryDirectory(prefix="case-",
                                               dir=temp_root) as folder:
                yield Path(folder)
            passed += 1
            print(f"PASS {name}")

        def write(folder, name, text):
            (folder / name).write_text(text, encoding="ascii")

        def read(folder, name):
            return (folder / name).read_text(encoding="ascii")

        def run(folder, program, expected=0, *arguments):
            result = subprocess.run([str(binaries[program]), *arguments],
                                    cwd=folder, capture_output=True,
                                    text=True, timeout=10)
            check(result.returncode == expected,
                  f"{program}: expected rc={expected}, "
                  f"got {result.returncode}\nstdout:\n{result.stdout}"
                  f"\nstderr:\n{result.stderr}")
            return result.stdout

        p1, p2, batch = PROGRAMS
        with case("employee fixture totals") as folder:
            shutil.copyfile(HERE / "employees.txt", folder / "employees.txt")
            stdout = run(folder, p1)
            contains(stdout, "valid=0000003", "invalid=0000000")
            report = read(folder, "employees-report.txt")
            contains(report, "EMPLOYEE 10001", "Grace Hopper", "25,200.75")
            count_is(report, "VALID EMPLOYEES:", 3)
            count_is(report, "INVALID EMPLOYEES:", 0)

        with case("employee optional path with spaces") as folder:
            write(folder, "custom employees.txt", lines(employee()))
            run(folder, p1, 0, str(folder / "custom employees.txt"))
            contains(read(folder, "employees-report.txt"), "12,500.00")

        with case("employee missing input preserves report") as folder:
            write(folder, "employees-report.txt", "KEEP REPORT\n")
            stdout = run(folder, p1, 2)
            contains(stdout, "INPUT OPEN failed:")
            check(read(folder, "employees-report.txt") == "KEEP REPORT\n",
                  "Missing input replaced the employee report")

        with case("employee reserved input name preserves data") as folder:
            original = lines(employee())
            write(folder, "employees-report.txt", original)
            run(folder, p1, 2, str(folder / "employees-report.txt"))
            check(read(folder, "employees-report.txt") == original,
                  "Input/output name collision truncated employee data")

        with case("employee empty input") as folder:
            write(folder, "employees.txt", "")
            run(folder, p1, 1)
            contains(read(folder, "employees-report.txt"), "EMPTY INPUT")

        with case("employee invalid fields and lengths") as folder:
            invalid = [employee("ABCDE"),
                       employee()[:-1] + "X",
                       employee(name=""),
                       employee()[:-1],
                       employee() + "0"]
            write(folder, "employees.txt", lines(*invalid, employee()))
            run(folder, p1, 1)
            report = read(folder, "employees-report.txt")
            count_is(report, "VALID EMPLOYEES:", 1)
            count_is(report, "INVALID EMPLOYEES:", 5)
            contains(report, "12,500.00")

        with case("employee output open failure") as folder:
            write(folder, "employees.txt", lines(employee()))
            (folder / "employees-report.txt").mkdir()
            contains(run(folder, p1, 2), "REPORT OPEN failed:")

        with case("batch fixture reconciles") as folder:
            shutil.copyfile(HERE / "transactions.txt",
                            folder / "transactions.txt")
            contains(run(folder, batch), "VALIDATED OK")
            report = read(folder, "batch-report.txt")
            contains(report, "48,500.25", "VALIDATED OK")
            count_is(report, "VALID DETAILS:", 4)
            count_is(report, "VALIDATION ERRORS:", 0)
            check(read(folder, "rejects.txt") == "", "Unexpected rejects")

        with case("batch optional input path") as folder:
            write(folder, "custom transactions.txt",
                  lines(header(), detail(), trailer()))
            run(folder, batch, 0, str(folder / "custom transactions.txt"))
            contains(read(folder, "batch-report.txt"), "15,000.75")

        with case("batch missing input preserves both outputs") as folder:
            for output in ("batch-report.txt", "rejects.txt"):
                write(folder, output, f"KEEP {output}\n")
            contains(run(folder, batch, 2), "INPUT OPEN failed:")
            for output in ("batch-report.txt", "rejects.txt"):
                check(read(folder, output) == f"KEEP {output}\n",
                      f"Missing input replaced {output}")

        for reserved in ("batch-report.txt", "rejects.txt"):
            with case(f"batch reserved name {reserved}") as folder:
                original = lines(header(), detail(), trailer())
                write(folder, reserved, original)
                run(folder, batch, 2, str(folder / reserved))
                check(read(folder, reserved) == original,
                      f"Input/output collision truncated {reserved}")

        bad_batches = [
            ("empty input", "", ("MISSING VALID HEADER", "MISSING TRAILER")),
            ("missing header", lines(detail(), trailer()),
             ("DETAIL BEFORE VALID HEADER", "MISSING VALID HEADER")),
            ("missing trailer", lines(header(), detail()),
             ("MISSING TRAILER",)),
            ("duplicate header", lines(header(), header(), detail(),
                                       trailer()), ("DUPLICATE HEADER",)),
            ("late header", lines("X", header(), trailer(0, 0)),
             ("UNKNOWN RECORD TYPE", "HEADER MUST BE FIRST")),
            ("invalid header date", lines("H2026X211DEC-BATCH ",
                                          trailer(0, 0)),
             ("NONNUMERIC HEADER DATE",)),
            ("invalid detail customer", lines(header(), detail("ABCDE"),
                                              trailer(0, 0)),
             ("NONNUMERIC CUSTOMER ID",)),
            ("invalid detail amount", lines(header(),
                                            detail()[:-1] + "X",
                                            trailer(0, 0)),
             ("NONNUMERIC DETAIL AMOUNT",)),
            ("short detail", lines(header(), detail()[:-1], trailer(0, 0)),
             ("INVALID DETAIL LENGTH",)),
            ("long detail", lines(header(), detail() + "0", trailer(0, 0)),
             ("INVALID DETAIL LENGTH",)),
            ("invalid trailer count", lines(header(), detail(),
                                            "TABCDE00001500075"),
             ("NONNUMERIC TRAILER COUNT",)),
            ("invalid trailer total", lines(header(), detail(),
                                            trailer()[:-1] + "X"),
             ("NONNUMERIC TRAILER TOTAL",)),
            ("trailer count mismatch", lines(header(), detail(),
                                             trailer(2)),
             ("TRAILER COUNT MISMATCH",)),
            ("trailer total mismatch", lines(header(), detail(),
                                             trailer(cents=1)),
             ("TRAILER TOTAL MISMATCH",)),
            ("detail after trailer", lines(header(), detail(), trailer(),
                                           detail()),
             ("DATA AFTER TRAILER",)),
            ("duplicate trailer", lines(header(), detail(), trailer(),
                                        trailer()),
             ("DATA AFTER TRAILER",)),
        ]
        for name, text, reasons in bad_batches:
            with case("batch " + name) as folder:
                write(folder, "transactions.txt", text)
                contains(run(folder, batch, 1), "VALIDATION FAILED")
                contains(read(folder, "rejects.txt"), *reasons)
                report = read(folder, "batch-report.txt")
                contains(report, "VALIDATION FAILED")
                check("VALIDATED OK" not in report,
                      "Invalid batch reported success")

        with case("zero-detail batch is structurally valid") as folder:
            write(folder, "transactions.txt", lines(header(), trailer(0, 0)))
            run(folder, batch)
            count_is(read(folder, "batch-report.txt"), "VALID DETAILS:", 0)

        with case("batch output open failure") as folder:
            write(folder, "transactions.txt", lines(header(), trailer(0, 0)))
            (folder / "batch-report.txt").mkdir()
            contains(run(folder, batch, 2), "REPORT OPEN failed:")

        with case("indexed CRUD statuses and repeatability") as folder:
            first = run(folder, p2)
            contains(first, "DUPLICATE WRITE status=22",
                     "READ MISSING 99999 status=23",
                     "READ DELETED 10001 status=23",
                     "READ NEXT status=10 (EOF)",
                     "SCAN COUNT=002", "INDEXED DEMO PASSED")
            scan_lines = [line for line in first.splitlines()
                          if line.startswith("SCAN ")]
            check(len(scan_lines) == 3, f"Unexpected scan: {scan_lines}")
            contains(scan_lines[0], "10002", "350.50")
            contains(scan_lines[1], "10003", "3,000.00")
            check("10001" not in "\n".join(scan_lines),
                  "Deleted customer remains in final scan")
            check(run(folder, p2) == first,
                  "Indexed demo was not repeatable in the same folder")

        with case("indexed output open failure") as folder:
            (folder / "demo-customers.idx").mkdir()
            contains(run(folder, p2, 2), "OPEN OUTPUT status=")

    print(f"All {passed} Module 12 regression cases passed.")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (AssertionError, OSError, subprocess.SubprocessError) as error:
        print(f"FAIL: {error}", file=sys.stderr)
        sys.exit(1)
