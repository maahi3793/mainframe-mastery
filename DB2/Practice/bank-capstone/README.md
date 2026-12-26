# One banking batch across COBOL, JCL, and Db2

COBOL Module 15 produced the held batch’s proposal, audit, rejects, and control report. JCL Module 17 ran the full held fixture and the separate four-record clean fixture. Db2 Module 16 stages and reconciles the two runs. Db2 Module 17 rehearses posting the clean candidate to private training tables, rolling back a failed attempt, and checking a rerun. [COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Match the inputs and decisions

| Case | Original reference evidence | Db2 control expectation |
| --- | --- | --- |
| Held | Twelve delivered rows, four accepted audit rows, and eight rejects. The JCL job’s `PAY` step returns 4 and its `HOLD` step records the hold. [Input](../../../Practice/module15/bank-transactions.txt) · [Rejects](../../../JCL/Practice/module17/expected-held-rejects.txt) · [Notice](../../../JCL/Practice/module17/expected-held-notice.txt) | `HELD / HOLD`. Retain all twelve rows, including both records with transaction ID `00000008`. The private posting gate declines this run. |
| Clean | Four delivered rows, four accepted audit rows, and an empty reject stream. `PAY` returns 0 and `CANDIDAT` records eligibility for review. [Input](../../../JCL/Practice/module17/bank-clean-transactions.txt) · [Notice](../../../JCL/Practice/module17/expected-clean-notice.txt) | `CLEAN / CANDIDATE`. Verify coverage, match accepted payloads to the held run, and reconcile all balances before the training post. |

The clean file’s positions `1, 2, 3, 4` map to held positions `1, 2, 3, 11`. The accepted audit runs in transaction-ID order `00000001, 00000002, 00000003, 00000010`, which maps to held positions `2, 3, 1, 11`. Keep the file positions with the raw records. The reject records at held positions 8 and 9 share an ID. [COBOL audit](../../../Practice/module15/expected-bank-audit.txt) · [Clean JCL audit](../../../JCL/Practice/module17/expected-clean-audit.txt)

| Account | Opening | Proposed in both runs |
| --- | ---: | ---: |
| `10001` | 1000.00 | 900.00 |
| `20002` | 500.00 | 650.00 |
| `30003` | 0.00 | 123.45 |
| **Total** | **1500.00** | **1673.45** |

Four accepted transactions contribute five signed ledger legs. The 200.00 transfer writes a debit and a credit to different accounts, which cancel in the portfolio total. Deposits add 223.45 and the withdrawal subtracts 50.00. Equal proposals across the two fixtures coexist with different release decisions. [COBOL proposed master](../../../Practice/module15/expected-bank-accounts-proposed.txt) · [Held JCL account output](../../../JCL/Practice/module17/expected-held-acctout.txt) · [Clean JCL account output](../../../JCL/Practice/module17/expected-clean-acctout.txt)

## Run the six labs in order

1. In an approved private schema, load the [shared banking setup](../bank-fixture/README.md) if needed. Load [clean-input.sql](clean-input.sql) into the same schema, verify the four positions above, and commit the setup. Each `BANK_CLEAN_INPUT` row retains its clean feed position, corresponding held position, and exact original 28-character payload.
2. Work through [Module 16](../../modules/module-16-stage-reconcile.html) in lab order. Check the committed staged inputs, the two run decisions, and all six proposal rows. Keep the resulting `M16_` tables frozen for Module 17.
3. Run [Module 17](../../modules/module-17-post-recover.html) in the same schema. Use a single training worker and execute one statement at a time with autocommit off. Compare affected counts before each commit. Verify the rollback evidence, then compare the committed receipts, signed legs, balances, and completion marker. Use the repeat lab to verify the same input produces zero new effects.
4. Keep both original fixture versions and their expected COBOL/JCL evidence with the run record. A change in input bytes, scope, or business decision needs investigation before reuse of a batch identity. Keep operational release authority separate from training outcomes.

Use the [local checker](../../authoring/README.md) to replay the six files sequentially in one isolated SQLite database. Native Db2 locking, authorizations, SQL diagnostics, and JES execution require an approved host run.
