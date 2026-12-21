# Module 15 practice: integration, interview prep and banking capstone

This final module has **two topic programs and one capstone banking program**. All three run locally with GnuCOBOL. The separate [mainframe reference directory](mainframe-reference/README.md) contains unexecuted z/OS, Db2, CICS and IMS templates; the local exercises do not connect to those systems.

## Build and run

From the project root, with an installed GnuCOBOL compiler:

```sh
cobc -x -Wall -debug -o Practice/module15/M15P01_CONTROL programs/M15P01_CONTROL.cbl
cobc -x -Wall -debug -o Practice/module15/M15P02_LOOKUP programs/M15P02_LOOKUP.cbl
cobc -x -Wall -debug -I programs/copybooks -o Practice/module15/M15C01_BANK programs/M15C01_BANK.cbl
cd Practice/module15
export BATCHIN="$PWD/control-batch.txt"
./M15P01_CONTROL
echo $?
./M15P02_LOOKUP
echo $?
./M15C01_BANK
echo $?
```

Use fixed format, without `-free`. M15POST is a separate program definition bundled after the capstone main's `END PROGRAM`; the same compilation includes it. It uses the shared [posting copybook](../../programs/copybooks/M15-POST.cpy). No separately loaded library is required by this module.

On native Windows, compile with `.exe` output filenames and a native GnuCOBOL toolchain. In PowerShell, after changing to the practice directory, set the input binding and inspect each exit code immediately:

```powershell
$env:BATCHIN = (Resolve-Path ./control-batch.txt).Path
./M15P01_CONTROL.exe
$LASTEXITCODE
./M15P02_LOOKUP.exe
$LASTEXITCODE
./M15C01_BANK.exe
$LASTEXITCODE
```

All drivers reject command-line arguments. Other filenames resolve from the current working directory. Use ordinary, distinct files in a dedicated practice directory rather than filesystem aliases to outputs.

## Module 15 return-code policy

| Code | Meaning in these exercises |
| --- | --- |
| 0 | Clean, validated outcome |
| 4 | Business rejection or lookup not found |
| 8 | Invalid batch controls/master, capacity, or integrity failure |
| 12 | File I/O, SORT/CALL availability, or command-line usage failure |

These codes are this module's documented policy, not a universal mainframe standard. Earlier course examples retain their own policies. P1's clean fixture returns 0; P2 intentionally has a not-found request and returns 4; the banking sample contains rejected transactions and returns 4. A nonzero code must not be hidden by a successful CLOSE or a later successful call.

## P1: batch controls and an external binding

P1 reads the path in the **required BATCHIN environment variable** and writes `control-report.txt`. This is a local binding exercise, not automatic JCL/DD compatibility. Missing BATCHIN or an unavailable input returns 12 before replacing the report. The ordinary input basename `control-report.txt` is reserved to prevent a direct input/output collision.

The input is a text file with three record layouts:

| Type | Fields after the type byte | Exact length |
| --- | --- | --- |
| H | Eight-digit batch ID | 9 |
| D | Five-digit identifier + nine-digit amount in cents | 15 |
| T | Five-digit detail count + eleven-digit amount total in cents | 17 |

The header must be first and unique; the trailer must be last and unique. Digit fields, physical lengths, record order, count and amount reconciliation are checked. EOF alone does not prove that a complete batch arrived. An empty file is invalid; a header/trailer pair with zero details and zero total is valid.

The provided three detail amounts are 100.25, 2,500.00 and 399.75, totaling **3,000.00**. A control failure returns 8 and the report is not marked successful.

## P2: the lookup boundary

Inputs are `lookup-accounts.txt` and `lookup-requests.txt`; output is `lookup-report.txt`. This program implements a **local file-backed lookup**, not Db2, SQLCA or embedded SQL. Its found/not-found/invalid/I/O paths make the boundary easy to explain before replacing the repository with a real database interface.

Account rows have exactly 34 characters:

| Columns | Field | Contract |
| --- | --- | --- |
| 1–5 | Account ID | Five digits; positive and strictly increasing |
| 6–25 | Name | Twenty characters, padded with spaces |
| 26–34 | Balance | Nine digits interpreted as `PIC 9(7)V99` |

The master must be nonempty, unique, sorted and no larger than 100 accounts. Requests contain one five-digit account ID per line. Empty requests are valid. An absent account is a normal not-found result that sets the process code to 4. Malformed request data sets 8, and I/O failure takes precedence with 12.

The sample finds accounts 10001 and 30003 and does not find 99999: **3 requests, 2 found, 1 not found, 0 invalid**, return code 4. Existing output is preserved when the required input cannot be opened or the account master fails validation.

## Capstone: banking proposals

The capstone reads `bank-accounts.txt` with the same 34-character master layout and `bank-transactions.txt` with exact 28-character rows:

| Columns | Field | Contract |
| --- | --- | --- |
| 1–8 | Transaction ID | Eight digits; positive |
| 9 | Operation | D deposit, W withdrawal, T transfer |
| 10–14 | Primary/from account | Five digits |
| 15–19 | Destination account | Five digits; 00000 for D/W |
| 20–28 | Amount | Nine digits, positive cents |

