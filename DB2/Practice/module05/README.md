# Db2 Module 05 · Data Changes & Transactions

[Open the lesson](../../modules/module-05-transactions.html) for the full SQL and physical-line explanations.

## Prepare and run

1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.
2. Run in a single manual-commit session using fresh private M05_ tables. Follow the lab’s affected-row checks before issuing COMMIT or ROLLBACK, then compare the last SELECT.
3. Inspect tool status and compare result columns, row order, amounts and nulls with the corresponding file.

### Module preparation

- Load the same shared banking fixture used in Modules 01–03. Verify three original accounts, twelve staged transactions and their original outcomes.
- Choose an approved training schema with the named M05 targets absent. Use an authorized connection with manual transaction control and a way to inspect affected counts.
- Keep one connection per lab. Execute through each named checkpoint, then decide which statement runs next.

### Module run steps

- Review the current schema, expected qualification and client commit mode before creating any practice table.
- Execute the statements in order one at a time. Confirm each count before continuing to the next data change or boundary.
- Send COMMIT only for the completed work that passed its checks. At a mismatch or SQL error, roll back pending work and record the evidence.
- Compare the final SELECT with the expected result file and record the actual SQL and commit or rollback results separately.

## Change one private review task at a time

Copy four original rejected records into a private review queue, mark one occurrence of a duplicate ID as reviewed, remove a closed queue task, and commit the changes.

[SQL source](../../labs/module05/DB05L01_QUEUE.sql) · [Expected table](expected-queue.txt)

Expect three queue rows in source-line order. Line 5 is absent, line 8 is REVIEWED, and lines 9 and 12 are OPEN. The raw stage and COBOL outcomes are unaffected.

### Before you run

- Use the private schema holding the shared fixture with a new M05_QUEUE table name. Run each statement in one manual-commit session. For a repeat, start in a fresh training schema provisioned with the same fixture.
- Run the INSERT source as a read-only SELECT first if practicing the preflight. It should find source lines 5, 8, 9 and 12. Preview the intended update and delete by both source line and original OPEN state.
- Execute one statement at a time in the same manual-commit session, including COMMIT and ROLLBACK. Check each affected count before running the next statement.

### Inspect

- Inspect the activity for 4 inserted, 1 updated and 1 deleted. Issue ROLLBACK immediately and investigate if a statement errors or any count differs. Proceed to COMMIT after confirming the three counts.
- Both rows with ID 00000008 survive, but their review states differ. Use SOURCE_LINE to prove exactly which one changed.
- The absence of line 5 applies to the private queue only. It remains a rejected source record in the shared tables.

## Restore the committed baseline after a rehearsal

Commit a copy of the three opening balances, rehearse a provisional update and removal in one unit of work, then roll back both before reading the baseline again.

[SQL source](../../labs/module05/DB05L02_ROLLBACK.sql) · [Expected table](expected-rollback.txt)

Expect the original three private opening balances after ROLLBACK. Account 10001 is again 1000.00 and account 30003 is present with 0.00.

### Before you run

- Choose a fresh private M05_ROLL_BAL name in the approved training schema with the banking fixture. Use one connection in manual-commit mode through the baseline commit, trial changes and rollback.
- The first COMMIT belongs to setup. Verify 3 inserted opening balances before it. The next two changes belong to a new unit of work and must remain pending until ROLLBACK.
- Execute one statement at a time in the same manual-commit session, including COMMIT and ROLLBACK. Check each affected count before running the next statement.

### Inspect

- Expect affected row counts of 1 for the provisional +100.00 adjustment and 1 for the provisional removal. Count diagnostics describe qualification and do not establish a final disposition.
- An optional same-session read before rollback would show 10001 at 1100.00 and leave only two rows. Stop and roll back if you encounter a statement error.
- After rollback the balance is 1000.00 and the removed row exists again. If either provisional value survives, inspect the client commit mode, connection identity and command history.

## Keep both sides of a training transfer together

