# Db2 Module 15 · Deployment & Production Changes

Attempt each exercise before reading its self-check.

## 1. Record a release preflight

A batch release ticket names only the source member and reports that a prior development run succeeded. List the identities and privileges you would confirm before allowing the training promotion.

**Self-check**

Confirm the target subsystem, schema, database and spaces, the executing job and load library, the load module and matching DBRM, collection, package version, plan and APPLCOMPAT. Validate the actual DDL runner, package owner and binder authority, and the runtime authorization and source version. A prior development outcome supplies no target evidence.

## 2. Trace the old reader across the additive change

Write the three-column projection used by the legacy account reader. Explain how the new reader can handle RELEASE_TAG before a backfill exists.

**Self-check**

Project ACCOUNT_ID, ACCOUNT_NAME and OPENING_BALANCE by name. The newer reader explicitly adds RELEASE_TAG and handles SQL NULL, such as through a correctly typed COBOL indicator. All three original rows still have their previous names and opening balances.

## 3. Detect a compatibility problem at rebind

A static job previously compiled with SELECT * INTO and three host variables keeps working after an additive column. A candidate rebind exposes a column-count error. Why can this happen and what should you inspect?

**Self-check**

The earlier static package can use its bound projection, while preparing the statement again against the expanded object can expose a shape change. Inspect the source, host variables, entry point and package version. Replace the broad projection with explicit columns for the intended contract and test both supported reader generations.

## 4. Separate catalog change from readiness

Assume the host reports a successful ALTER and a pending definition change for a production-sized example. What should the release record show before the new reader is routed?

**Self-check**

Capture the exact clause, qualified target, affected spaces and actual Db2 status. Confirm whether and how the approved REORG must materialize the pending definition, verify the utility outcome and object status, and rerun the supported reader probes against the resulting definition. The private lab’s simple nullable addition does not cover every DDL case.

## 5. Prove the baseline row comparison

Suppose account 10001 falls by 10.00 and account 20002 rises by 10.00 during a malformed private copy. Predict what counts and total can show and how Lab 1 detects it.

**Self-check**

Three rows and opening total 1500.00 could still match. The keyed legacy comparison shows CHECK on 10001 and 20002 while 30003 remains MATCH. A keyed left join also surfaces a missing account as CHECK; aggregate controls complement the per-key evidence.

## 6. Set the expected backfill counts

List the exact insert, first update and repeat update counts in Lab 2. Explain when a zero-row response is a pass.

**Self-check**

Expect 12 inserts from the held input, 12 labels set on the first pass, and zero changes on the committed repeat with the same scope and mapping. Validate the first pass and the durable classification before treating zero as expected. Zero on the initial pass requires investigation.

## 7. Verify a malformed amount and duplicate occurrences

Predict the two result rows when the Lab 2 output is correct. Explain why REJECTED has different input and numeric-amount counts.

**Self-check**

ACCEPTED gives 4 inputs, 4 numeric amounts, 0 duplicate occurrences and 0 evidence differences. REJECTED gives 8 inputs, 7 numeric amounts, 2 duplicate occurrences and 0 evidence differences. Line 12 contributes one rejected input with SQL NULL, and lines 8 and 9 share the same duplicate ID.

## 8. Use a zero-row guard to prevent activation

Change your paper scenario so only eleven original events have an outcome. Predict the matched count, the guarded activation result, and what can become durable in that unit.

**Self-check**

MATCHED_ROWS is eleven so the complete-coverage guard fails. The expected single pointer update does not occur. Stop and roll back the pending activation before recording any event. The committed initial pointer remains R01 and prior evidence stays available to diagnose the missing outcome.

## 9. Keep the two smoke-test populations distinct

A new reader produces the expected three proposed balances but reports four input records. Decide whether it passed the held-case smoke test and specify what to compare next.

**Self-check**

Four inputs are consistent with the clean case. The held case requires twelve delivered records, four accepted outcomes, eight rejects and preservation of the duplicate and malformed records. Verify the input identity and the run’s event mode from the retained evidence before assigning a result to either case.

## 10. Choose BIND or REBIND for two changes

Label the package action for a new embedded SQL statement and for an optimizer refresh using existing SQL after RUNSTATS. What release artifacts should be checked in each case?

**Self-check**

Prepare a matching DBRM and executable, then BIND PACKAGE for the changed SQL as required by the versioning plan. Use REBIND PACKAGE to reevaluate existing package SQL and relevant options after RUNSTATS. Confirm the plan package list, target qualifier, owner, options, compatibility and actual selected package for both routes.

## 11. Detect an APPLCOMPAT mismatch

A candidate statement requires a capability at a higher compatibility level than the earlier package. Name the two environment values to confirm and describe a coexistence check.

**Self-check**

Verify the activated subsystem function level and the package’s actual APPLCOMPAT. Review the requested bind value against the supported level and applicable client context. Test the earlier and candidate packages with matched load modules and input, including host types and query semantics, before switching the active route.

## 12. Choose the correct recovery layer

A managed switch to a previous access path is available after a regression, but a committed backfill also produced incorrect labels. What can SWITCH address and what remains?

**Self-check**

An eligible package switch can restore a saved package access path. Assess the committed labels separately, choosing controlled compensation or approved recovery based on the scope and any later updates. Verify old-reader compatibility, package and executable match, and reconcile external output if it was published.

## 13. Trace an ambiguous activation response

The connection drops after COMMIT for ACTIVATE was issued. Name the database facts to read before deciding whether activation may be attempted again.

**Self-check**

Open a fresh committed read of the pointer release and sequence, the exact activation event key and values, and the original HELD001 evidence identity. R02 with sequence one and the matching event indicates the activation unit committed. R01 at zero without its activation event indicates the initial state. Escalate inconsistent or changed evidence under the site procedure before writing again.

## 14. Read the durable backout history

Walk through Lab 3’s expected ordered result and explain why the first event is still needed after returning to R01.

**Self-check**

Sequence one records ACTIVATE from R01 to R02. Sequence two records BACKOUT from R02 to R01. The final pointer is R01 and both rows retain HELD001 with 3 accounts, 1500.00 opening total, 12 inputs, four accepted and eight rejected. The first event proves a candidate was active and provides the prior version, batch and sequencing evidence the backout guard uses.
