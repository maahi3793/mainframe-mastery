# Db2 Module 03 · Joins & Aggregation

[Open the lesson](../../modules/module-03-joins.html) for the full SQL and physical-line explanations.

## Prepare and run

1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.
2. Open the SQL file for each lab in your site’s approved Db2 SQL tool and execute it in that schema.
3. Inspect tool status and compare result columns, row order, amounts and nulls with the corresponding file.

### Module preparation

- Load the shared fixture from Practice/bank-fixture/README.md and resolve unqualified table names to the training schema. Confirm SELECT access to BANK_ACCOUNT, BANK_TXN and BANK_OUTCOME.
- Verify the three account rows, twelve input rows and twelve reference outcomes before comparing joins and totals.
- Keep the COBOL Module 15 expected banking report and the Db2 practice output files available for the final comparison.

### Module run steps

- Use the shared fixture from Module 01 in your training schema. Confirm the three bank tables and compare their identities and row counts before running joins.
- Run DB03L01_LOOKUPS.sql. Compare ordered rows, then trace the missing destination, self-transfer, duplicate ID and malformed amount to their physical input lines.
- Run DB03L02_ACCOUNT_DEPOSITS.sql. Verify the three account rows and explain the four measures for account 20002. Try the HAVING variation in a copy.
- Run DB03L03_RECONCILE.sql. Compare coverage and accepted amount totals to the original COBOL banking proposal. Diagnose the simulated missing outcome without modifying the data.
- Work through all 14 exercises. Write your predicted row population or control total before running each variation, then compare against the self-check.

## Trace each transaction to both account roles

Preserve each source line while retrieving origin and destination display names. Distinguish an absent destination, an account lookup miss and a successful lookup before checking validation outcomes.

[SQL source](../../labs/module03/DB03L01_LOOKUPS.sql) · [Expected table](expected-lookups.txt)

12 rows in physical source order. Line 5 retains destination 99999 and reports UNMATCHED. Line 6 matches both roles to Grace Hopper. Lines 8 and 9 share transaction ID 00000008. Line 12 displays the original amount 00000010X and a NULL parsed amount.

### Before you run

- Load the shared banking fixture and resolve its unqualified table names to your training schema.
- Identify source lines 5, 6, 8, 9 and 12 in BANK_TXN before you run the join. Use SOURCE_LINE for comparisons.

### Inspect

- The three lookup labels reflect destination presence and account identity. A MATCHED lookup can belong to a rejected row.
- Use the NULL token for SQL null in the reference output. Preserve the zeros in the transaction ID and raw amount columns.
- One master row per account makes the left joins safe for this source-line result. A duplicate master key would change the expected result grain.

## Count and total accepted deposits by account

Keep all three master accounts while grouping accepted origin deposits. Compare the count of joined rows with the count of actual deposit matches and examine the empty sum.

[SQL source](../../labs/module03/DB03L02_ACCOUNT_DEPOSITS.sql) · [Expected table](expected-account-deposits.txt)

3 account rows. The deposit counts for 10001, 20002 and 30003 are 1, 0 and 1. Account 20002 has JOIN_ROWS 1, DEPOSIT_SUM NULL and DEPOSIT_TOTAL 0.00. The combined displayed deposit total is 223.45.

### Before you run

- Load the shared fixture. Confirm BANK_ACCOUNT has an account for each of 10001, 20002 and 30003, and BANK_OUTCOME resolves source lines individually.
- Predict the qualifying deposit source lines before writing down any totals.

### Inspect

- Only source lines 2 and 11 enter the derived deposit set. Account 20002's accepted activity is a withdrawal from the account and a transfer into it.
- The left join emits one null-extended row for account 20002. COUNT(*) sees this row, while COUNT(D.SOURCE_LINE) sees zero deposits.
- DEPOSIT_SUM and DEPOSIT_TOTAL come from the same measure. The displayed zero is the reporting convention chosen for an empty sum.

## Reconcile the reference batch

