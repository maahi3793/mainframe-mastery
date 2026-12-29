"""Verify published lesson assets and the portable parts of the CICS banking labs."""
import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
from urllib.parse import unquote, urlsplit

from build_cics import COURSE, LESSON_NUMBERS, TRACK, lab_paths, lab_sources, load_pack
from check import Page, data_set_name, gate_is_true
from sort_lab_checks import dfsort_fixture
from source_checks import parameter_value, read_job
from verify_dialog import check_dialogue
from verify_online import check_online


BANK = COURSE / "Practice" / "module15" / "bank-accounts.txt"
QUALIFIER = "ZUSER.CICS.TRN"
HEADING = "BANKING TRAINING - OPENING BALANCES"
REVISED_HEADING = "BANKING TRAINING - VERIFIED BALANCES"


def lines(path):
    return path.read_text(encoding="ascii").splitlines()


def practice_file(number, filename):
    return TRACK / "Practice" / f"module{number:02}" / filename


def lab_file(number, filename):
    return TRACK / "labs" / f"module{number:02}" / filename


def check_pages():
    lab_count = exercise_count = source_lines = 0
    for number in LESSON_NUMBERS:
        lesson, bank, exercises = load_pack(number)
        assert lesson["module"] == number and len(lesson["sections"]) == 14
        assert len(bank["jobs"]) == 3 and len(exercises) == 14
        exercise_ids = {exercise["id"] for exercise in exercises}
        assert len(exercise_ids) == 14 and all(entry["self_check"].strip() for entry in exercises)
        page = Page()
        page.feed((TRACK / "modules" / lesson["slug"]).read_text(encoding="utf-8"))
        assert page.exercises == 14 and exercise_ids <= page.ids
        sources = {}
        outputs = {}
        tables = {}
        for job in bank["jobs"]:
            _, output = lab_paths(number, job)
            outputs[output.name] = (TRACK / output).read_text(encoding="ascii")
            for path, source in lab_sources(number, job):
                content = (TRACK / path).read_text(encoding="ascii")
                count = len(content.splitlines())
                assert [entry["line"] for entry in source["explanations"]] == list(range(1, count + 1)), path
                assert all(entry["text"].strip() for entry in source["explanations"]), path
                sources[path.name] = content
                tables[path.name] = count
                if path.suffix == ".jcl":
                    read_job(TRACK / path)
                if path.suffix in (".cbl", ".cpy", ".bms"):
                    assert max(map(len, content.splitlines())) <= 72, path
        assert page.sources == sources and page.expected == outputs and page.tables == tables, lesson["slug"]
        lab_count += len(bank["jobs"])
        exercise_count += len(exercises)
        source_lines += sum(tables.values())
    print(f"Checked {lab_count} rendered labs, {source_lines} explained lines and {exercise_count} self-checks.")


def check_practice_links():
    for path in TRACK.rglob("*.md"):
        content = path.read_text(encoding="utf-8")
        for reference in re.findall(r"\[[^\]]+\]\(([^)\s]+)\)", content):
            url = urlsplit(reference)
            if url.scheme or url.netloc:
                continue
            target = (path.parent / unquote(url.path)).resolve() if url.path else path.resolve()
            assert target.is_relative_to(COURSE) and target.is_file(), (path, reference)
            if url.fragment and target.suffix == ".html":
                page = Page()
                page.feed(target.read_text(encoding="utf-8"))
                assert unquote(url.fragment) in page.ids, (path, reference)


