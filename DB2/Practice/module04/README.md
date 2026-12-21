# Db2 Module 04 · Tables, Keys & Constraints

[Open the lesson](../../modules/module-04-tables.html) for the full SQL and physical-line explanations.

## Prepare and run

1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.
2. The labs create private M04_ tables. Use fresh names in your approved training schema and keep the BANK_ fixture tables available as inputs. Check statement diagnostics before comparing the last SELECT.
3. Inspect tool status and compare result columns, row order, amounts and nulls with the corresponding file.

### Module preparation

- Load the shared COBOL banking fixture or use the instructor's existing training setup. Verify the 3 master accounts, 12 input lines and 4 accepted outcomes before loading examples.
- Choose an approved training schema with permission to create private tables. Reserve the M04 names independently for each lab and keep the BANK_* tables read-only.
- For a site-managed database or explicit table spaces, have the instructor confirm placement and creation of the primary and unique indexes required by the examples.

### Module run steps

- Check current-schema name resolution and the original fixture counts, then execute one lab in its supplied statement order. Review every CREATE and INSERT diagnostic before comparing its final SELECT.
- Compare the ordered results with the expected files. Treat the pipe, decimal and NULL formatting in those files as a logical comparison convention.
- Record the approved transaction settings of the client and the SQL messages. Optional error probes belong in isolated practice runs after the successful result is recorded.

## Give the account master an enforceable key

Create an independent account snapshot and load all three opening master rows. Read the column definitions and the named key and balance rules, then compare the stored rows with the source master.

[SQL source](../../labs/module04/DB04L01_ACCOUNT.sql) · [Expected table](expected-account.txt)

Three accounts in ID order with opening balances 1000.00, 500.00 and 0.00. Their combined opening balance is 1500.00.

### Before you run

- Use a fresh training schema or provision fresh module-specific table names consistently. Resolve the shared BANK_* names to the training fixture and treat those tables as read-only.
- Check that M04_ACCOUNT is new, that the training ID can create and populate the practice object and that it has SELECT authority on BANK_ACCOUNT. Determine the expected result from the fixture before running.

### Inspect

- Distinguish successful table creation and INSERT diagnostics from the three-row result of the final SELECT.
- Account 30003 demonstrates that exactly 0.00 passes the nonnegative opening snapshot rule. The deposit or withdrawal amount has a different business rule.
- Compare character IDs, names and amounts with the original master. A CREATE TABLE collision on rerun means the first object's existence must be checked.

## Use a nullable foreign key without losing raw evidence

Define a small reference table of the fixture operation codes and a review table that can preserve an unknown raw code. Compare the confirmed code, the descriptive look-up and the default review state.

[SQL source](../../labs/module04/DB04L02_REVIEW.sql) · [Expected table](expected-review.txt)

Three lines in source order. Line 5 resolves T to TRANSFER and line 12 resolves D to DEPOSIT. Line 10 keeps raw X, has NULL in KNOWN_OP and OP_NAME, and remains visible. All three new rows have REVIEW_STATE N.

### Before you run

- Use a fresh training schema or provision fresh module-specific table names consistently. Resolve the shared BANK_* names to the training fixture and treat those tables as read-only.
- Use new M04_OPERATION and M04_REVIEW names in the selected training schema. Verify that the approved account can create both tables and the foreign key, and insert the reference rows before loading the dependent rows.

### Inspect

- Line 10 preserves the X in RAW_OP while the validated FK column and its joined label are null.
- Line 5 is a known operation with an unknown destination. Line 12 has a known operation and a malformed amount. Neither property makes the full transaction acceptable.
- Review state N comes from the omitted target column's default. This local workflow flag is separate from the capstone's accepted and rejected outcomes.

## Define a constrained snapshot of accepted input

Use the held run's saved decisions to select the four accepted events. Load their source identities and values into a table with primary and alternate keys, two account foreign keys and rules for amount and transaction shape.

[SQL source](../../labs/module04/DB04L03_ACCEPTED.sql) · [Expected table](expected-accepted.txt)

Four rows at original source positions 1, 2, 3 and 11. Only the transfer on line 1 has a destination. Both occurrences of rejected transaction 00000008 remain solely in the shared input and outcome evidence.

### Before you run

- Use a fresh training schema or provision fresh module-specific table names consistently. Resolve the shared BANK_* names to the training fixture and treat those tables as read-only.
- Use new M04_POST_ACCOUNT and M04_ACCEPTED names. Check the expected accepted positions in BANK_OUTCOME and keep the account parent setup before the dependent load.

### Inspect

- The result confirms the key and row-shape contract for selected accepted transactions. The INSERT source selects decisions already recorded by COBOL.
- Source lines 8 and 9 both keep transaction ID 00000008 in BANK_TXN. No uniqueness rule in M04_ACCEPTED changes this input.
- The four rows describe transfers, deposits and withdrawals with their original amounts. The lab does not update a balance or release the held batch.

## Notes and boundaries

- Lab 02's review state N records a local queue status. It does not replace the saved original outcome.
- Lab 03 models the accepted subset of this specific fixture. It makes no balance changes and cannot decide whether an entire held batch can be released.
- DDL authority, supporting index provisioning and commit settings depend on the approved Db2 environment.
- The local result check uses SQLite with foreign keys enabled. SQLite and Db2 for z/OS differ in type enforcement and diagnostics.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

COBOL Module 15 and JCL Module 17 retain every delivered record alongside the recorded outcome. This lesson preserves that evidence and loads a separate constrained projection of its four accepted rows. A destination check against the training master has an expected meaning without changing the newly modeled table into a posting system.

[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Technical references

- Column definitions, defaults, named table constraints and implicit placement. [IBM Db2 for z/OS CREATE TABLE](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-create-table)
- Primary, unique, foreign and composite keys. [IBM Db2 for z/OS Db2 keys](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-db2-keys)
- Parent keys, null foreign keys, enforcement and referential actions. [IBM Db2 for z/OS referential constraints](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=constraints-referential)
- Catalog tables and locations for constraints, columns and indexes. [IBM Db2 for z/OS catalog tables and table spaces](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-db2-catalog-table-spaces)
- Key column names and sequence. [IBM Db2 for z/OS SYSKEYCOLUSE](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-syskeycoluse)
- Schema changes and options for existing data. [IBM Db2 for z/OS ALTER TABLE](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-alter-table)
- Column lists, inserts from a query, defaults and constraint enforcement. [IBM Db2 for z/OS INSERT](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-insert)
- Utility checks for declared referential and table check constraints. [IBM Db2 for z/OS CHECK DATA](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=utilities-check-data)
- Duplicate unique key or unique index value. [IBM Db2 for z/OS SQLCODE -803](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-803)
- An inserted or updated foreign-key value has no matching parent. [IBM Db2 for z/OS SQLCODE -530](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=codes-530)
- A missing value violates a required column. [IBM Db2 for z/OS SQLCODE -407](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-407)
- A checked value fails a named table check constraint. [IBM Db2 for z/OS SQLCODE -545](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-545)
