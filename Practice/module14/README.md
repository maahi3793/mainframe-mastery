# Module 14 practice: subprograms and communication

The three core examples demonstrate parameter modes, dynamically loaded program state, and a file/SORT batch calling a pricing service. Supporting service sources and shared copybooks are included. All examples use fixed-format source within column 72; compile without `-free`.

## Build and run on Linux or WSL

Start in the project root, with an installed GnuCOBOL compiler:

```sh
mkdir -p Practice/module14/lib
cobc -m -Wall -debug -o Practice/module14/lib/M14COUNTER.so programs/module14/M14COUNTER.cbl
cobc -m -Wall -debug -I programs/copybooks -o Practice/module14/lib/M14PRICER.so programs/module14/M14PRICER.cbl
cobc -x -Wall -debug -o Practice/module14/M14P01_PARAMS programs/M14P01_PARAMS.cbl
cobc -x -Wall -debug -o Practice/module14/M14P02_STATE programs/M14P02_STATE.cbl
cobc -x -Wall -debug -I programs/copybooks -o Practice/module14/M14C01_INVOICE programs/M14C01_INVOICE.cbl
cd Practice/module14
export COB_LIBRARY_PATH="$PWD/lib"
./M14P01_PARAMS
echo $?
./M14P02_STATE
echo $?
./M14C01_INVOICE
echo $?
```

The `-m` builds create separate runtime modules; the STATE and INVOICE executables are compiled from their own driver sources. `COB_LIBRARY_PATH` tells the runtime where to find the named services. It is separate from `-I`, which tells the compiler where to find copybook text. Module filenames and PROGRAM-ID names match exactly in the examples.

The tested GnuCOBOL **3.1.2** emits `-Wunfinished` for the BY VALUE formal parameter in P1. The demonstrated BINARY-LONG calls pass the regression checks, including a static-call build, but that compiler warning remains visible. These checks establish behavior for this example and runtime, not compatibility with arbitrary compilers or foreign-language ABIs.

All filenames resolve from the current working directory. The programs take **no command-line arguments**. P1 and P2 write their transcripts to the console. C1 writes `invoice-report.txt` and `invoice-rejects.txt` in that directory.

The invoice sample deliberately contains invalid input and therefore returns **1**. P1 and P2 return 0 with their supplied samples.

## Native Windows build notes

With a native Windows GnuCOBOL toolchain, use `.dll` for the two service outputs and `.exe` for the three driver outputs. The corresponding commands use the same source files and flags. Create the library directory from the root with:

```powershell
New-Item -ItemType Directory -Force Practice/module14/lib
```

After building, change to `Practice/module14`, set the library path in that shell, and run the executables:

```powershell
$env:COB_LIBRARY_PATH = (Join-Path (Get-Location) 'lib')
./M14P01_PARAMS.exe
$LASTEXITCODE
./M14P02_STATE.exe
$LASTEXITCODE
./M14C01_INVOICE.exe
$LASTEXITCODE
```

The delivered checks were executed with Ubuntu/WSL GnuCOBOL 3.1.2. Native Windows binaries must be built with the native toolchain and matching runtime modules.

## P1: REFERENCE, CONTENT, VALUE

`parameters.txt` must contain exactly one physical line of exactly five ASCII digits. The sample is `00010`. Empty input, extra lines, wrong length, and nonnumeric text are data errors. Raw text is validated before moving it into numeric storage.

The driver converts the validated value to BINARY-LONG and demonstrates adding five three ways:

| CALL mode | Caller after call | Returned result |
| --- | --- | --- |
| BY REFERENCE | 15 | 15 |
| BY CONTENT | 10 | 15 |
| BY VALUE | 10 | 15 |

The two reference/content calls use the same reference-formal helper. CONTENT gives that helper a copy, so its change does not alter the original caller field. The value call uses a separate helper with a matching BY VALUE BINARY-LONG formal, plus a separate reference result field. Each helper returns with GOBACK and an explicit status captured by CALL RETURNING.

Both helper program definitions appear after the main's `END PROGRAM` in `M14P01_PARAMS.cbl`. They are separate programs in the same source, not contained programs. For a static-call experiment, build P1 from the project root with:

```sh
cobc -x -Wall -debug -fstatic-call -o Practice/module14/M14P01_STATIC programs/M14P01_PARAMS.cbl
```

Run it from the practice directory with the same input. Literal CALL syntax alone does not establish the linkage mode across compilers; compiler/linker options matter. The STATE example uses a data-item program name to demonstrate runtime resolution directly.

## P2: persistent state, LOCAL-STORAGE, CANCEL

`state-commands.txt` has one uppercase command per line:

- `C`: call M14COUNTER.
- `R`: cancel the inactive M14COUNTER.

The supplied `C, C, R, C, C` sequence produces persistent counts **1, 2, 1, 2**. Its LOCAL-STORAGE counter is **1 on every call**. A cancel before the first call is harmless; an empty command file is valid. An invalid command stops processing with return code 1 and may follow a partial transcript.