def check_host_preparation(original):
    stage, view = read_job(lab_file(2, "C02L02_STAGE.jcl"))["steps"]
    assert (stage["name"], view["name"]) == ("STAGE", "VIEWACCT")
    assert parameter_value(stage["parameters"], "PGM") == "SORT"
    assert parameter_value(view["parameters"], "PGM") == "IEBGENER"
    [(gate, sense)] = view["conditions"]
    assert sense and gate_is_true(gate, {"STAGE": 0}) and not gate_is_true(gate, {"STAGE": 8})
    dds = {dd["name"]: dd for dd in stage["dds"]}
    assert dds["SORTIN"]["data"] == original
    assert [card.strip() for card in dds["SYSIN"]["data"]] == ["SORT FIELDS=COPY", "OUTREC BUILD=(1,34)"]
    controls = {**dds, "SYSIN": {**dds["SYSIN"], "data": [" OPTION COPY", " OUTREC BUILD=(1,34)"]}}
    rows = dfsort_fixture(controls, lambda dd: controls[dd]["data"])["SORTOUT"]
    output = dds["SORTOUT"]
    assert data_set_name(output) == QUALIFIER + ".BANKIN"
    assert "RECFM=FB,LRECL=34" in parameter_value(output["parameters"], "DCB")
    view_dds = {dd["name"]: dd for dd in view["dds"]}
    assert data_set_name(view_dds["SYSUT1"]) == data_set_name(output)
    assert parameter_value(view_dds["SYSUT2"]["parameters"], "SYSOUT") == "*"
    expected = lines(practice_file(2, "expected-stage.txt"))
    assert rows == original == expected[-3:]
    assert original[1] in practice_file(2, "expected-ispf.txt").read_text(encoding="ascii")

    allocate, catalog = read_job(lab_file(2, "C02L03_ALLOC.jcl"))["steps"]
    assert (allocate["name"], catalog["name"]) == ("ALLOCLIB", "CATCHECK")
    assert parameter_value(allocate["parameters"], "PGM") == "IEFBR14"
    [(gate, sense)] = catalog["conditions"]
    assert sense and gate_is_true(gate, {"ALLOCLIB": 0}) and not gate_is_true(gate, {"ALLOCLIB": 8})
    assert parameter_value(catalog["parameters"], "PGM") == "IDCAMS"
    [sysin] = [dd for dd in catalog["dds"] if dd["name"] == "SYSIN"]
    catalog_card = " ".join(card.strip().removesuffix("-").rstrip() for card in sysin["data"])
    libraries = {"SRC": ("SOURCE", "FB", 80), "CPY": ("COPYLIB", "FB", 80),
                 "CNTL": ("JCL", "FB", 80), "OBJ": ("LOAD", "U", 0)}
    assert {dd["name"] for dd in allocate["dds"]} == libraries.keys()
    evidence = lines(practice_file(2, "expected-alloc.txt"))
    for dd in allocate["dds"]:
        suffix, recfm, lrecl = libraries[dd["name"]]
        name = data_set_name(dd)
        assert name == f"{QUALIFIER}.{suffix}" and name in catalog_card
        parms = dd["parameters"]
        assert parameter_value(parms, "DSNTYPE") == "LIBRARY"
        assert parameter_value(parms, "DISP") == "(NEW,CATLG,DELETE)"
        dcb = parameter_value(parms, "DCB").strip("()")
        assert parameter_value(dcb, "RECFM") == recfm and parameter_value(dcb, "LRECL") == str(lrecl)
        assert [name, "PDSE", recfm, f"LRECL {lrecl}"] in [
            [part.strip() for part in line.split("|")[:4]] for line in evidence
        ], name
    print("Checked the host staging deck, exact FB 34 records, and all four library allocations.")


def check_compile_deck(filename, qualifier, member):
    [build] = read_job(lab_file(3, filename))["steps"]
    assert build["name"] == "BUILD"
    assert build["parameters"].split(",", 1)[0] in ("DFHZITCL", "PROC=DFHZITCL")
    assert parameter_value(build["parameters"], "PROGLIB") == qualifier + ".LOAD"
    dds = {dd["name"]: dd for dd in build["dds"]}
    assert data_set_name(dds["COBOL.SYSIN"]) == f"{qualifier}.SOURCE({member})"
    assert [line.strip() for line in dds["LKED.SYSIN"]["data"]] == [f"NAME {member}(R)"]


def screen_rows(original, heading):
    def display_account(record):
        dollars, cents = divmod(int(record[25:]), 100)
        amount = f"{dollars}.{cents:02}"
        return f"{record[:5]} {record[5:25]}{amount:>7}"

    return [heading, *(display_account(record) for record in original)]


