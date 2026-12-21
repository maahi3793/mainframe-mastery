# Db2 Module 10 · SQLCODE Diagnostics

Attempt each exercise before reading its self-check.

## 1. Classify the two account lookups

Write the expected statement code, state and display value for account 30003 and the absent key 99999. Explain what the program can read from the balance field after each statement.

**Self-check**

30003 returns code 0 and state 00000, with an expected zero balance. The missing key returns +100 and 02000. Report NO-ROW using its requested key and leave the previous balance out of that record.

## 2. Check the final job against the statement outcome

DB10L02 has output containing -305 while the native application finishes with return code 0. Decide what evidence confirms the exercise succeeded.

**Self-check**

Check both application records, the first code and state, the second code and state, indicator -1 and the application return code. The first condition was deliberately provoked and handled. Retain the actual step and attachment messages as separate evidence.

## 3. Catch stale data after a missing lookup

Mentally change Lab 1 to read account 10001 before 99999. A maintainer prints HV-BALANCE after both statements without inspecting SQLCODE. Explain the misleading output and propose a guard.

**Self-check**

A previously returned 1000.00 can remain in host storage during the missing lookup. It would look as if key 99999 had that amount. Only consume HV-BALANCE on the clean return branch and identify the missing account by its request key.

## 4. Predict a row with a NULL amount

Trace source line 12 in Lab 2. Record what the source row contains, what happens without an indicator, and the expected corrected result.

**Self-check**

The row exists and the parsed amount is NULL because the raw amount contains a nonnumeric character. The unpaired output receives -305 and 22002. With the paired indicator, the statement can succeed and return indicator -1 while the program emits NULL.

## 5. Compare a stored zero with a NULL

Probe line 7 using the corrected SELECT from Lab 2 in a private read-only copy. Compare its results to line 12 and explain when the numeric host field can be printed.

**Self-check**

Line 7 has a numeric amount of 0.00 and its successful fetch has indicator 0. Line 12 has a successful result with indicator -1 and should display NULL. Read the numeric item only for a valid present value.

## 6. Preserve diagnostics across two statements

A proposed edit to Lab 2 removes FIRST-CODE and FIRST-STATE and prints SQLCODE and SQLSTATE for both lines after the corrected SELECT. Predict what evidence disappears and how to preserve it.

**Self-check**

Both lines could report the second result, which is code 0 and state 00000 in the fixture. Copy the -305 and 22002 from the failing SELECT before issuing the corrected one. Keep the first statement tag with the saved values.

## 7. Explain duplicate rows in staging

Identify why Lab 3 produces -811. Write the two observable source identities, operation codes and original outcome for transaction ID 00000008.

**Self-check**

The singleton predicate uses a repeated transaction ID. Source line 8 is D and line 9 is W, with R and DUPLICATE TRANSACTION ID in both corresponding held outcomes. SELECT INTO for that repeated key fails with -811 and 21000.

## 8. Choose a query that fits the caller

One consumer wants a known physical occurrence of transaction ID 00000008 and another needs every occurrence. Specify the query grain for both and why a row limit is an inadequate generic fix.

**Self-check**

Use SOURCE_LINE for the expected occurrence and check the business ID for corroboration. Use an ordered cursor or a multirow result for the investigation list. An arbitrary row limit hides other evidence and leaves the intended grain unresolved.

## 9. Trace a unique-index error separately

A private posting table rejects a retry with -803 and 23505. The batch input had a DUPLICATE TRANSACTION ID status in another run. Identify evidence you need before assuming the posting already happened.

**Self-check**

Record the failed statement, attempted key and target constraint or index. Verify the existing row and its originating input and commit identity under the actual unique key. The prior business rejection and this diagnostic belong to separate operations.

## 10. Investigate a successful return with a warning

A lookup returns SQLCODE 0, SQLWARN0 is W, and the displayed key appears shortened. Explain what you would capture and inspect before letting the report use it.

**Self-check**

Retain the warning fields and matching statement and host-field identities. Check the specific warning and declared source and host lengths, and confirm whether truncation occurred. Decide from the field contract whether the output is usable.

## 11. Collect evidence for -805

After a release, a program returns -805 and an operator has only the table name from the SQL. List the runtime fields that would help diagnose the package lookup.

**Self-check**

Collect the actual subsystem or location, plan, collection, package or DBRM name, consistency token and message reason code. Match them against the job execution route and plan package list before considering a controlled deployment correction.

## 12. Trace an inconsistent build pair

A job produces -818 after the load library switched to a new version. Describe how to distinguish a wrong loaded member from a stale bound artifact.

**Self-check**

Record the actual load library and member and trace the SQL processing build that produced it. Compare corresponding DBRM and bound-package identities and consistency information with the load build. Use the approved matched release to correct the discrepancy.

## 13. Compare two contention outcomes

A batch posting report shows -911 in one run and -913 in another. List which evidence must be collected before retrying either attempt.

**Self-check**

Record the statement, SQLSTATE, reason code, resource identity, time, attachment and transaction handling. Verify the last durable commit and restart marker after -911. For -913, establish the disposition of the rest of the unit and close or resolve it as required before restarting. Account for side effects outside Db2 in both cases.

## 14. Write a complete diagnostic handoff

Prepare a short incident note for Lab 3 that another learner could use to repeat the verification. Include the original condition, fixture identity, follow-up records and application result.

**Self-check**

Include the job and step or lab identity, actual subsystem and plan when available, statement label and attempted ID, and -811 with 21000. Include source lines 8 and 9 and both saved reasons. Preserve that the expected program returns 0 after the deliberate condition is handled.
