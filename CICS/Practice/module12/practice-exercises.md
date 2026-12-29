# CICS Module 12 · COBOL, CICS, and Db2

Attempt each exercise before reading its self-check.

## 1. Trace the teller’s claim

A teller sees 00000008 twice for Grace. Identify the two distinct rows, amounts and decisions. Decide what can be inferred about changes to her balance.

**Self-check**

Line 8 is D for 1.00 and line 9 is W for 1.00. Each outcome is R. The duplicate ID describes two rejected source records. Neither posted. A zero net change alone would also be consistent with two accepted offsetting entries, so use the two decisions as evidence.

## 2. Validate the input controls

BANK_TXN and BANK_OUTCOME both have 12 rows. An inner join returns 11. Construct one possible reason and describe the checkpoint before promotion.

**Self-check**

For example, outcome 12 was replaced by an unrelated outcome 13. Both tables still have twelve distinct keys. The input-to-outcome anti-join exposes missing line 12. Reverse the join to find the extra line 13. Hold the release until the fixture owner proves the original 1–12 pairing.

## 3. Compute both directions

A developer uses only FROM_ACCOUNT for the key 20002. List the visible positions before and after fixing the filter. Which additional case would a naive UNION ALL break?

**Self-check**

The first version returns withdrawal 3. Parenthesized sender-or-recipient also returns incoming transfer 1 before 3. With a UNION ALL, source 6 names 10001 on both sides and could show twice. The single-row predicate avoids that extra appearance.

## 4. Read a continuation dump

You receive 12100010007 on a PF8 turn. Decode the fields, name the next two events and show both outgoing tokens.

**Self-check**

Layout 12, account 10001, bound 0007. The first next task displays line 8, deposit 00000008, and returns 12100010008. The following task displays line 9, withdrawal under the same reference, and returns 12100010009. The SQL bound never uses the repeated ID.

## 5. Handle conflicting terminal input

The selected holder is 10001 at line 2. The operator types 20002 and presses PF8, then retypes 20002 and presses Enter. Predict what reaches file or database control on both turns.

**Self-check**

A modified ID with PF8 yields USE ENTER FOR A NEW ID. The previous continuation stays 12100010002 and the task runs no SQL. Enter discards that position, checks the master, and shows source 1 as TO for 20002 with continuation 12200020001. Neither request issues a VSAM operation.

## 6. Explain a master miss

The SQL control finds a reference to 99999. Explain why the program refuses to page it. What happens to the continuation and the next PF8?

**Self-check**

A reference to the unknown destination on line 5 is preserved for audit. The master aggregate returns zero with a clean SQL status. The program leaves the dashed selection and lower bound 0000, sends ACCOUNT NOT FOUND and skips OPEN. An empty PF8 then prompts ENTER ACCOUNT ID FIRST.

## 7. Protect an empty amount

The previous fetch returned 1.00. On position 12 assume a negative amount indicator and unchanged numeric bytes. Predict the display and compare it to position 7.

**Self-check**

Position 12 must show MISSING with a rejected status. The numeric cell belongs to a prior or unspecified value until the indicator permits inspection. Position 7 has a zero indicator, a zero packed amount and status R. It edits to 0.00. Reusing a numeric cell would incorrectly report 1.00 for the malformed input.

## 8. Save a primary failure

Write the terminal and diagnostic sequence when a fetch returns -305 and its close succeeds. Now make CLOSE fail too.

**Self-check**

Preserve FETCH, -305, the returned SQLSTATE and warning flag immediately. On CLOSE 0 keep the failed state and send HISTORY UNAVAILABLE - REF BQ12D with no new detail. On a failed CLOSE retain a second protected entry for CLOSE in addition to the original. In both cases leave the prior lower bound unchanged.

## 9. Compute the work per account

From a new screen, request Ada from the beginning, inspect the second row and press PF8 one more time. Count the actual executable SQL steps and name the last FETCH status.

**Self-check**

The first valid Enter issues COUNT, OPEN, FETCH and CLOSE. The two PF8 tasks each run OPEN, FETCH and CLOSE, for ten statements in total. The opening transaction issues none. The third FETCH reports +100 and cleanup still runs. The last successfully shown source key remains 0011.

## 10. Review a failed build gate

In SDSF, CBL returned 8, LKED was bypassed, and a prior BNKQ12 is visible in the private load library. Decide whether the binder can submit C12BIND and what must be rebuilt.

**Self-check**

Hold both bind and promotion. Capture the first SQL or COBOL error, check source columns and COPY release, and correct through the approved build. Require a clean compiler run and a binder map paired with the new DBRM. A visible prior member only proves a prior object existed.

## 11. Explain successful SQL on the wrong screen

An SPUFI control returns nine rows for Grace while the deployed inquiry returns a clean end on the first fetch. List three checks that can distinguish a data mismatch from a paging bug.

**Self-check**

First compare the active subsystem and package qualifier with the SQL session’s target and schema. Next verify the fixture load generation, commit and join controls. Finally inspect a redacted Enter trace for WS-KEY and lower bound zero. A held key from a previous version can exclude all rows even on the right data.

## 12. Diagnose a release after a plan change

The prompt works. An inquiry returns -805 after switching the plan. The package catalog shows the right member name. State which additional evidence decides whether the new release is usable.

**Self-check**

Read the loaded program revision and requested token from the operation evidence. Match location, collection, name, version and consistency token to the actual runtime subsystem and plan’s package list. Verify the installed BQ12 association, owner and execution identity. A package with a matching name in another collection cannot satisfy this specific request.

## 13. Find the misplaced commit

A code review suggests EXEC SQL COMMIT immediately before SEND MAP to free read resources. Explain the task boundary and propose the change for this inquiry.

**Self-check**

Close H12 on every successful OPEN and return from the top-level task after the panel send. CICS controls the unit of work and coordinates attached Db2 work. Remove the batch-style SQL COMMIT proposal. The task issues read-only statements and the continuation contains only the key and lower bound. There is no reason to hold a cursor across user think time.

## 14. Make a release decision

The opening map succeeds and 10001 Enter returns line 1. PF8 returns line 1 again. The plan is correct. Give a precise stop or go decision, two technical checks and an acceptance test after repair.

**Self-check**

Hold the route. Inspect outbound bytes 8–11 at RETURN and verify that the next task receives 0001 under version 12. Check the generated predicate for a strict greater-than comparison applied to both account roles. After a matched release, Grace must reach line 2 then 5. Alan must reach line 1 then 3. Capture the normal end state and PF3 exit before recommending activation.
