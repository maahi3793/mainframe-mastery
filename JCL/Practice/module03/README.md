# JCL Module 03: JOB & EXEC Statements

Open the [lesson](../../modules/module-03-job-exec.html). This module has two topic jobs and one cumulative job, full source explanations and fourteen practice exercises. Interview questions remain in Module 18.

## Jobs and expected behavior

| Job | Download | Suggested member | Source records | Expected behavior |
| --- | --- | --- | ---: | --- |
| J03JOB | [J03P01_JOB.jcl](../../jobs/module03/J03P01_JOB.jcl) | `J03P01` | 16 | Expected, not executed here: after an accepted target run, IDENTITY should return zero and BRIEF should copy exactly the four supplied records to SYSUT2. The job name, programmer-name field and routing controls are metadata rather than copied input. Review actual completion and diagnostics separately. |
| J03EXEC | [J03P02_EXEC.jcl](../../jobs/module03/J03P02_EXEC.jcl) | `J03P02` | 17 | Expected, not executed here: EMPTY should return zero when executed; COPYNOTE should copy exactly five supplied records. The step CPU limits are five and twenty seconds. The job has a two-minute CPU budget. The step REGION requests are 4M and 8M because JOB REGION is absent, with effective storage still subject to installation limits. |
| J03BANK | [J03C01_BANKRUN.jcl](../../jobs/module03/J03C01_BANKRUN.jcl) | `J03C01` | 20 | Expected, not executed here: ANCHOR should return zero and RUNBRIEF should copy exactly seven descriptive records. JOB REGION=8M takes precedence over the coded 4M and 16M EXEC REGION requests, subject to installation controls. Neither utility runs the banking program, reads the account or transaction fixture, validates its counts, posts funds or produces a banking return code. |

Expected text is supplied for comparison; it is not captured JES output. No target execution, job ID or utility log is fabricated. Compare the job-specific record contract and allow for documented fixed-record padding and spool presentation. Keep actual system diagnostics separate from application text.

## Prepare your practice copies

1. Use your installation’s approved training job card and library. ACCT and other marked values are literal placeholders; replace them according to site rules.
2. Transfer ASCII source using the appropriate target text conversion and record handling. Keep columns, straight quotes and source boundaries intact.
3. Use the short member names in the table. A downloaded filename and the job name inside it are different identities.
4. Preserve the original examples. Make the intended changes in separate training copies.
5. Review Module 02 statement fields, ordinary continuation, comments and in-stream data boundaries.
6. Obtain the approved JOB card, accounting information, job-name convention, execution class and retained-output class for your training environment.
7. Review the example TIME and REGION values with local requirements; these requests are teaching choices rather than universal utility requirements.
8. Save each supplied JCL file as a separate fixed-record member without tabs or a UTF-8 BOM, preserving physical columns and uppercase control syntax.
9. Identify the output facility used to inspect job/step completion, SYSPRINT and SYSUT2. No account or transaction data sets are needed.

## Submit and inspect

1. Read the complete selected job and its line explanations before changing the approved site-specific fields.
2. If locally appropriate, submit a clearly identified TYPRUN=SCAN practice copy and inspect its limited syntax-check evidence; do not expect utility output from that scan.
3. Prepare and submit the intended execution copy without SCAN or HOLD unless the local exercise explicitly calls for a hold and authorized release.
4. Inspect actual job and individual step completion, then the copy utility diagnostics. Do not infer an application result from a notification or a printed sentence.
5. Compare only the copied SYSUT2 data records with the matching expected text file, allowing for viewer decoration or display padding outside the logical text.
6. Retain actual target evidence and record any site adaptations. This package contains expectations and static checks, not a mainframe execution transcript.

### J03P01: Identify a job and route its evidence

Separate job identity and positional metadata from execution class, message class and message detail; follow two distinct named steps.

Expected, not executed here: after an accepted target run, IDENTITY should return zero and BRIEF should copy exactly the four supplied records to SYSUT2. The job name, programmer-name field and routing controls are metadata rather than copied input. Review actual completion and diagnostics separately.

[Expected text](expected-job-text.txt).

**Before running**

- Replace ACCT with approved accounting information; adapt job naming, programmer identification, CLASS=A and MSGCLASS=X to local rules. A and X are site examples only.
- Confirm the two-minute JOB CPU limit is acceptable. Retain or adapt NOTIFY=&SYSUID according to the submission environment.

**Inspect**

- Changing MSGLEVEL in an approved practice copy changes job-log detail; it does not rewrite SYSUT1's four records.
- SYSOUT=* selects the job's message output class for both utility diagnostics and copied text; the two DD streams remain distinct.

### J03P02: Apply TIME and REGION to individual steps