Reduce the raw batch and reference outcomes to one control row. Verify source-line coverage, accepted-only amounts and the combined dollar change across accounts.

[SQL source](../../labs/module03/DB03L03_RECONCILE.sql) · [Expected table](expected-reconcile.txt)

1 control row with 12 inputs, 12 matched outcomes, 4 accepted and 8 rejected. Deposits total 223.45, withdrawals 50.00 and transfers 200.00. Net change is 173.45 and coverage reads COUNTS_MATCH.

### Before you run

- Load the unchanged training batch and its reference outcomes, and keep the original COBOL Module 15 expected banking report available for comparison.
- Confirm BANK_OUTCOME is unique on SOURCE_LINE. Matching on repeated TXN_ID values would compromise per-line coverage and accepted totals.

### Inspect

- Read INPUT_ROWS, OUTCOME_ROWS and both classified counts together. A missing outcome can increase the gap between the first two columns while leaving the raw source line visible.
- The amount totals include accepted rows only. A transfer changes two individual balances and contributes zero to the change across the whole account portfolio.
- COUNTS_MATCH establishes coverage for the staged input under the unique-key contract. The fixture still contains eight rejected lines and its original proposal is held.

## Notes and boundaries

- The lookup and grouped reports are read-only. Practice experiments change a query copy and read the same shared training fixture.
- A valid lookup, a valid parsed amount and an accepted reference outcome are separate observations. Confirm the specific condition a report describes.
- All expected tables use pipes, stable ordering, the NULL marker and two decimal places for amounts.
- The supplied expected tables describe the training fixture. A site-approved test subsystem and schema are required for host execution.
- The source-line summaries compare the populated reference outcomes. The COBOL capstone supplies the business rules and its JCL continuation supplies the release gate.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The labs use the COBOL Module 15 held banking batch and the same reference outcomes carried into JCL Module 17. The joins preserve all twelve input records, including the duplicate, unknown destination and malformed amount. The SQL reconciliation recovers the four accepted and eight rejected outcomes and the proposed portfolio change while the existing capstone workflow retains responsibility for the hold decision.

[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Technical references

- Join forms and eligible row pairings. [IBM Db2 13 for z/OS — Ways to join data from more than one table](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=add-ways-join-data-from-more-than-one-table)
- Expected unmatched-row and null-extension behavior. [IBM Db2 13 for z/OS — Outer joins](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=table-outer-joins)
- Role-specific table references and qualified columns. [IBM Db2 13 for z/OS — Correlation names](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=names-correlation)
- Logical interpretation of SELECT clauses. [IBM Db2 13 for z/OS — How a SELECT statement works](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=data-how-select-statement-works)
- Join conditions and related SELECT clauses. [IBM Db2 13 for z/OS — SQL rules for statements that contain join operations](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=table-sql-rules-statements-that-contain-join-operations)
- Using a nested table expression in an outer join. [IBM Db2 13 for z/OS — Joining data from more than one table](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statement-joining-data-from-more-than-one-table)
- Grouping keys and selected aggregate expressions. [IBM Db2 13 for z/OS — Summarizing group values](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statement-summarizing-group-values)
- HAVING applied to grouped values. [IBM Db2 13 for z/OS — Filtering groups](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=values-filtering-groups)
- Row count, nonnull values and distinct values. [IBM Db2 13 for z/OS — COUNT aggregate function](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=functions-count)
- Numeric totals, null input and empty sets. [IBM Db2 13 for z/OS — SUM aggregate function](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=functions-sum)
- COALESCE selects the first nonnull expression. [IBM Db2 13 for z/OS — List of supported built-in functions](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=bifsf-list-supported-built-in-functions-user-defined-functions-supplied-db2)
- Conditional expressions for classification and aggregation. [IBM Db2 13 for z/OS — CASE expressions](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=expressions-case)
- Naming the intermediate one-row batch result. [IBM Db2 13 for z/OS — Common table expressions](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=expression-common-table-expressions)
- Explicit result ordering. [IBM Db2 13 for z/OS — ORDER BY clause](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=subselect-order-by-clause)
