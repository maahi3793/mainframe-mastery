# JCL Module 16: Troubleshooting & Recovery

Open the [lesson](../../modules/module-16-recovery.html). This module has two topic jobs and one cumulative job, full source explanations and fourteen practice exercises. Interview questions remain in Module 18.

## Jobs and expected behavior

| Job | Download | Suggested member | Source records | Expected behavior |
| --- | --- | --- | ---: | --- |
| J16TRIAG | [J16P01_TRIAGE.jcl](../../jobs/module16/J16P01_TRIAGE.jcl) | `J16P01` | 23 | CHECKIN completes normally with code 0008. USEGOOD is bypassed. NOTICE normally completes with 0000 and writes three records in NOTICE SYSUT2. AFTER is outside the decision and normally completes with 0000. |
| J16RSTR | [J16P02_RESTART.jcl](../../jobs/module16/J16P02_RESTART.jcl) | `J16P02` | 21 | The specified execution begins at RESUME. ORIGIN is interpreted but is not initiated, so it does not allocate &&ORIGIN or return a program code in this run. RESUME normally returns 0000 and its SYSUT2 contains the two records in expected-restart-text.txt. |
| J16RPLAY | [J16C01_REPLAY.jcl](../../jobs/module16/J16C01_REPLAY.jcl) | `J16C01` | 33 | STAGE normally completes with 0000. RECON sets a normal 0008 for this exercise. RELMARK is bypassed. REVIEW normally returns 0000 and writes four manifest records in REVIEW SYSUT2. The four lines describe a scenario and are not computed ledger output. |

Expected text is supplied for comparison; it is not captured JES output. No target execution, job ID or utility log is fabricated. Compare the job-specific record contract and allow for documented fixed-record padding and spool presentation. Keep actual system diagnostics separate from application text.

## Prepare your practice copies

1. Use your installation’s approved training job card and library. ACCT and other marked values are literal placeholders; replace them according to site rules.
2. Transfer ASCII source using the appropriate target text conversion and record handling. Keep columns, straight quotes and source boundaries intact.
3. Use the short member names in the table. A downloaded filename and the job name inside it are different identities.
4. Preserve the original examples. Make the intended changes in separate training copies.
5. Use an approved z/OS training job card, output class and small scratch disk unit. Confirm access to a spool view that can show actual per-step output.
6. Submit the three decks in separate members. Keep the RESTART parameter in the original J16P02 and preserve all in-stream delimiters.
7. Save the job ID and the actual per-step routes alongside copies of the expected record files. Start with proof of which step really ran.

## Submit and inspect

1. Submit J16P01_TRIAGE.jcl. Confirm CHECKIN RC 8, USEGOOD bypass, NOTICE SYSUT2 and AFTER RC 0.
2. Submit J16P02_RESTART.jcl. Confirm that execution begins at RESUME and its two rows come from the current job. Compare to a separate full-run copy if useful.
3. Submit J16C01_REPLAY.jcl. Confirm STAGE completes, RECON returns normal 8, RELMARK is bypassed and REVIEW retains the four manifest rows as spool output.
4. Complete the worksheet with the actual DDs, outcomes and recovery identity. Compare any variation to its own predicted path before declaring a discrepancy.

### J16P01: Trace a normal failure and the step it protects

Produce a controlled normal nonzero return code, follow the branch that reports it, and distinguish a downstream bypass from a second failure.

CHECKIN completes normally with code 0008. USEGOOD is bypassed. NOTICE normally completes with 0000 and writes three records in NOTICE SYSUT2. AFTER is outside the decision and normally completes with 0000.

[Expected text](expected-triage-text.txt).

**Before running**

- Use the approved training JOB information and held or browsable output class. Check availability of IDCAMS, IEBGENER and IEFBR14. This deck creates spool output only.
- Keep the IDCAMS command and the two input streams separate. The training variation changes only SET MAXCC to 0 in a separate copy.

**Inspect**