Read two named EXEC statements with different step CPU limits and region requests while retaining an overall job CPU budget and omitting JOB REGION.

Expected, not executed here: EMPTY should return zero when executed; COPYNOTE should copy exactly five supplied records. The step CPU limits are five and twenty seconds. The job has a two-minute CPU budget. The step REGION requests are 4M and 8M because JOB REGION is absent, with effective storage still subject to installation limits.

[Expected text](expected-exec-text.txt).

**Before running**

- Adapt the JOB card and check that the example TIME and REGION values are suitable for your installation and utility implementation.

**Inspect**

- A step's numeric TIME request does not erase the remaining numeric JOB budget.
- The printed text describes the coded controls; it does not measure actual CPU use or prove the effective region size.

### J03C01: Describe a controlled banking run

Combine job identity, step identity, CPU budgets and JOB REGION precedence while printing a bounded description of the future banking capstone.

Expected, not executed here: ANCHOR should return zero and RUNBRIEF should copy exactly seven descriptive records. JOB REGION=8M takes precedence over the coded 4M and 16M EXEC REGION requests, subject to installation controls. Neither utility runs the banking program, reads the account or transaction fixture, validates its counts, posts funds or produces a banking return code.

[Expected text](expected-bankrun-text.txt).

**Before running**

- Adapt the JOB card and verify the resource requests before submission. The deliberately conflicting REGION requests are a scope demonstration.
- Read ../capstone-bridge.md for the proposed Module 17 contract. No banking input files are required by this job.

**Inspect**

- The text mentioning the three-account, twelve-transaction sample and code 4 is documentation copied from SYSUT1, not an observed application result.
- The current Module 15 local source needs a deliberate target adaptation before Module 17 can run it with DD names and a verified parameter contract.

## Notes and limits

- All three jobs use existing built-in utilities: a DD-free IEFBR14 invocation and a simple IEBGENER copy with dummy SYSIN controls.
- Every physical record is explained in jobs.json, including all comments, continuations, input records, delimiters and null statements.
- Procedure definitions and overrides are developed in Module 11; target compile and link-edit chains are developed in Module 15.
- Keep interview preparation together in final Module 18. This module uses practical exercises and self-checks.
- The examples are prepared teaching JCL and have not been executed on z/OS in this workspace. Expected fixtures are predictions of copied records, not fabricated system logs.
- JOB card values, resource defaults, exits, classes, naming conventions, authorization and output handling depend on the installation.
- The ordinary numeric TIME discussion does not replace the separate rules for special TIME values or special scheduling environments.
- No banking executable, PROC, private load library, allocation/deletion workflow or target compiler chain is implemented by these utility jobs.
- The future banking target needs explicit runtime, DD, record-format and parameter contracts; a local executable cannot be assumed to satisfy them.

## Practice

Complete [the fourteen exercises](practice-exercises.md) and compare your explanation with their self-checks. Use the [run worksheet](run-evidence-template.md) for actual target evidence. Keep it marked Not run until execution occurs.

## Banking connection

J03C01_BANKRUN prints a description of the planned Module 17 orchestration of an adapted COBOL Module 15 banking application. It preserves the existing three-account, twelve-transaction sample and its intentional code-4 held-proposal meaning. The authoritative local design is Practice/capstone-bridge.md. This job does not read, validate, post or reconcile that fixture.

[Read the Module 17 connection plan](../capstone-bridge.md).

## Technical references

