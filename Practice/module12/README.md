# Module 12 practice: real files

These three programs turn the in-memory demonstrations from Modules 9–11 into real file operations. Use an installed GnuCOBOL compiler. The source uses fixed format; do not add `-free`.

From the repository root, compile into this practice directory:

```sh
cobc -x -Wall -debug -o Practice/module12/M12P01_SEQFILE programs/M12P01_SEQFILE.cbl
cobc -x -Wall -debug -o Practice/module12/M12P02_INDEXED programs/M12P02_INDEXED.cbl
cobc -x -Wall -debug -o Practice/module12/M12C01_BATCH programs/M12C01_BATCH.cbl
cd Practice/module12
./M12P01_SEQFILE
./M12P02_INDEXED
./M12C01_BATCH
```

In PowerShell, use `python` instead of `python3` where appropriate and run the compiled executables as `./M12P01_SEQFILE.exe`, etc. GnuCOBOL and its runtime must be available in that shell.

The programs resolve default input and output names against the **current working directory**. P1 and the cumulative program accept one optional input path, including a quoted path with spaces:

```sh
./M12P01_SEQFILE "/path/to/other employees.txt"
./M12C01_BATCH "/path/to/other transactions.txt"
```

Output names stay fixed in the current directory. The programs refuse input basenames reserved for their outputs, preventing ordinary relative/absolute input/output filename collisions. Use ordinary files in a dedicated practice directory; do not alias the input and output through links.

## Employee input

`employees.txt` has one employee per line, exactly **34 characters**, with no separators or trailing padding beyond the defined fields:

| Columns | Field | Format |
| --- | --- | --- |
| 1–5 | Employee ID | Five digits |
| 6–25 | Name | Twenty characters, right padded with spaces, not all spaces |
| 26–34 | Salary | Nine digits, interpreted as `PIC 9(7)V99` |

For example, salary bytes `001250000` mean `12,500.00`. The provided three employees total **25,200.75**. Physical record length and numeric class are checked before arithmetic. Invalid rows are identified by line number in `employees-report.txt`; valid rows continue processing. A completely empty file is invalid.

## Indexed customer demo

`M12P02_INDEXED` deliberately uses **OPEN OUTPUT**, replacing `demo-customers.idx` in the current directory on every run. That is disposable demo data, including any companion files created by the compiler's indexed-file backend. Run it only in your practice directory.

It writes three customers, closes the file, opens it I-O, checks duplicate key status `22`, reads and rewrites customer `10002` to a balance of `350.50`, checks missing key status `23`, deletes `10001`, checks that the deleted key returns `23`, and scans the remaining customers with `START` and `READ NEXT`. The scan ends with status `10`, two records, and balances `350.50` and `3,000.00`. Running it again starts from the same seed data and gives the same result. It does not take command-line arguments.

## H/D/T batch input

`transactions.txt` uses three exact line layouts. Numeric amounts store cents without a literal decimal point.

| Type | Layout after the type byte | Total length |
| --- | --- | --- |
| H | Eight digit date + ten character batch ID | 19 |
| D | Five digit customer ID + nine digit amount (`9(7)V99`) | 15 |
| T | Five digit detail count + eleven digit total (`9(9)V99`) | 17 |

The header must be first and have a nonblank batch ID. The date is checked for eight numeric digits; this example does not validate calendar dates. Exactly one trailer must be last. Each detail needs a valid preceding header. Unknown types, duplicate headers, malformed lengths, nonnumeric data, missing structure, and any records after a trailer make the batch fail validation.

Only valid detail rows contribute to the `COMP-3` count and total. The trailer must agree with both. A header/trailer pair with zero count and zero total is allowed; a completely empty file is invalid. The provided four details total **48,500.25** and reconcile with the trailer.

`batch-report.txt` contains the accepted details and summary. `rejects.txt` contains line numbers, reasons and source records. Missing structure or reconciliation failures at EOF use `<EOF>` as their source. A valid run produces an empty rejects file. Validation failures still produce a report and return a failing exit code; inspect both the exit code and summary before using the result.

## Status and replacement behavior

| Exit code | Meaning |
| --- | --- |
| 0 | Successful employee processing, validated batch, or passed indexed demo |
| 1 | Invalid employee/batch data, including empty input |
| 2 | Input/output operation failed, or an invalid CLI/output-name collision |

P1 and the cumulative program open the input first. If input OPEN fails, their existing output files remain untouched. After a successful input OPEN, OPEN OUTPUT replaces the existing report/reject files. OPEN, READ, WRITE, REWRITE, DELETE, START and CLOSE statuses are checked where used; normal EOF is handled separately from errors. A later I/O failure can leave a partial report and returns `2`.

## Regression checks

From the repository root:

```sh
python3 Practice/module12/verify.py
# Optional compiler override:
python3 Practice/module12/verify.py --cobc /path/to/cobc
```

The runner compiles all three sources with `cobc -x -Wall -debug` into a temporary directory. It runs every case in its own temporary working directory and checks actual exit codes, totals, rejected fields and structure, missing/empty input, preservation of outputs when input is missing, reserved input names, output-open failures, indexed statuses and repeatability. It leaves the checked-in fixtures and your practice reports untouched and requires no Python packages. A missing compiler is reported with exit code `2`; failed compilation or assertions return `1`.

## Captured comparison outputs

These files were captured from the supplied valid fixtures using GnuCOBOL 3.1.2 with runtime checks enabled:

- [Employee report](expected-employees-report.txt)
- [Indexed demo console](expected-indexed-output.txt)
- [Batch report](expected-batch-report.txt)

A valid batch also produces an empty `rejects.txt`. These expected files are references; the programs write their normal output filenames.
