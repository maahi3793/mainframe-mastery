# Db2 Module 11 · Locking, Isolation & Deadlocks

[Open the lesson](../../modules/module-11-locking.html) for the full SQL and physical-line explanations.

## Prepare and run

1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.
2. Use two independently connected sessions with autocommit off and private training tables. Run one labeled gate at a time using the lab’s schedule. Roll back both sessions before comparing the final baseline.
3. Record the actual outcome at each gate and compare the ordered baseline after both rollbacks.

### Module preparation

- Provision the shared banking fixture and approved private logged table spaces. Use independent connections with autocommit off.
- Read the paired A and B files together and agree on a short observation bound and cleanup route.
- Work only against fresh M11_ tables. Use the same training schema on both connections.

### Module run steps

- Use A1 once on each pair and commit the fixture copy before B starts.
- Execute only the marked action block in its specified session. Continue as the gate checklist directs.
- Save original diagnostics before running cleanup. After both units end, compare the ordered three-row baseline.

## Observe an uncommitted balance, then roll it back

Compare a committed read with an uncommitted read of the same private account while a second connection holds a pending adjustment.

[Session A](../../labs/module11/DB11L01_A.sql) · [Session B](../../labs/module11/DB11L01_B.sql) · [Expected evidence](expected-uncommitted-read.txt)

Expect 1000.00 at B1, a possible 1025.00 at B2, and the exact original three-row snapshot at B3. Preserve the actual observation if B2 differs.

### Before you run

- Use two independent, authorized connections to the same private training schema. Disable autocommit in both. Confirm they can hold a unit open and execute one marked action at a time.
- Match the private table names in both scripts and use fresh names for a repeat. Agree on a short observation bound and the site-approved way to stop only these training statements before starting.
- Never submit either file as a whole script. Use the A and B labels in the documented order and record the connection identity, time, result and boundary for each action.
- Run A1, B1, A2, B2, A3, B3, and B4 in that order. When B2 reaches the observation bound, release A with A3 and handle the B result or cancellation under the agreed training procedure.

### Inspect

- At B2, verify A2 has successfully updated exactly one row and has issued no commit. A 1025.00 result at B2 is exposure to a value that A then rolls back.
- Do not treat an uncommitted read as balance evidence. Use the B3 committed read for the result file.

## Separate a lock wait from a timeout

Request a conflicting update of account 10001 while A holds a change. Observe a wait with early release, or an installation timeout if authorized.

[Session A](../../labs/module11/DB11L02_A.sql) · [Session B](../../labs/module11/DB11L02_B.sql) · [Expected evidence](expected-wait.txt)

B2 can wait and succeed after A3, in which case B3 sees a pending 995.00, or it can return a timeout. A3 and B4 leave the original three balances for B5.

### Before you run

- Use two independent, authorized connections to the same private training schema. Disable autocommit in both. Confirm they can hold a unit open and execute one marked action at a time.
- Match the private table names in both scripts and use fresh names for a repeat. Agree on a short observation bound and the site-approved way to stop only these training statements before starting.
- Never submit either file as a whole script. Use the A and B labels in the documented order and record the connection identity, time, result and boundary for each action.
- Run A1, B1 and A2. Submit B2 separately so you can still operate A. The default route releases A when a wait is observed. Wait for a host timeout only when the training operator has approved that route and its time bound.
- After B2 returns retain its status. Run B3 only if B2 succeeded after A3. Run B4 on either route. Complete B5 and B6 after both A3 and B4.

### Inspect

- A single wait on a held lock is contention. It becomes a timeout only when the installation reports one.
- Record SQLCODE, SQLSTATE, reason and resource before any intervening SQL. A reason of 00C9008E is the common Db2 timeout identifier.
- Skip B3 after timeout or another non-success. End both units and use B5 to verify that neither adjustment survived.

## Recognize a two-resource lock cycle

Hold two independent private resources in different sessions, request them in opposite order, and verify a coherent committed snapshot after cleanup.

[Session A](../../labs/module11/DB11L03_A.sql) · [Session B](../../labs/module11/DB11L03_B.sql) · [Expected evidence](expected-deadlock.txt)

