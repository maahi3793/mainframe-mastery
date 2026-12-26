"""Check the published KSDS course and run its portable record fixtures."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
from urllib.parse import unquote, urlsplit

from build_vsam import COURSE, LESSON_NUMBERS, TRACK, lab_paths, lab_sources, load_pack
from check import Page, data_set_name, gate_is_true
from sort_lab_checks import dfsort_fixture
from source_checks import parameter_value, read_job
from vsam_workshop import MODULE as INTERVIEW_MODULE, authoring_packs, counts, verify_workshop


PRACTICE = COURSE / "Practice" / "module15"
JCL_BANK = COURSE / "JCL" / "Practice" / "module17"
BASE = "ZUSER.VS01.V001."
RECOVERY = "ZUSER.VS03.B001."
REFRESHER = "ZUSER.VS04.R001."


def lines(path):
    return path.read_text(encoding="ascii").splitlines()


def expected_path(number, filename):
    return TRACK / "Practice" / f"module{number:02}" / filename


def check_pages():
    lab_count = 0
    exercise_count = 0
    for number in LESSON_NUMBERS:
        lesson, bank, exercises = load_pack(number)
        assert lesson["module"] == number
        assert len(lesson["sections"]) == 14 and len(bank["jobs"]) == 3 and len(exercises) == 14
        assert all(exercise["self_check"] for exercise in exercises)
        page = Page()
        page.feed((TRACK / "modules" / lesson["slug"]).read_text(encoding="utf-8"))
        assert page.exercises == 14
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
                if path.suffix == ".cbl":
                    assert max(map(len, content.splitlines())) <= 72, path
        assert page.sources == sources and page.expected == outputs and page.tables == tables, lesson["slug"]
        lab_count += len(bank["jobs"])
        exercise_count += len(exercises)
    read_job(TRACK / "Practice" / "banking" / "VS02RUN.jcl")
    print(f"Checked {lab_count} rendered labs, all source lines and outputs, and {exercise_count} self-checks.")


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


def check_interviews():
    packs = authoring_packs(TRACK)
    slug = INTERVIEW_MODULE["slug"]
    html = (TRACK / "modules" / slug).read_text(encoding="utf-8")
    page = Page()
    page.feed(html)
    verify_workshop(TRACK, packs, page, html)
    for path, link in ((COURSE / "index.html", f"VSAM/modules/{slug}"),
                       (TRACK / "index.html", f"modules/{slug}"),
                       (TRACK / "modules" / "module-04-refresher.html", slug)):
        navigation = Page()
        navigation.feed(path.read_text(encoding="utf-8"))
        assert link in navigation.refs, path
    scenarios, followups, reported = counts(packs)
    print(f"Checked {scenarios} workshop scenarios, {followups} answered follow-ups and {reported} reported topic cards.")


class RecordFixture:
    """Run only the normal-path utility controls used in the six teaching decks."""

    def __init__(self, preloaded=None):
        self.datasets = dict(preloaded or {})
        self.clusters = set()
        self.output = []

    def run(self, deck):
        results = {}
        for step in read_job(deck)["steps"]:
            name = step["name"]
            if all(gate_is_true(condition, results) == sense for condition, sense in step["conditions"]):
                program = parameter_value(step["parameters"], "PGM")
                dds = {dd["name"]: dd for dd in step["dds"]}
                results[name] = self.execute(program, dds)
            else:
                results[name] = None
        return results

    def execute(self, program, dds):
        def read(dd_name):
            dd = dds[dd_name]
            return dd["data"] if "data" in dd else self.datasets[data_set_name(dd)]

        def write(dd_name, rows):
            dd = dds[dd_name]
            dataset = data_set_name(dd)
            if not dataset:
                assert parameter_value(dd["parameters"], "SYSOUT") == "*"
                self.output.extend(rows)
                return
            dcb = parameter_value(dd["parameters"], "DCB")
            assert dcb and "RECFM=FB" in dcb and "LRECL=34" in dcb
            assert dataset not in self.datasets and all(len(row) == 34 for row in rows), dataset
            self.datasets[dataset] = list(rows)

        if program == "SORT":
            # DFSORT accepts SORT FIELDS=COPY and OPTION COPY as equivalent.
            sysin = dds["SYSIN"]
            cards = [" OPTION COPY" if card.strip() == "SORT FIELDS=COPY" else card for card in sysin["data"]]
            dds = {**dds, "SYSIN": {**sysin, "data": cards}}
            for dd_name, records in dfsort_fixture(dds, read).items():
                write(dd_name, records)
        elif program == "IEBCOMPR":
            return 0 if read("SYSUT1") == read("SYSUT2") else 8
        elif program == "IEBGENER":
            write("SYSUT2", read("SYSUT1"))
        elif program == "ICETOOL":
            [control] = dds["TOOLIN"]["data"]
            match = re.fullmatch(r"COUNT FROM\((\w+)\) NOTEQUAL\((\d+)\)", control.strip())
            assert match, control
            return 0 if len(read(match[1])) == int(match[2]) else 12
        else:
            assert program == "IDCAMS", program
            self.idcams(dds, write)
        return 0

    def idcams(self, dds, write):
        cards = " ".join(line.strip().removesuffix("-").strip() for line in dds["SYSIN"]["data"])
        if cards.startswith("DEFINE CLUSTER "):
            names = re.findall(r"NAME\(([^)]+)\)", cards)
            assert len(names) == 3 and len(set(names)) == 3
            for name in names:
                assert len(name) <= 44 and all(re.fullmatch(r"[A-Z][A-Z0-9]{0,7}", q) for q in name.split(".")), name
            assert "INDEXED" in cards and "KEYS(5 0)" in cards and "RECORDSIZE(34 34)" in cards
            assert set(names).isdisjoint(self.datasets), names
            self.datasets[names[0]] = []
            self.clusters.add(names[0])
        elif cards.startswith("LISTCAT "):
            [name] = re.findall(r"ENTRIES\(([^)]+)\)", cards)
            assert name in self.clusters
        else:
            assert cards.startswith("REPRO "), cards
            match = re.fullmatch(r"REPRO IN(FILE|DATASET)\(([^)]+)\) OUT(FILE|DATASET)\(([^)]+)\)"
                                 r"(?: COUNT\((\d+)\))?( NOREPLACE)?", cards)
            assert match, cards
            in_kind, in_name, out_kind, out_name, count, no_replace = match.groups()
            source = data_set_name(dds[in_name]) if in_kind == "FILE" else in_name
            target = data_set_name(dds[out_name]) if out_kind == "FILE" else out_name
            rows = self.datasets[source]
            if count:
                rows = rows[:int(count)]
            if target in self.clusters:
                assert no_replace and all(len(row) == 34 for row in rows), cards
                keys = [row[:5] for row in self.datasets[target] + rows]
                assert keys == sorted(set(keys)), (target, keys)
                self.datasets[target].extend(rows)
            else:
                assert out_kind == "FILE", cards
                write(out_name, rows)


def check_records():
    original = lines(PRACTICE / "bank-accounts.txt")
    proposal = lines(PRACTICE / "expected-bank-accounts-proposed.txt")
    assert len(original) == len(proposal) == 3
    assert [row[:25] for row in original] == [row[:25] for row in proposal]
    assert all(len(row) == 34 and row[:5].isdigit() and row[25:].isdigit() for row in original + proposal)
    assert lines(JCL_BANK / "expected-clean-acctout.txt") == lines(JCL_BANK / "expected-held-acctout.txt") == proposal
    assert "CLEAN PROPOSAL ELIGIBLE FOR REVIEW" in (JCL_BANK / "expected-clean-notice.txt").read_text(encoding="ascii")
    assert "HOLD" in (JCL_BANK / "expected-held-notice.txt").read_text(encoding="ascii")

    def run(fixture, number, filename):
        return fixture.run(TRACK / "labs" / f"module{number:02}" / filename)

    setup = RecordFixture()
    assert run(setup, 1, "V01L01_DEFINE.jcl") == {"DEFBASE": 0, "CATALOG": 0}
    assert setup.datasets[BASE + "ACCTS"] == []
    assert run(setup, 1, "V01L02_LOAD.jcl") == {"STAGE": 0, "LOAD": 0}
    assert run(setup, 1, "V01L03_CHECK.jcl") == {"UNLOAD": 0, "COUNT": 0, "MATCH": 0, "SHOW": 0}
    assert all(setup.datasets[BASE + name] == original for name in ("SEED", "ACCTS", "CHECK"))
    assert setup.output == lines(expected_path(1, "expected-check.txt")) == original
    assert lines(expected_path(1, "expected-load.txt")) == original

    staged = RecordFixture({RECOVERY + "CLEANOUT": proposal})
    assert run(staged, 3, "V03P01_STAGE.jcl") == {"MKREF": 0, "CHKIN": 0, "FREEZE": 0}
    assert run(staged, 3, "V03P02_PARTIAL.jcl") == {"DEFPART": 0, "LOADONE": 0, "READPART": 0}
    assert run(staged, 3, "V03P03_REBUILD.jcl") == {
        "CHKBASE": 0, "DEFRETRY": 0, "LOADALL": 0, "READALL": 0, "CHKROWS": 0
    }
    for name, result in (("FROZEN", "frozen"), ("PART.ROWS", "partial"), ("RETRY.ROWS", "retry")):
        assert staged.datasets[RECOVERY + name] == lines(expected_path(3, f"expected-{result}.txt"))
    assert staged.datasets[RECOVERY + "PART.KSDS"] == proposal[:1]
    assert staged.datasets[RECOVERY + "RETRY.KSDS"] == staged.datasets[RECOVERY + "FROZEN"] == proposal

    mismatch = RecordFixture({RECOVERY + "CLEANOUT": original})
    assert run(mismatch, 3, "V03P01_STAGE.jcl") == {"MKREF": 0, "CHKIN": 8, "FREEZE": None}
    assert RECOVERY + "FROZEN" not in mismatch.datasets
    mismatch = RecordFixture({RECOVERY + "FROZEN": original, RECOVERY + "REF34": proposal})
    assert run(mismatch, 3, "V03P03_REBUILD.jcl") == {
        "CHKBASE": 8, "DEFRETRY": None, "LOADALL": None, "READALL": None, "CHKROWS": None
    }
    assert not mismatch.clusters
    print("Checked six JCL decks against the banking fixtures, including both blocked recovery paths.")
    return original


def refresher_commands(filename, step_names):
    """Check the three short IDCAMS decks and return their logical control statements."""
    parsed = read_job(TRACK / "labs" / "module04" / filename)
    assert [step["name"] for step in parsed["steps"]] == step_names, filename
    commands = {}
    completed = {}
    for step in parsed["steps"]:
        name = step["name"]
        assert parameter_value(step["parameters"], "PGM") == "IDCAMS", name
        previous = next(reversed(completed), None)
        if previous:
            assert any(previous + ".RC" in gate and sense for gate, sense in step["conditions"]), name
            failed = {**completed, previous: 8}
            assert not all(gate_is_true(gate, failed) == sense for gate, sense in step["conditions"]), name
        assert all(gate_is_true(gate, completed) == sense for gate, sense in step["conditions"]), name
        [sysin] = [dd for dd in step["dds"] if dd["name"] == "SYSIN"]
        logical = []
        pending = ""
        for line in sysin["data"]:
            card = line.strip()
            if card.endswith("-"):
                pending += card[:-1].rstrip() + " "
            else:
                logical.append(pending + card)
                pending = ""
        assert not pending, name
        commands[name] = (logical, {dd["name"]: dd for dd in step["dds"]})
        completed[name] = 0
    return commands


def check_refresher(original):
    def evidence(filename, steps):
        expected = lines(expected_path(4, filename))
        fields = dict(row.split("|", 1) for row in expected if "|" in row)
        assert all(fields[f"{step} STEP RC"] == "0" for step in steps), filename
        return expected, fields

    organizations = refresher_commands("V04R01_ORGS.jcl", ["DEFORGS", "CATORGS"])
    _, org_fields = evidence("expected-organizations.txt", organizations)
    definitions, _ = organizations["DEFORGS"]
    [catalog], _ = organizations["CATORGS"]
    assert len(definitions) == 3 and all(card.startswith("DEFINE CLUSTER ") for card in definitions)
    for card, suffix, organization, label in zip(definitions, ("EVENTS", "SLOTS", "PAGES"),
                                                  ("NONINDEXED", "NUMBERED", "LINEAR"),
                                                  ("ESDS", "FIXED RRDS", "LDS")):
        entry = REFRESHER + suffix
        assert f"NAME({entry})" in card and organization in card.split(), card
        assert entry in catalog and org_fields[label] == entry, entry
        assert org_fields[f"{label} ORGANIZATION"] == organization, label
        assert ("RECORDSIZE(34 34)" in card) == (suffix != "PAGES"), card
        if label != "LDS":
            assert org_fields[f"{label} AVERAGE AND MAXIMUM RECORD LENGTH"] == "34 34", label

    path_job = refresher_commands("V04R02_PATH.jcl", ["DEFBASE", "LOADBASE", "DEFAIX", "BUILDIX", "CATPATH"])
    expected, path_fields = evidence("expected-path.txt", path_job)
    base = REFRESHER + "ACCTS"
    index = REFRESHER + "NAMEX"
    path = REFRESHER + "NAMEPATH"
    [base_definition], _ = path_job["DEFBASE"]
    assert f"NAME({base})" in base_definition
    assert all(clause in base_definition for clause in (" INDEXED ", "KEYS(5 0)", "RECORDSIZE(34 34)", "NOREUSE"))
    [repro], load_dds = path_job["LOADBASE"]
    assert repro == "REPRO INFILE(BANKIN) OUTFILE(BANKOUT) NOREPLACE"
    assert data_set_name(load_dds["BANKIN"]) == BASE + "CHECK"
    assert data_set_name(load_dds["BANKOUT"]) == base
    assert parameter_value(load_dds["BANKIN"]["parameters"], "DISP") == "SHR"
    assert parameter_value(load_dds["BANKOUT"]["parameters"], "DISP") == "OLD"
    assert int(path_fields["LOADBASE RECORDS COPIED"]) == len(original)
    [define_index, define_path], _ = path_job["DEFAIX"]
    assert define_index.startswith("DEFINE ALTERNATEINDEX ")
    assert all(term in define_index for term in (f"NAME({index})", f"RELATE({base})", "NONUNIQUEKEY", "UPGRADE"))
    key = re.search(r"KEYS\((\d+) (\d+)\)", define_index)
    assert key and tuple(map(int, key.groups())) == (20, 5), define_index
    length, offset = map(int, key.groups())
    assert define_path.startswith("IF LASTCC = 0 THEN DEFINE PATH ")
    assert f"NAME({path})" in define_path and f"PATHENTRY({index})" in define_path
    assert path_job["BUILDIX"][0] == [f"BLDINDEX INDATASET({base}) OUTDATASET({index})"]
    assert path_job["CATPATH"][0] == [
        f"LISTCAT ENTRIES({index} {path}) ALL",
        f"PRINT INDATASET({path}) CHARACTER",
    ]
    assert path_fields["BASE KSDS"] == base and path_fields["PATH"] == path
    assert path_fields["ALTERNATE INDEX"] == path_fields["PATH TARGET"] == index
    assert path_fields["ALTERNATE KEY LENGTH AND OFFSET"] == f"{length} {offset}"
    assert path_fields["ALTERNATE INDEX UPGRADE"] == path_fields["ALTERNATE KEY DUPLICATES ALLOWED"] == "YES"
    expected_rows = [row for row in expected if len(row) == 34 and row[:5].isdigit()]
    assert expected_rows == sorted(original, key=lambda row: row[offset:offset + length].encode("cp037"))

    diagnostics = refresher_commands("V04R03_DIAG.jcl", ["CATBASE", "EXAMINE"])
    _, diagnostic_fields = evidence("expected-diagnostics.txt", diagnostics)
    assert diagnostics["CATBASE"][0] == [f"LISTCAT ENTRIES({base}) ALL"]
    assert diagnostics["EXAMINE"][0] == [f"EXAMINE NAME({base}) INDEXTEST DATATEST"]
    assert diagnostic_fields["BASE KSDS"] == base
    assert diagnostic_fields["PRIME KEY LENGTH AND OFFSET"] == "5 0"
    assert diagnostic_fields["AVERAGE AND MAXIMUM RECORD LENGTH"] == "34 34"
    assert diagnostic_fields["INDEXTEST"] == diagnostic_fields["DATATEST"] == "NO ERRORS DETECTED"
    print("Checked the refresher deck gates, organization and access-path definitions, alternate-key row order, and diagnostic commands.")


def check_cobol(cobc, original):
    bank = json.loads(expected_path(2, "jobs.json").read_text(encoding="utf-8-sig"))
    with tempfile.TemporaryDirectory(prefix="vsam-indexed-") as directory:
        work = Path(directory)
        extension = ".exe" if os.name == "nt" else ""
        fixture = work / ("seed-bank" + extension)
        seed_rows = work / "seed.txt"
        seed_rows.write_bytes(("\n".join(original) + "\n").encode("ascii"))
        subprocess.run([cobc, "-x", "-free", "-o", fixture, Path(__file__).with_name("indexed_fixture.cbl")],
                       check=True)
        for job in bank["jobs"]:
            source, result = lab_paths(2, job)
            executable = work / (source.stem + extension)
            bank_file = str(work / (source.stem + ".idx"))
            env = dict(os.environ, DD_BANKKSDS=bank_file, BANKKSDS=bank_file,
                       DD_SEEDROWS=str(seed_rows), SEEDROWS=str(seed_rows))
            subprocess.run([cobc, "-x", "-fixed", "-std=ibm", "-Wall", "-debug", "-o", executable, TRACK / source],
                           check=True)
            subprocess.run([fixture, "seed"], check=True, env=env)
            process = subprocess.run([executable], cwd=work, env=env, capture_output=True, text=True)
            assert process.returncode == 0 and process.stderr == "", (source, process)
            assert process.stdout == (TRACK / result).read_text(encoding="ascii"), (source, process.stdout)
            persisted = subprocess.run([fixture, "inspect"], env=env, check=True, capture_output=True, text=True)
            assert persisted.stdout.splitlines() == original, (source, persisted.stdout)
    print("Compiled and ran all three COBOL programs with GnuCOBOL. Outputs and all persisted rows matched.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--require-cobc", action="store_true")
    args = parser.parse_args()
    cobc = shutil.which("cobc")
    if args.require_cobc and not cobc:
        parser.error("--require-cobc needs GnuCOBOL (cobc) on PATH")
    check_pages()
    check_practice_links()
    check_interviews()
    original = check_records()
    check_refresher(original)
    if cobc:
        check_cobol(cobc, original)
    else:
        print("GnuCOBOL unavailable. Portable indexed-file execution skipped.")


if __name__ == "__main__":
    main()