def check_bank_transaction(original):
    source = lab_file(3, "BNKQ03.cbl").read_text(encoding="ascii")
    assert re.findall(r"'([0-9]{5}.{20}[0-9]{9})'", source) == original
    assert "PROGRAM-ID. BNKQ03." in source and "PIC 9(7)V99." in source
    assert "PIC ZZZ9.99." in source and "MOVE LENGTH OF WS-SCREEN TO WS-SEND-LENGTH" in source
    original_screen = screen_rows(original, HEADING)
    assert original_screen == lines(practice_file(1, "expected-sign-on.txt"))
    assert original_screen == lines(practice_file(3, "expected-deploy.txt"))
    assert screen_rows(original, REVISED_HEADING) == lines(practice_file(3, "expected-repair.txt"))[-4:]
    check_compile_deck("C03L01_BUILD.jcl", QUALIFIER, "BNKQ03")
    check_compile_deck("C03BOOT.jcl", "ZOWNER.CICS.DEMO", "BNKQ01")

    for filename, suffix in (("C03BOOT_RDO.txt", "01"), ("C03L02_DEPLOY.txt", "03")):
        steps = lines(lab_file(3, filename))
        program, transaction, group = f"BNKQ{suffix}", f"BQ{suffix}", f"BNKD{suffix}"
        expected = [f"CEDA DEFINE PROGRAM({program}) GROUP({group}) LANGUAGE(COBOL)",
                    f"CEDA DEFINE TRANSACTION({transaction}) GROUP({group}) PROGRAM({program})",
                    f"CEDA INSTALL GROUP({group})", f"CEMT INQUIRE TRANSACTION({transaction})",
                    f"CEMT INQUIRE PROGRAM({program})", transaction]
        positions = [steps.index(command) for command in expected]
        assert positions == sorted(positions), filename
    repair = lines(lab_file(3, "C03L03_REPAIR.txt"))
    assert any("BNKQBAD" in step and "NAME" in step for step in repair)
    assert repair.index("CEMT SET PROGRAM(BNKQ03) NEWCOPY") < repair.index("BQ03")
    print("Checked both host build targets, resource sequences and the three expected banking screens.")
    return source


def portable_screen_source(source):
    """Keep the COBOL data and formatting logic and stub its three CICS calls."""
    send = ("           MOVE ZERO TO WS-RESP WS-RESP2\n"
            "           DISPLAY WS-SCREEN\n")
    source, count = re.subn(r"(?ms)^ {11}EXEC CICS SEND TEXT\n.*?^ {11}END-EXEC\n", send, source)
    assert count == 1
    calls = [
        ("               EXEC CICS ABEND ABCODE('BQER') NODUMP END-EXEC",
         "               MOVE 8 TO RETURN-CODE\n               GOBACK"),
        ("           EXEC CICS RETURN END-EXEC.", "           GOBACK."),
        ("DFHRESP(NORMAL)", "0"),
    ]
    for original, replacement in calls:
        assert source.count(original) == 1, original
        source = source.replace(original, replacement)
    return source


def check_cobol(cobc, source, original):
    portable = portable_screen_source(source)
    with tempfile.TemporaryDirectory(prefix="cics-banking-") as directory:
        work = Path(directory)
        src = work / "bank.cbl"
        target = work / ("bank.exe" if os.name == "nt" else "bank")
        command = [cobc, "-x", "-fixed", "-std=ibm", "-o", target, src]
        variants = [("BNKQ01", HEADING), ("BNKQ03", HEADING), ("BNKQ03", REVISED_HEADING)]
        for member, heading in variants:
            content = portable.replace("PROGRAM-ID. BNKQ03.", f"PROGRAM-ID. {member}.").replace(HEADING, heading)
            src.write_text(content, encoding="ascii")
            subprocess.run(command, check=True, cwd=work, capture_output=True, text=True)
            result = subprocess.run([target], check=True, cwd=work, capture_output=True, text=True)
            [buffer] = result.stdout.splitlines()
            assert len(buffer) == 4 * 79 and not result.stderr
            rows = [buffer[start:start + 79].rstrip() for start in range(0, len(buffer), 79)]
            assert rows == screen_rows(original, heading), (member, rows)
        bad = portable.replace("MOVE WS-ACCOUNT-ID", "MVOE WS-ACCOUNT-ID", 1)
        assert bad != portable
        src.write_text(bad, encoding="ascii")
        compile_error = subprocess.run(command, cwd=work, capture_output=True, text=True)
        assert compile_error.returncode != 0 and compile_error.stderr, compile_error
    print("GnuCOBOL reproduced the exact screen buffers with CICS calls stubbed and rejected the deliberate syntax error.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--require-cobc", action="store_true")
    args = parser.parse_args()
    cobc = shutil.which("cobc")
    if args.require_cobc and not cobc:
        parser.error("--require-cobc needs GnuCOBOL (cobc) on PATH")
    check_pages()
    check_practice_links()
    original = lines(BANK)
    assert len(original) == 3 and all(len(record) == 34 and record[25:].isdigit() for record in original)
    check_host_preparation(original)
    source = check_bank_transaction(original)
    check_dialogue(TRACK, original, cobc)
    check_online(TRACK, original, cobc)
    if cobc:
        check_cobol(cobc, source, original)
    else:
        print("GnuCOBOL unavailable. Portable screen formatting execution skipped.")


if __name__ == "__main__":
    main()
