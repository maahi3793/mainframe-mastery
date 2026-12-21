# Db2 Module 03 · Joins & Aggregation

Attempt each exercise before reading its self-check.

## 1. Set the identity before writing a join

For each of the three lab files, write a one-sentence grain statement. Give the key to use for comparing results and predict the row count. Explain why the transaction ID is unsuitable for the first comparison.

**Self-check**

DB03L01 returns 12 rows keyed by SOURCE_LINE. DB03L02 returns 3 rows keyed by ACCOUNT_ID. DB03L03 returns 1 whole-batch control row. Source lines 8 and 9 are distinct inputs that both carry TXN_ID 00000008.

## 2. Measure what an inner join loses

In a copy of DB03L01, change only the destination join to INNER JOIN. List all source lines that survive. Restore the original join and explain what happened to the unknown destination and the absent destinations.

**Self-check**

Only lines 1 and 6 survive the inner destination join. Line 5 loses its unmatched key 99999 and the nine rows with no destination also disappear. The original left join preserves all 12.

## 3. Separate absent and unmatched

Keep the two outer joins from DB03L01. Write one filter for source rows that supplied a destination but did not find a master account, and a second filter for rows that supplied no destination. Compare their source-line lists.

**Self-check**

T.TO_ACCOUNT IS NOT NULL AND D.ACCOUNT_ID IS NULL returns only line 5. T.TO_ACCOUNT IS NULL returns lines 2, 3, 4 and 7–12. A filter on D.ACCOUNT_ID IS NULL alone returns both categories, for 10 rows.

## 4. Put a predicate on the intended side

Test two editions of DB03L01 with a destination-account condition for 20002. In one, add it to the destination ON clause. In the other, put it in the outer WHERE clause. Keep the same result ordering.

**Self-check**

AND D.ACCOUNT_ID = '20002' in ON retains 12 rows and only line 1 has a matched destination name. The WHERE condition reduces the result to line 1. In the ON edition, label the CASE result as a lookup under the restricted join because line 6 matches the unrestricted master.

## 5. Explain a group with zero accepted deposits

For account 20002 in DB03L02, predict JOIN_ROWS, DEPOSIT_COUNT, DEPOSIT_SUM and DEPOSIT_TOTAL. Find one accepted row involving that account and explain why it fails this lab's deposit criterion.

**Self-check**

The four values are 1, 0, NULL and 0.00. Source line 3 is a withdrawal from 20002 and source line 1 is a transfer into it. The classified operation must be D to become a deposit input.

## 6. Filter groups by a deposit threshold

Add a HAVING predicate to DB03L02 for accounts whose accepted deposit amounts exceed 100.00. Then run a separate variation for at least one accepted deposit.

**Self-check**

HAVING SUM(D.AMOUNT) > 100.00 retains only 30003 at 123.45. HAVING COUNT(D.SOURCE_LINE) >= 1 retains 10001 and 30003. Each HAVING clause follows GROUP BY and precedes ORDER BY.

## 7. Design a withdrawal summary without dropping accounts

Adapt DB03L02 to report accepted withdrawals at account grain. Rename the measures for the new operation and preserve the null versus displayed-zero distinction.

**Self-check**

Account 20002 has one accepted withdrawal of 50.00. Accounts 10001 and 30003 each have a match count of zero, a NULL raw sum and a displayed sum of 0.00. Line 4 was rejected and contributes no withdrawal amount.

## 8. Use two counts to inspect data quality

From BANK_TXN alone, display COUNT(*) and COUNT(AMOUNT) for the full fixture. Then return all staged rows whose amount fails numeric conversion and include the original amount text.

**Self-check**

The counts are 12 and 11. AMOUNT IS NULL returns line 12 with raw amount 00000010X and ID 00000011. Source line 7 is an actual numeric zero and remains in COUNT(AMOUNT).

## 9. Count rejected inputs by their recorded reason

Group BANK_OUTCOME by REASON for rejected status only, include COUNT(*) and sort by reason. Then keep only groups with more than one record.

**Self-check**

There are seven rejected-reason groups across eight input rows. DUPLICATE TRANSACTION ID is the unique reason with count 2. The accepted outcomes with null reasons are outside the selected population.

## 10. Expose a repeated transaction ID

From BANK_TXN, return business IDs for which the input has more than one source line. Then retrieve the source lines, operation and amount for that one ID in physical order.

**Self-check**

Group by TXN_ID and use HAVING COUNT(*) > 1. The only ID is 00000008, occurring at lines 8 and 9 with operations D and W and amounts of 1.00 each. Both input occurrences are present even though the amount values are equal.

## 11. Observe a join that multiplies rows

Self-join BANK_TXN as T1 and T2 on TXN_ID, restricting T1 to ID 00000008. Display the two source lines and T1.AMOUNT. Compare the raw amount sum over the join with the sum directly over the two source rows, then explain what SUM(DISTINCT T1.AMOUNT) does.

**Self-check**

The join pairs are (8,8), (8,9), (9,8) and (9,9). The four joined amounts sum to 4.00 and the two raw amounts sum to 2.00. SUM(DISTINCT T1.AMOUNT) returns 1.00 because it deduplicates equal amounts. For a per-line comparison, join unique source identities.

## 12. Make a missing outcome visible

In a copy of DB03L03, add AND O.SOURCE_LINE <> 12 to the outcome join ON clause. Predict the effect without deleting or editing the fixture. Then write a diagnostic query that identifies the input with an unmatched outcome under the same join condition.

**Self-check**

The control row has 12 inputs, 11 matched outcomes, 4 accepted and 7 rejected, with CHECK_OUTCOMES. Accepted money totals are unchanged since line 12 was rejected. An outer WHERE O.SOURCE_LINE IS NULL traces the missing result back to source line 12.

## 13. Reconcile the whole account portfolio

Sum OPENING_BALANCE from BANK_ACCOUNT and apply DB03L03's deposit and withdrawal totals. State the transfer volume separately. Compare your result with the original COBOL banking proposal report.

**Self-check**

1500.00 + 223.45 - 50.00 = 1673.45 and net change is 173.45. Accepted transfer volume is 200.00 and its portfolio effect is 0.00. The reported close is a proposed total and the fixture retains eight rejects.

## 14. Trace a count mismatch to evidence

Suppose a report shows 12 matched outcomes and four accepted, but only seven rejected. Write a short investigation sequence using the unmodified tables and fixture. Name which exact checks distinguish a missing outcome from an outcome-status filter.

**Self-check**

Count staged lines first, then left join on SOURCE_LINE and compare COUNT(*) with COUNT(O.SOURCE_LINE). Inspect unmatched keys and group matched rows by STATUS before applying any final report filters. The fixture returns 12 matched, groups A=4 and R=8, and no unmatched staged line. Trace per-line detail and predicates if the report still omits a reject.
