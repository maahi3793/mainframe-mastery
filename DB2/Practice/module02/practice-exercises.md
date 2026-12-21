# Db2 Module 02 · SELECT, Filters & Data Types

Attempt each exercise before reading its self-check.

## 1. Write a query for a three-column handoff

Read BANK_ACCOUNT and return ACCOUNT_ID, ACCOUNT_NAME and OPENING_BALANCE under the name START_BALANCE. Put the identifier first and order by account ID. Check the result metadata and row identities.

**Self-check**

The headings are ACCOUNT_ID, ACCOUNT_NAME and START_BALANCE in that order. Expect 10001 Grace Hopper 1000.00, 20002 Alan Turing 500.00 and 30003 Ada Lovelace 0.00. The projected balance keeps the numeric type of its source column.

## 2. Prove an inclusive range with two comparisons

Replace BETWEEN in a copy of D02L01 with two comparisons joined by AND. Predict the qualifying IDs and order, then compare all output cells to the supplied baseline.

**Self-check**

OPENING_BALANCE >= 500.00 AND OPENING_BALANCE <= 1000.00 keeps 20002 then 10001. The review balances remain 525.00 and 1025.00, and the two range-position labels match the baseline.

## 3. Change a policy boundary and keep the labels accurate

Widen D02L01 to include opening balances 0.00 through 1000.00. Update RANGE_POSITION along with the WHERE clause. Then try a separate copy of the original with a strictly interior interval.

**Self-check**

With the wider inclusive range, 30003 is LOW_ENDPOINT, 20002 is INSIDE_RANGE and 10001 is HIGH_ENDPOINT in that order. With OPENING_BALANCE > 500.00 AND OPENING_BALANCE < 1000.00, the query succeeds with zero rows.

## 4. Put a computed filter in the right scope

Starting from D02L01, keep its original range and add a requirement that the hypothetical review amount must be at least 510.00. Use the numeric expression in the filter. Compare with adding the same threshold against OPENING_BALANCE.

**Self-check**

With AND (OPENING_BALANCE + 25.00) >= 510.00 both 20002 and 10001 qualify. With AND OPENING_BALANCE >= 510.00 only 10001 qualifies. REVIEW_BALANCE is an output alias from the same query block, so use the source expression in WHERE.

## 5. Check precision before setting an output contract

On paper determine the largest positive opening balance allowed by DECIMAL(9,2). Add 25.00 and check whether DECIMAL(9,2) and DECIMAL(10,2) can each hold the result. Explain why displaying two decimal places in a client cannot establish the type.

**Self-check**

The largest opening balance is 9999999.99 and the sum is 10000024.99, with eight digits before the point. DECIMAL(9,2) has room for seven whole digits. DECIMAL(10,2) has room for eight, so the explicit result type fits. Inspect the declared type or result metadata for the actual precision and scale.

## 6. Use the declared type of a transaction identifier

Query BANK_TXN for the character identifier 00000008. Return SOURCE_LINE, TXN_ID and OPERATION ordered by SOURCE_LINE. Describe the row grain and which key can uniquely identify an input row.

**Self-check**

Use TXN_ID = '00000008'. Expect 8|00000008|D and 9|00000008|W. SOURCE_LINE identifies each captured record and the shared TXN_ID is the business identifier submitted in both records.

## 7. Choose how to handle an unknown comparison

Select SOURCE_LINE and AMOUNT where AMOUNT <> 0.00. Then write a second version that includes rows with unparsed amounts as well. Compare the two row counts and identify any added record.

**Self-check**

The first version returns ten rows. Zero at line 7 makes the predicate FALSE and NULL at line 12 makes it UNKNOWN. Adding OR AMOUNT IS NULL returns eleven rows by including line 12.

## 8. Trace the three-valued logic in an exception filter

Evaluate the two tests in D02L02, AMOUNT = 0.00 and AMOUNT IS NULL, for source lines 1, 7 and 12. Write each pair of values and the result of the OR.

**Self-check**

Line 1 gives FALSE and FALSE, yielding FALSE. Line 7 gives TRUE and FALSE, yielding TRUE. Line 12 gives UNKNOWN and TRUE, yielding TRUE. WHERE keeps lines 7 and 12.

## 9. Retain the source state behind a display default

Read D02L02 as if a report used only DISPLAY_AMOUNT. Identify the interpretation error and the smallest change to the report columns that makes the two result rows distinguishable by parse state. Run a separate query returning only unparsed rows.

**Self-check**

Both DISPLAY_AMOUNT values are 0.00. AMOUNT_CHECK adds ZERO and UNPARSED as separate labels. A filter of AMOUNT IS NULL returns only source line 12, and RAW_AMOUNT there is 00000010X.

## 10. Separate missing destinations from a supplied account ID

Query BANK_TXN once for TO_ACCOUNT IS NULL and once for TO_ACCOUNT = '99999'. Predict the counts and source lines, then explain which query reflects the mapping from the raw 00000 sentinel.

**Self-check**

NULL matches lines 2, 3, 4, 7, 8, 9, 10, 11 and 12. The fixture maps the nine raw 00000 destinations to NULL. The supplied destination 99999 matches line 5 and stays visible for lookup.

## 11. Check a code list with row-level evidence

Return SOURCE_LINE, TXN_ID and OPERATION for transfers and withdrawals in BANK_TXN, in source order. Write the predicate with IN, then try equivalent equality predicates joined by OR.

**Self-check**

OPERATION IN ('T', 'W') matches lines 1, 3, 4, 5, 6 and 9. The equality version uses OPERATION = 'T' OR OPERATION = 'W' and returns the same six source lines.

## 12. Catch an OR branch that escapes the ID pattern

Narrow the D02L03 pattern to '0000000_' and leave its parentheses intact. Predict which source lines now appear. Then remove the parentheses around the amount alternatives and compare the results.

**Self-check**

The parenthesized version has nine lines in the order 1, 2, 3, 4, 5, 6, 8, 9, 10. Lines 11 and 12 fail the narrower pattern and line 7 is zero. With parentheses removed, AND binds before OR. AMOUNT IS NULL now admits line 12, giving ten rows.

## 13. Make NULL placement and duplicate ordering explicit

Inspect the four keys in D02L03's ORDER BY. Explain what the CASE sort bucket does and identify the rows that the final key orders. Predict the Db2 for z/OS output difference from using ORDER BY AMOUNT DESC alone.

**Self-check**

The bucket places all known amounts ahead of NULL. The final key orders source lines 8 and 9, which tie on bucket, amount and TXN_ID. On Db2 for z/OS, AMOUNT DESC alone places line 12 first and leaves the order within the 1.00 group unspecified.

## 14. Validate a review report against the capstone evidence

Compare D02L03 rows for source lines 1, 4, 5 and 10 against the COBOL Module 15 audit and rejects or a separate query on BANK_OUTCOME. Summarize what each row proves about the value of OPERATION_CHECK for posting decisions.

**Self-check**

Line 1 is a known transfer accepted by the capstone. Lines 4 and 5 also have known codes. Their outcomes record insufficient funds and destination account lookup failure respectively. Line 10 carries X and was rejected for an unknown operation. Preserve SOURCE_LINE so a review row can be matched to the independent outcome.