A detected cycle may return the deadlock reason 00C90088 to either participant. Site timing can produce a timeout instead. B4 always compares the original snapshot after both rollbacks.

### Before you run

- Use two independent, authorized connections to the same private training schema. Disable autocommit in both. Confirm they can hold a unit open and execute one marked action at a time.
- Match the private table names in both scripts and use fresh names for a repeat. Agree on a short observation bound and the site-approved way to stop only these training statements before starting.
- Never submit either file as a whole script. Use the A and B labels in the documented order and record the connection identity, time, result and boundary for each action.
- Verify that the two private tables use independently lockable table spaces approved for the lab. If the first updates cannot both succeed with their units open, stop and roll back. Do not change subsystem or table space settings to force the example.
- After A1, run A2 and then B1. Submit A3 separately. While A3 is still pending, submit B2. As each pending statement returns, capture the outcome then run A4 or B3 in that session. If the bound expires, use the agreed cancellation and cleanup route. Run B4 and B5 only after both write units have ended.

### Inspect

- A3 holds the left resource and requests the right. B2 holds the right resource and requests the left.
- Capture actual reason and resource. With 00C90088, identify the observed victim from the returned evidence. A timeout or early release does not prove a cycle was detected.
- Both application units must be clean before B4. Compare all three balances, including the untouched 30003, and confirm the two setup sources produced disjoint key ranges.

## Notes and boundaries

- Expected files include a deterministic terminal snapshot and conditional observations. Record observed and expected values independently.
- Use the organization’s training cleanup rules for the private tables after completing the exercise.
- Local serialized replay checks the seed and rollback outcomes. Only the native Db2 sessions can establish their isolation behavior, timing or returned diagnostics.
- The two-session experiment requires connections that permit private units to stay open. Variations can legitimately terminate with waits, cancellation or timeout before the planned observation.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

This lesson uses the original opening accounts to isolate concurrency behavior from the batch’s four accepted and eight rejected outcomes. The shared COBOL and JCL datasets support independent verification. The next module uses that discipline to establish a durable restart position and protect a committed posting from replay.

[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Technical references

- Unit boundaries and the lifetime of locks protecting pending data. [IBM Db2 13 for z/OS · Unit of work](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recovery-unit-work)
- Isolation levels, timeouts, lock size and scope, escalation and related Db2 controls. [IBM Db2 13 for z/OS · Concurrency and locking controls](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=concurrency-controls-locking)
- Statement-level WITH RR, RS, CS and UR syntax and constraints. [IBM Db2 13 for z/OS · Isolation clause](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statement-isolation-clause)
- Automatic current-unit rollback and interpretation of the reason code. [IBM Db2 13 for z/OS · SQLCODE -911](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-911)
- Statement failure without automatic rollback, cursor behavior and diagnostics. [IBM Db2 13 for z/OS · SQLCODE -913](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-913)
- Db2 deadlock diagnostics. [IBM Db2 13 for z/OS · Reason 00C90088](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-00c90088)
- Db2 installation lock-timeout diagnostics. [IBM Db2 13 for z/OS · Reason 00C9008E](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-00c9008e)
- Full rollback and restrictions on the backing out of changes. [IBM Db2 13 for z/OS · ROLLBACK statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-rollback)
- Currently committed scope and read behavior during concurrent insert and delete. [IBM Db2 13 for z/OS · CONCURRENTACCESSRESOLUTION](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=services-concurrentaccessresolution)
- LOCKSIZE and LOCKMAX options and escalation behavior. [IBM Db2 13 for z/OS · ALTER TABLESPACE statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-alter-tablespace)
- Statistics and accounting evidence for waits, deadlocks and timeouts. [IBM Db2 13 for z/OS · Monitoring concurrency and locks](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=performance-monitoring-concurrency-locks)
- Holder and member evidence and Db2 messages for data sharing. [IBM Db2 13 for z/OS · Timeouts and deadlocks in a data sharing environment](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=diagnosis-timeouts-deadlocks-in-data-sharing-environment)
