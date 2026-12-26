"""Derive the Db2 clean-feed setup and comparison rows from earlier capstones."""
from decimal import Decimal

from fixture import TRACK, fixture_rows, literal, original_records


CAPSTONE = TRACK / "Practice" / "bank-capstone"
JCL = TRACK.parent / "JCL" / "Practice" / "module17"


def jcl_records(filename):
    return (JCL / filename).read_text(encoding="ascii").splitlines()


def clean_rows():
    fixtures = fixture_rows()
    transactions = fixtures["BANK_TXN"]
    rows = []
    for feed_line, record in enumerate(jcl_records("bank-clean-transactions.txt"), 1):
        assert len(record) == 28, (feed_line, record)
        held_line, = [row[0] for row in transactions if row[-1] == record]
        rows.append((feed_line, held_line, record))
    accepted_lines = [line for line, status, _ in fixtures["BANK_OUTCOME"] if status == "A"]
    assert accepted_lines == [1, 2, 3, 11] == [line for _, line, _ in rows], rows
    return rows


def clean_setup_sql():
    parts = [
        "-- Clean JCL Module 17 fixture and its original held-feed ordinals.",
        "-- Use the same private schema as the shared banking setup.",
        "CREATE TABLE BANK_CLEAN_INPUT (",
        "    FEED_LINE INTEGER NOT NULL PRIMARY KEY,",
        "    HELD_LINE INTEGER NOT NULL UNIQUE,",
        "    RAW_RECORD CHAR(28) NOT NULL",
        ");",
        "",
    ]
    for line, held_line, record in clean_rows():
        parts += [
            "INSERT INTO BANK_CLEAN_INPUT (FEED_LINE, HELD_LINE, RAW_RECORD)",
            f"VALUES ({line}, {held_line}, {literal(record)});",
        ]
    assert max(map(len, parts)) <= 72
    return "\n".join(parts) + "\n"


def proposal_balances():
    records = original_records("expected-bank-accounts-proposed.txt")
    for case in ("held", "clean"):
        assert jcl_records(f"expected-{case}-acctout.txt") == records, case
        audit = jcl_records(f"expected-{case}-audit.txt")
        assert audit == original_records("expected-bank-audit.txt"), case
        assert [line[4:12] for line in audit] == ["00000001", "00000002", "00000003", "00000010"], case
    assert jcl_records("expected-held-rejects.txt") == original_records("expected-bank-rejects.txt")
    assert not jcl_records("expected-clean-rejects.txt")
    assert jcl_records("expected-held-notice.txt")[0] == "BANK17 RC 4: HOLD THE PROPOSAL FOR REVIEW"
    assert jcl_records("expected-clean-notice.txt")[0] == "BANK17 RC 0: CLEAN PROPOSAL ELIGIBLE FOR REVIEW"
    assert all(len(line) == 34 and line[25:].isdigit() for line in records)
    return [(line[:5], Decimal(line[25:]).scaleb(-2)) for line in records]
