# JCL Module 10: exercises and self-checks

Try each learning task before reading the self-check. These are lesson exercises; interview preparation is reserved for Module 18.

## 1. Classify four step outcomes

Given A completes RC 0004, B shows S0C4, C has a conditional bypass message and D is omitted because conversion rejected its JOB, record each category and which can supply a normal RC to a following condition in the same job.

**Self-check**

A supplies a normal code 4 if the job reaches the test. B supplies a system abend, not a normal RC. C never invoked its program and has no normal RC. D's conversion failure must be investigated in JCL diagnostics rather than a program step result.

## 2. Compute a boundary by hand

For J10P01 trace BOUND and STRICT with WARN=0, WARN=4 and WARN=8. Write each comparison using the literal on the left. Use the supplied normal code to predict the SYSUT2 file and the code on FINISH.

**Self-check**

For codes 0, 4 and 8, 4 LT WARN.RC gives false, false and true. BOUND runs at 0 and 4. The 4 EQ WARN.RC test gives false, true and false. STRICT runs at 0 and 8. In the supplied code-4 lab, BOUND SYSUT2 has three rows and FINISH normally returns 0000.

## 3. Trace an EXEC bypass to a later step

Use J10P01's expected return codes to make a five-row step table. Include what evidence distinguishes STRICT from FINISH. Explain which rows should have utility data sets.

**Self-check**

START0 normally returns 0, WARN 4, BOUND 0, STRICT is bypassed, FINISH normally returns 0. A step message should show the condition-based bypass for STRICT and a normal executed step result for FINISH. WARN SYSPRINT carries IDCAMS messages, and BOUND has SYSPRINT and the SYSUT2 report.

## 4. Compare scoped and unscoped tuples

COPY finishes at 0 after EARLY returned 8. Predict a later AUDIT for COND=(4,LT,COPY), for COND=(4,LT), and for COND=((4,LT,COPY),(0,NE,EARLY)). Assume no abends or other gates.

**Self-check**

The named COPY test compares 4 < 0, so AUDIT is eligible. The unnamed test also sees EARLY's 8, so 4 < 8 bypasses AUDIT. The two-tuple test has false then true. Either true condition suffices, so AUDIT is bypassed.

## 5. Find the wider condition

On paper add COND=(4,LT) to the JOB and suppose the first two eligible steps return 0 and 8 in order. The next EXEC requests COND=EVEN. Which steps are now eligible and what does this change about a diagnostic plan?

**Self-check**

The first zero does not satisfy the job comparison, so the second executes. The 8 satisfies 4 < 8 at JOB scope and the rest of the job is bypassed. EVEN at EXEC scope cannot override that stop. Use a local gate and a separately eligible diagnostic step if the design needs it to run.

## 6. Predict the alternate branch

Trace DECIDE in J10P02 with the supplied normal RC 8. On paper change only the simulated code to a normal 4 and identify the reached marker, expected output, and result for FAILONLY and ALWAYS in each case.

**Self-check**

At 8 REVIEW executes and writes three rows. APPROVE and FAILONLY are bypassed, and ALWAYS executes. At 4 APPROVE executes, REVIEW and its SYSUT2 are absent, FAILONLY is still bypassed and ALWAYS is still eligible. Neither variation has an abend.

## 7. Protect a skipped producer

Assume the only earlier step referenced by COND=(0,NE,MAKE) was itself bypassed and a file-reading EXEC follows. Compare that EXEC gate with IF (MAKE.RC EQ 0) THEN. Which pattern represents a required producer?

**Self-check**

The skipped MAKE supplies no normal return code, so the COND comparison cannot veto the consumer based on MAKE's result. In the ordinary bypass case the IF test is false. A positive qualified IF expresses the required normal success, and the actual input identity and layout still need verification.

## 8. Qualify the step under test

If LOAD completed normally with 0 and CHECK completed normally with 8, evaluate IF (RC EQ 0), IF (LOAD.RC EQ 0), and IF (LOAD.RC EQ 0 AND CHECK.RC LE 4). Repeat the named LOAD test mentally if a branch had skipped LOAD entirely.

