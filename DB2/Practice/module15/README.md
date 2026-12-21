# Db2 Module 15 · Deployment & Production Changes

[Open the lesson](../../modules/module-15-deployment.html) for the full SQL and physical-line explanations.

## Prepare and run

1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.
2. Run in a single manual-commit session using fresh private M15_ tables. Follow the lab’s affected-row checks before issuing COMMIT or ROLLBACK, then compare the last SELECT.
3. Inspect tool status and compare result columns, row order, amounts and nulls with the corresponding file.

### Module preparation

- Use the same original held banking dataset and an approved private training schema for each lab.
- Use one operator and a manual-commit connection with visible statement diagnostics. Run individual SQL statements and check marked write gates.
- Record your actual schema, subsystem and planned package/load identifiers when rehearsing a native Db2 release. Preserve the previous artifacts and the approved recovery reference.

### Module run steps

- Match the expected source and reference outcomes to the immutable held fixture before changing private targets.
- Run the additive change and check legacy row equality, object readiness and nullability.
- Verify the scoped backfill counts before each commit and compare the original outcome evidence after the repeat.
- Record the initial release pointer, commit activation with its event and then rehearse the separate compensating backout.
- Compare committed output to the expected files and archive the real target diagnostics and release identity.

## Add a nullable column and compare both reader generations

Deploy an additive table shape to a private account copy and verify the legacy projection remains valid while the new attribute begins as NULL.

[SQL source](../../labs/module15/DB15L01_EXPAND.sql) · [Expected table](expected-expand.txt)

The three original accounts and opening balances remain unchanged. The legacy and expanded rows agree on their common fields, and RELEASE_TAG is NULL for all three rows.

### Before you run

- Use a fresh approved training schema, one manual-commit connection, and private M15_A tables. Keep the original BANK_ACCOUNT available as your baseline.
- Use the same seed as Modules 01–12. Verify the three account IDs and opening total of 1500.00 before beginning.
- Submit individual statements and preserve diagnostics. Allow a COMMIT only when the stated counts and prerequisite checks match.

### Inspect

- Expect three rows inserted in the private copy and three captured in the original projection before the first COMMIT.
- Inspect the actual ALTER result and relevant Db2 object availability before continuing. On failure of any uncommitted phase, stop and roll back that phase.
- The expected table checks a named, three-column legacy projection and the fourth nullable attribute on each original account.

## Backfill a new outcome label and verify a safe repeat

Classify the original held evidence inside a private 12-row copy using an additive outcome tag. Observe the first backfill and a repeat that changes zero rows.

[SQL source](../../labs/module15/DB15L02_BACKFILL.sql) · [Expected table](expected-backfill.txt)

ACCEPTED has 4 numeric rows and 0 duplicate-ID occurrences. REJECTED has 8 rows, 7 numeric amounts and 2 duplicate-ID occurrences. Both original source comparisons are clear.

### Before you run

- Use a fresh private M15_B table in the approved training schema. Use only one runner with autocommit disabled.
- Verify the reference population is the held batch. It has 12 source occurrences, four A decisions and eight R decisions, with an outcome on every source line.
- Execute each statement separately. Stop, preserve SQL diagnostics and roll back the pending unit whenever a count differs.

### Inspect

- Expect 12 inserts, 12 first-pass updates, and zero updates in the repeat. Verify only expected diagnostics for zero qualifying rows on the repeat.
- The original snapshot includes both occurrences of ID 00000008 under REJECTED. Source line 12 has an SQL NULL amount, which lowers the count of numeric values without lowering the row count.
- The four accepted occurrences correspond to the clean-input evidence used in the earlier capstone. The expected table classifies the complete held input.

## Activate a verified training release and record its backout

Commit a guarded release-pointer change with an event, simulate a failed smoke-test decision, then commit a separate compensating pointer change and event.

[SQL source](../../labs/module15/DB15L03_BACKOUT.sql) · [Expected table](expected-backout.txt)

Event 1 records R01 to R02; event 2 records R02 to R01. The final active release is R01. Both event rows retain the HELD001 control values of three accounts, 1500.00 opening, 12 inputs, four accepted and eight rejected.

### Before you run

- Use a fresh approved private M15_C schema footprint and a single authorized manual-commit connection. The control pointer and events model a training release decision.
- Use HELD001 only for the original held fixture. Require the expected account and input checks before moving the pointer.
- Execute statement-by-statement. Before the two transition commits, verify one guarded update and one event insert; roll back the current unit on any other result. Issue the backout unit only after recording the scripted smoke-test failure.

### Inspect

