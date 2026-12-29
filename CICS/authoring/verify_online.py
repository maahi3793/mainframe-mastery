"""Check Modules 07–09 and run their COBOL decisions against deterministic file-control doubles."""
from pathlib import Path
import os
import re
import shutil
import subprocess
import tempfile

from verify_dialog import check_map, model_copy, portable, read, run_turn
from source_checks import read_job


def verify_assets(track, original):
    labs = track / "labs"
    seed = read(labs / "module02/C02L02_STAGE.jcl")
    assert "\n".join(original) in seed
    for n in (7, 8, 9):
        folder = labs / f"module0{n}"
        program = f"BNKQ0{n}"
        deck = folder / f"C0{n}L02_BUILD.jcl"
        [job] = read_job(deck)["steps"]
        assert job["name"] == "BUILD" and f"SOURCE({program})" in read(deck)
        assert f"NAME {program}(R)" in read(deck)
        instructions = read(folder / f"C0{n}L02_DEPLOY.txt").splitlines()
        commands = [f"CEDA DEFINE PROGRAM({program}) GROUP(BNKD0{n}) LANGUAGE(COBOL)",
                    f"CEDA DEFINE TRANSACTION(BQ0{n}) GROUP(BNKD0{n}) PROGRAM({program})",
                    f"CEDA INSTALL GROUP(BNKD0{n})", f"CEMT INQUIRE PROGRAM({program})", f"BQ0{n}"]
        positions = [instructions.index(item) for item in commands]
        assert positions == sorted(positions)
        code = read(folder / f"{program}.cbl")
        assert "COPY BKACCT." in code and "COPY BKSEED." not in code
        assert f"RETURN TRANSID('BQ0{n}')" in code
        if n == 8:
            assert "MAPNAME=B08SET" in read(folder / "C08L01_MAP.jcl")
            assert "CEDA DEFINE MAPSET(B08SET) GROUP(BNKD08)" in instructions
            assert code.count("REQID(WS-BROWSE)") == 3
            assert code.index("EXEC CICS ENDBR") < code.index("EXEC CICS SEND MAP")
            continue
        seed_job = read(folder / f"C0{n}L01_SEED.jcl")
        owner = read(folder / f"C0{n}L01_FILES.txt")
        assert "KEYS(5 0)" in seed_job and "RECORDSIZE(34 34)" in seed_job
        assert "REPRO INFILE(BANKIN) OUTFILE(ACCTS)" in seed_job
        assert "ZUSER.CICS.TRN.BANKIN" in seed_job
        assert f"ZUSER.CICS.TRN.V00{n}.ACCTS" in seed_job and f"V00{n}.ACCTS" in owner
        if n == 7:
            assert "BROWSE YES, UPDATE NO" in owner
            assert "UPDATE" not in code and "READ FILE('BQACCT')" in code
            continue
        assert seed_job.count("LOG(UNDO)") == owner.count("BACKOUTONLY") == 2
        assert "KEYS(8 0)" in seed_job and "RECORDSIZE(28 28)" in seed_job
        [request] = re.findall(r"^ONL\d{4,}[NY]$", seed_job, re.M)
        assert request == "ONL00001" + original[0][:5] + original[1][:5] + "000010000N"
        proof = read(track / "Practice/module09/expected-03.txt")
        assert request[:-1] + "Y" in proof
        assert code.count(" UPDATE\n") == code.count("EXEC CICS REWRITE") == 2
        assert code.count("EXEC CICS SYNCPOINT") == 2
        assert "C09CHECK" in read(folder / "C09CHECK.jcl")
    cards = read(labs / "module08/B08SET.bms").splitlines()
    assert all(len(line) <= 72 for line in cards)
    for i, line in enumerate(cards):
        if len(line) == 72:
            assert line[71] == "X" and line[:71].rstrip().endswith(",")
            assert cards[i + 1].startswith(" " * 15)
    fields = {key: int(width) for key, width in re.findall(
        r"^(\w+)\s+DFHMDF POS=\(\d+,\d+\),LENGTH=(\d+)", "\n".join(cards), re.M)}
    assert fields == {"FROMID": 5, "ROWONE": 37, "ROWTWO": 37, "NARR": 60, "HINT": 60}
    print("Checked three online resource routes, B08SET, account keys, seed jobs and the pending reference.")
    return fields, request


