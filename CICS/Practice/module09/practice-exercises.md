# CICS Module 09 · Updates, Locks, and Recovery

Attempt each exercise before reading its self-check.

## 1. Reconcile the first evidence

At opening you find 1000.00, 500.00 and 0.00. After a session failure you find 800.00, 700.00 and 0.00 with a Y flag. Compute both totals and decide whether one posting is proved.

**Self-check**

Both totals equal 1500.00. Grace lost 200.00 and Alan gained 200.00. That is twice the requested movement. A Y only records a posted instruction. Preserve both images, suspend further attempts and ask the owner for the posting history.

## 2. Locate the cents and flag

Sketch the field boundaries in the fixed request. Encode its amount and predict what a blank in byte 28 should do.

**Self-check**

The key spans 1–8, source 9–13 and destination 14–18. The amount 000010000 occupies 19–27. Byte 28 must contain a valid N or Y. A blank is an invalid instruction. End the attempt safely and have the owner compare the loaded bytes with the approved seed.

## 3. Review two different FILE settings

The owner sees RECOVERY(BACKOUTONLY) in a saved definition. The effective catalog setting on the request KSDS is LOG(NONE). Decide whether the PF6 test is ready and predict the business risk.

**Self-check**

Hold the update keys. The explicit catalog value controls this case. If the marker persists while money changes back out, a real retry could be refused. Require an approved recoverable pair, verify the active mappings and settings after open and repeat the baseline on fresh data.

## 4. Use the actual 3270 keys

In a fresh session run an inquiry for 10001. On the newly painted screen press PF5 without modifying the input. Then propose an invalid five-character test and specify the evidence that must stay intact.

**Self-check**

With no modified account input, MAPFAIL or zero KEYINL leads to ENTER AN ACCOUNT ID. LAST GOOD remains history. Type 10A01 and check USE FIVE DIGITS. Type 20002 with PF5 and expect USE 10001 FOR ONL00001. Each rejection leaves the opening balances and N intact.

## 5. Catch a stale inquiry

An inquiry showed 1000.00. Another authorized process has since reduced the source to 75.00. Describe the update decision for a 100.00 request and the fields a support analyst should compare.

**Self-check**

Read the source again for update and test 75.00 against 100.00. Reject the debit, back out any pending marker and keep the current 75.00. The evidence should show the key, latest record, unchanged destination and N. The old screen amount cannot restore funds.

## 6. Review a mismatched update

A maintainer changes the destination key inside the source buffer after the debit read and executes REWRITE. Draw a correct command sequence that credits Alan.

**Self-check**

Keep 10001 on the debit image through its REWRITE. Check the response, obtain 20002 by a fresh READ UPDATE, validate the returned key and digits, add 100.00 and REWRITE that image. One final successful SYNCPOINT covers the marker and both accounts.

## 7. Calculate an overflow case

In a desk trace, Alan’s nine digits read 999995000. Compute the attempted credit and decide the outcome if the marker and debit were already rewritten.

**Self-check**

The current amount is 9999950.00. Adding 100.00 produces 10000050.00, which needs eight integer digits. The field allows seven. Detect size error and back out the whole attempt. Verify the previous Alan image, original source amount and N. The small map cannot display this edge case accurately.

## 8. Check the rollback drill

Predict the tentative images just before the PF6 rollback. Name three independent checks after the terminal returns DRILL ROLLED BACK.

**Self-check**

The task proposed Y and 000090000 for Grace. Alan is still at 000050000. Re-read Grace at 1000.00 and Alan at 500.00, then establish N using independent authorized evidence. Also compare Ada with 0.00 and check for outstanding recovery if a resource is unavailable.

## 9. Find a dangerous boundary

A change adds SYNCPOINT after Grace’s debit. Alan’s REWRITE then fails. Compute the settled balances if only the second unit backs out and explain the repair.

**Self-check**

The first decision can leave Grace at 900.00, Alan at 500.00, Ada at 0.00 and the marker Y. The total is short by 100.00. Remove the early syncpoint so both legs and the marker share one UOW. Escalate any affected historical rows for reconciliation separately from deploying the correction.

## 10. Predict two competing outcomes

Two tasks ask to post ONL00001 on the same seed. B waits for A’s update lock. What can B do after a normal commit by A? Repeat with a verified rollback by A.

**Self-check**

When B obtains the request following A’s commit it sees Y and returns ALREADY POSTED. After a clean rollback it can see N and attempt the whole transfer with fresh reads. The schedule assumes B survives the wait. A timeout or error requires its own trace and response check.

## 11. Draw the wait cycle

Request A holds 10001 and wants 20002. An independent reverse transfer B holds 20002 and wants 10001. Identify the dependency edges and redesign the acquisition order.

**Self-check**

A waits for B, and B waits for A. Both programs can acquire the lower account key before the higher key while applying the debit and credit according to the instruction. Adopt a common request-file order too. The second operation can still wait, but that specific two-account cycle is removed.

## 12. Handle a missing confirmation

The listing shows successful SYNCPOINT followed by a failing SEND MAP. A new session shows 900.00, 600.00 and 0.00. Explain what to check before repeating the test.

**Self-check**

Confirm the task and syncpoint evidence with the owner and match ONL00001, both keys, the amount and Y. The later terminal failure leaves the committed unit in place. A controlled replay of this same instruction should show ALREADY POSTED with all balances unchanged. Hold any attempt while recovery remains unclear.

## 13. Investigate a misleading normal response

The rollback response was NORMAL, yet one key remains inaccessible and the owner reports a failed backout. Produce a concise operations handoff.

**Self-check**

Capture region, transaction, task time, UOW identifier, file and data set, original command responses and recovery messages. A phase-two failure can shunt work and retain locks despite a normal response. Hold the drill while the owner resolves recovery. Require settled records and request evidence before resuming.

## 14. Give the release decision

Two SDSF steps passed and a teller screen shows 900.00. A colleague wants to compare the closing total with the JCL Module 17 proposal and sign off. Supply a release checklist and the expected difference.

**Self-check**

Verify the loaded BNKQ09 revision, route and both recoverable targets, PF6 baseline, first PF5, replay and all four resulting records. This transfer alone produces 900.00, 600.00 and 0.00 with Y. JCL Module 17 includes additional deposits and a withdrawal. Its reviewed proposal totals 1673.45. Keep each result with its own inputs and attach JES, terminal and owner evidence.
