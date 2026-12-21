# JCL Module 10: Conditional Execution

Open the [lesson](../../modules/module-10-conditions.html). This module has two topic jobs and one cumulative job, full source explanations and fourteen practice exercises. Interview questions remain in Module 18.

## Jobs and expected behavior

| Job | Download | Suggested member | Source records | Expected behavior |
| --- | --- | --- | ---: | --- |
| J10COND | [J10P01_COND.jcl](../../jobs/module10/J10P01_COND.jcl) | `J10P01` | 21 | On a normal target run, START0 returns 0000 and WARN returns 0004. The literal 4 is not less than WARN's 4, so BOUND executes and normally returns 0000. Its SYSUT2 matches expected-cond-text.txt. The equality test bypasses STRICT. FINISH executes after the one-step bypass and normally returns 0000. |
| J10IF | [J10P02_BRANCH.jcl](../../jobs/module10/J10P02_BRANCH.jcl) | `J10P02` | 24 | On a normal target run, CHECK returns 0008. APPROVE is bypassed and REVIEW runs. REVIEW SYSUT2 matches expected-branch-text.txt. FAILONLY is bypassed because no preceding step abended. ALWAYS is eligible and normally returns 0000. No abend is deliberately generated. |
| J10BANK | [J10C01_BANKHOLD.jcl](../../jobs/module10/J10C01_BANKHOLD.jcl) | `J10C01` | 29 | On a normal target run, BANKSIM returns 0004. ELIGIBLE and STOPPATH are bypassed. HOLD executes and normally returns zero. Its SYSUT2 matches expected-bankhold-text.txt. ENDMARK executes after both ENDIF records. This run produces a policy marker and has no account data, proposal file or ledger update. |

Expected text is supplied for comparison; it is not captured JES output. No target execution, job ID or utility log is fabricated. Compare the job-specific record contract and allow for documented fixed-record padding and spool presentation. Keep actual system diagnostics separate from application text.

## Prepare your practice copies

1. Use your installation’s approved training job card and library. ACCT and other marked values are literal placeholders; replace them according to site rules.
2. Transfer ASCII source using the appropriate target text conversion and record handling. Keep columns, straight quotes and source boundaries intact.
3. Use the short member names in the table. A downloaded filename and the job name inside it are different identities.
4. Preserve the original examples. Make the intended changes in separate training copies.
5. Use an authorized z/OS training environment and confirm standard IDCAMS, IEBGENER and IEFBR14 names are available.
6. Replace the ACCT accounting placeholder and adapt the job card fields such as MSGCLASS=H to the installation.
7. Transfer text with approved translation and record boundaries, preserving in-stream delimiters. Keep JCL at most 71 columns, without tabs or a BOM.
8. These sources use spool only. Preserve the predicted path and expected output for each baseline before changing a test code.

## Submit and inspect

1. Submit J10P01_COND.jcl. Record START0, WARN, BOUND, STRICT and FINISH outcomes and compare BOUND SYSUT2 with the expected file.
2. Submit J10P02_BRANCH.jcl. Compare REVIEW SYSUT2 and verify that APPROVE and FAILONLY were bypassed while ALWAYS ran.
3. Submit J10C01_BANKHOLD.jcl. Check BANKSIM's step result, bypass of ELIGIBLE and STOPPATH, and the HOLD output. Compare ENDMARK's return code separately.
4. Save each job identifier and the actual step, utility and output evidence available under site policy. Retain the reason for each observed bypass.

### J10P01: Read COND as a bypass test

Compare the same earlier code against a boundary and an equality test. Trace the kept path in SYSUT2 and prove that a bypassed step never produced a normal return code.

On a normal target run, START0 returns 0000 and WARN returns 0004. The literal 4 is not less than WARN's 4, so BOUND executes and normally returns 0000. Its SYSUT2 matches expected-cond-text.txt. The equality test bypasses STRICT. FINISH executes after the one-step bypass and normally returns 0000.

[Expected text](expected-cond-text.txt).

**Before running**

- Use an authorized z/OS training job and replace the literal ACCT placeholder and MSGCLASS as required. Confirm IDCAMS, IEBGENER and IEFBR14 are available under their standard names.
- The lab writes to spool only. Keep source at most 71 columns and preserve the in-stream control record and delimiter.

**Inspect**

- Locate WARN's actual condition code and SYSPRINT. Then identify BOUND, STRICT and FINISH in step messages. A zero on FINISH does not provide a zero for STRICT.
- Compare BOUND SYSUT2 with the expected three visible records. Use step-qualified spool identifiers when examining streams.

### J10P02: Choose the ELSE path after a normal RC 8

Make a two-way choice on a named prior return code, then compare how EVEN and ONLY react to the same normal nonzero completion.

On a normal target run, CHECK returns 0008. APPROVE is bypassed and REVIEW runs. REVIEW SYSUT2 matches expected-branch-text.txt. FAILONLY is bypassed because no preceding step abended. ALWAYS is eligible and normally returns 0000. No abend is deliberately generated.

[Expected text](expected-branch-text.txt).

**Before running**

- Replace site JOB values and verify the training system supplies IDCAMS, IEBGENER and IEFBR14. The lab requires no disk data sets.
- Keep the in-stream literals as supplied for a direct comparison. An approved practice variation that changes the code needs a separate expected trace.

**Inspect**

- Find CHECK's real step code and verify REVIEW's presence and APPROVE's absence from the executed steps. Use the step results to explain why the ELSE body ran.
- Confirm FAILONLY was bypassed and ALWAYS completed. A missing spool data set alone is weaker evidence of bypass than the JES step disposition.

