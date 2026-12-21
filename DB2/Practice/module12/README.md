# Db2 Module 12 · Checkpoints, Restart & Rerun Safety

[Open the lesson](../../modules/module-12-checkpoints.html) for the full SQL and physical-line explanations.

## Prepare and run

1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.
2. Run in a single manual-commit session using fresh private M12_ tables. Follow the lab’s affected-row checks before issuing COMMIT or ROLLBACK, then compare the last SELECT.
3. Inspect tool status and compare result columns, row order, amounts and nulls with the corresponding file.

### Module preparation

- Use the original held fixture with three accounts, twelve transaction occurrences, four accepted outcomes and eight rejects.
- Use an approved training schema with read-only access to BANK_ACCOUNT, BANK_TXN and BANK_OUTCOME and newly provisioned M12 targets.
- Select manual commit and one training worker. Use a client that exposes statement diagnostics and affected rows.

### Module run steps

- Establish the private working schema and verify the shared input population and immutable fixture identity.
- Run one statement at a time and record affected-row gates. On unexpected evidence roll back and stop before the next COMMIT.
- Look up the durable checkpoint and specific journal records after the planned boundaries. Obtain a fresh committed read when resolving a lost connection response.
- Before Lab 3's deliberate replay, run the same-key content comparison in the lesson and verify the original input version and complete coverage.
- Compare the exact output file and record the approved Db2 target diagnostics and run identity separately.

## Commit an accepted journal entry and its checkpoint together

Start the held fixture at zero, verify the first accepted transfer, and make its private journal row and progress marker durable in one unit.

[SQL source](../../labs/module12/DB12L01_CHECKPOINT.sql) · [Expected table](expected-checkpoint.txt)

Expect one durable journal row for source line 1 and transaction 00000003. The transfer amount is 200.00 and the checkpoint is 1.

### Before you run

- Use a fresh authorized schema with the read-only BANK fixture, private M12_A tables, and one manual-commit connection.
- Bind HELD001 to the original held 12-row input. Preview line 1 and verify T and accepted status before starting.
- Run one statement at a time. Execute the next statement only after checking the result or affected count.

### Inspect

- Initialization inserts one mark. After the first COMMIT the journal is empty and LAST_LINE is 0.
- The transition expects exactly one journal insert and one mark update. If either statement fails or its count differs, immediately roll back the pending unit and stop.
- After the second COMMIT compare both input and checkpoint positions. Record the actual commit result and verify the durable evidence through a committed read if needed.

## Roll back an interrupted unit and resume after its durable predecessor

Hold the first accepted line in a prior commit, interrupt the next accepted deposit after both changes, inspect what survived, and repeat the missing unit.

[SQL source](../../labs/module12/DB12L02_RESTART.sql) · [Expected table](expected-restart.txt)

The final row records a checkpoint of 1 and zero line-two receipts before retry, then a final marker of 2 with one new journal row for source 2 and amount 100.00.

### Before you run

- Open a fresh private training schema with the fixture and no M12_B targets. Use one authorized connection with autocommit disabled.
- Preview both accepted source lines. Position 1 is 00000003 and position 2 is 00000001. This rehearsal follows original arrival position.
- Execute each statement separately. Inspect the baseline, pending write counts, deliberate rollback and retry gates in order. Stop and roll back on unexpected results.

### Inspect

- Before simulating the failure, expect exactly one journal INSERT and one marker UPDATE after the baseline commit. Roll back the whole pending unit at the indicated point.
- The probe inspects the restored durable state. If the restored marker differs from 1 or line 2 is present already, the retry must not proceed as the successful training path.
- Before the final COMMIT expect one probe row, one resumed journal insert and one marker update. Finish by comparing the post-rollback observation with the committed marker and original input fields.

## Replay the same held batch and reconcile one set of effects

Use one receipt per physical source record, commit the completed marker, repeat the two guarded writes with the same identity, and calculate the proposal from unique accepted receipts.

[SQL source](../../labs/module12/DB12L03_RERUN.sql) · [Expected table](expected-rerun.txt)

The final report shows checkpoint 12, twelve receipts, four accepted, and eight rejected. The proposed balances are 900.00, 650.00, and 123.45, totaling 1673.45 after the no-change replay.

### Before you run

- Use one authorized, manual-commit connection and fresh private M12_C targets. The replay has exactly one worker in this demonstration.
- Verify HELD001 against the original held records, their ordering, and the outcome snapshot. These examples assume both inputs stay stable throughout.
- Preview the join by SOURCE_LINE. Check the twelve original positions, accepted lines 1, 2, 3, and 11, eight rejects, and both records carrying ID 00000008.
- Run the statements individually and check all write counts before crossing the next commit boundary.

### Inspect

- The first work unit inserts twelve receipts and advances one marker. Coverage confirms the full contiguous interval 1–12. Roll back and stop if the diagnostics or the controls disagree.
- The deliberate replay at the same batch identity expects zero journal inserts and zero marker updates. Any difference requires rollback and investigation.
- The code calculates accepted balance legs from the immutable journal and original opening master. Rejected receipts still count toward completed input coverage. Compare the final proposal with the COBOL held evidence before inferring any monetary result.

## Notes and boundaries

- HELD001 labels the original twelve-row held fixture throughout these exercises. Verify the exact input version and outcome snapshot each time.
- The full rollback in Lab 2 is deliberate. In all labs an unexpected diagnostic or affected count requires a stop and a rollback rather than continuing to the next boundary.
- The worksheet calls for separate host evidence. Local SQLite verification checks the fixture and the script's portable data flow.
- The labs use ordered arrival positions and one worker. Site-specific recovery procedures, distributed units of work and external publication need their own design.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The labs reuse the twelve original held transactions, their COBOL outcomes and the original account master. The replay follows source arrival position for its checkpoint and calculates the same accepted effects seen in the COBOL proposal and JCL held and clean comparisons. The durable receipts make it possible to reconcile both duplicate input occurrences and all three proposed balances after a repeated run.

[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Technical references

- Defines an application unit of work and its boundaries. [IBM Db2 13 for z/OS · Unit of work](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recovery-unit-work)
- Describes which pending database changes become durable. [IBM Db2 13 for z/OS · COMMIT statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-commit)
- Distinguishes full rollback from savepoint rollback and describes cursor effects. [IBM Db2 13 for z/OS · ROLLBACK statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-rollback)
- Documents the affected-row count and scope of previous statement diagnostics. [IBM Db2 13 for z/OS · GET DIAGNOSTICS](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-get-diagnostics)
- Documents unique constraints, primary keys and non-null identifiers. [IBM Db2 13 for z/OS · Db2 keys](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-db2-keys)
- Describes duplicate value errors raised by uniqueness enforcement. [IBM Db2 13 for z/OS · SQLCODE -803](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-803)
- Defines existence tests and the negated predicate used for the replay filter. [IBM Db2 13 for z/OS · EXISTS predicate](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=predicates-exists-predicate)
- Explains cursor state across commit. [IBM Db2 13 for z/OS · Held and non-held cursors](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=cursors-held-non-held)
- Documents situations involving no qualifying row or no more data. [IBM Db2 13 for z/OS · SQLCODE +100](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-100)
- Describes deferred JCL step and checkpoint restart. [IBM z/OS 3.2 · RESTART parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=parameters-restart-parameter)
