# Shared Db2 banking fixture

These lessons reuse the entire held-run input from COBOL Module 15 and JCL Module 17. Every transaction is loaded in original arrival order with its own source line, including both records for transaction ID `00000008`. The outcome table captures the original COBOL audit and rejects. [COBOL banking capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Source and table mapping

| Table and grain | COBOL source | Mapping |
| --- | --- | --- |
| `BANK_ACCOUNT`, one row per original account | [34-character master](../../../Practice/module15/bank-accounts.txt) | Positions 1–5 are the account ID, 6–25 are the blank-padded name and 26–34 are opening cents. Strip the name padding and divide cents by 100 for `OPENING_BALANCE`. |
| `BANK_TXN`, one row per input record | [28-character transactions](../../../Practice/module15/bank-transactions.txt) | Positions 1–8 are the transaction ID, 9 is the operation, 10–14 are the source account, 15–19 are the destination and 20–28 are the raw amount. Store the complete row in `RAW_RECORD` and its one-based arrival position in `SOURCE_LINE`. |
| `BANK_OUTCOME`, one row per input record | [Accepted audit](../../../Practice/module15/expected-bank-audit.txt) and [rejected rows](../../../Practice/module15/expected-bank-rejects.txt) | Rejects give the original line, reason and input record. The other input lines have matching accepted audit entries. Record `A` with a missing reason or `R` with the supplied reason. |

Account and transaction identifiers are character strings. The destination sentinel `00000` maps to SQL NULL in `TO_ACCOUNT`. An unknown destination such as `99999` stays in that column so a join can expose the missing master row. `RAW_AMOUNT` preserves all nine characters including `00000010X` on source line 12. `AMOUNT` contains parsed decimal dollars or SQL NULL when the field contains malformed digits. The zero amount on line 7 is numeric and distinct from the malformed amount. The staging table keys on `SOURCE_LINE`, allowing invalid account references and repeated IDs to remain available for review.

| Cross-check | Expected |
| --- | --- |
| Accounts and opening total | 3 and 1500.00 |
| Input and outcomes | 12 transactions, 4 accepted, 8 rejected |
| Accepted source lines | 1, 2, 3 and 11 |
| Repeated ID | `00000008` on source lines 8 and 9, both rejected |
| Accepted deposit, withdrawal and transfer amounts | 223.45, 50.00 and 200.00 respectively |
| Proposed closing total | 1673.45, accounting for the deposits and withdrawals. Transfers net to zero across the accounts. |

The opening balances stay in the master snapshot. Use the [original report](../../../Practice/module15/expected-bank-report.txt) and [proposed master](../../../Practice/module15/expected-bank-accounts-proposed.txt) to cross-check the closing total.

## Set up a Db2 for z/OS training session

1. Use an approved training subsystem and a new training schema, or have your instructor provision the three objects there. The supplied DDL uses implicit placement, which also creates the primary-key indexes. When the site supplies existing table spaces, ask the instructor to use the approved placement and create the required indexes as part of provisioning. [IBM CREATE TABLE reference](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-create-table)
2. In a dynamic SQL session with run behavior, issue `SET SCHEMA = 'ZTRAIN';` with your actual training schema substituted and verify it with `VALUES CURRENT SCHEMA;`. Repeat the setup if the tool opens a new session for each run. If the tool uses a different name resolution rule, explicitly qualify each table in the setup and lab copies with your approved schema. Use your authorized training ID. [IBM SET SCHEMA reference](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-set-schema) · [IBM object name resolution](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=elements-unqualified-object-name-resolution)
3. Execute [setup.sql](setup.sql) once with the training tool’s statement terminator and its approved commit settings. Check diagnostics and row counts after each setup phase. If the tool permits manual commit, commit the successful setup after the counts match. If execution fails partway, inspect which objects and rows already exist before retrying or ask for a fresh training schema. Keep the original sample files with their original record widths.
4. Run each lab in the same schema. Compare the column order, row order, leading zeros, nulls and two-decimal money fields with the corresponding expected table. The expected files use pipe separators, unpadded identifiers, decimal points and the literal token `NULL` for a missing value. SQL tools might use a different display marker. Record the tool’s actual messages separately from the data rows.
5. Modules 04 and 05 create private working tables from the fixture. Follow the lab's object names and transaction checkpoints. For a repeat, provision fresh working names in your private schema or use a new training schema with its own fixture. Module 06 also compares the held input with the [original four-record clean fixture](../../../JCL/Practice/module17/bank-clean-transactions.txt).
6. Modules 07–09 read the same tables through static SQL in COBOL. Bind each lab’s DBRM using the package qualifier for the schema that holds your fixture. Use the [build, bind and run lesson](../../modules/module-08-compile-bind-run.html) to confirm the loaded program, package, plan and subsystem.
7. Module 10 deliberately exercises read errors against the same tables. Module 11 uses separate training connections to observe contention on private copies. Module 12 keeps its batch journal and checkpoint in private tables seeded from the fixture. Follow the lab’s session and commit instructions for each exercise.
8. Modules 13–15 use the fixture to verify query results, utility outcomes and release changes. Create indexes, run utilities and rehearse changes on the private objects named in each lesson. The source tables remain the reference for row and balance comparisons.
9. Modules 16 and 17 add the independent clean input from JCL Module 17. Load the clean setup alongside this fixture and carry the Module 16 tables into Module 17. [Banking capstone evidence and run order](../bank-capstone/README.md)

Use the [Db2 roadmap](../../index.html) for the three lessons, or run the [local content and result checker](../../authoring/README.md) to compare all shipped results on a workstation without a Db2 connection.
