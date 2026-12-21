# Db2 Module 13 · Indexes & Access Paths

[Open the lesson](../../modules/module-13-indexes.html) for the full SQL and physical-line explanations.

## Prepare and run

1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.
2. Run the banking query and compare its rows. Use the separate Db2 EXPLAIN script with a private PLAN_TABLE to record the optimizer’s chosen path for that same query.
3. Compare the banking result rows and record the observed access path for each EXPLAIN query number.

### Module preparation

- Load the original held fixture with three accounts, twelve transaction occurrences and twelve verified outcomes.
- Use an authorized training schema and create only fresh M13 targets for Labs 2 and 3. Check the data and index qualifiers.
- For native EXPLAIN, record CURRENT SCHEMA and CURRENT SQLID and verify the effective qualifier for the application tables and the private PLAN_TABLE independently. Replace XPLAN with the qualifier of the table or alias where your target writes plan rows and reserve unused query tags.
- Use manual commit for setup and companion scripts, reviewing diagnostics after each statement. The logical result checks can also run on a local SQLite database.

### Module run steps

- Run the primary file first. Verify each tool status, persist only successful private setup and compare the final ordered result with its expected file.
- Run the Db2 companion in order using an approved session, preserving the baseline before any candidate index is created. Verify each target and query number independently.
- Capture each query plan with timestamp, scope and exact fields. For Labs 2 and 3 rerun only the final SELECT from the primary file after index creation and compare the result again.

## Explain an exact account-key lookup

Compare a one-row account lookup against an independently recorded Db2 plan for precisely the same SQL.

[SQL and expected result](../../labs/module13/DB13L01_ACCOUNT_KEY.sql) · [Db2 EXPLAIN and PLAN_TABLE](../../labs/module13/DB13L01_EXPLAIN.sql) · [Expected table](expected-account-key.txt)

The query returns one row for 10001, Grace Hopper, with opening balance 1000.00. The optional host probe should produce a new set of plan rows tagged with the chosen query number after a successful EXPLAIN.

### Before you run

- Run the primary SELECT against the approved banking schema and retain its result.
- Use the approved Db2-version-matched personal PLAN_TABLE owned by or aliased for the SQL authorization ID or qualifying role that explains the statement. Replace XPLAN only with the actual read-back qualifier.
- Reserve an unused query number and update the EXPLAIN and read-back together. Confirm the bank table and PLAN_TABLE identities independently.

### Inspect

- Verify that the logical result matches the one expected record.
- On the Db2 host, capture QBLOCKNO, PLANNO, ACCESSTYPE, ACCESSNAME, MATCHCOLS and INDEXONLY. A table-space scan or an index path can both satisfy the lookup.
- Explain an index path only when the observed values support it. A successful EXPLAIN records optimizer estimates without timing the actual SELECT.

## Compare a leading-key equality and trailing range

Keep six original transactions stable while observing whether a private account-plus-source-line index affects access or ordering.

[SQL and expected result](../../labs/module13/DB13L02_COMPOSITE_RANGE.sql) · [Db2 EXPLAIN and PLAN_TABLE](../../labs/module13/DB13L02_EXPLAIN.sql) · [Expected table](expected-composite-range.txt)

The query returns original source lines 5 through 10 for account 10001. Both occurrences of 00000008 survive, and line 7 has amount 0.00. The records are the same before and after any index change.

### Before you run

- Use a fresh approved training schema and run the primary setup in manual commit mode. Confirm M13_RANGE_TXN and the candidate index name are unused. Confirm the twelve-row insert before committing.
- Run the Db2 companion one statement at a time. Capture and retain the baseline before index creation. Use private candidate placement and two unused EXPLAIN tags.
- If approved location requirements call for explicit table-space placement, confirm the required primary-key enforcing index is available before inserting training rows.

### Inspect

- The FROM_ACCOUNT equality and SOURCE_LINE range are potential matching columns in that order. MATCHCOLS is a property of the plan Db2 actually chose.
- Compare ACCESSTYPE, ACCESSNAME, MATCHCOLS, INDEXONLY and the ORDER BY sort columns for the two runs. Both observations may describe the same plan on this fixture.
- After the native index change, run only the last SELECT of the primary file again and compare all six rows and duplicates. If a third experiment collects new statistics, tag it separately.

## Review a rejected-batch join and its sort

Keep all eight held rejects in source order while comparing a status-and-source index and the lookup into the transaction table.

[SQL and expected result](../../labs/module13/DB13L03_REJECT_REVIEW.sql) · [Db2 EXPLAIN and PLAN_TABLE](../../labs/module13/DB13L03_EXPLAIN.sql) · [Expected table](expected-reject-review.txt)

