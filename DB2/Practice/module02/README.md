# Db2 Module 02 · SELECT, Filters & Data Types

[Open the lesson](../../modules/module-02-select.html) for the full SQL and physical-line explanations.

## Prepare and run

1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.
2. Open the SQL file for each lab in your site’s approved Db2 SQL tool and execute it in that schema.
3. Inspect tool status and compare result columns, row order, amounts and nulls with the corresponding file.

### Module run steps

- Use the banking setup and training schema from Module 01. Confirm that BANK_ACCOUNT contains three account rows and BANK_TXN contains twelve input rows.
- Run D02L01_BALANCE_RANGE.sql. Compare two inclusive endpoints, the output labels and the two fixed-decimal review amounts.
- Run D02L02_AMOUNT_CHECK.sql. Compare the two raw amounts and keep SQL NULL visible beside the illustrative display default.
- Run D02L03_REVIEW_QUEUE.sql. Compare eleven row identities in order and inspect lines 8, 9, 10 and 12.
- Use the expected files and record your checks for row count, names, numeric amounts, NULL indicators and sequence. Then complete the exercises using copies of the lab statements.

## Check both ends of an opening-balance range

Select the accounts that meet an inclusive review range, retain the source balances, and model a fixed-decimal adjustment and range label in derived columns.

[SQL source](../../labs/module02/D02L01_BALANCE_RANGE.sql) · [Expected table](expected-balance-range.txt)

Account 20002 at 500.00 with LOW_ENDPOINT appears first, followed by 10001 at 1000.00 with HIGH_ENDPOINT. The corresponding hypothetical review balances are 525.00 and 1025.00.

### Before you run

- Use the shared banking fixture in your training schema. Run the Module 01 account baseline if you need to confirm the three opening balances.
- Predict which accounts are exactly on the bounds before submitting the statement. Treat 25.00 as a hypothetical training adjustment.

### Inspect

- Both range endpoints appear. The account with an opening balance of zero falls below the filter.
- REVIEW_BALANCE adds 25.00 at projection time. Opening-balance tests and the range labels read OPENING_BALANCE.
- Compare the selected column metadata as well as the values. REVIEW_BALANCE declares a DECIMAL(10,2) result explicitly.

## Distinguish a recorded zero from an unparsed amount

Review the two different amount exceptions. Compare the raw characters, nullable decimal and diagnostic label with an illustrative display default.

[SQL source](../../labs/module02/D02L02_AMOUNT_CHECK.sql) · [Expected table](expected-amount-check.txt)

Two rows. Source line 7 contains the recorded zero 0.00 and source line 12 has SQL NULL. Both display 0.00 in DISPLAY_AMOUNT, and the raw field and AMOUNT_CHECK preserve their distinct meanings.

### Before you run

- Use the shared BANK_TXN fixture. Review the RAW_AMOUNT and AMOUNT declarations and identify why AMOUNT allows NULL.
- Prepare to record the NULL token separately from blanks and numeric zero when comparing client output.

### Inspect

- The source field for line 12 ends in X. Keep raw evidence beside the nullable value when reporting parse failures.
- The two display values coincide. AMOUNT_CHECK distinguishes the source states, so retain it when demonstrating the difference.
- Compare on SOURCE_LINE, the unique original-row key. The fixture's transaction IDs are preserved as character values.

## Produce a stable transaction-review queue

Filter identifiers with a pattern, group two alternative amount conditions, identify known operation codes, and sort ties and NULLs explicitly.

[SQL source](../../labs/module02/D02L03_REVIEW_QUEUE.sql) · [Expected table](expected-review-queue.txt)

Eleven rows. Source line 1 leads at 200.00, lines 8 and 9 appear in input order within their tied amount and ID, line 10 is UNKNOWN_CODE, and line 12 with its NULL amount is last.

### Before you run

- Read the initial transaction order and locate lines 8 and 9 for transaction 00000008. Both belong to the fixture.
- Read the queue rule as a pattern requirement plus one of two amount states. Identify which line contains zero and which is unparsed.