- Baseline inserts one evidence row and one release pointer. The guarded activation and its event commit together; the logical pointer becomes R02.
- The exercise then chooses the rehearsed smoke-test failure. The second committed unit returns the pointer to R01 and appends a BACKOUT event. Both event sequence numbers persist.
- The observation proves private control-state compensation and retained input evidence. A production rollback also requires checking package/load matching, schema/data compatibility and delivery state.

## Notes and boundaries

- The held and clean banking paths remain separate release-evidence cases. The release labels and promotion/backout events are training values.
- Check actual Db2 authorization, object and package readiness before allowing a write or deployment boundary to proceed.
- Roll back a pending lab unit on an unexpected SQL result or affected count. Inspect durable state before retry after a lost commit response.
- SQLite confirms the portable SQL, affected-row decisions and final application tables. Db2 for z/OS is required for actual DDL states, authorization, package, utility and host timing evidence.
- The release-pointer exercise assumes one operator and stable input. Its control update models the release decision; real routing, package switches and object recovery use their own authorized actions.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

These labs use the original COBOL master, the twelve held records and their preserved outcomes. Each of the four accepted source positions corresponds to the accepted effects verified against the JCL clean input. The deployment checks protect both original fixture identities, keeping duplicate lines 8 and 9 and the malformed amount at line 12 visible when a new data contract is introduced.

[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Technical references

- Defines durable transaction scope and recovery boundaries. [IBM Db2 13 for z/OS · Unit of work](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recovery-unit-work)
- Describes how a commit ends the current unit of work. [IBM Db2 13 for z/OS · COMMIT statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-commit)
- Describes backout of the current unit or eligible work to a savepoint. [IBM Db2 13 for z/OS · ROLLBACK statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-rollback)
- Documents ROW_COUNT and diagnostic statement conditions. [IBM Db2 13 for z/OS · GET DIAGNOSTICS](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-get-diagnostics)
- Explains no qualifying rows and no more rows. [IBM Db2 13 for z/OS · SQLCODE +100](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-100)
- Documents ADD COLUMN, authorization and object restrictions. [IBM Db2 13 for z/OS · ALTER TABLE statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-alter-table)
- Covers default or null behavior, status and affected dependencies. [IBM Db2 13 for z/OS · Adding a column to a table](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-adding-column-table)
- Distinguishes pending definition changes and when they take effect. [IBM Db2 13 for z/OS · Pending data definition changes](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=design-pending-data-definition-changes)
- Describes materializing pending changes and associated serialization. [IBM Db2 13 for z/OS · Reorganization with pending definition changes](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tablespace-reorganization-pending-definition-changes)
- Describes reading operational status of database spaces. [IBM Db2 13 for z/OS · DISPLAY DATABASE command](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=commands-display-database-db2)
- Describes relevant table privileges, including ALTER and data access. [IBM Db2 13 for z/OS · Explicit table and view privileges](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=privileges-explicit-table-view)
- Defines binding a package from a DBRM and the applicable authority. [IBM Db2 13 for z/OS · BIND PACKAGE subcommand](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=commands-bind-package-dsn)
- Distinguishes reoptimization and bind-option changes for existing SQL. [IBM Db2 13 for z/OS · REBIND PACKAGE subcommand](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=commands-rebind-package-dsn)
- Documents plan-level changes including package lists. [IBM Db2 13 for z/OS · REBIND PLAN subcommand](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=commands-rebind-plan-dsn)
- Describes bind and run authorization validation. [IBM Db2 13 for z/OS · Validating authorization for executing plans and packages](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=ownership-validating-authorization-executing-plans-packages)
- Distinguishes the subsystem default, activated function level and per-package bind option. [IBM Db2 13 for z/OS · Specifying default application compatibility](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=13-specifying-default-application-compatibility-level)
- Describes setting and verifying SQL application compatibility. [IBM Db2 13 for z/OS · Controlling the application compatibility level](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=delivery-controlling-db2-application-compatibility)
- Distinguishes package static SQL compatibility from the initial special register for dynamic SQL. [IBM Db2 13 for z/OS · APPLCOMPAT bind option](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=services-applcompat)
- Defines BASIC, EXTENDED and package copy switching. [IBM Db2 13 for z/OS · Saving and switching to previous access paths](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=change-saving-switching-previous-access-paths)
- Describes comparing paths and using eligible stored access-path copies. [IBM Db2 13 for z/OS · Reusing and comparing access paths at bind and rebind](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=change-reusing-comparing-access-paths-bind-rebind)
- Relates isolation, locking controls and application behavior. [IBM Db2 13 for z/OS · Concurrency and locking controls](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=concurrency-controls-locking)
