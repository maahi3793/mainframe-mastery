# JCL Module 15: Compile, Link & Execute COBOL

Open the [lesson](../../modules/module-15-build.html). This module has two topic jobs and one cumulative job, full source explanations and fourteen practice exercises. Interview questions remain in Module 18.

## Jobs and expected behavior

| Job | Download | Suggested member | Source records | Expected behavior |
| --- | --- | --- | ---: | --- |
| J15CLG | [J15P01_CLG.jcl](../../jobs/module15/J15P01_CLG.jcl) | `J15P01` | 16 | With the approved IGYWCLG and a successful build, BUILD/COBOL, BUILD/LKED and BUILD/GO finish normally with RC 0. BUILD/GO SYSOUT contains the single line in expected-clg-text.txt. |
| J15GATE | [J15P02_GATE.jcl](../../jobs/module15/J15P02_GATE.jcl) | `J15P02` | 25 | BLD/COBOL and BLD/LKED are expected to return 0. RUNRC then loads J15GATE from the temporary PDSE, prints the line in expected-gate-text.txt and returns normal RC 4 by design. |
| J15BUILD | [J15C01_BUILD.jcl](../../jobs/module15/J15C01_BUILD.jcl) | `J15C01` | 59 | COMP, LINK and RECEIPT are expected to finish with normal RC 0. Compare the two lines in RECEIPT SYSOUT with expected-build-text.txt. LINK SYSPRINT carries diagnostics and the requested binder listings separately. |

Expected text is supplied for comparison; it is not captured JES output. No target execution, job ID or utility log is fabricated. Compare the job-specific record contract and allow for documented fixed-record padding and spool presentation. Keep actual system diagnostics separate from application text.

## Prepare your practice copies

1. Use your installation’s approved training job card and library. ACCT and other marked values are literal placeholders; replace them according to site rules.
2. Transfer ASCII source using the appropriate target text conversion and record handling. Keep columns, straight quotes and source boundaries intact.
3. Use the short member names in the table. A downloaded filename and the job name inside it are different identities.
4. Preserve the original examples. Make the intended changes in separate training copies.
5. Use an authorized z/OS training system with Enterprise COBOL 6.x, a compatible LE setup, the program binder and the approved IGYWCL and IGYWCLG equivalents.
6. Confirm JOB card, compiler and LE library qualifiers, scratch disk UNIT, procedure search and region settings. Review the expanded JCL and preserve each separate expected-output file.
7. Keep leading spaces in COBOL source and convert text to the site's code page as required. Never text-convert a real binary object deck or program library member.

## Submit and inspect

1. Run J15P01. Locate BUILD/COBOL and BUILD/LKED listings, their step evidence, and the BUILD/GO result DD.
2. Run J15P02. Check both zero build results and the intentional normal 4 on RUNRC. Compare its own SYSOUT with the expected line.
3. Run J15C01. Trace COMP SYSLIN, LINK SYSLIN and SYSLMOD, then the RECEIPT program referback and two expected lines.
4. Record which stages are proven by each message and output. Preserve job and build identities when comparing across submissions.

### J15P01: Compile, bind and run through the supplied procedure

Follow one inline COBOL program through the compiler and binder to its application output in one procedure invocation.

With the approved IGYWCLG and a successful build, BUILD/COBOL, BUILD/LKED and BUILD/GO finish normally with RC 0. BUILD/GO SYSOUT contains the single line in expected-clg-text.txt.

[Expected text](expected-clg-text.txt).

**Before running**

- Check that the approved IGYWCLG has the IBM-compatible COBOL, LKED and GO steps and resolves to the expected Enterprise COBOL release. Use the approved procedure search path and, when the site requires them, the correct LNGPRFX and LIBPRFX values.
- Submit as fixed-form source with original leading spaces. Preserve apostrophes and keep the source positions intact during host conversion.

**Inspect**

- In JESJCL confirm BUILD invokes the intended procedure, all three internal steps and the caller's GO SYSOUT route. The example expects normal RC 0 from each internal step.
- Find the compiler listing and binder SYSPRINT separately before comparing BUILD/GO SYSOUT. A listing containing the source literal does not establish execution.

### J15P02: Gate a separately named application step on the two build results

