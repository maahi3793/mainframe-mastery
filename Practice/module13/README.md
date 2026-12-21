# Module 13 practice: sorting and merging

These three fixed-format COBOL programs extend Module 12's file processing. They use GnuCOBOL's file SORT and MERGE facilities, not a hand-written table sort. Use ordinary files in this dedicated practice directory; keep input and output paths separate and do not alias them through filesystem links.

## Compile and run

With an installed GnuCOBOL compiler on PATH, start in the project root:

```sh
cobc -x -Wall -debug -o Practice/module13/M13P01_SORT programs/M13P01_SORT.cbl
cobc -x -Wall -debug -o Practice/module13/M13P02_MERGE programs/M13P02_MERGE.cbl
cobc -x -Wall -debug -o Practice/module13/M13C01_SALES programs/M13C01_SALES.cbl
cd Practice/module13
./M13P01_SORT
./M13P02_MERGE
./M13C01_SALES
```

Do not add `-free`: the sources use columns 8–72. On native Windows, compile with `.exe` output filenames and run `./M13P01_SORT.exe`, etc. In PowerShell, inspect `$LASTEXITCODE` immediately after each program; in Linux/WSL use `echo $?`. The samples accept **no command-line arguments**. All filenames resolve from the current working directory.

**The supplied cumulative sales sample deliberately returns 1:** it includes one malformed amount to demonstrate rejection. Its report and reject file are the expected result. P1 and P2 return 0 for the supplied valid fixtures. Remove the malformed sales row in a copy of the practice directory to demonstrate a fully valid run returning 0.

## P1: employee SORT with USING / GIVING

Input: `employees-unsorted.txt`. Output: `employees-sorted.txt`.

Each employee line has exactly 37 characters, without separators:

| Columns | Field | Contract |
| --- | --- | --- |
| 1–3 | Department | Three uppercase A–Z letters |
| 4–8 | Employee ID | Five digits |
| 9–28 | Employee name | Twenty characters, space padded, not all blank |
| 29–37 | Salary | Nine digits interpreted as `PIC 9(7)V99` |

The SD keys are department **ascending**, salary **descending**, then employee ID **ascending**. `WITH DUPLICATES IN ORDER` explicitly preserves the original order of records equal on all three keys. The fixture contains two such Alan records so this is visible. All eight input records remain in the result; sorting does not remove duplicates.

P1 validates every input row before invoking `SORT ... USING ... GIVING`. A missing input returns 2; invalid data returns 1. Both leave an existing sorted output unchanged. A valid empty input produces an empty output and returns 0.

After input validation, P1 checks output availability with a checked OPEN OUTPUT and CLOSE before SORT opens it again. P2 does the same before MERGE. This catches unusable output paths on the tested runtime. That preliminary OPEN replaces an old output on an otherwise valid run; the files are closed when the USING/GIVING operation starts.

## P2: MERGE of pre-sorted branch feeds

Inputs: `branch-east.txt` and `branch-west.txt`. Output: `branches-merged.txt`.

These files and the cumulative sales input share this exact 25-character layout:

| Columns | Field | Contract |
| --- | --- | --- |
| 1–5 | Customer | Five digits |
| 6–13 | Date | Eight digits, conventionally YYYYMMDD |
| 14–16 | Sequence | Three digits |
| 17–25 | Amount | Nine digits interpreted as `PIC 9(7)V99` |

For example, `000010050` represents 100.50. Dates are checked for numeric digits; calendar validity is outside these examples.

Each branch must already be in ascending **customer, date, sequence** order. P2 checks both file layouts and their ordering before invoking `MERGE`. One or both inputs can be empty. A key decrease returns 1 and preserves any existing output. A missing source returns 2. The sample produces eight records with a combined amount of 8,850.50.

Equal keys are allowed within and across inputs. MERGE retains the original records; it does not join matching customers, combine amounts, or remove duplicates. Do not rely on a portable precedence between different input files for equal keys. The captured comparison output shows the order observed with the tested GnuCOBOL runtime.

## Cumulative: RELEASE / RETURN and customer control breaks

Input: `sales-unsorted.txt`. Outputs: `sales-report.txt` and `sales-rejects.txt`.

The INPUT PROCEDURE reads and validates records. Malformed rows are rejected with their original bytes, physical line number, and reason. Valid zero amounts are counted as **filtered**, not rejected. Other valid rows are passed to SORT with `RELEASE`. The OUTPUT PROCEDURE uses `RETURN` to obtain customer/date/sequence order, writes details, flushes each customer subtotal, and writes the final customer's subtotal and grand total.

The supplied eight-row sample contains:

- Six accepted positive sales.
- One valid zero-amount row that is filtered out.
- One nonnumeric amount that is rejected.
- Customer 10001 subtotal **310.75**, customer 20002 subtotal **84.99**, and grand total **395.74**.

The sample therefore returns 1 and marks its report `VALIDATION FAILED`. Totals cover accepted records only. Exact duplicate sort keys keep their input order; the sample's 100.50 detail precedes its otherwise equal 10.25 detail. An empty file, or a file containing only valid zero amounts, returns 0 with zero totals and no invented customer subtotal. A file containing only rejected records returns 1.

## Return codes and output replacement

| Code | Meaning |
| --- | --- |
| 0 | Successful SORT/MERGE, or sales processing with no rejected data |
| 1 | Invalid employee/branch input, branch ordering failure, or rejected sales data |
| 2 | Input/output, sort/merge operation, or command-line usage failure |

`SORT-RETURN`, individual file statuses, and the business outcome are distinct. An I/O error takes precedence over data rejection. Input-open failures preserve existing outputs. P1/P2 also preserve outputs when their input preflight fails. Valid runs replace their named outputs. A later I/O failure can leave partial outputs; inspect the exit code before consuming them.

The P1/P2 preflight and subsequent automatic input pass assume the source files stay unchanged between passes. The examples do not implement locking, atomic publication, restart, or production posting. For the procedure-driven sort, the application owns its FD files; for USING/GIVING, the runtime owns them during the SORT/MERGE statement. The SD is never manually opened or closed.

## Verify the examples

From the project root, with Python and GnuCOBOL available in the same environment:

```sh
python3 Practice/module13/verify.py
# Optional compiler path:
python3 Practice/module13/verify.py --cobc /path/to/cobc
```

On Windows use `python` where appropriate. The runner compiles all three sources with `-x -Wall -debug`, runs each scenario in a fresh temporary directory, and leaves the checked-in sample files and your own reports unchanged. It independently checks compound ordering, stable ties, merge multiplicities, malformed/unsorted input, missing files, empty inputs, output-open failures, counts, subtotals, and return codes. No Python packages are required.

## Captured comparison files

These are reference outputs for the supplied samples:

- [Sorted employees](expected-employees-sorted.txt)
- [Merged branches](expected-branches-merged.txt)
- [Sales report](expected-sales-report.txt)
- [Sales rejects](expected-sales-rejects.txt)

The normal programs write the filenames shown above, without the `expected-` prefix.
