# JCL Module 04: DD Statements & Input/Output

Open the [lesson](../../modules/module-04-dd.html). This module has two topic jobs and one cumulative job, full source explanations and fourteen practice exercises. Interview questions remain in Module 18.

## Jobs and expected behavior

| Job | Download | Suggested member | Source records | Expected behavior |
| --- | --- | --- | ---: | --- |
| J04STRM | [J04P01_STREAM.jcl](../../jobs/module04/J04P01_STREAM.jcl) | `J04P01` | 13 | If COPY executes successfully, COPY/SYSUT2 should contain the three supplied records in order. COPY/SYSPRINT contains actual utility diagnostics, while the JES job log contains system execution evidence. The expected payload file is teaching text, not a captured run or an expected utility-message transcript. |
| J04EMPTY | [J04P02_EMPTY.jcl](../../jobs/module04/J04P02_EMPTY.jcl) | `J04P02` | 11 | If EMPTY executes successfully, it should copy zero payload records to SYSUT2. expected-empty-text.txt is intentionally zero bytes. An empty SYSUT2 may be absent from, or displayed specially by, the site's spool viewer. Inspect the real step completion and SYSPRINT diagnostics before concluding that the empty result is expected. |
| J04BANK | [J04C01_BANKFLOW.jcl](../../jobs/module04/J04C01_BANKFLOW.jcl) | `J04C01` | 23 | If STAGE and SHOW execute successfully, SHOW/SYSUT2 should contain the five supplied manifest records in order. STAGE/SYSUT2 names the temporary data set &&BANKDOC; SHOW/SYSUT1 reads that same data set through a new step's DD. The text proposes future banking DD names only. No account fixture is read, validated, posted or published. |

Expected text is supplied for comparison; it is not captured JES output. No target execution, job ID or utility log is fabricated. Compare the job-specific record contract and allow for documented fixed-record padding and spool presentation. Keep actual system diagnostics separate from application text.

## Prepare your practice copies

1. Use your installation’s approved training job card and library. ACCT and other marked values are literal placeholders; replace them according to site rules.
2. Transfer ASCII source using the appropriate target text conversion and record handling. Keep columns, straight quotes and source boundaries intact.
3. Use the short member names in the table. A downloaded filename and the job name inside it are different identities.
4. Preserve the original examples. Make the intended changes in separate training copies.
5. Complete the earlier syntax and JOB-statement lessons, and use an authorized z/OS training environment with an approved submission method.
6. Replace the literal ACCT placeholder and adapt job names, execution class and message class to local rules. ACCT is not a resolved symbol.
7. For J04C01, confirm the local SYSDA disk group and SMS allocation policy. Have the trainer supply any required storage attributes rather than guessing them.
8. Transfer the ASCII sources with the site's approved text conversion while preserving fixed-column records. The repository sources use no tabs or BOM and stay within column 71.

## Submit and inspect

1. Read each source and draw the input, copied-output, controls and messages bindings before submitting it.
2. Submit J04P01, inspect COPY's actual completion and SYSPRINT, then compare COPY/SYSUT2 with expected-stream-text.txt.
3. Submit J04P02 with both DCB continuations intact. Confirm EMPTY executed successfully before recording its expected zero payload records.
4. Submit all of J04C01 as one job. Inspect STAGE and SHOW independently, then compare SHOW/SYSUT2 with expected-bankflow-text.txt.
5. Record the site edits, job identifier, executed steps, actual results and DD-specific observations in the run-evidence template. Keep submitted input text separate from produced output evidence.

### J04P01: Separate copied data, controls and utility messages

Use the four IEBGENER DD names to distinguish input records, copied output, control input and diagnostic output within one step.

If COPY executes successfully, COPY/SYSUT2 should contain the three supplied records in order. COPY/SYSPRINT contains actual utility diagnostics, while the JES job log contains system execution evidence. The expected payload file is teaching text, not a captured run or an expected utility-message transcript.

[Expected text](expected-stream-text.txt).

**Before running**

