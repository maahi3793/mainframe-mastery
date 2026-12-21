# Db2 Module 05 · Data Changes & Transactions

Attempt each exercise before reading its self-check.

## 1. Separate fixture sources from write targets

List the SQL objects read by each lab and the objects that can change. State what a row represents for the shared transaction table, the private review queue, a balance copy and the log.

**Self-check**

The shared BANK_ACCOUNT, BANK_TXN and BANK_OUTCOME objects supply read-only inputs. Writes go to M05_QUEUE, M05_ROLL_BAL, M05_XFER_BAL or M05_XFER_LOG. BANK_TXN and M05_QUEUE each use one row per physical line in this batch within their respective populations. Balance copies use one row per account, and the private log uses one row per replayed source line.

## 2. Preview the four-row insert

Run or write the SELECT half of the queue INSERT alone. Add a deterministic sort and record the original keys, expected initial review state, and original reason for the task with an invalid destination.

**Self-check**

Use ORDER BY T.SOURCE_LINE on the standalone preview. The keys are 5, 8, 9 and 12 and the new app state for all four is OPEN. Source line 5 retains the reason DESTINATION ACCOUNT NOT FOUND. The INSERT column list maps SOURCE_LINE, TXN_ID, REVIEW_STATE and REASON to the four expressions in that order.

## 3. Target one physical occurrence of a duplicate

Before the queue changes, compare a preview using TXN_ID = 00000008 as an eight-character SQL string with a preview using SOURCE_LINE = 8 and REVIEW_STATE = OPEN. Predict how many rows an UPDATE with each filter would touch.

**Self-check**

Use quoted character literals for the values. The first condition qualifies both lines 8 and 9. The second qualifies line 8 only when it is still OPEN. The intended change updates one row and leaves the other occurrence untouched.

## 4. Count the effect and prove the exact queue removal

After Lab 1, compare the write counts with the surviving rows. Explain how you would catch a run that deleted source line 9 instead of line 5 even if the final row count matched.

**Self-check**

Expect four inserts, one update and one delete, followed by rows 8, 9 and 12 in that order. Line 8 is REVIEWED, while 9 and 12 are OPEN. The wrong delete could leave 5, 8 and 12, which also has three rows. The ordered keys and states expose that mismatch.

## 5. Distinguish changing a task from changing the outcome

After removing line 5 from M05_QUEUE, use a read-only lookup to explain where its destination and original disposition are still visible. Which objects would you consult to explain the rejection?

**Self-check**

Find SOURCE_LINE = 5 in BANK_TXN and BANK_OUTCOME and join by SOURCE_LINE. The input destination is 99999, status is R, and reason is DESTINATION ACCOUNT NOT FOUND. Deleting a private queue task does not remove the original source line or change its outcome.

## 6. Draw setup and trial as separate units

For Lab 2, mark the statements that belong to the baseline and to the trial. Identify both values that change provisionally and explain what happens if the baseline COMMIT is omitted.

**Self-check**

CREATE and INSERT establish the original copy and belong before the first COMMIT. UPDATE temporarily raises 10001 to 1100.00, and DELETE temporarily removes 30003. Both trial statements belong before the full ROLLBACK. With no first COMMIT, Db2 can also back out the uncommitted table definition and baseline rows.

## 7. Diagnose changes that survive ROLLBACK

Your expected rollback read has only two rows and account 10001 is 1100.00. Identify which lab changes survived, then list two evidence points to distinguish autocommit from a connection mistake.

**Self-check**

Both the trial update and the trial delete survived the intended backout. Check the client commit setting and history for implicit or explicit commits after those writes. Check that both DML statements and ROLLBACK used the same connection, location, and schema. Reconcile keyed results against the committed baseline before any retry.

## 8. Predict a savepoint outcome

On paper, place a savepoint after the Lab 2 trial UPDATE but before its DELETE. Predict the result of ROLLBACK TO SAVEPOINT followed by a read in that same session. Then predict the result of a full ROLLBACK taken before any new commit.

**Self-check**

The partial rollback restores 30003 to the private result while leaving the 1100.00 adjustment pending. Full rollback still backs out that earlier pending adjustment and restores 10001 to 1000.00. The original committed baseline remains the starting point.

## 9. Respond to a one-row transfer

For a fresh Lab 3 rehearsal, assume the destination no longer has its expected 500.00 balance and the origin remains eligible. Stop after the UPDATE. What does the affected count tell you and what comes next?

**Self-check**

Only the origin guard qualifies, so expect one direct update. Run a full rollback of the pending unit and investigate the destination prior value. Do not insert the evidence row or commit a debit without its paired credit.

## 10. Handle an evidence insert that qualifies zero rows

Assume both balance changes qualify, but the staged input used by the evidence INSERT does not match the original accepted line 1. What is the correct next boundary, and which input facts would you inspect?

**Self-check**

The evidence gate expects one row. A zero result calls for ROLLBACK of the pending unit, including both provisional balance changes. Verify original SOURCE_LINE 1 alongside outcome A, operation T, amount 200.00, origin 10001, and destination 20002. Check the active schema and fixture before repeating.

## 11. Reconcile the transfer-only outcome

Calculate each private balance after Lab 3 and prove the transfer conserved the total. Which account carries the linked evidence in the final report? Why does the COBOL proposal close at a different total?

**Self-check**

10001 is 800.00, 20002 is 700.00, and 30003 remains 0.00. The three sum to 1500.00. The left join displays source line 1 and amount 200.00 on the origin row. The COBOL held proposal also includes the accepted 223.45 in deposits and 50.00 in withdrawals, for 1673.45.

## 12. Interpret an unknown commit outcome

The transfer client disconnects after sending COMMIT and before showing its result. Write the checks you would perform on the same training tables before making a retry decision.

**Self-check**

Preserve the original source identity and execution time. In a confirmed connection to the same subsystem and schema, read the two keyed balances and source line 1 evidence. A confirmed 800.00, 700.00 and one matching log row shows the expected committed state in this private run. If the baseline persists without the log, reconcile the diagnostic evidence before retrying. Mixed state needs an investigation.

## 13. Design a key that can survive a second batch

M05_XFER_LOG allows one row per SOURCE_LINE. Explain why it works here and propose a key for tracking two different input batches that both have a source line 1. Distinguish that from a business rule about transaction IDs.

**Self-check**

The rehearsal uses one fixture and one accepted transfer. For multiple batches, a composite key such as BATCH_ID with SOURCE_LINE keeps source identity unique. A separate business duplicate policy can validate transaction IDs without losing distinct input records. The fixture already demonstrates why TXN_ID alone cannot identify every raw source row.

## 14. Assemble a complete run receipt

Outline what you would hand to another learner to demonstrate an actual Lab 3 run from setup through its final SELECT. Include the stage where you would decide to back out a mismatch.

**Self-check**

Include training connection and schema, source and SQL versions, starting balance rows, observed baseline commit, the two affected balance rows, one inserted evidence row, final COMMIT result and ordered account/evidence result. At any unexpected count or SQL error before the second commit, issue and record ROLLBACK and inspect both balances and the log again. Keep expected data distinct from captured output.
