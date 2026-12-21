# Run the COBOL banking capstone with JCL

[JCL Module 17](../modules/module-17-bank.html) wraps the [COBOL Module 15 banking application](../../modules/module-15-integration.html#capstone) in a compile-and-bind job and two training runs. The target source uses the original validation, transaction ordering, `M15POST` helper, balance calculation and reconciliation. The two runs build proposals for review.

## Prepare the private build

1. Select your approved training JOB card, spool class, disk unit, Enterprise COBOL installation, and IBM DFSORT settings. The examples assume that `PGM=SORT` resolves to IBM DFSORT and the LE runtime is in the site program search path. If your installation requires private LE allocations, concatenate its approved runtime libraries after the private application library on `PAY`'s `STEPLIB`. Use the site's DFSORT library and work allocation policy in both run jobs.
2. Replace `ZUSER` consistently and choose a fresh version qualifier in all three decks. Allocate a private source PDS or PDSE with `RECFM=FB,LRECL=80`; upload [BANK17.cbl](module17/BANK17.cbl) as member `BANK17` using the approved ASCII-to-EBCDIC text conversion. Keep the fixed-format margins and record boundaries. Allocate a separate, empty private program-object PDSE with `DSNTYPE=LIBRARY` and library `RECFM=U` per site defaults. An example pair is `ZUSER.JCL17.V001.SOURCE` and `ZUSER.JCL17.V001.LOAD`.
3. Submit [J17P01_BUILD.jcl](../jobs/module17/J17P01_BUILD.jcl). The IBM-supplied `IGYWCL` procedure must be available to the converter or provided through your site's procedure library. Match the `COBOL` and `LKED` step names to the actual procedure. Both results must be 0 for the receipt to appear. Check both listings, the `BANK17` entry and resolution of the static `M15POST` call in the binder map. Save the JOB ID, selected source and load member names, compiler options and listings with the build ID.

The target source uses fixed QSAM records and DD-name assignments. It embeds the original posting copybook fields in the caller and helper and uses the helper's COBOL return-code register for the static call. The JCL entry passes no application arguments. The internal `SORT` uses a fixed SD record and `SORTWK01`–`SORTWK03` at runtime. Treat a failed build or conflicting procedure as a setup issue before using its output. [IBM IGYWCL procedure](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=procedure-compile-link-edit-igywcl) · [IBM fixed record formats](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=cobol-establishing-record-formats) · [IBM COBOL sort DDs](https://www.ibm.com/docs/en/SS6SG3_6.5/pdf/pgmvs.pdf#page=275)

## Run the two fixtures

| Job | Inputs | Expected `PAY` outcome | Evidence |
| --- | --- | --- | --- |
| [J17P02_HOLD.jcl](../jobs/module17/J17P02_HOLD.jcl) | Three original accounts and all twelve original transaction rows in arrival order | RC 4, hold the proposal | Four accepted rows, eight rejects, both occurrences of transaction ID `00000008` retained in the rejects, and the `HOLD` notice |
| [J17C01_CLEAN.jcl](../jobs/module17/J17C01_CLEAN.jcl) | The same accounts and a separate four-row fixture containing original positions 1, 2, 3 and 11 in arrival order | RC 0, candidate for review | Four accepted rows, zero rejects, and the `CANDIDAT` notice |

The original [account fixture](../../Practice/module15/bank-accounts.txt) and [transaction fixture](../../Practice/module15/bank-transactions.txt) remain available in COBOL Module 15. The [clean fixture](module17/bank-clean-transactions.txt) is a separate test input. The same four transactions succeed in both runs, so the audit and proposed master match across the cases.

The first two steps of each run stage the known in-stream cards into `&&BANKACCT` and `&&BANKTXN` with DFSORT. `BUILD=(1,34)` and `BUILD=(1,28)` remove transport padding from these prevalidated fixtures. For another fixture, verify each original line's length, encoding and source order before upload or padding. Truncating a malformed input line can change the evidence.

| DD | Direction | `RECFM` and `LRECL` | Contents |
| --- | --- | --- | --- |
| `ACCTIN` | Input | FB 34 | Original master in ascending unique five-digit account order |
| `TXNIN` | Input | FB 28 | Eight-character ID, type, two five-digit account fields and nine amount digits |
| `ACCTOUT` | Output | FB 34 | Proposed master and balances |
| `REPORT` | Output | FB 132 | Counters, totals and reconciliation result |
| `REJECTS` | Output | FB 400 | Rejection reason, source line number and original row |
| `AUDIT` | Output | FB 256 | Accepted event with before and after balance evidence |

The four outputs go to separate `PAY` spool DDs. Browse each DD and retain its identity with the job ID and build ID. Use a site export that preserves single-byte logical records and the full record width, especially for `AUDIT` and `REJECTS`. Compare the payload separately from the program status and sort messages in `SYSOUT` and any LE diagnostics. Use the [Module 17 practice guide](module17/README.md) for the output files and the precise rows to inspect. [IBM SDSF output reference](https://www.ibm.com/docs/en/zos/3.1.0?topic=sdsf-printing-from-panels)

## Reconcile before accepting the evidence

- Count the original transactions, accepted audit rows and rejection rows. For the held run, check `12 = 4 + 8`. For the clean run, check `4 = 4 + 0`. Verify that the combined outcomes cover the original rows without gaps or duplicate acceptance. Retain both duplicate-ID reject records and their different source ordinals.
- Recompute the balance equation from the four accepted transactions. `1500.00 + 223.45 − 50.00 = 1673.45`. The transfer debits and credits cancel in the total. Proposed balances are `900.00`, `650.00` and `123.45`.
- Normal RC 4 holds the proposal. Normal RC 0 allows review against all four DDs. RC 8, RC 12, an abend, or missing/unreconciled evidence requires investigation. Both notices describe a review outcome for the training flow. The original master is an input, and the proposals have their own outputs.

For durable evidence, keep together the submitted source, job IDs, step outcomes, build identity, raw input snapshots and exported files. Spool retention is installation-dependent. For a new submission after failure, use the same verified source/build and original input records, stage both temporary inputs again and isolate the new outputs by JOB ID. A deferred `RESTART=PAY` cannot reconstruct expired `&&` inputs or earlier staging results. Business-level rerun safety, persistent checkpoints and ledger commit require their own application design.

## Verify on a workstation

Run the local comparison from the course root with Python 3 and GnuCOBOL. It compiles the two source versions into a temporary directory, checks the original text input widths, compares fixed-record results against the expected logical records, and checks the return codes and adapter input bytes.

```text
python JCL/Practice/module17/verify-bank17.py
```

To compare a training run, export its four application DDs as `ACCTOUT.txt`, `REPORT.txt`, `REJECTS.txt` and `AUDIT.txt` into a directory. In the zero-reject case, verify zero output records before representing that stream as an empty text file if your spool viewer omits it. Convert the payload to ASCII text with one line per record and preserve internal spaces. The comparison tolerates right padding. Record the actual JES job ID and `PAY` completion separately.

```text
python JCL/Practice/module17/verify-bank17.py --case held --observed path/to/exports
python JCL/Practice/module17/verify-bank17.py --case clean --observed path/to/exports
```

Both fixture cases were checked with GnuCOBOL. Verification of Enterprise COBOL build, allocation and JES/LE execution requires a z/OS training run. [Download the verifier](module17/verify-bank17.py)
