# Db2 Module 04 · Tables, Keys & Constraints

Attempt each exercise before reading its self-check.

## 1. State the grain

Describe one row in BANK_ACCOUNT, BANK_TXN, BANK_OUTCOME and M04_ACCEPTED. Identify the columns that preserve a reliable link back to raw intake.

**Self-check**

BANK_ACCOUNT has one account per ACCOUNT_ID, BANK_TXN has one raw input per SOURCE_LINE, BANK_OUTCOME has one recorded decision per SOURCE_LINE, and M04_ACCEPTED has one accepted event per SOURCE_LINE. The last three can be compared at original source-line grain.

## 2. Protect the duplicate evidence

Use the held fixture to explain what would happen if TXN_ID alone were the primary key of raw intake. List the input lines affected.

**Self-check**

Source lines 8 and 9 both use 00000008. A key on TXN_ID would reject one arrival or cause the load to fail, depending on the insertion approach. Keeping SOURCE_LINE as the raw key preserves both rejected records.

## 3. Carry the design to multiple files

Design the key for a collection that combines several banking batches with line numbers restarting at 1. The business ID is unique only within the accepted items of the same batch.

**Self-check**

Use (BATCH_ID, SOURCE_LINE) for physical identity, and a separate unique constraint on (BATCH_ID, TXN_ID) in the accepted table when the business guarantees within-batch uniqueness. The raw intake still preserves duplicate transaction IDs in each batch.

## 4. Predict the opening balance check

Compare opening balances 0.00, -0.01 and NULL as hypothetical values for a new M04_ACCOUNT row. Which rule allows or rejects each value?

**Self-check**

0.00 passes CHECK (OPENING_BALANCE >= 0.00). -0.01 fails M04A_BAL. NULL fails NOT NULL, which matters because a check comparison with NULL evaluates to unknown.

## 5. Plan the insert target mapping

In Lab 1, imagine the SELECT supplies OPENING_BALANCE immediately after ACCOUNT_ID. Which column order should the receiving list then use? Why avoid relying on implicit assignment?

**Self-check**

Use (ACCOUNT_ID, OPENING_BALANCE, ACCOUNT_NAME) to match the SELECT by position, or restore the original SELECT order. SQL does positional assignment from the query. A matching result label alone cannot redirect values between target columns.

## 6. Explain a default result

Before Lab 2's load, predict REVIEW_STATE for the three rows. On paper compare omitting that column, explicitly supplying 'R', explicitly supplying NULL and explicitly supplying a blank.

**Self-check**

Omission yields N for all three rows. R is valid and would store R. NULL fails NOT NULL and a blank fails the check that allows only N and R.

## 7. Trace an unknown operation

Follow original source line 10 through the first Lab 2 left join, the INSERT and the final SELECT. Predict its output row.

**Self-check**

The source operation is X and has no parent. The INSERT stores RAW_OP X, KNOWN_OP SQL null and default state N. The final join keeps its row with a null label. The output is 10|X|NULL|NULL|N.

## 8. Recognize an operation without approving it

Compare what Lab 2 reports about source lines 5 and 12 with the original COBOL reject evidence. Name the remaining fault in each one.

**Self-check**

The review table resolves T on line 5, which has an unknown destination 99999. It resolves D on line 12, which has malformed raw amount 00000010X. Operation matching alone leaves both reject reasons intact.

## 9. Name the parent and dependent sides

Identify the two foreign-key roles in Lab 3. Predict the behavior if the approved transfer supplies destination 99999, and if a deposit keeps its original null destination.

**Self-check**

FROM_ACCOUNT and TO_ACCOUNT separately reference M04_POST_ACCOUNT.ACCOUNT_ID. A supplied 99999 lacks a parent and violates M04X_DEST. A null deposit destination satisfies the shape rule and does not require a parent row.

## 10. Test the shape rule on paper

Compare a transfer 10001 to 10001, a transfer 10001 to NULL and a deposit 10001 to 20002. Assume the amount is positive and each supplied account exists.

**Self-check**

Under M04X_SHAPE all three fail. A transfer needs a supplied destination different from its origin, and a deposit needs a missing destination. Valid parent rows alone do not satisfy this cross-column check.

## 11. Isolate a duplicate-key failure

On paper propose a fifth Lab 3 row that repeats only the transaction ID of line 2. Give it a new source position and otherwise valid values. Predict the Db2 diagnostic and the expected number of accepted rows after that failed insert. If executed, use a separate private test run.

**Self-check**

For example, use (13, '00000001', 'D', '10001', NULL, 100.00) with the Lab 3 target list. M04X_ID is the only rule violated, so Db2 can report -803. Under an isolated attempt against the retained four-row baseline, the failed statement adds no fifth row.

## 12. Read a failed load report

A Lab 3 run recorded CREATE success and then -530 inserting an otherwise valid positive withdrawal. Describe the three checks you would make before a fresh attempt.

**Self-check**

Retain the failed statement and diagnostic, identify the named origin FK in the definition and check the exact FROM_ACCOUNT in M04_POST_ACCOUNT in the resolved training schema. Verify the parent load and inspect current target state before starting again.

## 13. Use catalog evidence

After successful Lab 3 provisioning, identify the exact key column expected for each of M04X_PK and M04X_ID. Describe how to scope the optional catalog query.

**Self-check**

M04X_PK has SOURCE_LINE and M04X_ID has TXN_ID, each at COLSEQ 1. Filter SYSIBM.SYSKEYCOLUSE by the actual training schema and M04_ACCEPTED rather than using the table name alone.

## 14. Reconcile the original evidence and projection

State the expected counts in original intake, original outcome and M04_ACCEPTED. Use the rejection file or BANK_OUTCOME to verify why the other eight are absent from the projection.

**Self-check**

BANK_TXN has 12 rows and BANK_OUTCOME has 12 decisions with 4 A and 8 R. M04_ACCEPTED contains lines 1, 2, 3 and 11. The load selects status A first. The original rejected rows remain in the read-only training fixture and still account for the held proposal.
