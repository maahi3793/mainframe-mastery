#!/usr/bin/env python3
"""Build and verify Module 14 without changing the practice files."""
import argparse
from contextlib import contextmanager
from decimal import Decimal, ROUND_HALF_UP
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
PROGRAMS = ("M14P01_PARAMS", "M14P02_STATE", "M14C01_INVOICE")
PROBE = '''       identification division.
       program-id. M14PROBE.
       data division.
       working-storage section.
       01 ws-case pic x(24).
       01 ws-service pic x(16) value "M14PRICER".
       01 ws-call-status binary-long.
       01 ws-expected-length binary-long.
       01 ws-gross pic 9(8).99.
       01 ws-discount pic 9(8).99.
       01 ws-net pic 9(8).99.
           copy "M14-REQUEST.cpy"
               replacing ==M14-REQUEST== by ==PROBE-REQUEST==.
           copy "M14-RESPONSE.cpy"
               replacing ==M14-RESPONSE== by ==PROBE-RESPONSE==.
       procedure division.
           initialize PROBE-REQUEST PROBE-RESPONSE
           move 1 to RQ-VERSION
           move length of PROBE-REQUEST to RQ-LENGTH
           move length of PROBE-RESPONSE to ws-expected-length
           move 12345 to RQ-ITEM
           move 3 to RQ-QUANTITY
           move 19.99 to RQ-UNIT-PRICE
           move 10 to RQ-DISCOUNT-PCT
           accept ws-case from command-line
           evaluate function trim(ws-case)
               when "VERSION" move 2 to RQ-VERSION
               when "BAD-VERSION" move "X" to RQ-VERSION(1:1)
               when "LENGTH" move 0 to RQ-LENGTH
               when "ITEM" move 0 to RQ-ITEM
               when "QUANTITY" move 0 to RQ-QUANTITY
               when "PRICE" move 0 to RQ-UNIT-PRICE
               when "DISCOUNT" move 51 to RQ-DISCOUNT-PCT
               when "BAD-ITEM" move "X" to RQ-ITEM(1:1)
               when "BAD-QTY" move "X" to RQ-QUANTITY(1:1)
               when "BAD-PRICE" move "X" to RQ-UNIT-PRICE(1:1)
               when "BAD-DISCOUNT"
                   move "X" to RQ-DISCOUNT-PCT(1:1)
               when "ROUND"
                   move 1 to RQ-QUANTITY
                   move 0.05 to RQ-UNIT-PRICE
               when "MAXIMUM"
                   move 999 to RQ-QUANTITY
                   move 99999.99 to RQ-UNIT-PRICE
                   move 50 to RQ-DISCOUNT-PCT
               when "NO-DISCOUNT" move 0 to RQ-DISCOUNT-PCT
           end-evaluate
           call ws-service using by content PROBE-REQUEST
               by reference PROBE-RESPONSE
               returning ws-call-status
               on exception
                   display "PROBE CALL EXCEPTION"
                   move 2 to return-code
                   goback
           end-call
           if ws-case = "RESET"
               move 0 to RQ-QUANTITY
               call ws-service using by content PROBE-REQUEST
                   by reference PROBE-RESPONSE
                   returning ws-call-status
               end-call
           end-if
           move RS-GROSS to ws-gross
           move RS-DISCOUNT to ws-discount
           move RS-NET to ws-net
           display "STATUS=" RS-STATUS " CALL=" ws-call-status
           display "VERSION=" RS-VERSION " LENGTH=" RS-LENGTH
               " EXPECTED=" ws-expected-length
           display "GROSS=" ws-gross " DISCOUNT=" ws-discount
               " NET=" ws-net
           move ws-call-status to return-code
           goback.
       end program M14PROBE.
'''


def check(condition, message):
    if not condition:
        raise AssertionError(message)


def item(ident="10001", quantity=3, cents=1234, discount=5):
    return f"{ident}{quantity:03d}{cents:07d}{discount:02d}"


def lines(records):
    return "\n".join(records) + ("\n" if records else "")


