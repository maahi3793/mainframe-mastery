# CICS Module 07 · Read the Banking KSDS

Attempt each exercise before reading its self-check.

## 1. Trace the teller's request

Draw the chain from typing BQ07 to reading the record for Alan. Mark the names you would search in the catalog and the ones you would ask the region owner to inspect.

**Self-check**

BQ07 selects BNKQ07. Its READ supplies FILE BQACCT and RIDFLD 20002. The local installed FILE directs the request to the private V007.ACCTS cluster. Inspect the first three names in CICS and use the full cluster name in the catalog. BANKIN is the staging input used by the batch loader.

## 2. Calculate the cluster attributes

A colleague enters KEYS(5 1) and RECORDSIZE(35 35), allowing one byte for the visible point. Calculate the correct parameters and the incorrect key extracted from Grace's row.

**Self-check**

The positions add up to 5 + 20 + 9 = 34. Use RECORDSIZE(34 34) and KEYS(5 0). With offset one the key would start on column 2 and become 0001G. The implied V adds zero bytes to the picture.

## 3. Verify the sequential input by hand

Write down the count of trailing spaces for Ada Lovelace, the first balance position, and the raw amount for 0.00. Explain why an editor showing 34 columns can still hide a damaged row.

**Self-check**

Ada Lovelace occupies 12 characters, leaving eight spaces in the 20-byte holder. The balance begins at position 26 and contains 000000000. If a conversion removes two spaces and then pads at the end, the line can still reach 34 while the last two amount positions become spaces.

## 4. Diagnose a partially loaded training file

The staging file has keys 10001, 30003, 20002. The operator sends only a successful allocation listing. Decide what proof to request before installation.

**Self-check**

The final key is out of order for an initial sequential KSDS load. Check the REPRO listing and count for a possible partial load. Have the owner identify the affected private target. Order and validate all three input keys, load a fresh target and compare every loaded row before handing it to CICS.

## 5. Interpret the active FILE

The approved CSD entry shows your cluster. CEMT in your session shows another learner's cluster under BQACCT. Decide where to stop and which evidence to preserve.

**Self-check**

Hold the terminal inquiries. Preserve the region and effective association, assigned cluster, release ID and authorized definition evidence. Ask the owner to check the target region, installed revision and any DD allocation override. Resume after matching the active target to the accepted load.

## 6. Reason about the first open

A first-reference FILE is CLOSED and ENABLED before any lookup. A coworker proposes changing the definition immediately. What should the owner compare first?

**Self-check**

Check the opening policy, local DSNAME and whether READ is allowed. The first permitted request can trigger opening. Ask the owner for a controlled opening or agreed first inquiry and capture the resulting status. For a failure correlate the resource state with the region messages and access identity.

## 7. Count the direct requests

From the initial prompt issue an empty Enter, 11A11, 00001, 20002 and PF3. Predict how many account READs should appear in an approved trace. Name their results.

**Self-check**

The empty field and 11A11 stop at the input checks. Both 00001 and 20002 reach file control, giving two requests. The former yields NOTFND and the latter returns Alan with 500.00. PF3 ends the dialogue without another account read.

## 8. Catch an unsafe search option

Predict the consequence of adding GTEQ to a direct lookup of 19999 on the supplied accounts. Explain the risk even with a returned-key validation.

**Self-check**

A request allowing a greater key can return 20002. A strict returned-key check would reject Alan's record, converting a routine miss into a technical discrepancy. Without the guard the wrong holder could appear. Keep the complete five-byte exact search in this inquiry.

## 9. Distinguish the two halfwords

A maintainer passes WS-LEN containing the dialogue size to the account READ. Calculate the mismatch and decide how to handle the receiving buffer.

**Self-check**

WS-LEN holds seven bytes of state, while the row needs 34. The area advertised is 27 bytes too short. LENGERR can leave a truncated record. Suppress all result fields, preserve the command evidence, then restore the separately initialized WS-SIZE for the next READ.

## 10. Interpret the saved pair

For local READs an instructor records response pairs 13 and 80, then 12 and 1 in a separate region. Write the teller message and first support action for each.

**Self-check**

The first pair is NOTFND for the exact key. Show ACCOUNT NOT FOUND and allow another lookup. The second is FILENOTFOUND. Show SERVICE UNAVAILABLE - REF BQ07F and ask the region owner to verify the local FILE name, installation and transaction route using the saved command evidence.

## 11. Predict four turns of history

Starting with a new session, enter 10001, 99999, 20A02 and 30003. For every turn state which balance is visible and what LAST GOOD holds.

**Self-check**

Grace gives 1000.00 and 10001. The missing key and malformed input each clear the visible details and keep 10001. The final successful response gives Ada, a visible 0.00 and 30003. A blank for Ada would indicate a separate display defect.

## 12. Test the map's upper limit on paper

Compare 000999999 and 001000000 in the raw amount field. How would you test the display limit while retaining the class fixture?

**Self-check**

They mean 9999.99 and 10000.00. The first uses all seven BAL positions. The latter needs eight, so withhold the current result and report the display restriction. Use a desk trace or isolated test double and verify that an oversized result cannot appear as a smaller plausible amount.

## 13. Review a green compile and an old screen

The compiler completed normally, the binder was bypassed and the terminal still offers the earlier diagnostic hints. What release evidence would you insist on before retesting?

**Self-check**

Locate the bypass reason in the expanded procedure, obtain an accepted bind to LOAD(BNKQ07) and record its listing and time. Trace the promoted revision to the region-visible library. Verify the BQ07 route and active program refresh with the owner. Start a clean session and prove a file-backed inquiry.

## 14. Design a reconciliation that catches swapped accounts

Two screens show 500.00 for Grace and 1000.00 for Alan. Ada still shows 0.00. The opening total passes. Prepare an evidence-based defect report.

**Self-check**

Both totals are 1500.00. Compare each returned ID with its requested key, then compare name and raw cents with the verified training image. The expected pairs are 10001 with 000100000, 20002 with 000050000 and 30003 with 000000000. Attach the region, private file association, release and task times. Hold acceptance until all three keyed results agree.