Build a temporary program library with IGYWCL, then run a named member only after both build steps finish with normal RC 0. See why an intentional application RC 4 is a different outcome.

BLD/COBOL and BLD/LKED are expected to return 0. RUNRC then loads J15GATE from the temporary PDSE, prints the line in expected-gate-text.txt and returns normal RC 4 by design.

[Expected text](expected-gate-text.txt).

**Before running**

- Use the IBM-compatible IGYWCL procedure with COBOL and LKED steps and writable temporary PDSE support. Change LEHLQ to the approved Language Environment library prefix if CEE is different at your site.
- Check the resolved program load path, approved LE libraries and the procedure's writable disk default. Use this deck as a standalone scratch job.

**Inspect**

- Find the separate COBOL and LKED compiler and binder listings and their qualified results. Both must be RC 0 for RUNRC to be eligible.
- Compare RUNRC SYSOUT with the one expected line and confirm that normal RC 4 belongs to RUNRC. A displayed number is not itself the system return code.

### J15C01: Build and run an interface receipt with explicit compiler and binder steps

Make the source, object, executable, run-time and evidence streams visible across explicit steps. The final program prints the two input widths used by the COBOL Module 15 bank exercise.

COMP, LINK and RECEIPT are expected to finish with normal RC 0. Compare the two lines in RECEIPT SYSOUT with expected-build-text.txt. LINK SYSPRINT carries diagnostics and the requested binder listings separately.

[Expected text](expected-build-text.txt).

**Before running**

- Set COMPPRFX and LEHLQ to the approved Enterprise COBOL compiler and LE data set prefixes. Verify SIGYCOMP, SCEERUN, SCEERUN2, SCEELKEX and SCEELKED in your installation and use its approved UNIT for temporary work.
- Use the Enterprise COBOL 6.x 31-bit batch setup shown. If the site's configured options require extra DDs or libraries, apply the local compile/link conventions and inspect the actual listing's effective options. Preserve fixed-form COBOL source columns.

**Inspect**

- Check the resolved COMP STEPLIB and SYSLIN, LINK SYSLIB and SYSLMOD, and the RECEIPT program referback. The compiler listing, binder map and runtime text serve different checks.
- Compare RECEIPT SYSOUT only after COMP and LINK show normal zero results. The two rows are interface descriptions. They do not come from reading bank records or computing balances.

## Notes and limits

- DDs named SYSIN, SYSLIN, SYSPRINT and SYSOUT take their meaning from the program and phase.
- The qualified procedure tests in J15P02 assume the IBM-compatible COBOL and LKED step names. Verify the local library and procedure definitions.
- The Db2 and BPXBATCH introductions are paper analysis. They assume no Db2 credentials, USS path or associated resource exists in the training job.
- The expected payloads are the supplied programs' logical DISPLAY records. Target job IDs, compiler listings, binder maps and run messages depend on actual execution.
- These are isolated training jobs with site-selectable procedures, libraries and disk choices. A host run is needed to prove conversion, authorization, allocation and execution on your installation.

## Practice

Complete [the fourteen exercises](practice-exercises.md) and compare your explanation with their self-checks. Use the [run worksheet](run-evidence-template.md) for actual target evidence. Keep it marked Not run until execution occurs.

## Banking connection

The explicit J15C01 build-and-run receipt identifies the account and transaction input widths used by the COBOL Module 15 banking exercise. JCL Module 17 uses the banking program and its distinct proposal, report, audit and reject contracts. Preserve the compiler and load member identity alongside the exact inputs, run outcome and reconciliation evidence.

[Read the Module 17 banking guide](../capstone-bridge.md).

## Technical references