- Inspect CHECKIN SYSPRINT and the step completion message. Find the conditional bypass for USEGOOD where the site shows it, and the distinct completion records for NOTICE and AFTER. A job summary code reflects the site's summary rules.
- Compare `NOTICE SYSUT2` against expected-triage-text.txt. The supplied notice lines are in-stream data. The job log, rather than the payload text alone, demonstrates which step actually ran.

### J16P02: Restart at a step with independent input

Submit a deferred-step restart in a self-contained deck. Compare the interpreted preceding step with the actual execution boundary and identify the resources RESUME uses.

The specified execution begins at RESUME. ORIGIN is interpreted but is not initiated, so it does not allocate &&ORIGIN or return a program code in this run. RESUME normally returns 0000 and its SYSUT2 contains the two records in expected-restart-text.txt.

[Expected text](expected-restart-text.txt).

**Before running**

- Use the approved JOB values. Leave RESTART=RESUME in the supplied copy and verify that the requested entry is permitted. The job itself contains the complete input for RESUME and needs no artifact from an earlier job.
- If comparing with the full path, remove only `,RESTART=RESUME` from a separate training copy and use the approved SYSDA equivalent for ORIGIN. There is no permanent data set in either run.

**Inspect**

- Record the actual JES job identity and verify that processed JCL still contains ORIGIN, while execution evidence starts at RESUME. Do not infer ORIGIN ran because its EXEC is visible.
- Compare RESUME SYSUT2 with expected-restart-text.txt. In the optional start-to-finish comparison ORIGIN gets a step result and writes its job-local scratch file. RESUME still produces the same two records because its input does not change.

### J16C01: Hold a proposal and preserve review evidence

Separate a successful staging step from a later normal reconciliation failure. Keep the release-marker path bypassed and recover the manifest from the same submission.

STAGE normally completes with 0000. RECON sets a normal 0008 for this exercise. RELMARK is bypassed. REVIEW normally returns 0000 and writes four manifest records in REVIEW SYSUT2. The four lines describe a scenario and are not computed ledger output.

[Expected text](expected-replay-text.txt).

**Before running**

- Use approved training JOB and disk allocation values. This deck stages only a scratch manifest composed from the known COBOL Module 15 scenario. No target banking executable or live data set is required by this recovery lab.
- Submit as supplied. For a replay comparison, use a new complete training submission, preserve the original run identification and compare from STAGE. Do not restart at REVIEW using a temporary data set from the earlier run.

**Inspect**

- Confirm STAGE's successful copy and the temporary allocation in the actual job evidence. Verify RECON SYSPRINT and normal code 8. Distinguish the site's job summary from the particular step that prevented readiness.
- Verify RELMARK did not execute and compare the four REVIEW SYSUT2 records against expected-replay-text.txt. Review owns the final receive-and-delete of this temporary manifest. Any retained evidence comes from the browsable output or an approved external record, outside the temporary data set.

## Notes and limits

- The test hold and reconciliation codes are deliberate normal return codes. Use paper traces in this lesson for abends and storage failures.
- For the two temporary-data labs, approved site parameters affect allocation and log routing. The restart deck supplies independent inline input for its restarted step.
- The expected TXT files state logical record text. They are not captured JES output.
- The banking recovery deck stages a manifest and simulates a reconciliation decision. It does not execute COBOL banking, publish a ledger or guarantee cross-run commits.

## Practice

Complete [the fourteen exercises](practice-exercises.md) and compare your explanation with their self-checks. Use the [run worksheet](run-evidence-template.md) for actual target evidence. Keep it marked Not run until execution occurs.

## Banking connection

COBOL Module 15 owns the source rows, posting rules and the original normal RC 4 proposal with four accepts and eight rejections. J16C01 uses those facts in an isolated evidence manifest and models a separate normal RC 8 reconciliation failure. Module 17 applies a shared evidence contract so the approved recovery path can distinguish a held proposal from an unreconciled attempt while preserving original input versions.

[Read the Module 17 banking guide](../capstone-bridge.md).

## Technical references

