# CICS Module 14 · Enterprise Change and Release

Attempt each exercise before reading its self-check.

## 1. Name the change being approved

Grace asks for a comma in her opening value. A teammate proposes changing the input master and then rebuilding every reader. Draft a narrower change record.

**Self-check**

Keep BQACCT and its 34-byte BKACCT constant. Change the numeric editing in the private BK14VIEW copied into BNKQ14 and label the two versions A1 and B2. Request one private transaction, two controlled libraries, a 10001 comparison and a tested fallback. No approved change requires rewriting account records.

## 2. Reconcile a tempting wrong control

The available records show Grace 900.00, Alan 600.00 and Ada 0.00. The opening control total also reads 1500.00. Is this a suitable release target?

**Self-check**

The total matches, but Grace has 100.00 less and Alan 100.00 more than the opening rows. The amounts resemble Module 09 after a transfer. Ask the owner to verify the actual read-only BQACCT generation before testing. This population has no opening value large enough to exercise the change.

## 3. Budget the terminal line

Calculate the two edited field widths, the significant output length in each revision and the available space if the supervisor later requests a 19-character suffix including its separator.

**Self-check**

A1 reserves 7 + 1 + 2 = 10 bytes. B2 reserves 7 + 2 + 1 + 2 = 12. The common prefix uses 30 bytes. At 40 and 42 bytes respectively they leave 20 and 18 of 60. A 19-byte suffix gives B2 a 61-byte requirement. Review the layout before adding it.

## 4. Choose the best acceptance key

Only one clear-screen inquiry can run before a time checkpoint. Choose a key and state exactly which two independent assertions it must satisfy after promotion.

**Self-check**

Choose BQ14 10001. Require B2 on the result and the literal 1,000.00 for Grace alongside the correct ID. Obtain the runtime library evidence separately. Alan and Ada could both hide a missed thousands grouping. One pass alone earns continuation to the other checks, not final acceptance.

## 5. Catch the wrong COPY override

The B job compiles with RC 0, yet its expansion shows VIEW-TAG A1 and ZZZZZZ9.99. Which evidence should the builder obtain and what should the reviewer do?

**Self-check**

Check JESJCL for the effective procedure overrides and full COBOL.SYSLIB concatenation. Compare the expanded BK14VIEW with the B2 source member and listing date. Hold promotion, repair the private copy stage and recompile to a fresh candidate generation. Verify the other COPY against the unchanged BKACCT as well.

## 6. Explain the stable member name

Both builds produce BNKQ14. Explain how a reviewer can distinguish them after a shift change even when job names have been reused.

**Self-check**

Record each JES job ID, input revision, actual expanded view, resolved copy path, binder listing and staging member identity. Add the site release fingerprint or comparable program-object evidence, accepted target DSNAME and reviewer. The same logical member name is required for the stable program definition.

## 7. Read a partial promotion report

IEBCOPY wrote one member to TOA and zero to TOB. The operator shows that BNKQ14 is already present in TOB. Make a gate decision.

**Self-check**

Hold the pair. The preflight required an empty private B target and one actual copy. A preexisting object could have skipped replacement. Save both reports and the conflicting identity. Obtain a fresh owner-approved target or generation and repeat controlled promotion and identity checks before activating anything.

## 8. Solve the ordered search

A display shows DFHRPL at 10, USERTEST at 12, B14CAND at 15 and B14BASE at 20. All are enabled. USERTEST and both B14 libraries contain BNKQ14. Predict selection if DFHRPL lacks it.

**Self-check**

USERTEST is searched ahead of both training releases. Its member wins a fresh lookup. Stop the switch and have the owner provide an isolated, conflict-free route or new unique names. Never disturb a shared library to force the sample to pass.

## 9. Decide whether the program is idle

The owner has disabled BQ14. The task list shows a private caller still linked to BNKQ14, and its active use count is one. What do you record and when can the gate move?

**Self-check**

There is still an active program reference despite disabled terminal entry. Record the caller and task and let the owner drain it and control alternative starts. Reinspect the current use count, route and hold state. Proceed only with zero active use and owner clearance. The cumulative historical counter need not be zero.

## 10. Review a proposed PHASEIN

A colleague suggests switching automatically to PHASEIN whenever a NEWCOPY fails. Explain the operational implication for the three-pass proof and give a safe next step.

**Self-check**

PHASEIN permits existing users to finish on their old copy while new uses acquire the new program. The lab depends on a controlled boundary with one active interpretation per pass. Maintain the hold, capture the refusal and recheck active references, held copies and deployment ownership. Use the approved owner route after correcting the cause.

## 11. Separate a tag from a result

SDSF identifies the B release. The first teller line reads B2 10001 Grace Hopper 1000.00. What exactly failed and what evidence would you preserve?

**Self-check**

The visible release tag suggests B, but the grouping control for 10001 has failed. Keep the timestamped response, active object inquiry, compiler expansion and library evidence. Record a business smoke failure and back out under the agreed gate. Check both the edit picture and the STRING path before submitting a replacement.

## 12. Calculate the last safe decision

The change window ends at 21:40. Restoring the path takes 3 minutes, draining takes 2, confirmation takes 4 and the owner requires 3 minutes of reserve. At 21:29 the last candidate test is outstanding. Decide.

**Self-check**

The protected interval is 3 + 2 + 4 + 3 = 12 minutes, so the decision deadline is 21:28. At 21:29 only eleven minutes remain. Stop candidate testing, notify the owner that the reserve is at risk and execute the approved recovery route. Do not invent a successful final case to complete the worksheet.

## 13. Prove backout after a restart

The training route shows A1 after backout. The saved restart group still makes an earlier B candidate eligible in a second definition. Is the change ready to close?

**Self-check**

The runtime observation is only one half of closure. Compare the current ordered path with the saved startup groups, library statuses, overrides and deployment automation. Have the owner reconcile the persistent route or keep the service on hold as agreed. Preserve the baseline acceptance and schedule another owner-verifiable startup check.

## 14. Write an operational handoff

Prepare a handoff for a passing B2 rehearsal that deliberately restored A1. Include proof, user impact, responsibility and the boundary of what was recovered.

**Self-check**

Example. In the assigned private application region BQ14 reached the accepted B2 member and Grace showed 1,000.00. All five cases agreed in each of three passes. The owner excluded B14CAND, refreshed the drained BNKQ14 from B14BASE and verified 1000.00 on the original read-only accounts. Attach actual region, times, job IDs, object evidence, measured recovery interval and owner sign-off. The route finishes on A1 with no posted business changes. The next shift confirms the assigned restart and cleanup plan.
