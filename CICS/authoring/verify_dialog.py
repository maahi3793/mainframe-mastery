"""Check BMS and host release contracts, then replay COBOL with explicit workstation substitutes."""
from pathlib import Path
import os
import re
import subprocess
import shutil
import tempfile

from source_checks import parameter_value, read_job
from check import data_set_name


def read(path):
    return path.read_text(encoding="ascii")


def check_map(path):
    source = read(path).splitlines()
    logical = []
    pending = ""
    for card in source:
        assert len(card) <= 72
        if pending:
            assert card[:15] == " " * 15 and card[15] != " ", card
        pending += card[:71].strip()
        if len(card) == 72:
            assert card[-1] == "X" and pending.endswith(","), card
        else:
            logical.append(pending)
            pending = ""
    assert not pending and logical[0].startswith("B04SET   DFHMSD TYPE=&SYSPARM,")
    assert all(term in logical[0] for term in ["MODE=INOUT", "LANG=COBOL", "TIOAPFX=YES"])
    assert logical[1] == "B04MAP   DFHMDI SIZE=(24,80),LINE=1,COLUMN=1"
    assert logical[-2:] == ["DFHMSD TYPE=FINAL", "END"]
    interface = {}
    screen = {}
    used = set()
    for field in logical[2:-2]:
        name = field.split("DFHMDF")[0].strip()
        layout = re.search(r"POS=\((\d+),(\d+)\),LENGTH=(\d+),ATTRB=\(([^)]+)\)", field)
        assert layout, field
        row, column, width = map(int, layout.groups()[:3])
        assert 1 <= row <= 24 and 1 <= column <= 80 - width, field
        positions = {(row, col) for col in range(column, column + width + 1)}
        assert used.isdisjoint(positions), field
        used.update(positions)
        attributes = layout.group(4).split(",")
        if name == "KEYIN":
            assert (row, column, width) == (3, 14, 5)
            assert attributes == ["UNPROT", "IC"]
        else:
            assert "ASKIP" in attributes, field
        if name:
            assert name not in interface and len(name) <= 7
            interface[name] = width
        if literal := re.search(r"INITIAL='([^']*)'", field):
            assert len(literal[1]) <= width, field
            screen[row] = literal[1]
    assert any("POS=(3,20),LENGTH=1,ATTRB=(ASKIP,NORM)" in line for line in logical)
    assert interface == {"KEYIN": 5, "BID": 5, "BNAME": 20, "BAL": 7, "LASTOK": 5, "NARR": 60, "HINT": 60}
    return interface, screen