Expect eight ordered rows, including duplicate-ID lines 8 and 9 and NULL amount at line 12. Observe each step of the before and after plans separately from this result table.

### Before you run

- Run the primary file once using fresh M13_REVIEW targets in an approved private schema. Check both twelve-row inserts and query output before starting the Db2 companion.
- Reserve two new query numbers and capture the baseline plan before creating M13_OUT_STATUS_LINE on the private outcome table.
- Keep SQL text, connection settings, data and statistics practices comparable. Record any extra collection as a separate experiment.

### Inspect

- Capture all plan rows for each query number. Read table names, method, QBLOCKNO and PLANNO with the sort and index evidence rather than examining the first row alone.
- Eight of twelve outcomes qualify in this fixture. The candidate does not cover O.REASON or transaction columns, and sort avoidance depends on the full plan.
- After the candidate EXPLAIN, run the final SELECT only and compare the eighth row, both duplicate occurrences and the expected control 12 = 4 + 8.

## Notes and boundaries

- Access type, join method, sort selection and timing require Db2 for z/OS observation. The expected files contain logical data rows checked locally.
- Use a fresh private namespace for another run. Consult the approved training process for object cleanup and Db2 catalog changes.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The original capstone rejected eight held input occurrences and retained both rows that use transaction ID 00000008. The last lab preserves those outcomes, source positions, amounts and reasons while testing one access-path change on a private copy. This is the same evidence a support analyst uses to verify a tuning change leaves the reported batch intact.

[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Technical references

- Introduces access, join, sort and plan interpretation. [IBM Db2 13 for z/OS · Using EXPLAIN to understand the access path](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=performance-using-explain-understand-access-path)
- Documents syntax, tag semantics, scope and authorization. [IBM Db2 13 for z/OS · EXPLAIN statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-explain)
- Covers basic PLAN_TABLE prerequisites and approved creation methods. [IBM Db2 13 for z/OS · Creating EXPLAIN tables](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=explain-creating-tables)
- Defines the plan fields and access codes used in the labs. [IBM Db2 13 for z/OS · PLAN_TABLE](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-plan-table)
- Organizes plan interpretation by access, join and sorting evidence. [IBM Db2 13 for z/OS · Questions for investigating data access](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=explain-questions-investigating-data-access)
- Explains leading keys, matching counts, range predicates and exceptions. [IBM Db2 13 for z/OS · Matching index scan](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=dx-matching-index-scan-matchcols0)
- Covers index keys, uniqueness, coverage and placement choices. [IBM Db2 13 for z/OS · CREATE INDEX statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-create-index)
- Explains nonunique indexes and physical clustering. [IBM Db2 13 for z/OS · Indexes](https://www.ibm.com/docs/en/SSEPEK_13.0.0/pdf/db2z_13_introbook.pdf#page=131)
- Gives the sequence of matching, screening and later predicates. [IBM Db2 12 for z/OS · Summary of predicate processing](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=efficiently-summary-predicate-processing)
- Explains stage classification, type and predicate form. [IBM Db2 12 for z/OS · Stage 1 and stage 2 predicates](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=selection-stage-1-stage-2-predicates)
- Explains index-only access and practical access design. [IBM Db2 13 for z/OS · Physical database and query performance](https://www.ibm.com/docs/en/SSEPEK_13.0.0/pdf/db2z_13_introbook.pdf#page=245)
- Covers RUNSTATS, use of catalog statistics and comparing EXPLAIN data. [IBM Db2 13 for z/OS · Maintaining Db2 database statistics](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statistics-maintaining-db2-database)
- Details the optimizer context, maintenance and comparison tools. [IBM Db2 13 for z/OS · Maintaining data organization and statistics](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=performance-maintaining-data-organization-statistics)
- Covers profile-based utility collection and its effect on catalog evidence. [IBM Db2 13 for z/OS · Collecting statistics by using statistics profiles](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=profiles-collecting-statistics-by-using-statistics)
- Lists the SQL, statistics and host plan evidence useful for troubleshooting. [IBM Db2 13 for z/OS · Collecting access path diagnostic data](https://www.ibm.com/docs/en/SSEPEK_13.0.0/pdf/db2z_13_trbshootbook.pdf#page=490)
- Describes how package bind options capture static SQL plan evidence. [IBM Db2 13 for z/OS · EXPLAIN bind option](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=services-explain)
- Explains dynamic name resolution and the EXPLAIN output exception. [IBM Db2 13 for z/OS · Unqualified object name resolution](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=elements-unqualified-object-name-resolution)
