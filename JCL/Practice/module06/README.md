# JCL Module 06: DISP & Data Set Lifecycle

Open the [lesson](../../modules/module-06-disp.html). This module has two topic jobs and one cumulative job, full source explanations and fourteen practice exercises. Interview questions remain in Module 18.

## Jobs and expected behavior

| Job | Download | Suggested member | Source records | Expected behavior |
| --- | --- | --- | ---: | --- |
| J06P01 | [J06P01_PASS.jcl](../../jobs/module06/J06P01_PASS.jcl) | `J06P01` | 22 | On a successful target run, MAKE completes normally with RC 0. SHOW reads the two records from the passed work data set and writes their visible text to SHOW SYSUT2. The final DD requests deletion of the job-local work at step termination. |
| J06P02 | [J06P02_RC4.jcl](../../jobs/module06/J06P02_RC4.jcl) | `J06P02` | 28 | On a successful target run, SEED returns 0, WARN completes normally with condition code 0004, and SHOW returns 0 and copies one payload record. WARN has only control and diagnostic DDs. Its RC and the later work data readback are separate observations. |
| J06C01 | [J06C01_HANDOFF.jcl](../../jobs/module06/J06C01_HANDOFF.jcl) | `J06C01` | 32 | On a successful target run, SEED, TAIL and SHOW complete normally with RC 0. SHOW SYSUT2 has four visible records in the oracle order. The first two were written by SEED and the final two were appended by TAIL. The final DD requests deletion of the job-local note. |

Expected text is supplied for comparison; it is not captured JES output. No target execution, job ID or utility log is fabricated. Compare the job-specific record contract and allow for documented fixed-record padding and spool presentation. Keep actual system diagnostics separate from application text.

## Prepare your practice copies

1. Use your installation’s approved training job card and library. ACCT and other marked values are literal placeholders; replace them according to site rules.
2. Transfer ASCII source using the appropriate target text conversion and record handling. Keep columns, straight quotes and source boundaries intact.
3. Use the short member names in the table. A downloaded filename and the job name inside it are different identities.
4. Preserve the original examples. Make the intended changes in separate training copies.
5. Use an authorized z/OS training environment. The examples have been source-reviewed and do not include a host run.
6. Replace ACCT and adapt the JOB name, job card, accounting, class and message class to the site.
7. Confirm the approved DASD unit name and PS FB80 allocation. IEBGENER is used in all three jobs and IDCAMS is needed for J06P02.
8. Transfer JCL as text with correct host translation and intact record boundaries. Preserve columns 1–71, && names and in-stream delimiters.

## Submit and inspect

1. Submit J06P01_PASS.jcl on the training host. Compare MAKE and SHOW allocation details and the two visible records on SHOW SYSUT2.
2. Submit J06P02_RC4.jcl. Inspect the actual WARN completion message and IDCAMS SYSPRINT before comparing SHOW SYSUT2 to the one-record expected output.
3. Submit J06C01_HANDOFF.jcl. Trace SEED, TAIL and SHOW to the same generated name and compare the four visible records in order.
4. Save actual per-step outcomes, DD-specific messages and readback evidence. If a step is bypassed or the output differs, record the actual path and diagnose the first relevant message.

### J06P01: Pass, read and release a temporary sequential data set

Follow one DSN from creation to a second step and observe the payload and disposition through separate spool items.

On a successful target run, MAKE completes normally with RC 0. SHOW reads the two records from the passed work data set and writes their visible text to SHOW SYSUT2. The final DD requests deletion of the job-local work at step termination.

[Expected text](expected-pass-text.txt).

**Before running**

- Use an authorized z/OS training environment. The supplied jobs were reviewed as source and have no captured host runs.
- Replace ACCT and set the JOB accounting fields, class, message class and job name to values approved by the training site.
- Confirm UNIT=SYSDA or substitute the approved DASD esoteric. Confirm the site can allocate PS FB80 temporary work. Use only the storage classes the site requires.
- Transfer the member as text with host translation and record boundaries. Keep the JCL within columns 1–71 and preserve the && names.

**Inspect**

- Capture the MAKE and SHOW step outcomes and the IEBGENER diagnostics from each SYSPRINT. Compare SHOW SYSUT2, in order, with the expected two visible records.
- Trace SYSUT2 in MAKE and SYSUT1 in SHOW to the same generated data set name in allocation and disposition messages. Record deletion if the host reports it. Temporary work is normally gone after the job completes.