def check_builds(track, original):
    labs = track / "labs"
    job = read_job(labs / "module04/C04L01_MAP.jcl")
    [maps] = job["steps"]
    args = maps["parameters"]
    assert args.split(",")[0] in ("DFHMAPS", "PROC=DFHMAPS")
    assert parameter_value(args, "MAPNAME") == "B04SET"
    assert parameter_value(args, "MAPLIB") == "ZUSER.CICS.TRN.LOAD"
    assert parameter_value(args, "DSCTLIB") == "ZUSER.CICS.TRN.COPYLIB"
    [source] = maps["dds"]
    assert source["name"] == "SYSUT1" and data_set_name(source) == "ZUSER.CICS.TRN.SOURCE(B04SET)"
    copy = read(labs / "module04/BKSEED.cpy")
    assert re.findall(r"'(\d{5}.{20}\d{9})'", copy) == original
    assert "PIC 9(7)V99." in copy
    assert "PIC X(2)." in read(labs / "module05/BQSTATE.cpy")
    assert "PIC X(5)." in read(labs / "module05/BQSTATE.cpy")
    for number, operation in [(4, "INSTALL"), (5, "DEPLOY"), (6, "DEPLOY")]:
        folder = labs / f"module{number:02}"
        module, tid, grp = f"BNKQ{number:02}", f"BQ{number:02}", f"BNKD{number:02}"
        program = read(folder / f"{module}.cbl")
        assert f"PROGRAM-ID. {module}." in program
        assert "COPY B04SET." in program and "COPY BKSEED." in program
        assert "SEND MAP('B04MAP')" in program and "MAPSET('B04SET') FROM(B04MAPO)" in program
        if number >= 5:
            assert all(item in program for item in ("COPY BQSTATE.", "COPY DFHAID.", "RECEIVE MAP('B04MAP')",
                       "MAPSET('B04SET') INTO(B04MAPI)", f"RETURN TRANSID('{tid}')", "COMMAREA(WS-STATE) LENGTH(WS-LEN)"))
            assert program.index("WHEN EIBCALEN NOT = WS-LEN") < program.index("WHEN DFHCOMMAREA(1:2)")
        [step] = read_job(folder / f"C{number:02}L02_BUILD.jcl")["steps"]
        assert step["parameters"].split(",")[0] in ("DFHZITCL", "PROC=DFHZITCL")
        assert parameter_value(step["parameters"], "PROGLIB") == "ZUSER.CICS.TRN.LOAD"
        dds = {dd["name"]: dd for dd in step["dds"]}
        assert data_set_name(dds["COBOL.SYSIN"]) == f"ZUSER.CICS.TRN.SOURCE({module})"
        syss = dds["COBOL.SYSLIB"]
        assert data_set_name(syss) == "ZUSER.CICS.TRN.COPYLIB"
        assert any(data_set_name(dd).endswith(".SDFHCOB") for dd in syss["concatenation"])
        assert [record.strip() for record in dds["LKED.SYSIN"]["data"]] == [f"NAME {module}(R)"]
        seq = 3 if number == 4 else 2
        steps = read(folder / f"C{number:02}L{seq:02}_{operation}.txt").splitlines()
        expected = [f"CEDA DEFINE PROGRAM({module}) GROUP({grp}) LANGUAGE(COBOL)",
                    f"CEDA DEFINE TRANSACTION({tid}) GROUP({grp}) PROGRAM({module})",
                    f"CEDA INSTALL GROUP({grp})", f"CEMT INQUIRE TRANSACTION({tid})",
                    f"CEMT INQUIRE PROGRAM({module})", tid]
        if number == 4:
            expected.insert(0, "CEDA DEFINE MAPSET(B04SET) GROUP(BNKD04)")
        positions = [steps.index(entry) for entry in expected]
        assert positions == sorted(positions), folder
    diagnostic = read(labs / "module06/BNKQ06.cbl")
    assert diagnostic.count("EXEC CICS READ FILE('BQ6MISS')") == 1
    assert "EXEC CICS WRITE " not in diagnostic and "EXEC CICS REWRITE" not in diagnostic
    assert diagnostic.index("WHEN DFHRESP(FILENOTFOUND)") < diagnostic.index("PERFORM SAVE-ERROR", diagnostic.index("WHEN DFHRESP(FILENOTFOUND)"))
    print("Verified BMS layout, map assembly destinations, original 34-byte records and three host build and installation routes.")


def model_copy(interface):
    """Approximate only the named elementary fields and their input/output overlay."""
    rows = ["       01 B04MAPI.", "          02 FILLER PIC X(12)."]
    for name, width in interface.items():
        rows.extend([f"          02 {name}L PIC S9(4) COMP.", f"          02 {name}F PIC X.",
                     f"          02 {name}I PIC X({width})."])
    rows.extend(["       01 B04MAPO REDEFINES B04MAPI.", "          02 FILLER PIC X(12)."])
    for name, width in interface.items():
        rows.extend(["          02 FILLER PIC X(3).", f"          02 {name}O PIC X({width})."])
    return "\n".join(rows)


