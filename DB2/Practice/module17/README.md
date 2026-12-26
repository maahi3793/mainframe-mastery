# Db2 Module 17 · Banking Capstone II · Post & Recover

[Open the lesson](../../modules/module-17-post-recover.html) for the full SQL and physical-line explanations.

## Prepare and run

1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.
2. Use the same private training schema for all six capstone labs, in order. Keep completed staging tables for Module 17. Run each statement with autocommit off and check affected rows before each commit.
3. Keep each committed prerequisite and verify the held and clean evidence before moving to the next lab.

[COBOL, JCL and Db2 evidence guide](../../Practice/bank-capstone/README.md)

[Clean JCL input setup](../../Practice/bank-capstone/clean-input.sql)

### Module preparation

- Complete all three Module 16 labs first and preserve their private durable handoff.
- Use the same authorized training schema, one writer and a manual-commit connection with statement diagnostics.
- Keep the M16 evidence frozen throughout the rehearsal. Ensure the M17 tables do not exist before the first lab.
- Record the original clean and held input identities, expected route and planned account balances.

### Module run steps

- Run Lab 1, check both route rows and the actual 2, 3, 4, 5 and 1 initialization counts, and retain the READY marker.
- Run each Lab 2 statement individually. Observe the first 1, 4, 5, 3, 1 counts and intentionally roll back that pending unit.
- Require READY with no receipt, movement or balance difference. Preserve the proof, retry and commit only after all five retry counts match.
- Run Lab 3 against POSTED. Verify the five zero affected counts, exact existing receipts and all three unchanged balances.

## Approve only the clean candidate for the rehearsal

Read the two Module 16 routes, establish private opening balances and preserve the approved clean input identities and five planned legs.

[SQL source](../../labs/module17/DB17L01_GATE.sql) · [Expected table](expected-gate.txt)

The independent CLEAN run is eligible with four accepted and zero rejected. HELD remains denied with twelve inputs, four accepted and eight rejected.

### Before you run

- Complete Module 16 Labs 1–3 and retain the opening data, both control rows and both proposed masters in the same authorized training schema.
- Use one operator and a manual-commit connection. The M17 objects start empty and are used throughout all three labs.
- Confirm both Module 16 results and exact input identity before allowing the clean candidate to enter the private rehearsal.

### Inspect

- The route copy inserts two rows. The account copy, input snapshot and intent insert affect 3, 4 and 5 rows respectively.
- Before COMMIT require one clean READY marker. There must be no held marker and no financial receipts or legs.
- If SQL diagnostics or counts differ from the stated route, stop and roll back the pending initialization.

## Roll back a clean posting attempt and commit one retry

Post the complete clean unit in private tables, back out a fault before commit, preserve evidence of rollback and retry from the durable ready state.

[SQL source](../../labs/module17/DB17L02_POST_RECOVER.sql) · [Expected table](expected-post-recover.txt)

Rollback restores READY, zero receipts, zero legs and all opening values. After retry, POSTED has four receipts, five legs and the three committed balances.

### Before you run

- Use the durable initialization from Lab 1. Keep the Module 16 evidence frozen for the entire rehearsal.
- Allow one writer and disable autocommit. Step through each statement and check affected row counts before either boundary.
- Intentionally roll back the first completed pending attempt. A committed attempt is always a separate operation.

### Inspect

- The two attempts each affect 1 marker, 4 receipts, 5 legs, 3 balances and 1 marker. If any write differs, back out and inspect the actual state.
- After the intentional ROLLBACK, require the one probe row at READY with counts 0, 0 and 0. Verify the persisted probe before the retry.
- Use a fresh read unit after the posting COMMIT. Confirm five signed legs and four receipts. The portfolio is 1673.45.

## Prove an identical rerun has no posting effect

Replay the same posting statements against the durable completion marker and verify exact receipts, both proposals and final private balances.

[SQL source](../../labs/module17/DB17L03_REPLAY.sql) · [Expected table](expected-replay.txt)

All five business writes affect zero rows. The ordered balance comparison matches both proposals with zero receipt identity differences, unchanged counts and a denied held route.

### Before you run

- Begin after the successful Lab 2 commitment. Use the same clean fixture and the same committed M17 marker and evidence.
- Compare the source identity and durable receipts before trusting a result of zero affected rows. Changed or missing evidence is a stop condition.
- Continue using one writer and manual commit. A zero-row gate by itself does not establish whether the batch had already completed.

### Inspect

- Record five zero counts for claim, receipt insert, leg insert, balance update and completion marker.
- The final three-account table must agree on the posted and proposed values. Ensure any existing receipt with a changed payload fails the identity check.
- The repeat ends with ROLLBACK of its empty unit. The earlier committed POSTED marker and its durable effects persist.

## Notes and boundaries

- In local verification the scripts share the same isolated database through both capstone modules.
- A rejected training route is a valid result only when the original source and recorded decisions match the expected evidence.
- Preserve the single approved clean run and single-writer training scope for these scripts.
- The accepted outcomes come from the original COBOL banking evidence. The posting unit consumes those decisions and reconciles final amounts.
- A native Db2 for z/OS execution requires real diagnostics, explicit qualification and an approved training schema.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

This final rehearsal uses the COBOL Module 15 bank program opening file and accepted evidence, the JCL Module 17 mixed and independent clean runs, and the durable Module 16 Db2 handoff. Both proposal files agree on all three balances. Only the explicitly reviewed clean candidate enters the private posting unit.

[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Technical references

- Describes how a Db2 unit of recovery ends at a commit point. [IBM Db2 13 for z/OS · Units of recovery and points of consistency](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=made-units-recovery-points-consistency)
- Documents the scope of committed changes in a unit of recovery. [IBM Db2 13 for z/OS · COMMIT statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-commit)
- Documents explicit transactional backout and separate savepoint behavior. [IBM Db2 13 for z/OS · ROLLBACK statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-rollback)
- Defines ROW_COUNT and other evidence associated with a statement. [IBM Db2 for z/OS · GET DIAGNOSTICS statement](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=statements-get-diagnostics)
- Explains object recovery points and index considerations. [IBM Db2 13 for z/OS · Point-in-time recovery](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recover-point-in-time-recovery)
- Describes the separate JCL restart control. [IBM z/OS 3.2 · RESTART parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=statement-restart-parameter)
- Describes Db2 controls that influence concurrency. [IBM Db2 13 for z/OS · Concurrency and locking controls](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=concurrency-controls-locking)
