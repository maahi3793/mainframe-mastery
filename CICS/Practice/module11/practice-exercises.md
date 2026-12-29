# CICS Module 11 · Temporary and Transient Data Queues

Attempt each exercise before reading its self-check.

## 1. Predict the second visit

A supervisor opens Alan twice. A reviewer requests two distinct pending reviews. Choose the API for each and name what the second call should return after the controlled initial load.

**Self-check**

BV11 issues READQ TS with ITEM 2 and shows 20002 again. Two BR11 calls issue separate READQ TD commands. The first returns sequence 01, then the next returns 02. The supervisor needs a repeatable selection, while the reviewer needs progress through the work.

## 2. Reconstruct the second image

Take 20002, Alan Turing and 500.00. Count the blanks, stored cents and complete TS item length. Show what the receiver must reset before its next read.

**Self-check**

Five key bytes plus eleven name bytes and nine padding spaces make 25. Multiplying 500.00 by 100 yields 50000, padded to 000050000. The raw record is 20002Alan Turing         000050000. Set WS-LEN to 34 again before the next READQ. No decimal character occupies the file.

## 3. Measure capacity before approval

A teller selection can hold 80 FB 34 rows. Estimate payload across 250 simultaneous selections and explain why this alone cannot establish a safe region limit.

**Self-check**

80 times 34 equals 2720 data bytes. Multiplying by 250 gives 680000 payload bytes, about 664 KiB. Queue control structures, storage granularity, retained old sessions, other transactions and burst growth need additional capacity. Measure actual high-water usage and reserve headroom with the owner.

## 4. Diagnose an interrupted seed

BQ11 fails its BQACCT key check on account 30003 after two good appends. A second BQ11 starts. Predict its first service response and a safe repair sequence.

**Self-check**

Item one exists and READQ TS returns NORMAL. The program refuses to append with QUEUE EXISTS - CHECK OWNER. MAIN leaves the earlier copies possible after task failure. Freeze this private list, compare the two accepted items with the seed and fix the wrong file mapping or row. Have the owner approve removal of that list before seeding once again.

## 5. Separate a missing item from a missing queue

Run BE11 after a successful seed. Then remove the private list with BK11 and run BV11. What two command outcomes explain the screens?

**Self-check**

BE11 gets ITEMERR on item four and displays ITEM OUT OF RANGE. The name still existed when the item request failed. BK11 removes the whole queue. BV11 then receives QIDERR and displays LIST ABSENT. Check routing before concluding a missing queue was intentionally deleted.

## 6. Find the cause of a fourth row

A change removed ITEM and REWRITE from the TS update command. The post-change BV11 still shows Alan Turing. Predict the count and identify the correct repair.

**Self-check**

An ordinary WRITEQ appends a fourth item. The second record retains the original name and its raw cents. Validate position two under exclusive ownership and restore the paired ITEM and REWRITE operands. Rerun using a fresh private baseline, verify three items, then compare BQ07 independently.

## 7. Track an apparently vanished selection

A customer sees a created list in region A, but a second task receives QIDERR in region B. Give three concrete checks before anyone starts loading again.

**Self-check**

Compare the exact eight-byte name including padding on the two requests. Inspect the serving regions and effective matching TS models for routing and pool differences. Check A for the original queue, its owner and lifecycle evidence. A second list in B can create two diverging snapshots. Agree on affinity or a shared route before resuming.

## 8. Read the producer’s bytes

Parse 0110001000100000 and 0220002000050000 by position. Reconcile the amounts, then say what would be missing if the two tickets were called a complete ledger.

**Self-check**

Rows 01 and 02 identify 10001 and 20002. Their 000100000 and 000050000 fields give 1000.00 and 500.00, or 1500.00 together. Ada contributes zero but her record remains essential. A total cannot prove the presence of every key, and these are inquiry images without posting references or journal outcomes.

## 9. Challenge a duplicate load

The operator accidentally ran BW11 twice on an empty BD11. Supply the next four successful BR11 sequence values, the fifth result and a prevention strategy.

**Self-check**

The sequence is 01, 02, 01, 02, then QZERO. FIFO preserved both attempts. Disable further producer entry during proof and reconcile the task IDs. A durable unique event key and a receiver-side accepted-event check provide repeat protection in a real application.

## 10. Distinguish idle from busy

Compare a BR11 result of QZERO with a QBUSY returned using NOSUSPEND. Describe the incident evidence that would change your next action.

**Self-check**

In this isolated, idle test QZERO is an ordinary empty observation. QBUSY means a conflicting task can prevent the read. Record the destination, action, response, region and task, then consult the owner for a holder and pending work. Another request is appropriate only after the conflict is resolved or the approved bounded retry policy permits it.

## 11. Explain a falling depth

SDSF shows a clean compile and the writer acknowledges two records. The owner sees zero before your BR11. Give two credible explanations and a controlled retest.

**Self-check**

Check the active region and effective destination because a remote or indirect route may point elsewhere. Check for ATI or another polling consumer using task history. Reserve a new isolated destination with trigger zero and a single operator. Observe zero, then two, then one, then zero in distinct completed tasks.

## 12. Predict the recovery trace

Write the expected BC11 depth after BX11, BY11, BZ11 and BZ11. Describe how the result changes if BC11 accidentally uses nonrecoverable storage.

**Self-check**

With LOGICAL recovery and verified completion expect 1, 1, 0 and 0. Both successful reads carry 0330003000000000 and the last read gets QZERO. In a nonrecoverable rehearsal the dequeue is already effective before the requested backout, so the expected depths become 1, 0, 0 and 0. Check configuration before accepting the drill.

## 13. Handle a missing confirmation

The consumer logged a successful syncpoint and then Q1SN. A caller asks for another write to replace the missing screen. Decide what to investigate first.

**Self-check**

The completed syncpoint precedes terminal output. Identify the ticket, region, task and UOW, then check independent destination and downstream evidence. The consumer can finish its work and lose only the reply. A new producer task would create a second ticket. Reconcile the original outcome before a controlled replay decision.

## 14. Design the night-shift handover

Describe a five-line handover for a learner who expects the rollback task to restore Ada’s ticket. Explain how you would keep a sensitive customer payload out of the note.

**Self-check**

Line 1 identifies the isolated region, BC11 and its LOGICAL setting. Line 2 records the single producer task and a safe correlation reference. Line 3 records the control length, read and rollback response with recovery evidence. Line 4 identifies the fresh successful consumer and commit. Line 5 records the empty probe, any unresolved work and named owner. For real data use a permitted opaque reference, with protected source evidence retained in the controlled region.
