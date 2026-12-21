# Db2 Module 01 · Introduction to Db2 for z/OS

[Open the lesson](../../modules/module-01-intro.html) for the full SQL and physical-line explanations.

## Prepare and run

1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.
2. Open the SQL file for each lab in your site’s approved Db2 SQL tool and execute it in that schema.
3. Inspect tool status and compare result columns, row order, amounts and nulls with the corresponding file.

### Module preparation

- Confirm access to the Db2 for z/OS training target and SELECT privileges for BANK_ACCOUNT and BANK_TXN under the approved training schema.
- Confirm that the training owner provisioned the three-account master and twelve raw incoming transactions from the mixed fixture. Follow the shared instructions in Practice/bank-fixture/README.md for environment setup.
- Choose SPUFI, the site's approved DSNTEP2 wrapper, or another approved Db2 SQL client. Keep one scratch output reference per statement.
- In a dynamic SQL session with run behavior, issue SET SCHEMA = 'ZTRAIN' using the site's approved qualifier and confirm it with VALUES CURRENT SCHEMA. Apply the same preparation in any new SQL session. For a tool with different name resolution, explicitly qualify the table names in your own lab copies.

### Module run steps

- Confirm the connected training target and seed. Verify CURRENT SCHEMA in the session that will run the labs, or record the explicitly qualified table references if your installed client uses a different resolution rule.
- Run the roster SELECT and compare all three account rows with the expected table.
- Run the raw transaction SELECT and verify the statement returned the original input rows in sequence.
- Run the separate count SELECT, then reconcile its value to the raw detail result and document the relationship to the COBOL counts.
- Record the statement outcome and review the normalized result together with the original output or spool reference.

## Check the opening-account roster

Read the three rows of BANK_ACCOUNT in the approved training schema. Verify identity and opening balance against the source master.

[SQL source](../../labs/module01/DB01L01_ACCOUNTS.sql) · [Expected table](expected-accounts.txt)

Three rows. The ordered accounts are 10001, 20002 and 30003, with opening balances 1000.00, 500.00 and 0.00.

### Before you run

- Verify the training connection, current schema and read authority for BANK_ACCOUNT. Confirm that the original account master is the seed.
- Before execution, predict which field distinguishes two accounts that happen to have the same name or balance.

### Inspect

- Account 30003 is present with 0.00. A zero balance is a stored value.
- Normalize cents to two decimal places. Preserve any significant spaces in account names.
- Record the SQL outcome and check names and balances as well as the three-row count.

## Read the incoming transactions in source order

Inspect all twelve rows of BANK_TXN in the approved training schema. Use physical source sequence to identify each occurrence.

[SQL source](../../labs/module01/DB01L02_RAW_TXNS.sql) · [Expected table](expected-raw-txns.txt)

Twelve rows. Line 1 contains transaction 00000003. Lines 8 and 9 share transaction 00000008, and line 12 preserves amount 00000010X.

### Before you run

- Verify the current training schema and the shared mixed seed of twelve transactions. Check that source sequence starts at 1 before sorting.
- Open the fixed-width COBOL source input beside the query result. Compare character IDs and the nine amount characters.

### Inspect

- The first transaction ID is 00000003 even though SOURCE_LINE is 1. Sorting by TXN_ID would change the received order.
- NULL in TO_ACCOUNT reflects the 00000 sentinel in the file. The submitted 99999 remains visible.
- The duplicate transaction ID and the amount ending in X are expected. Both point to rows that would be lost by treating the raw feed as an accepted-only transaction table.

## Count the full raw input population

Establish the twelve-row BANK_TXN baseline independently of the account roster, posting decisions, or detail report pagination.

[SQL source](../../labs/module01/DB01L03_TXN_COUNT.sql) · [Expected table](expected-txn-count.txt)

One result row with RAW_TXN_COUNT equal to 12. Both submissions with ID 00000008 count, and invalid amounts remain in the input population.

### Before you run

- Count the detail rows from the second lab and predict the one-cell aggregate result.
- Use the same training target, verified current schema and unchanged fixture as the raw detail lab.

### Inspect

- A single aggregate result row can declare a population of twelve. Distinguish the number of rows shown from the value in the count cell.
- Only four incoming transactions were accepted by the COBOL application. The raw COUNT(*) still equals twelve.
- An explicit ORDER BY is unnecessary for this statement's single aggregate row.

## Notes and boundaries

- Each lab member contains one read-only SELECT and expects a provisioned training seed.
- Expected files show logical result rows in pipe-delimited form. Keep tool messages, page formatting and job completion evidence in the original run output.
- The supplied names resolve through CURRENT SCHEMA when dynamic SQL uses run behavior. The training fixture guide covers explicit qualification for other modes.
- These expected results describe the supplied fixture. A host run requires the site's connection, privileges, client setup and preloaded training data.
- The lab outputs use normalized text and omit tool-specific messages, page decoration and numeric padding.
- The module introduces environment and SELECT evidence. Setup policy, application posting, and later query topics are handled separately.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The lesson reads the original three-account master and twelve mixed incoming transactions used in COBOL Module 15 and JCL Module 17. COBOL accepted four and rejected eight in the mixed fixture, and JCL held the proposed master at application RC 4. The twelve Db2 raw rows preserve the source evidence for later checks. Their presence in the training schema records the input snapshot and does not authorize or execute a posting.

[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Technical references

- Relationships among databases, tables, table spaces, indexes, and storage. [IBM Db2 13 for z/OS - Database objects overview](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=concepts-db2-database-objects-overview)
- Catalog ownership, qualification, and metadata descriptions. [IBM Db2 13 for z/OS - Catalog tables and table spaces](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-db2-catalog-table-spaces)
- Interactive setup, input data sets, and output handling. [IBM Db2 13 for z/OS - Executing SQL by using SPUFI](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=zos-executing-sql-by-using-spufi)
- Dynamic SQL, input and output DDs, and installation-specific parameters. [IBM Db2 13 for z/OS - DSNTEP2 and DSNTEP4 sample programs](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=dpasp-dsntep2-dsntep4-sample-programs)
- Result tables, expressions, and top-level result ordering. [IBM Db2 13 for z/OS - SELECT statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-select)
- Common no-data, authorization, and unresolved-object states. [IBM Db2 13 for z/OS - SQLSTATE values and common error codes](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-sqlstate-values-common-error)
- Context for an empty result and end of data. [IBM Db2 13 for z/OS - SQLCODE +100](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-100)
- Distinguishes location, subsystem member, and attachment names. [IBM Db2 13 for z/OS - Naming in Db2 data sharing](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=sharing-naming-db2-data)
- How COUNT(*) counts rows, including rows containing NULL. [IBM Db2 13 for z/OS - COUNT aggregate function](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=functions-count)
- Sets the CURRENT SCHEMA special register for the session. [IBM Db2 13 for z/OS - SET SCHEMA statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-set-schema)
- Explains which schema resolves unqualified table names under dynamic SQL. [IBM Db2 13 for z/OS - Unqualified object name resolution](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=elements-unqualified-object-name-resolution)