def price(record):
    quantity = int(record[5:8])
    cents = int(record[8:15])
    discount_pct = int(record[15:17])
    gross = quantity * cents
    discount = int((Decimal(gross) * discount_pct / 100).quantize(
        Decimal("1"), rounding=ROUND_HALF_UP))
    return gross, discount, gross - discount


def count(report, label, expected):
    match = re.search(re.escape(label) + r"\s*(\d+)", report)
    check(match is not None and int(match.group(1)) == expected,
          f"Wrong/missing {label}, expected {expected}:\n{report}")


def money(report, label, expected):
    match = re.search(re.escape(label) + r"\s*\$?\s*([\d,]+\.\d{2})", report)
    check(match is not None, f"Missing {label}:\n{report}")
    actual = Decimal(match.group(1).replace(",", ""))
    check(actual == Decimal(expected) / 100,
          f"{label}: expected {Decimal(expected)/100}, got {actual}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cobc", default="cobc")
    parser.add_argument("--capture-json", type=Path)
    args = parser.parse_args()
    compiler = shutil.which(args.cobc)
    if compiler is None:
        print(f"Compiler not found: {args.cobc}", file=sys.stderr)
        return 2
    failures, captured = [], {}
    passed = 0
    with tempfile.TemporaryDirectory(prefix="cobol-module14-") as temporary:
        build = Path(temporary)
        library = build / "lib"
        library.mkdir()
        executables = {}

        def compile_file(source, target, module=False, static=False):
            command = [compiler, "-m" if module else "-x", "-Wall", "-debug",
                       "-I", str(ROOT / "programs/copybooks")]
            if static:
                command.append("-fstatic-call")
            command += ["-o", str(target), str(source)]
            result = subprocess.run(command, text=True, capture_output=True, timeout=60)
            check(result.returncode == 0,
                  f"Compile failed {source.name}:\n{result.stdout}{result.stderr}")
            if result.stdout or result.stderr:
                print(result.stdout + result.stderr, end="")
            print("COMPILED", target.name, flush=True)
            return target.with_suffix(".exe") if not target.exists() and target.with_suffix(".exe").exists() else target

        extension = ".dll" if os.name == "nt" else ".so"
        for service in ("M14COUNTER", "M14PRICER"):
            compile_file(ROOT / "programs/module14" / (service + ".cbl"),
                         library / (service + extension), module=True)
        for name in PROGRAMS:
            executables[name] = compile_file(ROOT / "programs" / (name + ".cbl"), build / name)
        executables["PARAMS_STATIC"] = compile_file(
            ROOT / "programs/M14P01_PARAMS.cbl", build / "PARAMS_STATIC", static=True)
        probe_source = build / "M14PROBE.cbl"
        probe_source.write_text(PROBE, encoding="ascii")
        executables["PROBE"] = compile_file(probe_source, build / "M14PROBE")
        incompatible_library = build / "incompatible-lib"
        incompatible_library.mkdir()
        incompatible_source = build / "INCOMPATIBLE.cbl"
        incompatible_source.write_text('''       identification division.
       program-id. M14PRICER.
       data division.
       linkage section.
           copy "M14-REQUEST.cpy"
               replacing ==M14-REQUEST== by ==LK-REQUEST==.
           copy "M14-RESPONSE.cpy"
               replacing ==M14-RESPONSE== by ==LK-RESPONSE==.
       procedure division using LK-REQUEST LK-RESPONSE.
           initialize LK-RESPONSE
           move 1 to RS-VERSION
           move length of LK-RESPONSE to RS-LENGTH
           move "00" to RS-STATUS
           move 10 to RS-GROSS
           move 1 to RS-DISCOUNT
           move 99 to RS-NET
           move 0 to return-code
           goback.
       end program M14PRICER.
''', encoding="ascii")
        compile_file(incompatible_source, incompatible_library / ("M14PRICER" + extension), module=True)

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
            print(f"PASS {name}", flush=True)

        def write(folder, name, text):
            (folder / name).write_text(text, encoding="ascii")

        def read(folder, name):
            return (folder / name).read_text(encoding="ascii")

        def run(folder, name, expected=0, arguments=(), with_library=True, service_library=None):
            environment = os.environ.copy()
            environment.pop("COB_PRE_LOAD", None)
            environment["COB_LIBRARY_PATH"] = str(service_library or (
                library if with_library else folder / "missing-library"))
            result = subprocess.run([str(executables[name]), *arguments], cwd=folder,
                                    env=environment, text=True, capture_output=True, timeout=15)
            check(result.returncode == expected,
                  f"{name}: expected rc {expected}, got {result.returncode}\n"
                  f"stdout:\n{result.stdout}\nstderr:\n{result.stderr}")
            return result.stdout

        def verify_parameters(console, initial):
            for mode, after in (("REFERENCE", initial + 5), ("CONTENT", initial), ("VALUE", initial)):
                match = re.search(mode + r" BEFORE=([+\d]+) AFTER=([+\d]+) RESULT=([+\d]+)", console)
                check(match is not None, f"Missing {mode} result:\n{console}")
                check(tuple(map(int, match.groups())) == (initial, after, initial + 5),
                      f"Incorrect {mode} semantics: {match.groups()}")

        with case("PARAMS supplied sample and all three passing modes") as folder:
            source = (HERE / "parameters.txt").read_text(encoding="ascii")
            write(folder, "parameters.txt", source)
            console = run(folder, PROGRAMS[0])
            verify_parameters(console, int(source.strip()))
            check(read(folder, "parameters.txt") == source, "Parameter input changed")
            captured[PROGRAMS[0]] = {"stdout": console, "returncode": 0, "files": {}}

        with case("PARAMS static-call build gives identical semantics") as folder:
            write(folder, "parameters.txt", "00010\n")
            verify_parameters(run(folder, "PARAMS_STATIC"), 10)

        for value in (0, 99999):
            with case(f"PARAMS boundary {value}") as folder:
                write(folder, "parameters.txt", f"{value:05d}\n")
                verify_parameters(run(folder, PROGRAMS[0]), value)

        for label, source in (("empty", ""), ("short", "0010\n"),
                              ("long", "000010\n"), ("nonnumeric", "00X10\n"),
                              ("extra row", "00010\n00020\n"), ("blank row", "\n")):
            with case("PARAMS rejects " + label) as folder:
                write(folder, "parameters.txt", source)
                run(folder, PROGRAMS[0], 1)

        with case("PARAMS missing input") as folder:
            run(folder, PROGRAMS[0], 2)
        with case("PARAMS rejects command-line arguments") as folder:
            run(folder, PROGRAMS[0], 2, ("unexpected",))

        def verify_history(console, expected):
            actual = [tuple(map(int, values)) for values in re.findall(
                r"CALL COUNT=([+\d]+) LOCAL=([+\d]+)", console)]
            check(actual == [(value, 1) for value in expected],
                  f"Incorrect persistent/local state: {actual}, expected {expected}")

        with case("STATE sample: persistence, local storage, CANCEL reset") as folder:
            write(folder, "state-commands.txt", (HERE / "state-commands.txt").read_text(encoding="ascii"))
            console = run(folder, PROGRAMS[1])
            verify_history(console, [1, 2, 1, 2])
            captured[PROGRAMS[1]] = {"stdout": console, "returncode": 0, "files": {}}

        for commands, expected, label in ((["C", "C", "C"], [1, 2, 3], "retained state"),
                                          (["R", "C", "R", "R", "C"], [1, 1], "cancel before first call"),
                                          ([], [], "empty commands"), (["R"], [], "cancel without call")):
            with case("STATE " + label) as folder:
                write(folder, "state-commands.txt", lines(commands))
                verify_history(run(folder, PROGRAMS[1]), expected)

        for invalid in ("X", "CC", "c", ""):
            with case("STATE rejects command " + repr(invalid)) as folder:
                write(folder, "state-commands.txt", lines(["C", invalid]))
                console = run(folder, PROGRAMS[1], 1)
                verify_history(console, [1])
        with case("STATE missing input") as folder:
            run(folder, PROGRAMS[1], 2)
        with case("STATE missing runtime service invokes ON EXCEPTION") as folder:
            write(folder, "state-commands.txt", "C\n")
            run(folder, PROGRAMS[1], 2, with_library=False)
        with case("STATE unexpected arguments") as folder:
            run(folder, PROGRAMS[1], 2, ("unexpected",))

        def verify_invoice(report, records):
            accepted = [(index, row) for index, row in enumerate(records, 1)
                        if len(row) == 17 and row.isdigit() and int(row[:5]) > 0
                        and int(row[5:8]) > 0 and int(row[8:15]) > 0 and int(row[15:]) <= 50]
            count(report, "READ RECORDS:", len(records))
            count(report, "ACCEPTED RECORDS:", len(accepted))
            count(report, "REJECTED RECORDS:", len(records) - len(accepted))
            expected_details = [(row[:5], int(row[5:8]), *price(row))
                                for _, row in sorted(accepted, key=lambda pair: (pair[1][:5], pair[0]))]
            details = re.findall(
                r"^ITEM (\d{5}) QTY (\d{3}) GROSS\s*\$?\s*([\d,]+\.\d{2})"
                r" DISCOUNT\s*\$?\s*([\d,]+\.\d{2}) NET\s*\$?\s*([\d,]+\.\d{2})\s*$",
                report, flags=re.MULTILINE)
            actual_details = [(ident, int(qty), *(int(Decimal(v.replace(",", "")) * 100)
                                                 for v in (gross, discount, net)))
                              for ident, qty, gross, discount, net in details]
            check(actual_details == expected_details,
                  f"Wrong invoice detail ordering/calculation:\nexpected {expected_details}\nactual {actual_details}\n{report}")
            totals = [sum(price(row)[column] for _, row in accepted) for column in range(3)]
            for label, value in zip(("GROSS TOTAL:", "DISCOUNT TOTAL:", "NET TOTAL:"), totals):
                money(report, label, value)
            check(("VALIDATION FAILED" in report) == (len(accepted) != len(records)),
                  "Report business outcome does not match rejected records")

        with case("INVOICE supplied sample: communication, rejects, and rounded totals") as folder:
            original = (HERE / "invoice-items.txt").read_text(encoding="ascii")
            write(folder, "invoice-items.txt", original)
            console = run(folder, PROGRAMS[2], 1)
            report, rejects = read(folder, "invoice-report.txt"), read(folder, "invoice-rejects.txt")
            verify_invoice(report, original.splitlines())
            check(len(rejects.splitlines()) == 3, "Expected three reject records")
            check(read(folder, "invoice-items.txt") == original, "Invoice source changed")
            captured[PROGRAMS[2]] = {"stdout": console, "returncode": 1,
                                      "files": {"invoice-report.txt": report, "invoice-rejects.txt": rejects}}

        for records, label in (([], "empty input"),
                               ([item()], "valid input"),
                               ([item(quantity=1, cents=5, discount=10)], "half-cent rounding"),
                               ([item(quantity=1, cents=1, discount=50)], "rounded discount with zero net"),
                               ([item(quantity=999, cents=9999999, discount=50)], "maximum fields"),
                               ([item(ident="20002"), item(ident="10001"), item(ident="10001", cents=5)], "stable item order")):
            with case("INVOICE " + label) as folder:
                write(folder, "invoice-items.txt", lines(records))
                run(folder, PROGRAMS[2])
                verify_invoice(read(folder, "invoice-report.txt"), records)
                check(read(folder, "invoice-rejects.txt") == "", "Valid input produced rejects")

        bad_items = {"short": item()[:-1], "long": item() + "X", "blank": "",
                     "nonnumeric item": "X" + item()[1:],
                     "nonnumeric quantity": item()[:5] + "X" + item()[6:],
                     "nonnumeric price": item()[:8] + "X" + item()[9:],
                     "nonnumeric discount": item()[:-1] + "X",
                     "zero item": item(ident="00000"), "zero quantity": item(quantity=0),
                     "zero price": item(cents=0), "discount above 50": item(discount=51)}
        for label, bad in bad_items.items():
            with case("INVOICE rejects " + label) as folder:
                write(folder, "invoice-items.txt", lines([bad, item()]))
                run(folder, PROGRAMS[2], 1)
                verify_invoice(read(folder, "invoice-report.txt"), [bad, item()])
                check("LINE 0000001" in read(folder, "invoice-rejects.txt"), "Wrong rejected source line")

        with case("INVOICE all rejected without fake details") as folder:
            records = ["BAD", item(quantity=0)]
            write(folder, "invoice-items.txt", lines(records))
            run(folder, PROGRAMS[2], 1)
            verify_invoice(read(folder, "invoice-report.txt"), records)
        with case("INVOICE missing input preserves outputs") as folder:
            for name in ("invoice-report.txt", "invoice-rejects.txt"):
                write(folder, name, "KEEP\n")
            run(folder, PROGRAMS[2], 2)
            for name in ("invoice-report.txt", "invoice-rejects.txt"):
                check(read(folder, name) == "KEEP\n", "Missing input replaced " + name)
        with case("INVOICE missing pricing service") as folder:
            write(folder, "invoice-items.txt", lines([item()]))
            run(folder, PROGRAMS[2], 2, with_library=False)
            if (folder / "invoice-report.txt").exists():
                check("VALIDATED OK" not in read(folder, "invoice-report.txt"), "Service failure marked success")
        with case("INVOICE rejects inconsistent numeric success response") as folder:
            write(folder, "invoice-items.txt", lines([item()]))
            run(folder, PROGRAMS[2], 2, service_library=incompatible_library)
            report = read(folder, "invoice-report.txt")
            check("VALIDATED OK" not in report and "ITEM 10001" not in report,
                  "An inconsistent service response entered accepted output")
        for name in ("invoice-report.txt", "invoice-rejects.txt"):
            with case("INVOICE output failure " + name) as folder:
                write(folder, "invoice-items.txt", lines([item()]))
                (folder / name).mkdir()
                run(folder, PROGRAMS[2], 2)
        with case("INVOICE rejects unexpected arguments") as folder:
            run(folder, PROGRAMS[2], 2, ("unexpected",))

        probe_cases = {"OK": ("00", 0, 5997, 600, 5397),
                       "ROUND": ("00", 0, 5, 1, 4),
                       "NO-DISCOUNT": ("00", 0, 5997, 0, 5997),
                       "MAXIMUM": ("00", 0, 9989999001, 4994999501, 4994999500),
                       "VERSION": ("10", 1, 0, 0, 0), "BAD-VERSION": ("10", 1, 0, 0, 0),
                       "LENGTH": ("11", 1, 0, 0, 0), "ITEM": ("20", 1, 0, 0, 0),
                       "BAD-ITEM": ("20", 1, 0, 0, 0), "QUANTITY": ("21", 1, 0, 0, 0),
                       "BAD-QTY": ("21", 1, 0, 0, 0), "PRICE": ("22", 1, 0, 0, 0),
                       "BAD-PRICE": ("22", 1, 0, 0, 0), "DISCOUNT": ("23", 1, 0, 0, 0),
                       "BAD-DISCOUNT": ("23", 1, 0, 0, 0), "RESET": ("21", 1, 0, 0, 0)}
        for label, (status, returncode, gross, discount, net) in probe_cases.items():
            with case("PRICER independent interface probe " + label) as folder:
                console = run(folder, "PROBE", returncode, (label,))
                check("STATUS=" + status in console, "Wrong pricing response status:\n" + console)
                match = re.search(r"VERSION=(\d+) LENGTH=([+\d]+) EXPECTED=([+\d]+)", console)
                check(match is not None and int(match.group(1)) == 1
                      and int(match.group(2)) == int(match.group(3)), "Response header mismatch:\n" + console)
                for field, value in (("GROSS=", gross), ("DISCOUNT=", discount), ("NET=", net)):
                    money(console, field, value)

    if failures:
        print(f"{len(failures)} cases failed; {passed} passed.", file=sys.stderr)
        return 1
    if args.capture_json:
        args.capture_json.parent.mkdir(parents=True, exist_ok=True)
        args.capture_json.write_text(json.dumps(captured, indent=2), encoding="utf-8")
    print(f"All {passed} Module 14 regression cases passed.")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (AssertionError, OSError, subprocess.SubprocessError) as error:
        print(f"FAIL: {error}", file=sys.stderr)
        raise SystemExit(1)
