# Db2 Module 06 · Advanced SQL & Reconciliation

Attempt each exercise before reading its self-check.

## 1. Identify the comparison grains

For DB06L01, DB06L02's CTE operands and DB06L03's SIGNED_LEGS CTE, state what one row represents and how to distinguish two rows that share the same business ID or amount.

**Self-check**

DB06L01 shows one flagged physical input keyed by SOURCE_LINE. Each set operand uses SOURCE_LINE and RAW_RECORD. SIGNED_LEGS uses the original source line and posting role, and the two legs of a transfer go to different accounts.

## 2. Use an uncorrelated threshold

Write a query returning accounts whose opening balance is strictly greater than the average opening balance of all three accounts. Use one scalar subquery and order the accounts by ID.

**Self-check**

Use WHERE A.OPENING_BALANCE > (SELECT AVG(B.OPENING_BALANCE) FROM BANK_ACCOUNT AS B). The average is 500.00. Only account 10001 qualifies at 1000.00.

## 3. Predict either duplicate measure

For source lines 5, 8 and 9, compute the lab's ID_ROWS. Then add AND D.SOURCE_LINE <> T.SOURCE_LINE to the scalar subquery and compute the new number for those three rows before changing the outer predicate.

**Self-check**

ID_ROWS is 1, 2 and 2 because the subquery counts the current input. Excluding it gives 0, 1 and 1. A revised duplicate condition should then use ID_ROWS > 0. Keeping > 1 would miss both repeats.

## 4. Diagnose the scalar result shape

On paper replace the COUNT(*) in the scalar fullselect with D.SOURCE_LINE. For source line 8, list the inner result and explain why the revised scalar expression fails in Db2. Where would an EXISTS predicate help?

**Self-check**

The inner read gives source lines 8 and 9, so a scalar fullselect cannot yield one single-column value. Use COUNT for the number of matching rows or EXISTS with an explicit other-line predicate for a yes/no duplicate test.

## 5. Compare NOT EXISTS and NOT IN

List accounts whose key never appears in BANK_TXN.TO_ACCOUNT. Test the destination subquery once with NOT IN and again with correlated NOT EXISTS, using the entire held fixture. Explain the result difference.

**Self-check**

The unguarded NOT IN yields zero rows. Its subquery contains SQL null, making an otherwise unmatched comparison unknown. NOT EXISTS returns account 30003. Add WHERE TO_ACCOUNT IS NOT NULL to the NOT IN subquery to obtain the same result for these nonnull account keys.

## 6. Read the missing destination flag

On a copy of DB06L01, change NOT EXISTS to EXISTS and remove the duplicate arm from the final WHERE condition. Predict which transfer rows now qualify. Explain why one of them can still have a recorded reject.

**Self-check**

It returns lines 1 and 6. Both have matching destination keys. Line 6 also has the same origin and destination, so its saved outcome is R for TRANSFER ACCOUNTS MUST DIFFER. Existence answers one lookup question.

## 7. Compare equal counts with unequal sets

In a scratch copy of DB06L02 replace the final CLEAN_INPUT pair with source line 4 and the exact RAW_RECORD for line 4 from the held fixture. Keep the original held outcome evidence. Predict the seven counts and identify the two directional differences.

**Self-check**

The counts become 12, 4, 4, 3, 1, 1 and 8. Accepted-only contains original line 11. Clean-only contains original line 4. The equal populations of four each would hide the substitution if you checked only row counts.

## 8. Inspect the original held-only population

Use DB06L02's CTEs to view SOURCE_LINE and RAW_RECORD directly from HELD_INPUT_ONLY, ordered by source line. List the rows and identify the duplicate transaction ID by its first eight characters.

**Self-check**

The source lines are 4, 5, 6, 7, 8, 9, 10 and 12. Lines 8 and 9 both start with 00000008, and their operation characters differ. Both remain in the output.

## 9. Measure the cost of projecting only IDs

On paper and then with a query, project TXN_ID only in the two branches of HELD_INPUT EXCEPT CLEAN_INPUT. Compare that count with the shipped source-line result. Explain how to recover the original multiplicity.

**Self-check**

There are seven distinct held-only business IDs because 00000008 occurs in two held-only rows. The shipped result has eight because its projection includes SOURCE_LINE. Compare at that key when the question concerns physical inputs.

## 10. Choose between UNION and UNION ALL

Create a scratch SELECT from BANK_OUTCOME that emits integer 1 for each accepted row in each of two identical select branches. Predict the row counts when the branches use UNION and UNION ALL.

**Self-check**

Each branch emits four copies of 1. UNION ALL appends all eight rows. UNION gives one distinct value. The posting calculation uses UNION ALL to preserve contributors even when report projections happen to contain identical values.

## 11. Trace the accepted transfer

Change the final SELECT of DB06L03 to list the SIGNED_LEGS rows for SOURCE_LINE = 1. Show the account, role and signed value for both legs. Report their combined effect on the portfolio.

**Self-check**

Account 10001 has T and -200.00. Account 20002 has I and 200.00. The two values sum to 0.00 for the portfolio. Each account's proposal still depends on its own leg.

## 12. Rebuild each opening-to-closing equation

Without using the final proposed column, reconstruct the closing value for all three accounts from the positive movement totals. Then compare their sum with the expected COBOL total.

**Self-check**

10001 is 1000.00 + 100.00 - 200.00 = 900.00. 20002 is 500.00 - 50.00 + 200.00 = 650.00. 30003 is 0.00 + 123.45 = 123.45. Their sum is 1673.45.

## 13. Detect a suppressed transfer branch

On a scratch copy of DB06L03, add AND SOURCE_LINE <> 1 to the incoming transfer branch only. Predict the changed leg count, transfer totals, proposed balance for 20002 and proposed total. Leave the original file unchanged.

**Self-check**

One credit leg disappears, so the leg count is 4. Transfer-out is 200.00 and transfer-in is 0.00. Account 20002 ends at 450.00 and the portfolio proposal falls to 1473.45. The input and acceptance counts remain 12 and 4.

## 14. Write a reconciliation handoff

Write compact run evidence that distinguishes the SQL calculations from the saved held outcome. Include population counts, the two difference counts, the account-level proposals, the portfolio total and the control that governs release.

**Self-check**

Record 12 staged rows, 4 accepted, 8 rejected, 4 clean matches, 0 accepted-only and 0 clean-only, and 5 posting legs. List 900.00, 650.00 and 123.45 by account and the 1673.45 proposal. The original held batch remains held under its capstone release rule.
