# Db2 Module 06 · Advanced SQL & Reconciliation

[Open the lesson](../../modules/module-06-reconciliation.html) for the full SQL and physical-line explanations.

## Prepare and run

1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.
2. Open the SQL file for each lab in your site’s approved Db2 SQL tool and execute it in that schema.
3. Inspect tool status and compare result columns, row order, amounts and nulls with the corresponding file.

### Module preparation

- Use the original three-account, twelve-transaction banking fixture and its recorded outcomes. All three lab scripts read these tables without changing them.
- Keep the original COBOL proposed account file and JCL clean transaction file beside the expected SQL outputs for cross-checks.

### Module run steps

- Run DB06L01 and review which original input lines are flagged by its two focused conditions.
- Run DB06L02 and verify both directional differences, the clean membership count and the held input excluded from clean.
- Run DB06L03 and compare each account-level result with the original COBOL proposed master, then check the combined control totals.

## Find repeated inputs and unresolved transfer destinations

Run two read-only evidence tests at source-line grain. Compare observed flags with saved COBOL rejection reasons.

[SQL source](../../labs/module06/DB06L01_EXCEPTIONS.sql) · [Expected table](expected-exceptions.txt)

Source lines 5, 8 and 9 appear in order. Line 5 has one occurrence of its ID and reports an unresolved destination. Lines 8 and 9 each have two occurrences of their shared ID. The carried outcome is R for all three rows.

### Before you run

- Load the shared held-run fixture and confirm that BANK_ACCOUNT, BANK_TXN and BANK_OUTCOME resolve to your training schema.
- Predict the output separately for each predicate. Keep the original transaction ID and one-based source line visible in your comparison.

### Inspect

- Both appearances of 00000008 survive the query. Its occurrence count is an ID-level measure displayed on each physical input.
- Unknown supplied destination 99999 triggers the anti-match. The normalized NULL destination on deposit or withdrawal records stays outside this particular rule.
- Tests in the projection use the current table snapshot. STATUS and REASON come from the persisted COBOL evidence.

## Compare held acceptance with the original clean selection

Use intersection and directional set differences on original source identity and exact raw record. Reconcile the clean JCL selection with the accepted rows of the held batch.

[SQL source](../../labs/module06/DB06L02_COMPARE_RUNS.sql) · [Expected table](expected-run-comparison.txt)

Seven measures in check order. Held inputs 12, clean reference rows 4, held accepted 4, common rows 4, accepted-only 0, clean-only 0 and held input outside clean 8.

### Before you run

- Read the four original clean raw records in JCL Module 17. Confirm each payload and its original held source position in the CLEAN_INPUT literals.
- Keep held outcome evidence separate from clean membership. The reference uses the clean file's payloads and original positions from the shared held fixture.

### Inspect

- Clean file positions 1, 2, 3 and 4 map to held source lines 1, 2, 3 and 11. Both directions compare original identity plus payload.
- The aggregate anchor provides one row to each literal SELECT independent of held row count. An omitted held row can still appear in CLEAN_ONLY.
- The eight held inputs outside the clean reference still exist in BANK_TXN. The two physical occurrences of transaction ID 00000008 each contribute one held-only row.

## Reconcile proposed balances from signed posting legs

Turn the four accepted banking transactions into five accounting legs and aggregate them by account to rebuild the original proposed master balances without changing a table.

[SQL source](../../labs/module06/DB06L03_PROPOSE_BALANCES.sql) · [Expected table](expected-proposed-balances.txt)

Three account rows with proposed balances 900.00, 650.00 and 123.45. Leg counts total five. Transfer-out and transfer-in each total 200.00. The combined opening, net change and proposed sums are 1500.00, 173.45 and 1673.45.

### Before you run

- Confirm original held outcome counts of 4 accepted and 8 rejected. Check that accepted operations have numeric amounts and valid posting accounts.
- Use both original COBOL source and proposed master samples when comparing openings and proposals. The supplied query issues no UPDATE or INSERT.

### Inspect

- Source line 1 transfers 200.00 from 10001 to 20002. It contributes a debit to 10001 and an equal credit to 20002.
- Compare debit and credit volume separately, then verify they cancel in the combined net. An account-level transfer balance is allowed to be nonzero.
- The original held batch stays held with eight rejects. All displayed balances are calculated proposals rather than persisted movements.

## Notes and boundaries

- Preserve RAW_RECORD and SOURCE_LINE when comparing against the held input. Clean-file row sequence and original held line sequence differ for the fourth record.
- For any nonempty discrepancy, inspect the responsible CTE using the necessary earlier definitions and a final SELECT ordered by its comparison key.
- The clean comparison uses four fixed reference payloads from the JCL sample and their mapped held source positions. A different run requires its own independent clean evidence and mapping.
- Expected output represents a reproducible calculation from the fixture. Record actual Db2 for z/OS SQL status and execution evidence on your approved training connection.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The three SQL labs build on the COBOL Module 15 held input and JCL Module 17 held and clean runs. They preserve both duplicate inputs and the original source-line identities, recover four accepted and eight rejected arrivals, and reproduce proposals of 900.00, 650.00 and 123.45. The source report and account proposals provide independent evidence for the 1673.45 combined total and original hold decision.

[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Technical references

- Reference for scalar fullselects, compatible operand rows and set operator semantics. [IBM Db2 for z/OS fullselect and set operators](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=queries-fullselect)
- Explains how inner expressions depend on each outer row or group. [IBM Db2 for z/OS correlated subqueries](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=subqueries-correlated)
- Defines the presence test and its negation. [IBM Db2 for z/OS EXISTS predicate](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=predicates-exists-predicate)
- Covers set membership and unknown results involving null. [IBM Db2 for z/OS IN predicate](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=predicates-in-predicate)
- Defines counting for total rows and nonnull expressions. [IBM Db2 for z/OS COUNT](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=functions-count)
- Explains the failure when a single-row operation receives more than one row. [IBM Db2 for z/OS cardinality error -811](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-811)
- Describes searched conditions and compatible result types. [IBM Db2 for z/OS CASE expressions](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=e-case-expressions)
- Reference for defining and linking common table expressions. [IBM Db2 for z/OS common-table-expression](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statement-common-table-expression)
- Explains statement lifetime and reuse of named intermediate results. [IBM Db2 for z/OS common table expressions](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=expression-common-table-expressions)
- Explains empty sets and null results under aggregation. [IBM Db2 for z/OS aggregate functions](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=functions-aggregate)
- Reference for explicit ordering of a result. [IBM Db2 for z/OS ORDER BY clause](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=subselect-order-by-clause)
