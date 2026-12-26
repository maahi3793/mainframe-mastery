# Db2 Module 17 · Banking Capstone II · Post & Recover

Attempt each exercise before reading its self-check.

## 1. Tie each clean key to the original source occurrence

List the clean feed positions and their held positions in arrival order. Then write the transaction ID order used by the accepted COBOL audit. Identify which two orderings your receipt comparison should use.

**Self-check**

CLEAN positions 1, 2, 3 and 4 map to HELD 1, 2, 3 and 11. The audit order is 00000001, 00000002, 00000003 and 00000010, which maps to held positions 2, 3, 1 and 11. Verify receipts by their clean keys and preserved held positions, independent of audit display order.

## 2. Use the release evidence on both proposals

The held and clean proposals both show 900.00, 650.00 and 123.45. Decide which receives a marker, and which counts prevent the other route from proceeding.

**Self-check**

The complete clean run may receive one READY marker after review. It has four inputs, four accepted and zero rejects. HELD has twelve inputs, four accepted and eight rejects, so it remains HOLD with eligibility N and no posting marker.

## 3. Reconstruct the five signed movements

List the signed amount and destination account of each leg. Include both movements created by the original transfer.

**Self-check**

Clean source 1 has 10001 −200.00 and 20002 +200.00. Source 2 has 10001 +100.00. Source 3 has 20002 −50.00. Source 4 has 30003 +123.45. Four receipts describe those five leg rows.

## 4. Reconcile account effects and the portfolio

Start with 1000.00, 500.00 and 0.00. Apply the previously accepted legs and state how a missing transfer credit would appear.

**Self-check**

The correct account totals are 900.00, 650.00 and 123.45, summing to 1673.45. Omitting the credit leaves 20002 at 450.00 and the portfolio at 1473.45, with just four posted legs. Check both account and portfolio evidence.

## 5. Distinguish READY and APPLYING

After setup the candidate has a READY marker. Specify what the first statement changes in the pending unit and what the next four affected counts should be.

**Self-check**

The first statement moves one marker from READY to APPLYING. The following statements write four receipts, five legs, three balances and one POSTED marker. Record the counts individually and verify the successful diagnostics before deciding on the unit boundary.

## 6. Detect the receipt-only protection gap

A redesign adds a duplicate-insert guard to the receipt table but removes the phase predicate from an additive balance UPDATE. Explain what should change before approving the design.

**Self-check**

A second run could still reach the additive UPDATE when receipt insertion affects zero. Apply the same durable claim to each financial statement and the completion marker, and keep all effects in one unit. Verify zero retries for the balance update as well as for the receipt and leg inserts.

## 7. Read the deliberate rollback proof

Predict the exact durable phase, receipt count, leg count and balance difference count after the first Lab 2 ROLLBACK. Say what a committed change would do to this proof.

**Self-check**

Expect READY with counts 0, 0 and 0. A prior commit creates a different durable boundary. A surviving receipt or changed balance fails preflight and requires an investigation before retry; it must not be reset to force this expected result.

## 8. Find the incomplete retry before commit

The retry produces counts 1, 4, 4, 3 and 0, and its SQL client reports no statement error. Decide what to do and which evidence helps.

**Self-check**

The leg insertion should affect five rows, and the completion marker must update once. Roll back the pending unit and retain the actual statement and leg details. Compare the transfer positions and both signed amounts to locate the missing movement.

## 9. Interpret the five zero-row results

Lab 3 shows five zero counts. Identify what you still need to check before declaring the same completed batch was safely repeated.

**Self-check**

Read POSTED, four receipts, five legs and the same three account balances. Confirm the current clean decision and the exact raw, lineage and accepted status comparisons, with zero identity differences in both directions. A failed prerequisite could also have returned zero writes.

## 10. Handle the same line number with changed content

A source position stays at clean line 4, but its raw record changes after the previous commit. State what the unchanged posting marker signifies and how the final comparison responds.

**Self-check**

The existing POSTED marker still prevents financial writes. The raw comparison reports one identity mismatch even though counts and keys can agree. Keep the original source version and reject treating this changed input as a verified replay.

## 11. Find a removed clean source after posting

After a completed run, an operator sees three stage rows and four original receipts. Tell them which comparison finds the missing source and why the opposite direction can appear clean.

**Self-check**

Compare from durable receipts back to the current clean stage using the same SOURCE_LINE. The original receipt without a current row is counted. Walking only the three existing source rows toward the receipts can still match every row it sees.

## 12. Investigate a lost commit response

The connection is interrupted immediately after COMMIT was sent. Write the checks before another operator submits a posting step.

**Self-check**

Preserve the prior last statement, run identity, subsystem and connection details. Resolve whether the prior unit is active or recovering. Use committed evidence to distinguish intact READY and no effects from POSTED and all exact effects. Escalate ambiguous, partial or unavailable evidence before further writes.

## 13. Separate JES restart and Db2 consistency

A scheduler proposes restarting the JCL posting step after a later step failed. Explain how the original clean input and previously committed Db2 effects influence the restart decision.

**Self-check**

Identify the original clean job and verify its exact input version and predecessor outputs. Check the Db2 marker, receipts and legs separately from the scheduler step state. A consistent POSTED completion uses a verification route; a controlled retry requires the reconciled READY state with no effects.

## 14. Prepare a recovery handoff

Draft the evidence you would give another support analyst when an operator suspects the wrong balance was already committed. State which Module 14 operation is separate from this application's pre-commit rollback rehearsal.

**Self-check**

Provide held and clean source identity, eligibility, previous and current unit states, actual diagnostics, affected counts, receipt and leg evidence, and per-account proposal differences. A previously committed correction needs an authorized application or recovery process. RECOVER of a table space operates at an object recovery point with a broader scope.