def portable(source, layout):
    """Stub the EXEC blocks and EIB for repeatable task-level COBOL tests."""
    source = source.replace("       COPY B04SET.", layout)
    source = source.replace("       COPY DFHAID.", """       01 DFHENTER PIC X VALUE 'E'.
       01 DFHPF3 PIC X VALUE '3'.
       01 DFHPF5 PIC X VALUE '5'.
       01 DFHCLEAR PIC X VALUE 'C'.""")
    source = source.replace("       LINKAGE SECTION.", "")
    harness = """       01 TEST-VECTOR.
           05 IN-LEN       PIC 9(2).
           05 IN-STATE     PIC X(7).
           05 EIBAID       PIC X.
           05 IN-KEY       PIC X(5).
           05 IN-SIZE      PIC 9.
           05 IN-RECV      PIC 99.
           05 IN-FILE      PIC 99.
           05 IN-SECOND    PIC 99.
           05 IN-FAIL      PIC X.
       01 EIBCALEN        PIC S9(4) COMP.
       PROCEDURE DIVISION.
           ACCEPT TEST-VECTOR
           MOVE IN-LEN TO EIBCALEN
           MOVE IN-STATE TO DFHCOMMAREA"""
    if "01  DFHCOMMAREA" not in source:
        harness = harness.replace("           MOVE IN-STATE TO DFHCOMMAREA", "")
    source = source.replace("       PROCEDURE DIVISION.", harness)
    def replace(match):
        command = " ".join(match[1].split())
        if command.startswith("SEND MAP"):
            body = """DISPLAY 'P|' NARRO '|' BIDO '|' BNAMEO '|'
               BALO '|' LASTOKO '|' HINTO
           MOVE 0 TO WS-RC WS-R2
           IF IN-FAIL = 'S' MOVE 16 TO WS-RC END-IF"""
        elif command.startswith("RECEIVE MAP"):
            body = """MOVE IN-RECV TO WS-RC
           MOVE 0 TO WS-R2
           MOVE IN-KEY TO KEYINI
           MOVE IN-SIZE TO KEYINL"""
        elif command.startswith("READ FILE"):
            body = """MOVE IN-FILE TO WS-RC
           MOVE IN-SECOND TO WS-R2"""
        elif command.startswith("SEND TEXT"):
            body = """DISPLAY 'END|' WS-GOODBYE
           MOVE 0 TO WS-RC WS-R2
           IF IN-FAIL = 'E' MOVE 16 TO WS-RC END-IF"""
        elif command.startswith("RETURN TRANSID"):
            body = """MOVE 16 TO WS-RC
           MOVE 2 TO WS-R2
           IF IN-FAIL NOT = 'R'
               DISPLAY 'NEXT|' WS-STATE
               GOBACK
           END-IF"""
        elif command == "RETURN":
            body = "GOBACK"
        elif command.startswith("ABEND"):
            [code] = re.findall(r"ABCODE\('(\w+)'\)", command)
            body = f"DISPLAY 'ABEND|{code}' GOBACK"
        else:
            raise ValueError(command)
        return body
    source = re.sub(r"EXEC CICS (.*?)END-EXEC", replace, source, flags=re.S)
    for condition, rc in {"NORMAL":0, "MAPFAIL":36, "FILENOTFOUND":12}.items():
        source = source.replace(f"DFHRESP({condition})", str(rc))
    assert "EXEC CICS" not in source and "DFHRESP(" not in source
    return source


def run_turn(target, state="", aid="E", key="", recv=None, read_rc=12, secondary=1, fail=" ", length=None):
    if recv is None:
        recv = 0 if key else 36
    size = len(state) if length is None else length
    vector = f"{size:02}{state:<7}{aid}{key:<5}{len(key)}{recv:02}{read_rc:02}{secondary:02}{fail}"
    result = subprocess.run([target], cwd=target.parent, input=vector + "\n", encoding="ascii",
                            capture_output=True, check=True)
    assert not result.stderr, result.stderr
    return [[s.strip(' \x00') for s in row.split("|")] for row in result.stdout.splitlines()]


