# Db2 Module 11 · Locking, Isolation & Deadlocks

Attempt each exercise before reading its self-check.

## 1. Set up a trustworthy pair of sessions

Create a setup checklist for two learners running Lab 1. Include where the fixture lives, how to check the connection identities, what A1 commits, and where the transaction settings are checked.

**Self-check**

Both connections use the same authorized training subsystem and private schema but keep independent units. Turn off autocommit before A1. A1 commits the M11_ copy so B can see it. Read and save the original balance before A starts the pending adjustment.

## 2. Predict the pending and committed balances

Walk Lab 1 through B1, A2, B2, A3 and B3. Give the expected value for 10001 at B1 and B3, the possible UR value at B2 and the evidence needed to classify that value.

**Self-check**

B1 and B3 show 1000.00. With A2 active and uncommitted, B2 can show 1025.00. Confirm the same row and schema, the explicit WITH UR, the A2 success and no intervening commit. After A3 confirm B3 returns 1000.00, 500.00 and 0.00.

## 3. Find an unintended commit

Assume B2 reads 1025.00 and B3 still reads 1025.00 after A3. One actor claims that UR broke rollback. Describe what to verify first and what to do before another lab run.

**Self-check**

Check the actual A transaction boundary and client autocommit, whether A2 and A3 used the same live connection, and whether both readers resolved the same intended table. If A2 committed, A3 cannot undo that prior unit. Use fresh approved practice names and seed the original fixture again.

## 4. Pick observations for three business questions

Select a starting isolation approach for sampling an in-flight value in class, checking a committed balance after cleanup, and repeating a complete reconciliation population within a unit. Explain the trade-offs.

**Self-check**

Use UR for the labeled in-flight sample, CS for a committed read of the settled fixture, and consider RR for a population that must repeat within one unit. Read and access footprint can grow under RR. The application still needs a stable input identity and control totals.

## 5. Explain the difference between RS and RR

A reviewer reads the qualifying accounts twice while another unit adds a new qualifying account. Explain what may change under RS and why RR is sometimes chosen. Keep the result predicate unchanged.

**Self-check**

RS protects the existing qualifying rows against update or deletion while the unit remains active. A new qualifying row may appear. RR protects repeatability of the result and may hold more locks because it also protects accessed rows outside the qualified set.

## 6. Predict Lab 2 after early release

A2 has a pending 1025.00 and B2 is waiting. A3 successfully rolls back. Assume B2 then succeeds and B4 rolls back. Write the B3 value and all three B5 values.

**Self-check**

B2 subtracts 5.00 after A restores the original 1000.00. B3 inside B’s unit reads 995.00. After B4 all balances are 10001 at 1000.00, 20002 at 500.00 and 30003 at 0.00.

## 7. Classify two returned reasons

Two separate runs report reason 00C9008E and reason 00C90088. State the classification and the other diagnostic fields you would save alongside each.

**Self-check**

00C9008E is a common Db2 lock-timeout reason. 00C90088 is a common Db2 deadlock reason. Save the SQLCODE, SQLSTATE, resource type and resource name, session identities, timing and the sequence of hold, request and release.

## 8. Decide the next boundary for -911 and -913

A batch posts a first change and receives -911 on its second SQL statement. Another test returns -913. Explain how far each current unit may have progressed and choose a cleanup action in training.

**Self-check**

For -911 Db2 rolled back the current unit to its previous commit. For -913 the failing statement did not complete, and earlier work can remain pending. Save the original status in both tests, roll back any remaining pending training work and verify the settled state before replay.

## 9. Draw the deadlock graph by hand

Using the Lab 3 timetable, give the resource A holds, the resource B holds, and which numbered requests add the two edges. State whether one can predict the victim from this graph.

**Self-check**

A2 holds the left resource and B1 the right. A3 requests right, creating A waits for B. B2 requests left, creating B waits for A. The cycle describes mutual dependency. Identify the actual victim from the response and retained diagnostics.

## 10. Handle an initial wait before both edges

In Lab 3, B1 waits before A submits A3. Explain what this proves, what to do next and which environment facts deserve inspection.

**Self-check**

There is contention during an initial acquisition. Stop the planned cycle and end the private units when safe. Verify disjoint object placement, real connection identities, resource scope and any other holder. The timing trace has only the first wait and does not establish a cycle.

## 11. Explain the risk of skipped locked rows

A colleague proposes SKIP LOCKED DATA for a report that must account for every row of the held banking batch. Explain the evidence the report can lose and suggest a more suitable starting control.

**Self-check**

A skip can omit an input that was locked when the statement ran. A complete report checks the expected stable population and independently reconciles the 12 inputs, 4 accepted and 8 rejected. Use a read strategy that satisfies that coverage and surface any incompleteness.

## 12. Review a tempting extra COMMIT

A team proposes committing after the debit of each transfer, then starting a second unit for the credit, hoping to reduce waits. Describe a failure between the two and how to reduce contention while keeping the transfer consistent.

**Self-check**

The debit can survive while the credit never happens. Acquire shared resources in a documented consistent order, keep unrelated work outside the unit, and keep the atomic posting and recovery evidence together. Verify restart before changing the interval.

## 13. Spot a misleading total

After cleanup, a check returns the expected portfolio total of 1500.00, but account 10001 reads 1025.00 and account 20002 reads 475.00. Is the lab clean? Give the expected per-account result and first evidence to review.

**Self-check**

The unchanged total masks two wrong accounts. Verify exactly 10001 at 1000.00, 20002 at 500.00 and 30003 at 0.00. Review which training unit changed each key and whether a commit or missing rollback preserved the changes.

## 14. Create the incident handoff

Draft five lines of a handoff for a Lab 3 run that timed out before a cycle was detected. Include the data cleanup condition and identify what an independent DBA could use.

**Self-check**

Identify the test, collection time, subsystem, schema and both connection IDs. Give A2 and B1 outcomes and A3/B2 order. Record the actual code, state, 00C9008E reason if returned and resource. State both cleanup actions and attach the exact final baseline. The timeout result does not establish a detected deadlock.