- Replace ACCT and adapt the job name, execution class and message class to your training system. Preserve the physical records and input delimiter.

**Inspect**

- Identify COPY/SYSUT2, COPY/SYSPRINT and the JES job log separately even when your viewer groups them under the same job.
- Compare the three visible payload records with expected-stream-text.txt. Fixed input records may contain trailing padding that a spool viewer suppresses.

### J04P02: Supply deliberate end of input with DUMMY

Observe a simple IEBGENER copy with no input data records while supplying the DCB attributes required for dummy SYSUT1.

If EMPTY executes successfully, it should copy zero payload records to SYSUT2. expected-empty-text.txt is intentionally zero bytes. An empty SYSUT2 may be absent from, or displayed specially by, the site's spool viewer. Inspect the real step completion and SYSPRINT diagnostics before concluding that the empty result is expected.

[Expected text](expected-empty-text.txt).

**Before running**

- Make the same local JOB-card edits as for J04P01. Keep both complete DCB lists for this exercise.

**Inspect**

- Record zero copied records as a payload expectation, not as proof of successful execution.
- Do not substitute this job for a method to erase or reset an existing data set; its output is spool and no existing file is opened for output.
- Do not generalize IEBGENER's empty-copy behavior to a banking or other business program; consult that program's contract.

### J04C01: Pass a temporary banking teaching manifest between steps

Follow five opaque teaching records from STAGE/SYSUT1 through a job-local temporary data set to SHOW/SYSUT2, using real utility bindings in both steps.

If STAGE and SHOW execute successfully, SHOW/SYSUT2 should contain the five supplied manifest records in order. STAGE/SYSUT2 names the temporary data set &&BANKDOC; SHOW/SYSUT1 reads that same data set through a new step's DD. The text proposes future banking DD names only. No account fixture is read, validated, posted or published.

[Expected text](expected-bankflow-text.txt).

**Before running**

- Adapt ACCT, the job name and both class values to the training system.
- Confirm UNIT=SYSDA is defined and permitted, or have the trainer supply the local SMS-compatible allocation. SPACE and DCB are a bounded preview for this tiny sequential temporary data set.
- Submit the whole job so the temporary name remains within one job and is passed from STAGE to SHOW.

**Inspect**

- Compare SHOW/SYSUT2 with expected-bankflow-text.txt only after checking both steps' real execution evidence.
- Map STAGE/SYSUT2 and SHOW/SYSUT1 to the same temporary data set while keeping their ddnames and step owners distinct.
- This introductory job has no application return-code gate or restart policy. An unsuccessful STAGE invalidates the expected-flow conclusion even if a later step executes.

## Notes and limits

- Expected files contain visible payload text, not captured mainframe logs. They omit fixed-record trailing padding and viewer-specific presentation.
- No target z/OS execution is claimed for these repository examples. Actual diagnostics, completion codes and spool presentation must be observed on the training system.
- The empty-output expectation belongs to this simple IEBGENER copy; each business program defines its own response to end of input.
- Module 06 expands DISP and Module 08 expands concatenation. The temporary allocation here is a documented preview serving the DD-binding exercise.
- The jobs assume the site's approved JOB card, utility availability, spool access and authorized temporary allocation policy.
- Permanent output creation, comprehensive disposition processing, record-format design, conditional execution and restart policy are developed in later modules.
- No account or transaction fixture is read, validated or posted, and no banking proposal is produced or published.

## Practice

Complete [the fourteen exercises](practice-exercises.md) and compare your explanation with their self-checks. Use the [run worksheet](run-evidence-template.md) for actual target evidence. Keep it marked Not run until execution occurs.

## Banking connection

COBOL Module 15 owns the banking business rules, fixture layouts and proposal-output contract. The J04C01 manifest copies proposed target DD names through two real utility steps. JCL Module 17 is planned to adapt a compatible banking build through a target DD/file adapter and add outcome gates, reconciliation, publication and recovery; these introductory copies do not perform that application work.

[Read the Module 17 connection plan](../capstone-bridge.md).

## Technical references