- [IBM — JES2 system data sets](https://www.ibm.com/docs/en/zos/3.1.0?topic=punches-jes2-system-data-sets) — Role of JESMSGLG, JESJCL, JESYSMSG and JESJCLIN.
- [IBM — JOB positional and frequently used parameters](https://www.ibm.com/docs/en/zos-basic-skills?topic=do-jcl-job-statements-positional-frequently-used-parameters) — Output class and message detail.
- [IBM — Reusable JCL for sequential copying](https://www.ibm.com/docs/en/zos-basic-skills?topic=sample-reusable-jcl-copying-sequential-data-set) — TYPRUN=SCAN use and converter limitations.
- [IBM — IEF452I](https://www.ibm.com/docs/en/zos/3.1.0?topic=messages-ief452i) — A generic job-not-run symptom that must be investigated in context.
- [IBM — IEF212I](https://www.ibm.com/docs/en/zos/3.2.0?topic=messages-ief212i) — DD, catalog and passed-resource lookup conditions.
- [IBM — IEC030I](https://www.ibm.com/docs/en/zos/2.5.0?topic=messages-iec030i) — Identification of the affected DD and end-of-volume cause.
- [IBM — IEF142I](https://www.ibm.com/docs/en/zos/3.2.0?topic=messages-ief142i) — Normal condition-code reporting for a step.
- [IBM — System Messages IEF450I and IEF452I](https://publibz.boulder.ibm.com/epubs/pdf/iea2m8a1.pdf#page=141) — Step abnormal completion and job-not-run classification.
- [IBM — System Messages IEF202I and IEF206I](https://publibz.boulder.ibm.com/epubs/pdf/iea2m8a1.pdf#page=86) — Step bypass due to COND or IF expression.
- [IBM — Access Method Services condition codes](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-condition-codes) — The IDCAMS maximum code crosses the step boundary.
- [IBM — MVS system codes 0Cx](https://www.ibm.com/docs/en/zos/3.1.0?topic=codes-0cx) — Meaning of 0C7 and neighboring system exceptions.
- [IBM — DFSORT miscellaneous system abends](https://www.ibm.com/docs/en/zos/3.2.0?topic=errors-miscellaneous-system-abends) — Examples of numeric format, block size and module lookup failures.
- [IBM — Generating a Language Environment dump](https://www.ibm.com/docs/en/zos/3.2.0?topic=cee3dmp-generating-language-environment-dump) — Runtime conditions, traceback, file information and CEEDUMP.
- [IBM — Using IF/THEN/ELSE/ENDIF](https://www.ibm.com/docs/en/zos/3.1.0?topic=steps-using-ifthenelseendif-statement-construct) — Condition scopes for job and procedure steps.
- [IBM — Execution after a preceding system or user abend](https://www.ibm.com/docs/en/zos/3.2.0?topic=codes-step-execution-after-preceding-step-abnormally-terminates) — EVEN and ONLY, plus exceptions that can prevent follow-up.
- [IBM — Deferred step restart](https://www.ibm.com/docs/en/zos/2.5.0?topic=restart-deferred-step) — Interpretation of earlier steps and deferred restart at a specific step.
- [IBM — RESTART parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=parameters-restart-parameter) — Syntax for a job or procedure step and an optional checkpoint ID.
- [IBM — COND processing when the JOB contains RESTART](https://www.ibm.com/docs/en/zos/2.5.0?topic=parameter-when-job-statement-contains-restart) — Restart entry begins as the effective first step and prior tests change.
- [IBM — IF conditions and worked restart examples](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=418) — Effect of missing prior RCs and tested RUN alternatives in restarted jobs.
- [IBM — Automatic step restart](https://www.ibm.com/docs/en/zos/2.5.0?topic=restart-automatic-step) — RD request, eligible failure and operating authority.
- [IBM — JCL requirements for deferred step restart](https://www.ibm.com/docs/en/zos/2.5.0?topic=restart-jcl-requirements-restrictions-deferred-step) — Passed-resource definition, generation identities and earlier references.