### J06P02: Observe a normal return code of 4

Set a controlled IDCAMS return code and check that a branch requiring normal RC 4 can read a record passed by an earlier producer.

On a successful target run, SEED returns 0, WARN completes normally with condition code 0004, and SHOW returns 0 and copies one payload record. WARN has only control and diagnostic DDs. Its RC and the later work data readback are separate observations.

[Expected text](expected-rc4-text.txt).

**Before running**

- Use an authorized z/OS training environment. The supplied jobs were reviewed as source and have no captured host runs.
- Replace ACCT and set the JOB accounting fields, class, message class and job name to values approved by the training site.
- Confirm UNIT=SYSDA or substitute the approved DASD esoteric. Confirm the site can allocate PS FB80 temporary work. Use only the storage classes the site requires.
- Transfer the member as text with host translation and record boundaries. Keep the JCL within columns 1–71 and preserve the && names.
- Confirm IDCAMS is available as well as IEBGENER. Treat the intentional WARN code 4 as the condition to observe in this job.

**Inspect**

- Use the actual WARN step result and its SYSPRINT to confirm the normal condition code 0004. Compare SHOW SYSUT2 with the one-record oracle. A job summary can show 0004 even when the training path worked as designed.
- Follow &&M06WARN from SEED to SHOW across the intervening WARN step. No persistent DD disposition or abnormal cleanup path is exercised by WARN.

### J06C01: Append a review note and verify the complete handoff

Use NEW, MOD and OLD in one guarded flow. Trace order and lifetime while drafting documentation for the future banking proposal handoff.

On a successful target run, SEED, TAIL and SHOW complete normally with RC 0. SHOW SYSUT2 has four visible records in the oracle order. The first two were written by SEED and the final two were appended by TAIL. The final DD requests deletion of the job-local note.

[Expected text](expected-handoff-text.txt).

**Before running**

- Use an authorized z/OS training environment. The supplied jobs were reviewed as source and have no captured host runs.
- Replace ACCT and set the JOB accounting fields, class, message class and job name to values approved by the training site.
- Confirm UNIT=SYSDA or substitute the approved DASD esoteric. Confirm the site can allocate PS FB80 temporary work. Use only the storage classes the site requires.
- Transfer the member as text with host translation and record boundaries. Keep the JCL within columns 1–71 and preserve the && names.

**Inspect**

- Compare SHOW SYSUT2 with all four expected visible records in order. A missing pair, duplicate pair or changed order is a meaningful mismatch.
- Trace the same generated data set through SEED SYSUT2, TAIL SYSUT2 and SHOW SYSUT1. Record the RC and diagnostics for each step. The payload describes future review actions and contains no banking data.

## Notes and limits

- Expected files contain visible payload only, without FB trailing blanks or spool headers. Use job logs for actual host evidence.
- Keep && names intact. Their deletion is confined to the temporary work allocated by the submitted training job.
- Treat J06P02 WARN RC 4 as deliberate. Inspect both its normal completion and SHOW readback.
- The banking handoff markers are documentation records and contain no application data.
- Host behavior remains to be verified in an authorized z/OS environment. Site accounting, allocation policy, job classes and spool presentation can affect the required setup and reported messages.
- The runnable examples cover ordinary PS FB80 work. The permanent retention cases are paper exercises. VSAM, GDGs, multivolume output and complex restarts require their own rules.
- The supplied fixtures verify visible payload only. They supply no evidence of encoding, physical blocking or banking reconciliation.

## Practice

Complete [the fourteen exercises](practice-exercises.md) and compare your explanation with their self-checks. Use the [run worksheet](run-evidence-template.md) for actual target evidence. Keep it marked Not run until execution occurs.

## Banking connection

Model the banking proposal as validated input snapshots, job-local intermediate work and approved review artifacts. Keep the Module 15 counts, totals, rejects and reconciliation in the release decision. The cumulative lab copies documentation markers for that design. No banking executable is invoked.

[Read the Module 17 connection plan](../capstone-bridge.md).

## Technical references