**Self-check**

The unqualified test sees highest prior normal code 8 and is false. LOAD.RC EQ 0 is true. The joint condition is false because CHECK returned 8. If LOAD was bypassed, its qualified normal zero test is false rather than treating its missing code as zero.

## 9. Separate RUN and ABEND

Draw a distinction between TEST.RUN=TRUE, TEST.ABEND, TEST.ABENDCC=S0C4 and TEST.RC EQ 0 in two paper traces. In the first TEST starts and returns 0. In the second TEST takes control and abends S0C4. Assume follow-up is otherwise eligible.

**Self-check**

When TEST returns 0, the start and normal zero tests are true, while the abend tests are false. When TEST takes control and ends with S0C4, RUN indicates it started and both abend conditions identify the outcome. No normal zero RC is available for that TEST execution. Any actual follow-up must be configured to remain eligible after an abend.

## 10. Check the abend-only cleanup path

Assume, in turn, CHECK returns normal 8, CHECK abends during program execution while the job can continue, and the job is cancelled. Trace independent steps with no option, EVEN and ONLY. Then add a numeric bypass test (4,LT,CHECK) to EVEN in the first trace.

**Self-check**

On a normal 8, a plain step and EVEN are eligible, and ONLY is bypassed. For an ordinary abend eligible for follow-up, plain is normally bypassed and EVEN and ONLY can run. Cancellation may prevent all later execution. With COND=((4,LT,CHECK),EVEN) on the normal-8 case the true numeric test bypasses EVEN's step.

## 11. Trace three nested outcomes

In J10C01 evaluate CLEAN and REJECTS for BANKSIM RC 0, 4 and 8. State which marker can execute between the outer IF and its closing ENDIF, and when an expected HOLD SYSUT2 exists.

**Self-check**

At 0 ELIGIBLE executes and the entire alternate clause is skipped. At 4 the outer ELSE is selected, REJECTS succeeds and HOLD SYSUT2 contains the five notice rows if the copy succeeds. At 8 both normal-code comparisons fail and STOPPATH executes. ENDMARK is outside the construct and eligible on each normal path.

## 12. Read the job summary alongside the branch

Assume BANKSIM RC 4, HOLD RC 0 and ENDMARK RC 0 in a normal J10C01 run. Calculate the job completion code under MAXRC and LASTRC. Choose the evidence that demonstrates the hold was selected and confirm whether the report's numbers came from computation.

**Self-check**

MAXRC gives 4 and LASTRC gives 0. Use BANKSIM's normal step completion, HOLD's execution and HOLD SYSUT2, plus the skipped alternative steps. The three account and twelve transaction counts are literal input to IEBGENER. The lab did not calculate the four accepted and eight rejected results.

## 13. Plan a restart before a required gate

Original MAKE passed an && output and SHOW was gated by MAKE.RC EQ 0. After the job ends, someone proposes a new deferred restart at SHOW based on MAKE's earlier printout. Record the two independent obstacles and name a justified restart strategy.

**Self-check**

The ordinary job-local && data set no longer exists, and the new deferred restart cannot use MAKE's prior result for its qualified IF. Rerun MAKE with its dependent validation and SHOW, or use an approved restart path with identified retained inputs and fresh gate evidence when the design provides it.

## 14. Define a release decision for Module 17

Build a decision matrix for normal 0, normal 4, other normal codes and an abend around the real COBOL proposal. For each route, specify whether reconciliation or investigation comes next and whether release is permitted. Compare J10C01 to your matrix.

**Self-check**

Normal 0 can continue to input-identity and reconciliation checks before a separate release approval. Normal 4 keeps the proposal and evidence on hold for review. Other normal codes need investigation without release. An abend calls for identification of any partial or absent outputs and recovery without release. J10C01 models the selection for 4 with static notice text and does not perform the application's work.
