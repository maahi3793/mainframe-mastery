# Db2 Module 14 · Utilities & Recovery

Attempt each exercise before reading its self-check.

## 1. Identify the actual recovery scope

Two people both say 'account table'. One check points to ZTRAIN.BANK_ACCOUNT and the other to Z14OWN.M14_ACCOUNT. State the SQL source, SQL target, and database/table space to put on the Module 14 recovery request.

**Self-check**

Use ZTRAIN.BANK_ACCOUNT only as source evidence. Confirm Z14OWN.M14_ACCOUNT is the single private table in Z14BANK.ACCTTS and bind the recovery request to that physical target. Stop if the catalog mapping or owner differs.

## 2. Read a partial UNLOAD attempt

An extract data set was cataloged, but the last message reports that one field conversion failed. Explain what to save and what to compare before using the two output files.

**Self-check**

Save the actual utility ID, SYSPRINT and allocation messages, supplied SYSIN and both output names. Inspect RC, processed and rejected counts, actual record format and the generated mapping. Treat the pair as unresolved until the full three-key comparison and normal completion are verified.

## 3. Tie control records to row records

An operator pulls SYSREC from today's Lab 1 run and SYSPUNCH from a previous test with a modified amount column. Describe the failure that can survive a three-record count.

**Self-check**

The control positions and types can interpret today's fields incorrectly despite three physical records. Keep data and LOAD controls paired by the actual run. Compare decoded keys, names and two-place balances with the fixture and verify the matched record format.

## 4. Prepare a separate LOAD rehearsal

A peer asks to submit the generated SYSPUNCH controls as-is for a test. Specify the boundaries and evidence you would require before invoking a LOAD.

**Self-check**

Review the generated INDDN and field format, point to a separately approved empty compatible table and review RESUME or REPLACE, logging, copy policy, constraint/index effects and expected counts. Retain the original unload untouched and verify target state and logical values after the rehearsal.

## 5. Explain a RUNSTATS discrepancy

Live SQL against the private table reports three rows and 1500.00, while CARDF shows 2. Check three details in order before proposing any data correction.

**Self-check**

Check the catalog schema/name and database/space filters. Check STATSTIME and the exact intended RUNSTATS utility result. Check sampling and UPDATE options and whether the data was different during the collection. Correct an evidence or collection mismatch before changing any rows.

## 6. Choose between statistics and REORG

Your last EXPLAIN shows a scan on a three-row table and a separate incident reports physical disorder on a larger table. For each, describe which evidence would justify RUNSTATS or REORG.

**Self-check**

Review current statistics, predicate shape and alternatives before treating the tiny scan as a problem. Choose a suitable RUNSTATS scope when optimizer inputs are stale or missing. For physical disorder confirm metrics, space, share level, phase availability and expected impact before an approved REORG.

## 7. Read the COPY catalog gate

COPY seems complete, but section B finds an ICTYPE I row for the name in RECOVER. Give the expected evidence and your next action.

**Self-check**

The lesson needs a whole-space row with DSNUM 0, ICTYPE F, SHRLEVEL R, exact database, space and unique DSN, plus actual COPY RC 0. An incremental row fails this gate. Preserve the report and review the intended full-copy attempt before making the test change.

## 8. Prove the change was durable

At section C you select 1025.00 from the same SQL session immediately after UPDATE. Is that enough to show the fixture is ready for the recovery comparison? Give the additional checks.

**Self-check**

Require the guarded update to affect one row, verify the COMMIT result, and read the changed value in a committed read unit. Compare the other two balances and end the reader before recovery. A provisional read cannot establish durability.

## 9. Match the exact copy

A colleague replaces TOCOPY with a recent file from the same database whose TSNAME differs. List the checks that make you reject the substitution.

**Self-check**

Check the exact physical space, whole-space scope, unique dataset, full reference copy marker and copy point against the recorded baseline. A copy of another space has a different recoverable object. Obtain the actual verified copy for this lab before proceeding.

## 10. Read an interrupted recovery job

RECUP stops at a nonzero RC and RBLD is bypassed. Explain what conclusion you may draw, what evidence to retain, and what you verify before further work.

**Self-check**

Mark the rehearsal incomplete. Save the first failure diagnostic, exact utility IDs, copy data set, job control and relevant allocation and phase reports. Determine actual table-space and index state with the training owner before planning any follow-up. A bypassed index step supplies no completion evidence.

## 11. Compare equal totals with different rows

After a recovery, a report shows 1500.00 total and three accounts. The balance for 10001 is 1050.00, the balance for 20002 is 450.00, and the third is zero. Is the lab's baseline satisfied?

**Self-check**

The detailed comparison fails on the first two rows despite matching count and total. Expected amounts are 1000.00 and 500.00 for those keys. Verify table identity, recovery point and post-recovery activity before accepting the result.

## 12. Distinguish recovery from rollback

Compare backing out the Lab 3 update before COMMIT, recovering to current after COMMIT, and restoring the full reference copy selected before COMMIT.

**Self-check**

Rollback before commit removes pending work in the current unit. Current recovery aims to preserve committed changes by using applicable copies and logs. TOCOPY in this exercise selects the earlier image, producing the original 1000.00 value after the later change had committed.

## 13. Plan a related-object assessment

Suppose a new version of the account design adds a dependent ledger table space and externally published files. List the decisions that must be made before applying the exercise pattern to it.

**Self-check**

Identify the dependencies, an agreed consistent recovery point, relevant index and related object states, and which committed work and external publications require reconciliation or approved replay. The training deck was scoped to one isolated space. Have the affected owners review the new scope and return-to-service evidence.

## 14. Build the handoff worksheet

List the minimum facts you would hand to the next operator to explain how the original opening account data passed through UNLOAD, RUNSTATS and recovery.

**Self-check**

Include actual subsystem, qualified table, database/space, source and output identities, dates/times, utility IDs, actual return codes and phase status. Record three decoded extract rows, live count/total, catalog row/timestamp, verified copy registration and the before, committed-change and restored balances.
