# Db2 Module 09 · Cursors & Batch Processing

Attempt each exercise before reading its self-check.

## 1. Match a result shape to its query

Choose singleton SELECT INTO or a cursor for three questions. Look up account 10001, list all opening accounts, and emit one row per held input in original arrival order.

**Self-check**

The one known account fits singleton SELECT INTO. An embedded program that consumes the roster or the raw input as a sequence needs a cursor with the appropriate projection and stable unique ordering.

## 2. Mark the lifecycle in one original run

Trace DECLARE, OPEN, FETCH and CLOSE for DB09L01. List the successful account IDs, the count of FETCH calls, and the observed control at the last call.

**Self-check**

DECLARE defines the cursor without running it. After OPEN, FETCH returns 10001, 20002 and 30003, then +100 at the fourth call. No row is processed on the fourth call. CLOSE succeeds and END reports 00003.

## 3. Predict an immediate empty result

In a training copy of Lab 1, use WHERE ACCOUNT_ID = '99999' before ORDER BY. Predict the first FETCH, the application end count and the checks needed to decide whether the empty result is expected.

**Self-check**

The first FETCH reaches +100 if the cursor opened normally. The program prints the header and END|00000, and closes normally. Verify the intended predicate and the qualified training table before concluding that empty output demonstrates the correct behavior.

## 4. Catch a stale-buffer EOF bug

Move the roster's PROCESS-ROW before its FETCH decision in a thought experiment. State how its last output and count could change on the original fixture.

**Self-check**

The fourth call supplies no new row, but working storage can still contain account 30003. Premature processing can repeat the last account and produce a count of four. Consume the row and increment its count only on the clean fetch path.

## 5. Trace an input host-variable change

Suppose you adapt Lab 1 to use WHERE ACCOUNT_ID = :HV-FILTER. Start with 10001, change the buffer to 30003 after OPEN and describe what should happen before the next OPEN.

**Self-check**

The active cursor is established with the value used at its OPEN. End and close it, set 30003, open again and check that OPEN succeeded before fetching the new account.

## 6. Read two indicators and two amounts

Write the amount indicator and reporting value for original source lines 7 and 12. Explain why a 1.00 value from source line 9 cannot be reused.

**Self-check**

Line 7 has indicator zero and reports 0.00. Line 12 has indicator -1 and reports NULL. The indicator prevents the program from consuming any retained contents in the numeric host item.

## 7. Map SELECT fields to hosts

For Lab 2, match SOURCE_LINE, TXN_ID and AMOUNT to the COBOL format and length. Predict which kind of evidence a numeric transaction ID would damage.

**Self-check**

The ordinal is an INTEGER in signed four-byte binary. The ID needs eight characters and leading zeroes; converting it to a number can change report identity. The sampled amount is signed packed DECIMAL(9,2) with a separate signed halfword indicator.

## 8. Preserve both instances of a duplicate

List the matching result rows for TXN_ID 00000008 and explain how an ORDER BY TXN_ID alone or a DISTINCT TXN_ID report changes what you can verify.

**Self-check**

Source lines 8 and 9 both remain separate. Ordering by the repeated ID alone leaves their relative order unspecified. DISTINCT TXN_ID collapses their visible identities. SOURCE_LINE ordering and display show both original arrivals.

## 9. Protect the first SQL condition

If FETCH fails and CLOSE returns zero, say what to record immediately, what can follow it, and what the learner should expect for the normal terminal record.

**Self-check**

Capture the FETCH phase and its SQLCODE, SQLSTATE and warning indicator before CLOSE. Record the CLOSE result separately. Keep the failure flag set and withhold the normal completion record even when cleanup succeeds.

## 10. Detect a missing outcome

Assume a separately approved teaching copy omits the outcome for source line 5. Compare the logical behavior of Lab 3's left join with an inner join, and predict whether the program should publish counts.

**Self-check**

The left join preserves source line 5 and the selected outcome marker is '?', producing DATA-ERROR. An inner join could drop that input and mask broken coverage. Lab 3 stops and omits its successful summary.

## 11. Explain the five money controls

Identify the D, W and T contributions from the accepted held rows. Calculate external net change and proposed aggregate balance.

**Self-check**

Deposits 100.00 and 123.45 sum to 223.45. Withdrawal volume is 50.00 and transfer volume is 200.00. Net external change is 173.45. Adding opening total 1500.00 gives the original proposed total 1673.45.

## 12. Compare two cursor lifetime choices

Describe what happens if a change commits before EOF with the default declaration, then outline what WITH HOLD addresses if the job must take authorized commit boundaries.

**Self-check**

The default non-held cursor closes at COMMIT in the ordinary Db2 case. WITH HOLD can keep the cursor open over commit using Db2's post-commit position rules. It does not provide a durable restart marker or avoid other possible cursor closures.

## 13. Separate warnings from end of data

On paper replace a successful FETCH with SQLCODE 0 and SQLWARN0 W. Show how each lab reacts and explain which additional evidence you would ask for.

**Self-check**

The strict laboratory decision treats that combination as failure and does not use the row. Capture SQLCODE, SQLSTATE and the warning flags before a new SQL call, then compare the actual SQLCA details and host types with the relevant Db2 warning.

## 14. Decide whether to use a partial batch report

A run produced three of four expected detail rows, later printed SQL-ERROR and ended without an END marker. Describe the next safe verification and the input identities to preserve.

**Self-check**

Keep the partial output with its run ID for diagnosis and require a clean repeat for comparison. Inspect the first failing SQL operation, source version, schema, package, plan, and stable fixture IDs. Rerun with distinct output and verify four detail rows, one NULL and the END marker.