def check_screen_traces(track, original, cobc, fields):
    with tempfile.TemporaryDirectory(prefix="bank-screen-") as stage:
        private = Path(stage)
        for module, copy in ((4, "BKSEED"), (5, "BQSTATE")):
            shutil.copyfile(track / f"labs/module{module:02}/{copy}.cpy", private / copy)
        count = 0
        for number in (4, 5, 6):
            suffix = f"{number:02}"
            path = track / f"labs/module{suffix}/BNKQ{suffix}.cbl"
            target = private / ("bank" + suffix + (".exe" if os.name == "nt" else ""))
            src = private / f"backend{suffix}.cbl"
            src.write_text(portable(read(path), model_copy(fields)), encoding="ascii")
            build = subprocess.run([cobc, "-x", "-fixed", "-std=ibm", "-debug", "-o", target, src],
                                   cwd=private, capture_output=True, text=True)
            if build.returncode:
                raise ValueError(build.stderr)
            if number == 4:
                [out] = run_turn(target)
                assert out == ["P", "OPENING SNAPSHOT - PREVIEW ONLY", "10001", "Grace Hopper", "1000.00",
                               "10001", "CLEAR TO LEAVE PREVIEW"], out
                count += 1
                continue
            filename = "expected-keys.txt" if number == 5 else "expected-recovery.txt"
            events = read(track / f"Practice/module{suffix}/{filename}").splitlines()[1:]
            state = ""
            for line in events:
                action, *details = [item.strip() for item in line.split("|")]
                if action in ("Owner evidence for READ", "Example DISPLAY with whitespace normalized", "Other branches"):
                    continue
                if action == "BQ" + suffix:
                    assert not state
                    actual = run_turn(target)
                elif action in ("Empty Enter", "Clear") or action.startswith("PF"):
                    aid = "C" if action == "Clear" else "E" if action == "Empty Enter" else action[-1]
                    actual = run_turn(target, state, aid=aid)
                else:
                    actual = run_turn(target, state, key=action)
                count += 1
                if action == "PF3":
                    assert actual == [["END", details[0]]], actual
                    state = ""
                    continue
                if action == "PF5":
                    assert " ".join(actual.pop(0)[0].split()) == "BQ06 READ RC= 00000012 R2= 00000001"
                panel, next_state = actual
                assert len(details) == 3 and panel[:2] == ["P", details[0]], (action, panel, details)
                account = " ".join(filter(None, panel[2:5])) or "empty"
                assert account == details[1] and panel[5] == details[2], (action, panel, details)
                if account != "empty":
                    [row] = [item for item in original if item.startswith(panel[2])]
                    assert panel[3] == row[5:25].strip() and panel[4] == f"{int(row[25:])/100:.2f}"
                assert next_state == ["NEXT", suffix + panel[5]], next_state
                state = next_state[1]
            assert state == ""
            good = suffix + "10001"
            for incoming in ("ZZ20002", "042", "0530003" if number == 6 else "0630003"):
                reset = run_turn(target, incoming, key="10001")
                assert reset[0][1:6] == ["STATE RESET - ENTER ACCOUNT ID", "", "", "", "-----"], reset
                assert reset[-1] == ["NEXT", suffix + "-----"]
            assert run_turn(target, good, aid="3", key="20002") == [["END", "BANK INQUIRY ENDED"]]
            assert run_turn(target, good, recv=0)[0][1] == "ENTER AN ACCOUNT ID"
            assert run_turn(target, good, recv=36, key="20002")[0][1] == "ENTER AN ACCOUNT ID"
            assert run_turn(target, good, fail="S")[-1] == ["ABEND", f"B{number}SN"]
            assert run_turn(target, good, fail="R")[-1] == ["ABEND", f"B{number}RT"]
            assert run_turn(target, good, aid="3", fail="E")[-1] == ["ABEND", f"B{number}EX"]
            count += 9
            if number == 6:
                assert run_turn(target, good, aid="5", read_rc=0, secondary=0)[0][1] == "STOP TEST - ASK REGION OWNER"
                other = run_turn(target, good, aid="5", read_rc=70, secondary=101)
                assert other[1][1:6] == ["CHECK FAILED - REF BQ06X", "", "", "", "10001"]
                assert run_turn(target, good, recv=16)[-1] == ["END", "INPUT UNAVAILABLE"]
                count += 3
        print(f"GnuCOBOL verified {count} screen and branch cases with BMS, AIDs and CICS commands stubbed.")


def check_dialogue(track, original, cobc):
    fields, labels = check_map(track / "labs/module04/B04SET.bms")
    assert labels == {1:"BANKING TRAINING - ACCOUNT INQUIRY", 3:"ACCOUNT ID:", 5:"RESULT ID:",
                      6:"HOLDER:", 7:"BALANCE:", 9:"LAST GOOD:"}, labels
    check_builds(track, original)
    if cobc:
        check_screen_traces(track, original, cobc, fields)