- [IBM — How programs are compiled on z/OS](https://www.ibm.com/docs/en/zos-basic-skills?topic=zos-how-programs-are-compiled) — Batch compiler source and cataloged compile workflow.
- [IBM — How a load module is created](https://www.ibm.com/docs/en/zos-basic-skills?topic=zos-how-load-module-is-created) — Binder inputs and executable outputs, including PDSE program objects.
- [IBM — Enterprise COBOL, writing JCL to compile programs](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=jcl-writing-compile-programs) — Direct IGYCRCTL sample with compiler libraries and work files.
- [IBM — Using a cataloged procedure](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=jcl-using-cataloged-procedure) — Source and copybook DDs and standard procedure choices.
- [IBM — Compile and link-edit procedure (IGYWCL)](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=procedure-compile-link-edit-igywcl) — IBM procedure step names, parameters and temporary executable contract.
- [IBM — Compile, link-edit and run procedure (IGYWCLG)](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=procedure-compile-link-edit-run-igywclg) — IBM compatible compiler, binder and GO definitions, with execution gates.
- [IBM — Location of DD statements in JCL](https://www.ibm.com/docs/en/zos/3.1.0?topic=d-location-in-jcl-3) — Caller DD placement for overrides, additions and in-stream data.
- [IBM — Data sets used by the compiler under z/OS](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=output-data-sets-used-by-compiler-under-zos) — Compiler streams, SYSLIN, work files and options affecting allocation.
- [IBM — Logical record length and block size](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=zos-logical-record-length-block-size) — Fixed source, copy library and object stream attributes.
- [IBM — COBOL compiler options](https://www.ibm.com/docs/en/zos/3.2.0?topic=options-cobol-compiler) — Effects of listing and DISPLAY options.
- [IBM — Binder SYSLIN DD statement](https://www.ibm.com/docs/en/zos/3.1.0?topic=statements-syslin-dd-statement) — Primary binder input, supported object record formats and concatenation.
- [IBM — z/OS MVS Program Management, Binder Return Codes](https://www.ibm.com/docs/en/zos/3.1.0?topic=binder-return-codes) — Binder output status and the distinction between warnings and errors.
- [IBM — Temporary program library](https://www.ibm.com/docs/en/zos/3.2.0?topic=library-temporary) — EXEC PGM backward reference to a prior member-bearing DD.
- [IBM — Program library definition and search order](https://www.ibm.com/docs/en/zos/3.1.0?topic=load-program-library-definition-search-order) — JOBLIB, STEPLIB and program search.
- [IBM — Enterprise COBOL OUTDD option](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=options-outdd) — DISPLAY routing and possible overlap with the selected LE message DD.
- [IBM — Displaying data on the system logical output device](https://www.ibm.com/docs/en/SS6SG3_6.4.0/pdf/pgmvs.pdf#page=72) — Default batch display allocation and differing USS defaults.
- [IBM — Enterprise COBOL message format and return codes](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=guide-message-format-return-codes) — Severity letters and normal compiler return code meanings.
- [IBM — Using the IF/THEN/ELSE/ENDIF statement construct](https://www.ibm.com/docs/en/zos/3.1.0?topic=steps-using-ifthenelseendif-statement-construct) — Step and procedure step return-code tests.
- [IBM — Batch processing and JES scenario](https://www.ibm.com/docs/en/zos-basic-skills?topic=jobs-batch-processing-jes-scenario-1) — Tracing the separate compiler, binder and run phases in batch.
- [IBM — JCL requirements and restrictions on deferred step restart](https://www.ibm.com/docs/en/zos/2.5.0?topic=restart-jcl-requirements-restrictions-deferred-step) — Resource and condition prerequisites for new submission restart.
- [IBM — Preparing an application to run on Db2 for z/OS](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=zos-preparing-application-run-db2) — DBRM and package preparation in addition to the executable build.
- [IBM — Compiling with the SQL option](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=environment-compiling-sql-option) — The compiler coprocessor and its DBRMLIB binding.
- [IBM — Db2 coprocessor](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=environment-db2-coprocessor) — SQL processing without a separate precompile step.
- [IBM — Invoking BPXBATCH in a batch job](https://www.ibm.com/docs/en/zos/3.2.0?topic=utility-invoking-bpxbatch-in-batch-job) — Batch UNIX execution, SH/PGM and standard streams.
- [IBM — Ways to define STDPARM](https://www.ibm.com/docs/en/zos/3.2.0?topic=bpxbatch-ways-define-stdparm) — Supplying BPXBATCH parameters through a DD.
- [IBM — Running COBOL programs under z/OS UNIX](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=environments-running-cobol-programs-under-zos-unix) — Executable and runtime requirements for Enterprise COBOL programs under UNIX.
