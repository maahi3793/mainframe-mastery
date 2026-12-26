# Db2 Module 16 · Banking Capstone I · Stage & Reconcile

[Open the lesson](../../modules/module-16-stage-reconcile.html) for the full SQL and physical-line explanations.

## Prepare and run

1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.
2. Use the same private training schema for all six capstone labs, in order. Keep completed staging tables for Module 17. Run each statement with autocommit off and check affected rows before each commit.
3. Keep each committed prerequisite and verify the held and clean evidence before moving to the next lab.

[COBOL, JCL and Db2 evidence guide](../../Practice/bank-capstone/README.md)

[Clean JCL input setup](../../Practice/bank-capstone/clean-input.sql)

### Module preparation

- Create or choose an approved private schema. Load the original shared fixture and its independent clean-input supplement before Lab 1.
- Use a single manual-commit connection and check the diagnostics and affected count after each statement.
- Keep the same schema and committed handoff through Labs 1–3 and Module 17.

## Stage both feeds and preserve source identity

Take a private opening-account snapshot and load the held and clean occurrences using their independent input positions and the original outcome evidence.

[SQL source](../../labs/module16/DB16L01_STAGE.sql) · [Expected table](expected-stage.txt)

The result has 16 rows across the two feeds. HELD retains all 12 inputs, including both instances of 00000008 and the malformed line 12. CLEAN lines 1 through 4 map to held lines 1, 2, 3 and 11.

### Before you run

- Use an approved private schema with the shared BANK fixture and BANK_CLEAN_INPUT installed. Use one manual-commit connection for the worked sequence.
- Confirm the held 12-card input, the independently delivered clean four-card input, and the accepted and rejected source evidence before staging.
- Execute one statement at a time. Keep both created tables for Labs 2 and 3.

### Inspect

- Expect three account inserts, twelve held detail inserts, and four clean detail inserts. Roll back and stop on any mismatch or unexpected diagnostic before COMMIT.
- Compare both source ordinals, status and the preserved raw input. The malformed raw amount stays in line 12 even though AMOUNT is NULL.
- The clean stage acquires status from the original adjudication evidence after an exact card match. The load does not recalculate acceptance.

## Reconcile the two feed dispositions

Check counts and independently match the clean input to the accepted held occurrences. Keep both release classifications in a durable control table.

[SQL source](../../labs/module16/DB16L02_CONTROL.sql) · [Expected table](expected-control.txt)

HELD returns 12 input, 4 accepted and 8 rejected with HOLD. CLEAN returns 4 input, 4 accepted and 0 rejected with CANDIDATE.

### Before you run

- Reuse the two committed Lab 1 tables and the two original input references. Start with no M16_CONTROL in the same private schema.
- Use one manual-commit connection and retain all statement diagnostics. Compare the expected fixture counts to the captured COBOL and JCL reports.

### Inspect

- The two inserts create explicit default CHECK rows. The count update must affect two rows and each decision update must affect exactly one.
- Check both legs of the clean-versus-held set comparison. Equal counts alone cannot detect a different card or a missing accepted ordinal.
- A clean candidate still needs review. Preserve the hold on the original input even if the two proposed masters match.

## Reconcile both balance proposals against the master

Use the accepted occurrence evidence to derive signed account movements, compare both proposed masters, and pass the results and original dispositions to Module 17.

[SQL source](../../labs/module16/DB16L03_PROPOSE.sql) · [Expected table](expected-proposal.txt)

Both proposals show 10001 = 900.00, 20002 = 650.00, and 30003 = 123.45 for a combined balance of 1673.45 per run. The decisions remain HELD/HOLD and CLEAN/CANDIDATE.

### Before you run

- Reuse the verified tables from Labs 1 and 2 in the same private schema. Retain M16_ACCOUNT, M16_STAGE, M16_CONTROL and the new M16_PROPOSAL for Module 17.
- Have both COBOL proposed-master evidence and JCL held and clean account outputs available. Compare by account key using exact decimals.
- The SQL summarizes already-adjudicated accepted movements. It does not evaluate COBOL’s transaction-time funds and ordering rules.

### Inspect

- Expect six inserted proposal rows, representing three accounts for each case. Check accepted source account, transfer destination, and amount on the four reference accepted occurrences.
- For each case, compare external deposits 223.45, withdrawal 50.00, and the internal transfer 200.00. Its signed legs cancel in the portfolio.
- The held balance proposal is retained as evidence for review. Only the clean candidate can enter the separate guarded training handoff.

## Notes and boundaries

- All three SQL files are designed to run in order. Preserve each earlier lab’s committed tables and observations.
- Original expected text represents decoded logical records after site-specific export and conversion.
- The signed-effects totals use COBOL’s already-adjudicated outcomes. The SQL here does not implement the original transaction-by-transaction validation routine.
- The stage and control sequence assumes stable inputs, one operator and a private schema. Native Db2 privileges, DDL states, SQL diagnostics and host commits require an approved installation.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The twelve input records, the four-record clean feed, the accepted and rejected occurrence evidence, and the proposed master are carried forward from COBOL Module 15 and JCL Module 17. This module keeps the original HOLD disposition and reconciles the clean candidate against the same account-level balances. Module 17 consumes the verified case decision and proposal when it rehearses posting and recovery in a separate set of tables.

[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Technical references

- Defines targets, nullability and key constraints for the private staging and proposal tables. [IBM Db2 for z/OS 13 · CREATE TABLE statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-create-table)
- Describes insertion of a result table into named target columns. [IBM Db2 for z/OS 13 · INSERT statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-insert)
- Defines matches and empty-result testing for the lineage comparisons. [IBM Db2 for z/OS 13 · EXISTS predicate](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=predicates-exists-predicate)
- Defines completion of a recovery unit and when its changes become committed. [IBM Db2 for z/OS 13 · COMMIT statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-commit)
- Explains work boundaries, visibility and recovery under commit and full rollback. [IBM Db2 for z/OS 13 · Unit of work](https://www.ibm.com/docs/en/SSEPEK_13.0.0/pdf/db2z_13_introbook.pdf#page=61)
- Explains diagnostic information and affected ROW_COUNT for the previous statement. [IBM Db2 for z/OS 13 · GET DIAGNOSTICS statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-get-diagnostics)
- Defines counting of rows, values and distinct values. [IBM Db2 for z/OS 13 · COUNT aggregate function](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=functions-count)
- Defines ordering of the reported rows. [IBM Db2 for z/OS 13 · ORDER BY clause](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=subselect-order-by-clause)
- Defines searched updates and the predicates that choose target rows. [IBM Db2 for z/OS 13 · UPDATE statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-update)
- Documents set operators and the row-preserving UNION ALL expression. [IBM Db2 for z/OS 13 · fullselect](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=queries-fullselect)
- Explains exact numeric aggregation and the result for an empty input. [IBM Db2 for z/OS 13 · SUM aggregate function](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=functions-sum)
- Documents decimal precision and scale for money comparisons. [IBM Db2 for z/OS 13 · Numeric data types](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=modeling-entity-attributes)