def file_double(match):
    """Map each file command to its local operation. Leave terminal calls to verify_dialog."""
    command = " ".join(match[1].split())
    if command.startswith("READ FILE"):
        if "BQ9ONCE" in command:
            return "MOVE 0 TO WS-RC WS-R2\n               MOVE TICKET TO WS-REQUEST"
        return "PERFORM SIM-READ"
    if command.startswith("STARTBR"):
        return """MOVE 0 TO WS-RC WS-R2
           PERFORM VARYING POSN FROM 1 BY 1 UNTIL POSN > 3
               IF T-ROW(POSN)(1:5) >= WS-KEY
                   EXIT PERFORM
               END-IF
           END-PERFORM
           IF POSN > 3 MOVE 13 TO WS-RC END-IF"""
    if command.startswith("READNEXT"):
        return """MOVE 0 TO WS-RC WS-R2
           EVALUATE TRUE
               WHEN POSN > 3 MOVE 20 TO WS-RC
               WHEN IN-FAIL = 'N' AND POSN = 2
                   MOVE 17 TO WS-RC
               WHEN OTHER
                   MOVE T-ROW(POSN) TO WS-ACCOUNT
                   MOVE BANK-ID TO WS-KEY
                   ADD 1 TO POSN
           END-EVALUATE"""
    if command.startswith("ENDBR"):
        return """DISPLAY 'CLOSE'
           MOVE 0 TO WS-RC WS-R2
           IF IN-FAIL = 'B' MOVE 16 TO WS-RC END-IF"""
    if command.startswith("REWRITE"):
        if "BQ9ONCE" in command:
            return """MOVE WS-REQUEST TO TICKET
                   MOVE 0 TO WS-RC WS-R2
                   DISPLAY 'MARK|' REQ-FLAG"""
        return """MOVE 0 TO WS-RC WS-R2
           IF IN-FAIL = 'W' AND POSN = 2
               MOVE 17 TO WS-RC
           ELSE
               MOVE WS-ACCOUNT TO T-ROW(POSN)
               DISPLAY 'STAGE|' WS-ACCOUNT
           END-IF"""
    if command.startswith("SYNCPOINT ROLLBACK"):
        return """MOVE 0 TO WS-RC WS-R2
           DISPLAY 'BACKOUT'
           MOVE BACKUP-IMAGE TO PRIVATE-IMAGE
           IF IN-FAIL = 'R' MOVE 16 TO WS-RC END-IF"""
    if command.startswith("SYNCPOINT"):
        return """MOVE 0 TO WS-RC WS-R2
           IF IN-FAIL = 'U'
               MOVE BACKUP-IMAGE TO PRIVATE-IMAGE
               MOVE 82 TO WS-RC
           ELSE
               DISPLAY 'COMMIT'
           END-IF"""
    return match[0]


def offline(program, fields, original, request, browse):
    """Reuse the screen harness and replace IBM file control with a three-row, task-local model."""
    program = program.replace("COPY B08SET.", "COPY B04SET.")
    program = re.sub(r"EXEC CICS (.*?)END-EXEC", file_double, program, flags=re.S)
    for rc, value in [("NOTFND", 13), ("ENDFILE", 20), ("ROLLEDBACK", 82)]:
        program = program.replace(f"DFHRESP({rc})", str(value))
    src = portable(program, model_copy(fields))
    data = """       01 DFHPF6 PIC X VALUE '6'.
       01 DFHPF7 PIC X VALUE '7'.
       01 DFHPF8 PIC X VALUE '8'.
       01 POSN PIC 9.
       01 PRIVATE-IMAGE.
          02 T-ROW PIC X(34) OCCURS 3.
          02 TICKET PIC X(28).
       01 BACKUP-IMAGE PIC X(130).
"""
    src = src.replace("       01 TEST-VECTOR.", data + "       01 TEST-VECTOR.")
    init = "\n".join(f"           MOVE '{row}' TO T-ROW({i})" for i, row in enumerate(original, 1))
    init += f"""
           MOVE '{request}' TO TICKET
           IF IN-FAIL = 'D'
               MOVE 'Y' TO TICKET(28:1)
               MOVE '000090000' TO T-ROW(1)(26:9)
               MOVE '000060000' TO T-ROW(2)(26:9)
           END-IF
           IF IN-FAIL = 'L' MOVE '000009999' TO T-ROW(1)(26:9)
           END-IF
           IF IN-FAIL = 'O' MOVE '999999999' TO T-ROW(2)(26:9)
           END-IF
           MOVE PRIVATE-IMAGE TO BACKUP-IMAGE"""
    src = src.replace("           ACCEPT TEST-VECTOR", "           ACCEPT TEST-VECTOR\n" + init)
    src = src.replace("DISPLAY 'P|' NARRO", "DISPLAY 'IMAGE|' PRIVATE-IMAGE\n           DISPLAY 'P|' NARRO")
    if browse:
        src = src.replace("B04MAP", "B08MAP").replace("KEYIN", "FROMID")
        src = src.replace("BIDO '|' BNAMEO '|'\n               BALO '|' LASTOKO", "ROWONEO '|'\n               ROWTWOO")
    else:
        src += """
       SIM-READ.
           MOVE 13 TO WS-RC
           MOVE ZERO TO WS-R2
           PERFORM VARYING POSN FROM 1 BY 1 UNTIL POSN > 3
               IF T-ROW(POSN)(1:5) = WS-KEY
                   MOVE T-ROW(POSN) TO WS-ACCOUNT
                   MOVE 0 TO WS-RC
                   EXIT PERFORM
               END-IF
           END-PERFORM
           IF IN-FAIL = 'F' MOVE 17 TO WS-RC END-IF.
"""
    return src