Rehearse original source line 1 in isolation with opening balances, commit both balance changes with a private evidence row, and reconcile the result.

[SQL source](../../labs/module05/DB05L03_TRANSFER.sql) · [Expected table](expected-transfer.txt)

Three balances remain. The origin ends at 800.00, destination at 700.00 and the third account at 0.00. The original source line 1 and amount 200.00 appear on the origin evidence row. The three balances still total 1500.00.

### Before you run

- Use new M05_XFER_BAL and M05_XFER_LOG tables in your approved schema and keep the same manual-commit session. Verify that the shared source line 1 is an A-status T from 10001 to 20002 for 200.00.
- After confirming the three opening rows and committing setup, execute the guarded UPDATE through its semicolon. Advance only if Db2 reports two qualifying rows. On zero, one, or any SQL error, roll back the unit and stop.
- Execute the evidence INSERT separately and expect one inserted row. Verify both balances and the evidence row in the same session if comparing before commit. Execute the second COMMIT only after these checks match.
- Execute one statement at a time in the same manual-commit session, including COMMIT and ROLLBACK. Check each affected count before running the next statement.

### Inspect

- The debit and credit use the same 200.00 amount. The total balance stays 1500.00. The evidence key is source line 1 for the one-batch fixture.
- If you only debit or receive an unexpected count, a full rollback must also undo any uncommitted evidence row. The SQL file relies on the operator gates described above. Run the statements through those gates instead of sending an unattended script.
- This exercise isolates a transfer from the held proposal. The COBOL proposal for the entire fixture also reflects deposits and withdrawals. Its different total must be reconciled against that wider set of outcomes.

## Notes and boundaries

- The supplied expected results model the successful paths and the planned rollback in a private manual-commit training session.
- Execute each statement through the described gates. Automatic transaction control, live bank tables and an externally coordinated unit of work require their own environment-specific procedures.
- The transfer replays one accepted source line in isolation. The mixed original COBOL/JCL proposal contains eight rejects and remains a held case.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The shared fixture preserves all twelve original COBOL Module 15 inputs and their accepted and rejected outcomes. This module reuses four of those rejects for a private work queue and replays source line 1 in isolation, using the same three opening balances. JCL Module 17 runs the original held proposal, whose $1673.45 total also includes accepted deposits and withdrawals.

[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Technical references

- Column lists, VALUES, and inserting the rows produced by a fullselect. [IBM Db2 13 for z/OS · INSERT statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-insert)
- Searched updates and qualification of the target rows. [IBM Db2 13 for z/OS · UPDATE statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-update)
- Searched deletes, including how the search condition controls target scope. [IBM Db2 13 for z/OS · DELETE statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-delete)
- A transaction boundary creates a point of consistency in Db2. [IBM Db2 13 for z/OS · Units of recovery and points of consistency](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=made-units-recovery-points-consistency)
- The scope of a commit and effects on the unit of recovery. [IBM Db2 13 for z/OS · COMMIT statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-commit)
- Full rollback and rollback to a named savepoint. [IBM Db2 13 for z/OS · ROLLBACK statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-rollback)
- Named markers within a unit of recovery and cursor and lock qualifications. [IBM Db2 13 for z/OS · SAVEPOINT statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-savepoint)
- The source and meaning of ROW_COUNT for data-change statements. [IBM Db2 13 for z/OS · GET DIAGNOSTICS statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-get-diagnostics)
- Input line widths and the SPUFI AUTOCOMMIT and DEFER controls. [IBM Db2 13 for z/OS · The SPUFI panel](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=spufi-panel)
- The differences between autocommit and manual transaction control in a client. [IBM Db2 13 for z/OS · Commit and rollback in Db2 ODBC](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=odbc-commit-rollback-in-db2)
- Consistency and lock management at transaction boundaries. [IBM Db2 13 for z/OS · Locking, commit, and rollback](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recovery-locking-commit-rollback)
- Matched and unmatched branches and source-to-target row restrictions. [IBM Db2 13 for z/OS · MERGE statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-merge)