### Inspect

- A dashed destination display comes from a null TO_ACCOUNT. The 99999 value on line 5 remains visible for separate account validation.
- All qualifying numeric amounts appear before the unparsed record. Duplicate transaction IDs remain separate rows.
- The operation label recognizes D, W and T. Actual capstone outcomes come from BANK_OUTCOME.

## Notes and boundaries

- The SQL files issue one SELECT each. Prepare the shared banking fixture once before running them.
- Expected files use pipe separators, uppercase output headings, two digits after the decimal point for monetary columns and the token NULL for SQL null. Preserve source identifiers and meaningful blanks when comparing results.
- The two transaction rows with TXN_ID 00000008 are both intentional and keep their original source lines. Grammar examples for a future datetime column use hypothetical schema names.
- Use an authorized Db2 training schema and the connection instructions supplied for your environment. The result text represents logical values and order. Client grid styles, null markers and fixed-width padding can vary.
- The examples use the common SQL required for this lesson. Confirm Db2-specific type enforcement, expression metadata and sort defaults on the target subsystem if using a local practice runner.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The account and transaction rows are the SQL representation of the COBOL Module 15 posting exercise used by JCL Module 17. Module 02 builds independent checks for balances, invalid numeric input and an ordered review list. Use SOURCE_LINE to reconcile the query output with BANK_OUTCOME and the file-based audit or rejects.

[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Technical references

- Projection, output names and result data types. [IBM Db2 13 for z/OS — SELECT clause](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=subselect-select-clause)
- Logical clause order and visibility of a select-list alias. [IBM Db2 13 for z/OS — How a SELECT statement works](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=data-how-select-statement-works)
- Fixed-length and varying-length character storage. [IBM Db2 13 for z/OS — String data types](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=columns-string-data-types)
- Integer types and exact decimal definitions. [IBM Db2 13 for z/OS — Numeric data types](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=columns-numeric-data-types)
- Literal forms and decimal precision and scale. [IBM Db2 13 for z/OS — Constants](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=elements-constants)
- Declaring the data type of a derived expression. [IBM Db2 13 for z/OS — CAST specification](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=expressions-cast-specification)
- Precision and scale, including error conditions for decimal conversion. [IBM Db2 13 for z/OS — DECIMAL or DEC scalar function](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=functions-decimal-dec)
- Datetime domain types and presentation options. [IBM Db2 13 for z/OS — Date, time and timestamp data types](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=columns-date-time-timestamp-data-types)
- Inclusive lower and upper limits of BETWEEN. [IBM Db2 13 for z/OS — Ranges of values](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=rows-ranges-values)
- Membership and unknown results for null comparisons. [IBM Db2 13 for z/OS — IN predicate](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=predicates-in-predicate)
- Pattern matching, single-character and multi-character wildcards, and escaping. [IBM Db2 13 for z/OS — LIKE predicate](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=predicates-like-predicate)
- IS NULL and IS NOT NULL tests. [IBM Db2 13 for z/OS — NULL predicate](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=predicates-null-predicate)
- Filtering nullable operands and distinguishing absent values. [IBM Db2 13 for z/OS — Handling null values](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statement-handling-null-values)
- Truth values and combining predicates. [IBM Db2 13 for z/OS — Search conditions](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=elements-search-conditions)
- Searched CASE evaluation and compatible result types. [IBM Db2 13 for z/OS — CASE expressions](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=e-case-expressions)
- Compatible fallback arguments and first non-null result. [IBM Db2 13 for z/OS — COALESCE scalar function](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=functions-coalesce)
- Ordering rows with multiple sort keys, including NULL. [IBM Db2 13 for z/OS — ORDER BY clause](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=subselect-order-by-clause)
- Practical examples of column and expression sort keys. [IBM Db2 13 for z/OS — Ordering the result table rows](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=table-ordering-result-rows)
