"""Translate the original COBOL held-run fixtures to Db2 training tables."""
from decimal import Decimal
from pathlib import Path
import re


TRACK = Path(__file__).resolve().parents[1]
ORIGINAL = TRACK.parent / "Practice" / "module15"
FIXTURE = TRACK / "Practice" / "bank-fixture"
DDL = """CREATE TABLE BANK_ACCOUNT (
    ACCOUNT_ID CHAR(5) NOT NULL PRIMARY KEY,
    ACCOUNT_NAME VARCHAR(20) NOT NULL,
    OPENING_BALANCE DECIMAL(9,2) NOT NULL
);

CREATE TABLE BANK_TXN (
    SOURCE_LINE INTEGER NOT NULL PRIMARY KEY,
    TXN_ID CHAR(8) NOT NULL,
    OPERATION CHAR(1) NOT NULL,
    FROM_ACCOUNT CHAR(5) NOT NULL,
    TO_ACCOUNT CHAR(5),
    RAW_AMOUNT CHAR(9) NOT NULL,
    AMOUNT DECIMAL(9,2),
    RAW_RECORD CHAR(28) NOT NULL
);

CREATE TABLE BANK_OUTCOME (
    SOURCE_LINE INTEGER NOT NULL PRIMARY KEY,
    STATUS CHAR(1) NOT NULL CHECK (STATUS IN ('A', 'R')),
    REASON VARCHAR(80)
);
"""


def original_records(filename):
    return (ORIGINAL / filename).read_text(encoding="ascii").splitlines()


def fixture_rows():
    accounts = []
    for row in original_records("bank-accounts.txt"):
        assert len(row) == 34 and row[:5].isdigit() and row[25:].isdigit(), row
        accounts.append((row[:5], row[5:25].rstrip(), Decimal(row[25:]).scaleb(-2)))

    transactions = []
    for position, row in enumerate(original_records("bank-transactions.txt"), 1):
        assert len(row) == 28, row
        target, raw = row[14:19], row[19:28]
        amount = Decimal(raw).scaleb(-2) if raw.isdigit() else None
        transactions.append((position, row[:8], row[8], row[9:14],
                             None if target == "00000" else target, raw, amount, row))

    rejects = {}
    for row in original_records("expected-bank-rejects.txt"):
        match = re.fullmatch(r"LINE (\d{7}) (.+) \| (.{28}) *", row)
        assert match is not None, row
        position, reason, raw_record = match.groups()
        index = int(position)
        assert 1 <= index <= len(transactions) and index not in rejects, row
        assert transactions[index - 1][-1] == raw_record, row
        rejects[index] = reason
    outcomes = [(row[0], "R" if row[0] in rejects else "A", rejects.get(row[0]))
                for row in transactions]

    audit_ids = []
    for row in original_records("expected-bank-audit.txt"):
        match = re.match(r"TXN=(\d{8}) ", row)
        assert match is not None, row
        audit_ids.append(match.group(1))
    accepted = [row for row in transactions if row[0] not in rejects]
    assert sorted(row[1] for row in accepted) == sorted(audit_ids)
    assert (len(accounts), len(transactions), len(accepted), len(rejects)) == (3, 12, 4, 8)
    opening = sum(row[2] for row in accounts)
    totals = {operation: sum(row[6] for row in accepted if row[2] == operation)
              for operation in ("D", "W", "T")}
    proposed = sum(Decimal(row[25:]).scaleb(-2)
                   for row in original_records("expected-bank-accounts-proposed.txt"))
    expected_totals = tuple(Decimal(value) for value in (
        "1500.00", "223.45", "50.00", "200.00", "1673.45"
    ))
    assert (opening, totals["D"], totals["W"], totals["T"], proposed) == expected_totals
    assert opening + totals["D"] - totals["W"] == proposed
    return {"BANK_ACCOUNT": accounts, "BANK_TXN": transactions, "BANK_OUTCOME": outcomes}


def literal(value):
    if value is None:
        return "NULL"
    if isinstance(value, str):
        return "'" + value.replace("'", "''") + "'"
    return str(value)


def setup_sql():
    parts = [
        "-- COBOL Module 15 held-run fixture for Db2 Modules 01-03.",
        "-- Set the current schema to your training schema before running.",
        "-- Run once in an empty training schema and verify before commit.",
        "",
        DDL.rstrip(),
        "",
    ]
    for table, rows in fixture_rows().items():
        for row in rows:
            values = ",\n    ".join(literal(value) for value in row)
            parts.append(f"INSERT INTO {table} VALUES (\n    {values}\n);")
        parts.append("")
    result = "\n".join(parts)
    assert max(map(len, result.splitlines())) <= 72
    return result


if __name__ == "__main__":
    FIXTURE.mkdir(parents=True, exist_ok=True)
    (FIXTURE / "setup.sql").write_text(setup_sql(), encoding="ascii", newline="\n")
