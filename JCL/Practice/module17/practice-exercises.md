# JCL Module 17: exercises and self-checks

Try each learning task before reading the self-check. These are lesson exercises; interview preparation is reserved for Module 18.

## 1. Review a private build handoff

Write the source member, expected output member, two inner steps, and result required for each. If COBOL finishes at 4 and LKED at 0, decide whether the receipt and either run are appropriate.

**Self-check**

Use the approved SOURCE(BANK17) and matching private LOAD(BANK17). Require BUILD.COBOL and BUILD.LKED both zero and verify the listings and actual object. A compiler 4 leaves this deck's receipt bypassed. Investigate the warning before accepting this build.

## 2. Trace a failed static call link

The binder reports an unresolved reference to M15POST. Explain why replacing transactions or adding a GO DD cannot fix it. Identify the build evidence to inspect.

**Self-check**

NODYNAM makes the literal reference part of the bind contract. Check that the complete source contains the helper, that its object was generated, and that its compatible external name matches the call. Inspect the object list and binder diagnostics before either runtime deck.

## 3. Check both incoming layouts

Sketch the start and end columns for every account and transaction field. Where does the malformed held fixture fail, and why does correct width not prove valid input?

**Self-check**

Accounts use 1–5 ID, 6–25 name and 26–34 balance. Transactions use 1–8 ID, 9 operation, 10–14 primary account, 15–19 destination and 20–28 amount. The original final X is in the amount at position 28. A field can be the right width but contain invalid characters.

## 4. Protect original row length

A new raw feed has a 29-character transaction record with an extra digit. Someone proposes reusing OUTREC BUILD=(1,28) because the existing deck passes its tests. Choose where the long record must be detected.

**Self-check**

Check the original external width before trimming, padding or target conversion. The current BUILD discards known JES padding only. Trimming an extra digit can alter content while making the 29-character row look valid. Hold the new feed and retain the raw record for diagnosis.

## 5. Review a one-sided staging failure

ACCTSTG is normal zero and TXNSTG is normal 8 in the held job. Mark PAY and HOLD and name the first evidence to retrieve.

**Self-check**

PAY is bypassed because the conjunction fails. HOLD is inside the false outer stage and cannot run. Inspect TXNSTG and its messages, input boundaries and output attributes. No bank proposal is expected from this submission.

## 6. Reconstruct the sorted posting order

Trace the accepted events in original physical arrival order and in posting order for the clean input. If you sort the held fixture ahead of PAY, what evidence may change?

**Self-check**

Arrival order is 00000003, 00000001, 00000002 and 00000010. Posting order is 00000001, 00000002, 00000003 and 00000010. An input sort before PAY can change the source ordinals in the reject evidence. Keep raw order for the two supplied cases.

## 7. Keep both duplicate occurrences

Count the supplied rows for 00000008 and state exactly what should appear in the audit and rejection records for that ID. Explain why deduplication before PAY is harmful.

**Self-check**

The deposit at source ordinal 8 and withdrawal at ordinal 9 both reject as duplicate transaction IDs and neither appears in the audit. Dropping one row could hide the duplicate and cause the remaining record to be treated as unique.

## 8. Audit the held decision

PAY returns 4 and HOLD returns 0. The report shows RECONCILIATION: OK. Decide what outcome to record and identify the evidence needed to support it.

**Self-check**

Record a held proposal. Keep the PAY step result, all four PAY outputs and the marker. The later utility result confirms copying the marker. Arithmetic success does not resolve eight business rejects or authorize a release.

## 9. Reconcile in integer cents

Calculate closing cents from opening, deposits and withdrawal. Then track the transfer across the actual source and destination balances. Verify that the two fixture cases have the same proposed totals.

**Self-check**

Calculate 150000 plus 22345 minus 5000 = 167345 cents. Account 10001 is 100000 plus 10000 minus 20000 = 90000. Account 20002 is 50000 minus 5000 plus 20000 = 65000. Account 30003 is 12345. Both runs accept the same movements from the same opening snapshot.

## 10. Verify no rejected rows

In a completed clean run, the spool browser shows no REJECTS entry. List the evidence you need to distinguish a zero-row result from an unobserved or failed DD.

**Self-check**

Check the expanded and actual PAY REJECTS binding, look for allocation and program errors, verify clean PAY completion and zero reject count, and confirm the site's handling of empty SYSOUT. Export an empty REJECTS.txt only after verifying zero rows. Compare all other outputs.

## 11. Spot a misleading success marker

In the original run, PAY shows normal zero and an inspectable proposed master. Neither HOLD nor the clean job's CANDIDAT notice is present. What do you do?

**Self-check**

Stop this comparison and identify the first mismatch. The original case expects normal 4. Check job identity, actual fixture payloads and which BANK17 was loaded. Both normal zero and arithmetic results can describe another run, not the required held case.

## 12. Handle missing or partial output

PAY returns 12, an audit has two visible records and no report is available. Plan the handover, including exactly what should be compared or preserved now.

**Self-check**

Preserve the actual job, diagnostics, allocated input/output identities and partial audit. Do not treat it as a valid proposal or verify it against a successful-run oracle as if it were complete. Check the first file or sort diagnostic and repeat only once the failed prerequisite is understood.

## 13. Decide whether to restart at PAY

After the first run ended, a coworker proposes RESTART=PAY because staging once worked. Explain both missing prerequisites and describe a replay that preserves source identity.

**Self-check**

The prior && data sets have job lifetime, and prior named RC tests do not become fresh success evidence in a deferred submission. Rerun both staging steps in a new full deck using the same verified load member and original input records. Keep the old and new JES IDs separate.

## 14. Produce the review packet

Design a two-row result matrix for the held and clean attempts. Include observed build and input identities, individual step outcomes, four DD comparisons, arithmetic and the operator decision.

**Self-check**

The held row expects the original 12/4/8 and normal PAY 4 with HOLD. The clean row expects 4/4/0 and normal PAY 0 with CANDIDAT. Both show a proposed total of 1673.45 from the same opening snapshot. Keep actual observed fields unfilled until there is a target run. Record held or candidate for review as appropriate, with no ledger update.