For D and W, the primary account is the account being changed and destination must be zero. A transfer needs two existing, distinct accounts. Balances cannot become negative or exceed **9,999,999.99**.

Processing follows a deliberate contract:

1. Validate and load the sorted, unique account master, up to 100 rows.
2. Read the transaction stream and preserve physical source line numbers.
3. SORT by transaction ID, then source line. Transaction ID order is the posting order; input physical order may differ.
4. Reject **every row** in a repeated-ID group. No ambiguous first occurrence is posted. A correctly sized row with a valid ID still participates in duplicate detection if its business payload is malformed.
5. Validate the unique transaction, locate the accounts, and CALL the bundled posting helper.
6. Prepare and check both proposed balances before applying an accepted transfer to the in-memory table. A rejected transfer changes neither account.
7. Write accepted audit entries, individual reject reasons, a proposed account master, and reconciled totals.

The shared copybook gives the main and helper matching request/response layouts. The helper returns candidate balances and an explicit status; the main checks the response and applies the changes only after success. GOBACK returns from the helper to the CALL inside the SORT output procedure; the driver's own final return occurs after SORT and cleanup.

### Outputs

| File | Purpose |
| --- | --- |
| `bank-report.txt` | Counts, opening/closing totals and cash reconciliation |
| `bank-rejects.txt` | Original source line, reason and record for each rejected transaction |
| `bank-audit.txt` | Accepted transactions in posting order, with amount and balance evidence |
| `bank-accounts-proposed.txt` | Proposed closing master in the original 34-character layout |

The input master and transaction files are preserved. The proposed master reflects **accepted transactions only**. A code 4 report is marked `PROPOSAL WITH REJECTS`; it is not approval to promote that file or post a real ledger.

The report verifies both:

```text
read records = accepted records + rejected records
closing total = opening total + accepted deposits - accepted withdrawals
```

Transfers move value between accounts and have zero net effect on the total bank balance. Their accepted amount is reported separately. Exact sample balances, rejects and totals are in the captured comparison files below.

The supplied bank fixture reads **12 records: 4 accepted and 8 rejected**. Opening total is **1,500.00**, accepted deposits **223.45**, withdrawals **50.00**, and transfers **200.00**, giving closing total **1,673.45**. Proposed balances are **900.00** for 10001, **650.00** for 20002, and **123.45** for 30003. The supplied run returns 4.

Helper response statuses are a separate namespace from process return codes. For example, `PS-STATUS` 12 means insufficient funds; the driver records that as a business rejection and returns process code 4. Process code 12 instead means an I/O, SORT/CALL, or usage failure.

### Limits that matter to integration

This is a bounded, single-process learning prototype, with at most 100 accounts and 9,999,999 input transaction records. Per-transaction checks protect the two in-memory account changes; they do not make several output files crash-atomic. It does not implement locks against concurrent jobs, a durable commit log, restart checkpoints, or duplicate detection across previous runs. Re-reading the unchanged original master makes demonstration reruns repeatable, but is not persistent idempotent posting.

A production implementation must choose transaction-ID scope, an authoritative ledger, unit-of-work ownership, recoverable resources, locking and restart rules. Those choices are discussed in the lesson and [mainframe references](mainframe-reference/README.md).

Input-open and fatal master-validation failures preserve existing outputs. Once valid inputs are available, demonstration outputs can be replaced. A later I/O failure can leave partial outputs and returns 12. Inspect both the return code and reconciliation result before using any generated file.

## Run the checks

From the project root, with Python and GnuCOBOL in the same environment:

```sh
python3 Practice/module15/verify.py
# Optional compiler override:
python3 Practice/module15/verify.py --cobc /path/to/cobc
```

On Windows use `python` where appropriate. The runner builds all three programs with warnings and runtime checks, then uses fresh temporary files for every case. Its independent Python integer-cent ledger checks the capstone's proposed balances, global posting order, duplicate rejection, transfer failure atomicity, counts, audit and cash totals. It also checks control records, lookup results, malformed data, maximum balances, the account-table limit, missing inputs and output failures. No Python packages are required, and checked-in samples and your own practice outputs are left unchanged.

## Captured comparisons

- [Control report](expected-control-report.txt)
- [Lookup report](expected-lookup-report.txt)
- [Bank report](expected-bank-report.txt)
- [Bank rejects](expected-bank-rejects.txt)
- [Bank audit](expected-bank-audit.txt)
- [Proposed account master](expected-bank-accounts-proposed.txt)

These are reference results for the supplied sample files. Normal programs write the corresponding names without the `expected-` prefix.

## Interview walkthrough

Use one accepted deposit, one rejected withdrawal, one accepted transfer and one duplicate-ID group. For each, explain validation, lookup, candidate calculation, mutation, audit/reject evidence and return-code impact. Then explain what changes when a real Db2/CICS unit of work replaces the in-memory proposal, including ledger uniqueness, both account updates, commit/rollback and recovery after a failure.