- [IBM: reusable sequential-copy sample naming rules](https://www.ibm.com/docs/en/zos-basic-skills?topic=sample-reusable-jcl-copying-sequential-data-set) — Ordinary one-to-eight-character job and step names; unique labels identify steps.
- [IBM: JOB parameter field](https://www.ibm.com/docs/en/zos/3.1.0?topic=d-parameter-field-7) — JOB positional metadata precedes keyword controls; submission requirements are installation dependent.
- [IBM: preparing reusable JCL samples](https://www.ibm.com/docs/en/zos-basic-skills?topic=collection-preparing-use-jcl-samples-in-this) — Ordinary continuation and installation-specific preparation of training jobs.
- [IBM: job class assignment](https://www.ibm.com/docs/en/zos/3.1.0?topic=pjpc-performance-control-by-job-class-assignment-non-appc) — CLASS selects a site-defined job class, not the job-log output class.
- [IBM: MSGCLASS parameter](https://www.ibm.com/docs/en/zos/2.5.0?topic=statement-msgclass-parameter) — MSGCLASS assigns the job log to an output class; SYSOUT=* uses that class in these simple examples.
- [IBM: job-control output listing](https://www.ibm.com/docs/en/zos/3.1.0?topic=reference-job-control-statements-output-listing) — MSGLEVEL=(1,1) requests detailed job-control and processing evidence.
- [IBM: JOBCLASS parameter descriptions](https://www.ibm.com/docs/en/zos/2.5.0?topic=class-parameter-description-jobclassclassstctsu) — MSGLEVEL values, step TIME defaults and class-level scan behavior.
- [IBM: reusable JCL collection — completion notification example](https://www.ibm.com/docs/zosbasics/com.ibm.zos.zjcl/zjcl_book.pdf#page=56) — NOTIFY=&SYSUID requests completion information for the submitting identity in the ordinary sample context.
- [IBM: scanning JCL for errors](https://www.ibm.com/docs/en/zos/3.1.0?topic=testing-scanning-jcl-errors-non-appc) — SCAN does not execute steps or allocate devices and has incomplete syntax coverage.
- [IBM: job input control by holding job entrance](https://www.ibm.com/docs/en/zos/3.1.0?topic=ejjic-job-input-control-by-holding-job-entrance-non-appc) — Holding work for later release is distinct from scanning and from output retention.
- [IBM: JOB TIME rules and examples](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=485) — A step's numeric CPU allowance is constrained by its limit or default and the remaining numeric job allowance.
- [IBM: IEFUTL time-limit exit](https://www.ibm.com/docs/en/zos/3.1.0?topic=exits-iefutl-time-limit-exit) — Installation timing intervention and the smaller of remaining job time and step allowance.
- [IBM: system completion code 322](https://www.ibm.com/docs/en/zos/3.1.0?topic=codes-322) — Investigate program errors and installation maximums when a timing limit is exceeded.
- [IBM: EXEC positional and common parameters](https://www.ibm.com/docs/en/zos-basic-skills?topic=do-jcl-exec-statements-positional-frequently-used-parameters) — PGM selects a program; PARM needs a receiving program contract. No bank PARM is invented here.
- [IBM: REGION parameter](https://www.ibm.com/docs/en/zos/2.5.0?topic=statement-region-parameter) — Storage requirements and the effect of IEFUSI and IEALIMIT.
- [IBM: why control region size or region limit](https://www.ibm.com/docs/en/zos/2.5.0?topic=size-why-control-region-region-limit) — Region limits and defaults are installation resource controls, not a portable unlimited-memory promise.
- [IBM: limiting storage use above the bar](https://www.ibm.com/support/pages/limiting-storage-use-above-bar-zarchitecture) — MEMLIMIT and installation exits govern above-bar storage; REGION=0M is not a promise of physical memory.
- [IBM: EXEC parameter field](https://www.ibm.com/docs/en/zos/3.2.0?topic=d-parameter-field-3) — PGM, PROC or procedure name is the initial positional selector; following keywords have their own rules.
- [IBM: running an application under batch](https://www.ibm.com/docs/en/zos/3.1.0?topic=batch-running-application-under) — EXEC begins a step and selects an executable or procedure.
- [IBM: EXEC PARM syntax](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=379) — Ordinary PARM length, commas and quoted values; illustrative APPNAME is not a supplied executable.
- [IBM: IEBGENER utility](https://www.ibm.com/docs/en/zos-basic-skills?topic=utilities-iebgener-utility-generate-copy-sequential-data-set) — SYSUT1 supplies copied input, SYSUT2 copied output, SYSPRINT diagnostics and SYSIN optional transformation controls.
- [IBM: copying a data set to tape — SYSIN DUMMY](https://www.ibm.com/docs/en/zos-basic-skills?topic=sample-reusable-jcl-copying-data-set-tape) — Dummy SYSIN controls are appropriate for a simple copy, not a claim of application validation.
- [IBM: IEFBR14 behavior in a DBB tutorial](https://www.ibm.com/docs/en/adffz/dbb/1.1.x?topic=scripts-tutorial-using-dbb-api) — IEFBR14 returns zero when executed; it does not implement application validation.
- [IBM: program library definition and search order](https://www.ibm.com/docs/en/zos/3.2.0?topic=batch-program-library-definition-search-order) — STEPLIB scope, JOBLIB exclusion for that step, LPA/ELPA and link-list system libraries.
- [IBM: how z/OS finds the program or procedure](https://www.ibm.com/docs/en/zos-basic-skills?topic=jswdesd-jcl-exec-statements-how-zos-finds-program-procedure) — Executable lookup through JOBLIB/STEPLIB differs from procedure lookup through JCLLIB.
- [IBM: JCL statement purposes](https://www.ibm.com/docs/en/zos/3.1.0?topic=statements-jcl) — JCLLIB identifies lookup libraries for procedures and INCLUDE groups rather than executable load modules.
- [IBM: JOB REGION precedence](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=473) — JOB REGION overrides EXEC REGION; installation routines can impose effective limits.