- [IBM: what the DD statement does](https://www.ibm.com/docs/en/zos-basic-skills?topic=concepts-jcl-statements-what-does-dd-statement-do) — DD definitions bind program-facing logical names to data sets and describe attributes and disposition.
- [IBM: data-set types and name syntax](https://www.ibm.com/docs/en/zos-basic-skills?topic=jcl-coding-data-set-types-name-syntax) — Data-set and member notation differ from DD names. Temporary names use && within the job.
- [IBM: MVS JCL Reference - DD location in the JCL](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=138) — Ordinary step DD definitions follow their EXEC; special job-level DDs and procedure overrides have additional placement rules.
- [IBM: IEBGENER utility](https://www.ibm.com/docs/en/zos-basic-skills?topic=utilities-iebgener-utility-generate-copy-sequential-data-set) — IEBGENER uses SYSUT1 input, SYSUT2 output, SYSPRINT messages and SYSIN controls. A simple sequential copy can use dummy SYSIN.
- [IBM: reusable JCL for copying a sequential data set](https://www.ibm.com/docs/en/zos-basic-skills?topic=sample-reusable-jcl-copying-sequential-data-set) — Retain the required SYSUT1 name. A simple sequential copy without editing controls uses dummy SYSIN; cataloged input and installation-specific allocations need appropriate definitions.
- [IBM: DD parameter field](https://www.ibm.com/docs/en/zos/3.1.0?topic=d-parameter-field-2) — DISP identifies data-set status and termination actions; SPACE requests new DASD space; the SYSOUT asterisk selects the JOB MSGCLASS.
- [IBM: DLM parameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=statement-dlm-parameter) — An assigned delimiter controls the end of an in-stream data set according to the documented JES rules; this module only recaps the Module 02 technique.
- [IBM: suppressing processing with DUMMY](https://www.ibm.com/docs/en/zos/3.2.0?topic=control-processing-by-suppressing-processing) — Dummy reads immediately reach end of data; writes transmit no data; required DCB information may still be needed.
- [IBM: IEBGENER SYSUT1 requirements](https://www.ibm.com/docs/en/zos/3.2.0?topic=statements-sysut1-dd-statement) — Dummy input requires an explicit record format and logical record length; the input block size must be available.
- [IBM: IEBGENER SYSUT2 statement](https://www.ibm.com/docs/en/zos/3.1.0?topic=statements-sysut2-dd-statement) — A fixed unblocked input can be copied to FB output with a block size that is a multiple of LRECL.
- [IBM: SYSOUT parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=statement-sysout-parameter) — SYSOUT defines a spool output data set and its output class; equal classes can group output with the job log.
- [IBM: job-control information on the output listing](https://www.ibm.com/docs/en/zos/3.1.0?topic=reference-job-control-statements-output-listing) — MSGLEVEL=(1,1) requests detailed JCL and system processing information. It does not define copied payload streams.
- [IBM: temporary data sets](https://www.ibm.com/docs/en/zos/3.1.0?topic=set-temporary-data-sets) — Temporary data sets are job-local resources; SMS selection and end-of-job deletion apply.
- [IBM: normal termination disposition subparameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=definition-normal-termination-disposition-subparameter) — PASS makes a data set available to another step within the same job. This lesson previews lifecycle roles rather than the full disposition matrix.
- [IBM: concatenating data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=jcl-concatenating-data-sets) — A named input DD followed by unnamed DDs defines an ordered concatenation. Output concatenation is restricted; supported attributes and program behavior must be checked.
- [IBM: EXEC parameter field](https://www.ibm.com/docs/en/zos/3.2.0?topic=d-parameter-field-3) — EXEC selects the program and PARM passes variable information to it; parameter meaning is program-specific.
- [IBM: preparing JCL samples](https://www.ibm.com/docs/en/zos-basic-skills?topic=collection-preparing-use-jcl-samples-in-this) — Accounting, classes, device groups and SMS attributes must be adapted to the installation.
- [IBM JCL Reference · Temporary disposition example](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=206) — How the second disposition applies to this job-local data set after normal or abnormal step termination.