M14COUNTER's WORKING-STORAGE retains its count across calls in one run. CANCEL makes the next call start in its initial state. LOCAL-STORAGE starts from its VALUE on each invocation. This is a logical-state demonstration; physical unloading depends on implementation and build conditions. It is not a promise that CANCEL frees every kind of resource or behaves as a transaction rollback.

To observe a lookup failure, run a copy of this exercise with the module unavailable on the runtime search path. The driver's `ON EXCEPTION` handles that failure and returns 2. The handler does not turn every error inside a successfully loaded service into a handled CALL exception.

## Cumulative: an invoice batch and shared service interface

`invoice-items.txt` contains exact 17-character records, without separators:

| Columns | Field | Contract |
| --- | --- | --- |
| 1–5 | Item ID | Five digits; the service requires a positive value |
| 6–8 | Quantity | Three digits; the service requires a positive value |
| 9–15 | Unit price | Seven digits interpreted as `PIC 9(5)V99`; positive |
| 16–17 | Discount percent | Two digits; permitted range 00–50 |

The input procedure rejects malformed physical records and nonnumeric fields before numeric use. Numeric records enter SORT with their original source line. The output procedure obtains item/source-line order with RETURN, constructs a request, calls M14PRICER, checks its response, and either reports the priced item or writes a rejection using the original input line number and bytes.

The caller passes the request **BY CONTENT** and the response **BY REFERENCE**. The service receives compatible reference formals for both; the content request refers to a temporary copy. The caller captures the service's RETURN-CODE through CALL RETURNING separately from the response's business status.

Before accepting a successful response, the caller checks its version, length, numeric amount fields, positive gross, discount no greater than gross, and `net = gross - discount`. A rounded discount can consume a one-cent gross, so zero net is valid. An inconsistent success response is an interface failure with exit code 2.

`programs/copybooks/M14-REQUEST.cpy` and `M14-RESPONSE.cpy` are used by both sides. COPY REPLACING changes the level-01 group name to WS-REQUEST/WS-RESPONSE in the caller and LK-REQUEST/LK-RESPONSE in the service. The child field names and layouts remain shared. An interface change requires rebuilding both sides. The version and byte-length checks assume the caller already passed a correctly allocated, compatible argument; they do not provide runtime memory type safety.

| Response status | Meaning |
| --- | --- |
| 00 | Priced successfully; call status 0 |
| 10 | Unsupported or invalid request version |
| 11 | Request length mismatch |
| 20 | Invalid or zero item ID |
| 21 | Invalid or zero quantity |
| 22 | Invalid or zero unit price |
| 23 | Invalid discount or percent above 50 |
| 30 | Arithmetic size error |

Business rejections return call status 1. The service initializes the entire response on every call, including errors, and supplies response version/length metadata. Error amounts are zero. The current valid input bounds fit the response amount fields; status 30 is a defensive branch for a future contract change.

Gross is quantity times unit price. Discount is rounded once to cents using COBOL ROUNDED, and net is gross minus that rounded discount. The sample's 0.05 item at 10% discount produces 0.01 discount and 0.04 net.

The six sample rows produce **3 accepted and 3 rejected** records: one malformed amount, a zero quantity, and a discount of 51. Accepted totals are **gross 77.05, discount 5.86, net 71.19**. The report is marked `VALIDATION FAILED` and the program returns 1. Rejections can appear in validation or sorted-processing order; the stored source line number identifies the original row.

## Return codes and replacement behavior

| Exit code | Meaning |
| --- | --- |
| 0 | Valid parameter/state demonstration or invoice run with no rejected rows |
| 1 | Invalid input/commands or rejected invoice rows |
| 2 | Input/output, CALL/loading, SORT, interface/invariant, or CLI failure |

C1 opens its input before replacing either output. Missing input preserves existing outputs. After a successful input open, its demonstration outputs are replaced. A later failure can leave partial output; use the exit code and report outcome before consuming results. Empty invoice input is valid and produces zero totals. These examples teach interfaces and processing, not atomic posting or restart recovery.

## Run the regression checks

From the project root, with Python and GnuCOBOL in the same environment:

```sh
python3 Practice/module14/verify.py
# Optional compiler override:
python3 Practice/module14/verify.py --cobc /path/to/cobc
```

On Windows use `python` where appropriate. The runner builds the drivers, separate runtime modules, an alternate static-call P1, and an independent pricing-interface probe in a temporary directory. Each scenario has isolated input/output and a controlled library path. It checks parameter semantics, boundaries, CANCEL/state, missing modules, numeric validation, interface statuses, response reset, line ordering, rounding, counts, totals, and file failures. It leaves your checked-in samples and practice outputs unchanged and needs no Python packages.

## Captured comparisons

- [Parameter transcript](expected-parameters-console.txt)
- [State transcript](expected-state-console.txt)
- [Invoice report](expected-invoice-report.txt)
- [Invoice rejects](expected-invoice-rejects.txt)

These correspond to the supplied samples. Normal programs produce console output or the filenames listed above, without the `expected-` prefix.