def replay(target, n, original, request, proof):
    state = f"0{n}-----"
    count = 0

    def turn(message, key="", aid="E", fail=" ", incoming=state, outgoing=state):
        nonlocal count
        trace = run_turn(target, incoming, aid, key, fail=fail)
        screen, = [row for row in trace if row[0] == "P"]
        assert screen[1] == message and trace[-1] == ["NEXT", outgoing], trace
        count += 1
        return screen, trace

    assert run_turn(target, state, aid="3") == [["END", "BANK INQUIRY ENDED"]]
    turn("USE FIVE DIGITS", "12A45")
    if n == 8:
        first, trace = turn("PF8 FOR MORE", incoming="", outgoing="0830003")
        assert first[2].split() == ["10001", "Grace", "Hopper", "1000.00"]
        assert first[3].split() == ["20002", "Alan", "Turing", "500.00"]
        assert trace.count(["CLOSE"]) == 1
        last, _ = turn("END OF ACCOUNTS", aid="8", incoming="0830003")
        assert last[2].split() == ["30003", "Ada", "Lovelace", "0.00"] and not last[3]
        empty, trace = turn("NO MORE - PF7 FIRST", aid="8")
        assert empty[2:4] == ["", ""] and ["CLOSE"] not in trace
        assert turn("PF8 FOR MORE", aid="7", outgoing="0830003")[0] == first
        page, _ = turn("END OF ACCOUNTS", "15000")
        assert page[2:] == [first[3], last[2], first[4]]
        assert ["CLOSE"] not in turn("NO ACCOUNTS IN RANGE", "40000")[1]
        for fault in "NB":
            page, trace = turn("BROWSE UNAVAILABLE", "00000", fail=fault)
            assert trace.count(["CLOSE"]) == 1 and page[2:4] == ["", ""]
        return count + 1

    for record in original:
        key, name, digits = record[:5], record[5:25].strip(), record[25:]
        screen, _ = turn("ACCOUNT FOUND", key, outgoing=state[:2] + key)
        assert screen[2:5] == [key, name, f"{int(digits)/100:.2f}"], screen
    if n == 7:
        good = "0720002"
        miss, _ = turn("ACCOUNT NOT FOUND", "15000", incoming=good, outgoing=good)
        assert miss[2:6] == ["", "", "", "20002"]
        turn("SERVICE UNAVAILABLE - REF BQ07F", "10001", fail="F")
        return count + 1

    before = "".join(original) + request
    after = "".join(proof)
    assert len(after) == len(before) == 130
    for aid, fault, message, image, legs in [
        ("6", " ", "DRILL ROLLED BACK", before, 1),
        ("5", " ", "TRANSFER COMMITTED", after, 2),
        ("5", "D", "ALREADY POSTED", after, 0),
        ("5", "W", "CHECK ONL00001 WITH SUPPORT", before, 1),
        ("5", "L", "INSUFFICIENT FUNDS", before[:25] + "000009999" + before[34:], 0),
        ("5", "O", "CREDIT LIMIT EXCEEDED", before[:59] + "999999999" + before[68:], 1),
        ("5", "U", "ROLLED BACK - CHECK ONL00001", before, 2),
    ]:
        _, trace = turn(message, "10001", aid, fault)
        assert ["IMAGE", image] in trace, trace
        assert sum(row[0] == "STAGE" for row in trace) == legs
        assert (["COMMIT"] in trace) == (message == "TRANSFER COMMITTED")
    assert run_turn(target, state, aid="6", key="10001", fail="R")[-1] == ["ABEND", "B9RB"]
    lost = run_turn(target, state, aid="5", key="10001", fail="S")
    assert ["COMMIT"] in lost and ["IMAGE", after] in lost and lost[-1] == ["ABEND", "B9SN"]
    return count + 3


def check_online(track, original, cobc):
    browse_fields, request = verify_assets(track, original)
    if not cobc:
        return
    inquiry_fields, _ = check_map(track / "labs/module04/B04SET.bms")
    proof = [row for row in read(track / "Practice/module09/expected-03.txt").splitlines()
             if (len(row) == 34 and row[:5].isdigit()) or row.startswith("ONL00001")]
    with tempfile.TemporaryDirectory(prefix="online-bank-") as scratch:
        work = Path(scratch)
        for number, name in [(5, "BQSTATE"), (7, "BKACCT")]:
            shutil.copyfile(track / f"labs/module0{number}/{name}.cpy", work / name)
        count = 0
        for n in (7, 8, 9):
            program = read(track / f"labs/module0{n}/BNKQ0{n}.cbl")
            fields = browse_fields if n == 8 else inquiry_fields
            test = offline(program, fields, original, request, n == 8)
            source = work / f"test{n}.cbl"
            source.write_text(test, encoding="ascii")
            target = work / (f"test{n}" + (".exe" if os.name == "nt" else ""))
            subprocess.run([cobc, "-x", "-fixed", "-std=ibm", "-debug", "-o", target, source],
                           cwd=work, check=True)
            count += replay(target, n, original, request, proof)
        print(f"GnuCOBOL passed {count} inquiry, browse and transfer cases using local CICS doubles.")
