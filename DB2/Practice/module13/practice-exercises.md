# Db2 Module 13 · Indexes & Access Paths

Attempt each exercise before reading its self-check.

## 1. Establish the account lookup result

Run Lab 1. Then try account 30003 and an ID outside the three original accounts in separate query copies. State which result is zero and which result is empty.

**Self-check**

10001 returns Grace Hopper and 1000.00. 30003 returns Ada Lovelace and 0.00. A missing key such as 99999 returns no row. A database row with a zero balance is valid banking data.

## 2. Trace an EXPLAIN capture to its session

Record CURRENT SCHEMA, CURRENT SQLID, target subsystem, actual qualifying plan table and the Lab 1 query number. Suppose the SELECT works and the qualifying PLAN_TABLE has no rows for that number. List two facts to check.

**Self-check**

Check whether EXPLAIN itself succeeded under the explaining identity and whether its output was written to the object you queried. Compare the actual tag and time. Object name resolution can place application tables and evidence under different qualifiers.

## 3. Read mutually exclusive path observations

Consider an access row with ACCESSTYPE R, blank ACCESSNAME and MATCHCOLS 0. Consider a second capture with ACCESSTYPE I, an index name and MATCHCOLS 1. Explain what each shows for the lookup.

**Self-check**

R indicates a table-space scan. An applicable I row identifies the named index access with one matching column. Both plans can produce the same one-row result. The values describe choices without establishing which plan ran faster.

## 4. Predict the matching prefix

For the Lab 2 equality FROM_ACCOUNT and range SOURCE_LINE, evaluate candidate orders (FROM_ACCOUNT, SOURCE_LINE, OPERATION) and (SOURCE_LINE, FROM_ACCOUNT). Use a hypothetical additional equality on OPERATION.

**Self-check**

The first order can ordinarily use FROM_ACCOUNT and SOURCE_LINE for matching. The range on SOURCE_LINE ends the ordinary prefix before OPERATION, which can still be evaluated as another filter. In the reverse order the leading SOURCE_LINE range usually ends the matching prefix after one key. Verify the actual plan and any optimizer exceptions.

## 5. Remove the leading equality in a query copy

Change only the final Lab 2 SELECT to keep SOURCE_LINE BETWEEN 5 AND 10 without the account filter. Predict the output count and say why the plan still deserves comparison.

**Self-check**

All six positions happen to belong to 10001 in this fixture, so the result remains six rows. The FROM_ACCOUNT leading key is now unconstrained. The predicate contract is broader and may return other accounts on different data. Compare which index, if any, Db2 chose instead of treating fixture equality as equivalence.

## 6. Extend the range and retain nulls

In a copy of the final Lab 2 SELECT, extend the upper bound to twelve. List the source lines that qualify and identify the two different unusual amount values.

**Self-check**

The qualifying lines are 5, 6, 7, 8, 9, 10 and 12. Line 11 belongs to account 30003. Line 7 has numeric 0.00 and line 12 has SQL NULL. The result preserves both original duplicate-ID rows.

## 7. Judge index-only access from a projection

Explain why the two-column candidate in Lab 2 cannot by itself cover all four projected fields. Which two projected fields would build a simple covered variant to investigate?

**Self-check**

The candidate contains FROM_ACCOUNT and SOURCE_LINE. It contains neither TXN_ID nor AMOUNT. A variant projecting only FROM_ACCOUNT and SOURCE_LINE can make coverage possible if Db2 uses the candidate and needs no additional columns. Read INDEXONLY for the chosen step.

## 8. Assess the ordering claim

A developer proposes removing ORDER BY SOURCE_LINE because the candidate keeps source lines sorted within one account. Review that change for an application that promises arrival order.

**Self-check**

Keep ORDER BY in the statement. An access path can supply its requested sequence without a sort, yet the optimizer may use a different path later. The consumer needs a statement-level ordering contract independent of which index is used. Compare sort evidence without changing that requirement.

## 9. Keep the duplicate rejection occurrences

List the two business-identical IDs in the reject review and give their occurrence keys and operation codes. Explain why testing only total row count can miss a regression.

**Self-check**

ID 00000008 appears on source lines 8 and 9 with D and W respectively. A missing row and an extra row can leave the same count. Compare ordered source-line keys, classification, operation, amount and reason. The original inputs and their stored outcomes match on unique source position.

## 10. Read the reject plan across both tables

Collect both QUERYNO sets in the native Lab 3 companion. Describe a method to compare access to the outcome and transaction copies and any sort.

**Self-check**

Separate the baseline and candidate by QUERYNO and EXPLAIN_TIME. Walk QBLOCKNO, PLANNO and MIXOPSEQ within each capture. For each named input record METHOD, ACCESSTYPE, ACCESSNAME, MATCHCOLS and INDEXONLY, then inspect the ORDER BY sort fields and any separate steps. Verify all eight output rows after the change.

## 11. Reason about status selectivity

Eight of twelve held outcomes are rejected. Another batch has very few rejects. What evidence should you gather before predicting that a status-leading index will benefit both?

**Self-check**

Record row and page counts, relevant statistics and the frequency of each target value, together with the exact predicates and output volume. Obtain plans in matching contexts and representative workload measurements if runtime matters. The twelve-row fixture provides an observation and does not model the larger population.

## 12. Isolate the index and statistics effects

You create the candidate and collect new statistics before taking one combined post-change plan. Propose a more informative comparison that still uses the same logical report.

**Self-check**

Save the original plan, then capture another after index creation under documented unchanged collection conditions. If approved, collect the relevant statistics with the specified profile and capture a third plan. Use distinct query tags, exact query text and data version, and verify each unchanged query result.

## 13. Distinguish package evidence from scratch SQL

A COBOL batch uses bound static SQL. An interactive SELECT with similar wording explains a candidate index, while the nightly package still consumes excessive CPU. What do you request?

**Self-check**

Gather the exact static statement identity, package and version, bind context and actual package plan evidence. Compare the resolved tables, catalog statistics and production telemetry for the workload. Keep the interactive plan as a separate experiment.

## 14. Hand off a clean before-and-after observation

Write a short review note for Lab 3 if both captures use a scan and the ordered eight-row results are unchanged. Include a valid next piece of evidence.

**Self-check**

Record the held fixture identity and counts, both fresh query tags and timestamps, the scan evidence, the candidate index and target schema, and a match to the complete ordered output. Explain that this fixture showed no path change. Obtain an appropriate representative plan and runtime comparison before deciding whether to use the candidate.