- [IBM — DISP parameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=statement-disp-parameter) — Lifecycle, initiation-time ENQ, normal step completion and abnormal completion indicators.
- [IBM — DISP syntax](https://www.ibm.com/docs/en/SSLTBW_2.5.0/pdf/ieab600_v2r5.pdf#page=196) — Valid options by position and comma placeholders.
- [IBM — DISP status and OPEN positioning](https://www.ibm.com/docs/en/SSLTBW_2.4.0/pdf/ieab600_v2r4.pdf#page=199) — NEW, OLD, SHR, MOD, sequential positioning and requirements for treating MOD as NEW.
- [IBM — Disposition defaults and QSAM restriction](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=199) — Defaults, omitted abnormal action with PASS and the FBS restriction.
- [IBM — Normal termination disposition subparameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=definition-normal-termination-disposition-subparameter) — Requested actions, SMS behavior and catalog resolution details.
- [IBM — Abnormal termination disposition subparameter](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=198) — Conditional disposition options and qualifications.
- [IBM — ABDISPCC parameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=statement-abdispcc-parameter) — Select abnormal disposition processing using a normal completion code.
- [IBM — Disposition processing of unreceived passed data sets](https://www.ibm.com/docs/en/zos/3.1.0?topic=set-disposition-processing-unreceived-passed-data-sets) — End-of-job consequences and the caution about passing already cataloged data.
- [IBM — Temporary data sets](https://www.ibm.com/docs/en/zos/3.1.0?topic=set-temporary-data-sets) — Job-local scope, system-generated names, temporary KEEP and CATLG treatment.
- [IBM — Disposition of temporary data sets](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=200) — The second subparameter applies on temporary DDs even after an abend.
- [IBM — System temporary name generation](https://www.ibm.com/docs/en/zos/3.2.0?topic=sc-parameters-3) — TEMPDSFORMAT controls generated name shape and inclusion of the JCL label.
- [IBM — System-managed temporary storage](https://www.ibm.com/docs/SSLTBW_3.2.0/pdf/idai600_v3r2.pdf#page=119) — Storage selection and management cleanup of residual system-managed temporary data.
- [IBM — DSENQSHR parameter](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=447) — Job-level control and rules for downgrading an exclusive request.
- [IBM — Sharing non-VSAM data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=files-sharing-non-vsam-data-sets) — Shared allocation and the need for serialization when updating shared data.
- [IBM — Using the IF/THEN/ELSE/ENDIF construct](https://www.ibm.com/docs/en/zos/3.1.0?topic=steps-using-ifthenelseendif-statement-construct) — Conditional steps, compound guards and nesting.
- [IBM — Relational-expression keywords](https://www.ibm.com/docs/en/zos/3.2.0?topic=field-relational-expression-keywords) — Step-qualified RUN, ABEND and RC tests.
- [IBM — Access Method Services SET command](https://www.ibm.com/docs/en/zos/3.1.0?topic=commands-set-command) — SET MAXCC command syntax.
- [IBM — IEBGENER utility](https://www.ibm.com/docs/en/zos-basic-skills?topic=utilities-iebgener-utility-generate-copy-sequential-data-set) — Utility DD contracts and ordinary sequential copying.
- [IBM — Multivolume positioning and disposition discussion](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=201) — Access method positioning and conditions for appending on sequential output.
- [IBM — IEBGENER output append example](https://www.ibm.com/support/pages/how-concatenate-multiple-files-single-file-then-copy-file-using-sterling-connectdirect-zos) — IBM example of using DISP=MOD on IEBGENER SYSUT2 with compatible sequential input.
- [IBM — Completing the data control block](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-completing-data-control-block) — How attributes from the label and other sources are resolved at OPEN.
- [IBM — IMS System Definition](https://www.ibm.com/docs/en/SSEPH2_15.1.0/pdf/IMS_15_System_Definition.pdf) — The RDDS example distinguishes IEBGENER initialization from allocation by IEFBR14.
- [IBM — Creating and submitting a job](https://www.ibm.com/docs/en/zos-basic-skills?topic=jcl-exercise-creating-submitting-job) — Job listing, step result and allocation message locations.
- [IBM — IEF283I](https://www.ibm.com/docs/en/zos/3.1.0?topic=messages-ief283i) — Requested deletion could not be completed.
- [IBM — IEF287I](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieam800_v3r1.pdf#page=199) — Explanation and reason codes for failed catalog disposition.
