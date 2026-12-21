# Db2 Module 12 · Checkpoints, Restart & Rerun Safety

Attempt each exercise before reading its self-check.

## 1. Define an immutable input identity

List the identities you would record before assigning HELD001. Explain whether the JCL clean file can reuse it because the proposals match.

**Self-check**

Record the exact held file generation or training fixture version, its twelve positions, the outcome snapshot, and the batch registration. Give the clean file its own identity because the input population differs, even though its four accepted effects produce the same final proposal.

## 2. Keep duplicate business IDs distinct

Query the original transaction fixture for ID 00000008 in source order and identify the durable keys Lab 3 records.

**Self-check**

There are two rows, at original positions 8 and 9. The applicable keys are (HELD001, 8) and (HELD001, 9). Both carry a rejected outcome. Deduplicating only by TXN_ID would lose one delivered row and break input reconciliation.

## 3. Trace the first successful work unit

Walk Lab 1 after its setup COMMIT. State the write counts, expected source fields and final durable marker.

**Self-check**

The marker begins at 0. The next input is line 1, transaction 00000003, accepted transfer T for 200.00. The journal INSERT and marker UPDATE each affect one row. The resulting evidence joins the held journal and marker at position 1 after the commit.

## 4. Stop on an unexpected affected count

The journal write in Lab 1 affects one row, but the guarded marker update affects zero. State the next action and three facts to gather.

**Self-check**

Capture the Db2 statement diagnostics and actual affected count, roll back the pending unit, and inspect the current batch and marker, the exact journal key and payload, and your target schema and subsystem. The expected one-row transition failed its gate. The one affected insert alone cannot justify a commit.

## 5. Predict the failure windows of separate commits

Sketch what can go wrong if journal evidence is committed before progress, then sketch what can go wrong if progress is committed first.

**Self-check**

If the journal write is durable while the marker stays behind, the next reader can try to process the handled row again. If the marker leads the journal, restart can skip work that was never made durable. One commit for the work and marker avoids both gaps within this Db2 unit.

## 6. Reconstruct state after full rollback

Walk Lab 2 just after its full rollback. Name the marker, journal population and contents of the upcoming probe.

**Self-check**

The earlier committed marker stays 1, and the journal contains only source line 1. The provisional journal row for line 2 and its marker update are both backed out. The inserted probe records HELD001, marker 1 and zero line-two rows before the retry.

## 7. Write the correct resume predicate

For a report ordered by arrival position, propose the restart condition when durable progress is 1. Explain why using greater-than-or-equal is risky.

**Self-check**

Use SOURCE_LINE > 1 with ORDER BY SOURCE_LINE to resume an ordered stream, or an exact next-position predicate for the known contiguous one-row example. Using >= selects already handled source line 1 again. Preserve the same batch identity and stage order across attempts.

## 8. Separate JCL step restart from data progress

A job failed after committing line 1. The operator plans to restart at its COBOL step with the same plan. Identify two further checks before handling records.

**Self-check**

Confirm that the restarted step has the approved original input and any required recreated job-local datasets. Reconnect to the intended subsystem and read that batch's durable marker and matching journal row. A JCL step entry point needs application evidence to prove which source item comes next.

## 9. Detect changed payload at an existing key

Suppose a revised held file moves the two original duplicate-ID records or modifies the raw amount on one previously received line. Explain what to look for using the lesson's comparison query.

**Self-check**

Matching batch and line alone would skip the changed receipt. Compare RAW_RECORD, original disposition and coverage against the retained snapshot. A same-position difference remains visible even if TXN_ID matches. Stop to reconcile identity and preserve the original version before authorizing any distinct corrective work.

## 10. Show why a replay is a no-change transaction

Record the expected first pass and replay counts for the two guarded writes in Lab 3. List the conditions that make zero expected on replay.

**Self-check**

The first unit inserts 12 receipts and updates one marker. The repeat inserts zero and updates zero. The committed marker is 12, all 12 distinct physical keys remain durable, their raw content and outcomes match the same verified input, and one worker owns the execution. A duplicate diagnostic or input conflict must be investigated.

## 11. Prove progress includes rejected rows

If an implementer marks the full batch handled as soon as four accepted rows are written, explain which evidence is missing and how the supplied lab catches it.

**Self-check**

The eight rejected occurrences still require durable dispositions. Lab 3 needs 12 receipts whose unique source positions span 1 to 12 before progress can reach 12. Four accepted receipts cannot pass that coverage check. The final report also requires 12 = 4 + 8 and keeps the original held result.

## 12. Reconcile the effect of the accepted transfer

Calculate all three proposed balances and the closing total. Identify what would be wrong if both transfer legs were debits.

**Self-check**

For 10001 use 1000.00 minus 200.00 plus 100.00 = 900.00. For 20002 use 500.00 plus 200.00 minus 50.00 = 650.00. For 30003 use 0.00 plus 123.45 = 123.45. Total is 1673.45. Two debits would subtract a net 400.00 from the portfolio instead of canceling internally and leave 20002 at 250.00.

## 13. Resolve an ambiguous client outcome

The connection disappears immediately after sending the line-2 COMMIT. Compare the next actions for marker 1 with no line-two journal and marker 2 with the correct line-two journal.

**Self-check**

First establish a committed read in the same verified target. Marker 1 with no line-two journal allows source 2 to be retried after confirming input identity. Marker 2 with the correct entry proves progress through line 2, so reopen beyond it. A marker/receipt mismatch or unresolved state requires investigation before continuing.

## 14. Plan restart evidence for a file report

The proposed account file is written outside the Db2 unit and the job fails after duplicating its append. Outline what evidence or design would stop the same publication from being accepted twice.

**Self-check**

Uncontrolled file appends have separate durability. Use the input and result identity, an identifiable publication record, and committed receipt evidence to verify or regenerate the correct output. Reconcile the published artifact to the journal and verify the receiver's result on retry. The Db2 marker and unique journal cover only the effects committed in Db2.