### J10C01: Route the simulated banking proposal to hold

Distinguish a clean proposal candidate, an expected business hold and another normal outcome with nested branches. Keep the release decision outside the laboratory job.

On a normal target run, BANKSIM returns 0004. ELIGIBLE and STOPPATH are bypassed. HOLD executes and normally returns zero. Its SYSUT2 matches expected-bankhold-text.txt. ENDMARK executes after both ENDIF records. This run produces a policy marker and has no account data, proposal file or ledger update.

[Expected text](expected-bankhold-text.txt).

**Before running**

- Use an authorized training system and a site-correct job card. Keep the job spool-only and the lab's IDCAMS, IEBGENER and IEFBR14 names unchanged unless the site requires an approved equivalent.
- Read COBOL Module 15's capstone and its expected fixture result before tracing the job. The IDCAMS test stands in for the normal business code only.

**Inspect**

- Compare BANKSIM's step code with HOLD's code and SYSUT2. Confirm ELIGIBLE and STOPPATH were bypassed. A successful HOLD marker does not reconcile the fixture or authorize release.
- Save the decision step and its outcome along with the branch and copy evidence. If a scheduler or JES view summarizes the job differently, retain the separately observed per-step code and explain the available summary policy.

## Notes and limits

- Expected text is derived from the provided in-stream records. It contains no captured JES listing, dynamic RC substitution, job identifiers or host observations.
- If a step result differs, first check actual JCL, utility diagnostics and message routing. A variation in the supplied status changes which output should exist.
- Use the abend cases as paper traces. The three provided downloads use ordinary controlled program end states.
- This module covers same-job JCL choices. Scheduler decisions across jobs or installations can add other rules.
- The training jobs do not cause abends. Recoverable and system-terminating abend cases are lesson traces.
- The source comparison does not certify conversion, execution or message behavior on a target. The banking job demonstrates conditional routing only.

## Practice

Complete [the fourteen exercises](practice-exercises.md) and compare your explanation with their self-checks. Use the [run worksheet](run-evidence-template.md) for actual target evidence. Keep it marked Not run until execution occurs.

## Banking connection

J10C01 routes a simulated normal code 4 to a hold notice and traces it separately from its final marker's return code. COBOL Module 15 supplies the real proposal contract and training fixture. JCL Module 17 plans to bind a compatible program, preserve the versioned inputs and complete outputs, reconcile the proposal and treatment of rejects, and keep publication behind a separate positive decision.

[Read the Module 17 connection plan](../capstone-bridge.md).

## Technical references

- [IBM — Bypassing or executing steps based on return codes](https://www.ibm.com/docs/en/zos/3.2.0?topic=execution-bypassing-executing-steps-based-return-codes) — EXEC versus JOB scope, examples of test forms and EXEC-level bypass.
- [IBM — Summary of COND parameters](https://www.ibm.com/docs/en/zos/2.5.0?topic=parameter-summary-cond-parameters) — Literal and return-code order, including the effect of EVEN and ONLY.
- [IBM — Step execution after a preceding step abnormally terminates](https://www.ibm.com/docs/en/zos/3.1.0?topic=codes-step-execution-after-preceding-step-abnormally-terminates) — EXEC EVEN/ONLY behavior, and normal return-code tests that still apply.
- [IBM — MVS JCL Reference, JOB COND](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=446) — JOB return-code conditions and precedence over the EXEC COND parameter.
- [IBM — THEN and ELSE clauses](https://www.ibm.com/docs/en/zos/2.5.0?topic=description-then-else-clauses) — IF clause bounds, minimum EXEC content and which statements are conditional.
- [IBM — MVS JCL Reference, errors that prevent execution](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=414) — Cancellation and other limits on conditional follow-up. The list continues on the next page.
- [IBM — MVS JCL User's Guide, processing control](https://www.ibm.com/docs/SSLTBW_3.2.0/pdf/ieab500_v3r2.pdf#page=95) — Job and step qualification, qualified RC on a bypass, and relationship between IF and COND.
- [IBM — Relational-expression keywords](https://www.ibm.com/docs/en/zos/3.2.0?topic=field-relational-expression-keywords) — Detailed RC, ABEND, ABENDCC and RUN forms.
- [IBM — MVS JCL Reference, considerations for restarted jobs](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=415) — Automatic versus deferred restart and attempts to reference predecessor return codes.
- [IBM — SET Command](https://www.ibm.com/docs/en/zos/3.1.0?topic=commands-set-command) — IDCAMS syntax to set MAXCC or LASTCC.
- [IBM — IEF142I normal step execution message](https://www.ibm.com/docs/en/zos/3.2.0?topic=messages-ief142i) — Normal completion and a recorded step return code.
- [IBM — MVS System Messages, IEF202I and IEF206I](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieam800_v3r1.pdf#page=142) — Evidence of condition-code, COND=ONLY and IF-related bypass.
- [IBM — MVS JCL Reference, JOBRC](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=453) — Job completion code selection and fallback rules.
- [IBM — JES2 JOBCLASS parameters](https://www.ibm.com/docs/en/zos/3.1.0?topic=class-parameter-description-jobclassclassstctsu) — MAXRC and LASTRC as available class defaults.
- [IBM — IEBGENER utility](https://www.ibm.com/docs/en/zos-basic-skills?topic=utilities-iebgener-utility-generate-copy-sequential-data-set) — Input, output and utility message DD roles.
