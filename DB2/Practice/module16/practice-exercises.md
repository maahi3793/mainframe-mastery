# Db2 Module 16 · Banking Capstone I · Stage & Reconcile

Attempt each exercise before reading its self-check.

## 1. Trace a single card across all three tracks

Start with transaction 00000010. Identify its original arrival position, its clean-file position, the accepted audit evidence, and the row identity you would report from each Db2 stage case.

**Self-check**

The original held position is 11 and the clean-file position is 4. Use the accepted audit from the matching PAY run and compare the exact card from each input. In Db2 the held key is (HELD, 11) and the clean key is (CLEAN, 4). Both rows retain HELD_LINE 11, status A and the same RAW_RECORD.

## 2. Decode an original card without changing its identity

For 00000003T1000120002000020000 record the transaction ID, operation, account fields and decimal amount. State which fields would be lost if the ID was converted to a plain integer and the raw card was discarded.

**Self-check**

The ID is 00000003, operation T, origin 10001, destination 20002. The nine amount characters 000020000 mean 200.00. An integer ID display loses leading zeros. Keeping RAW_RECORD supports exact comparison, including the original textual representation.

## 3. Design the stage key around a repeated transaction ID

Show the stage keys of both held occurrences of transaction 00000008. Explain the effect of using TXN_ID alone as a primary key or using a distinct transaction count for the held input.

**Self-check**

Keep (HELD, 8) and (HELD, 9) with held positions 8 and 9 and their distinct raw cards. TXN_ID alone would prevent storing the second occurrence. Counting distinct IDs yields 11 rather than 12 original occurrences. Both duplicate-ID rows belong in the held reject evidence.

## 4. Reconstruct the clean feed in arrival order

Write the four mappings clean position to held position with their transaction IDs. Compare that order to the accepted audit records from the original COBOL flow.

**Self-check**

The mappings are 1→1 for 00000003, 2→2 for 00000001, 3→3 for 00000002 and 4→11 for 00000010. The COBOL audit is in transaction-ID order, giving held positions 2, 3, 1 and 11. Compare identities and payloads, then evaluate row order under each output contract.

## 5. Keep malformed money visible next to numeric zero

Inspect original held lines 7 and 12. Predict the values of AMOUNT, RAW_RECORD and STATUS before reviewing the rejection reasons.

**Self-check**

Line 7 has numeric AMOUNT 0.00 and status R because the amount must be positive. Line 12 has a NULL AMOUNT and status R because its amount field contains a nonnumeric character. Keep both raw cards, including the trailing X at line 12. Neither row contributes signed money to a proposal.

## 6. Decide what to do with an incomplete stage copy

Assume the Lab 1 account and held inserts return 3 and 12 and the clean insert returns 3 instead of 4. The SQLCODE is zero. Explain the exact action at the COMMIT gate and which evidence to inspect.

**Self-check**

Do not issue COMMIT for that uncommitted stage unit. Save statement diagnostics and roll back. Compare each BANK_CLEAN_INPUT feed position and held position with the original held card and outcome. A successful insert can produce too few rows when an inner join removes a mismatch.

## 7. Separate three diagnostic layers

The reference held job has PAY RC 4. Its line 8 contains a duplicate-ID rejection, and the Db2 stage insert still succeeds. Classify all three observations and say what they tell you about release.

**Self-check**

PAY RC 4 is the original application hold result. The duplicate-ID record is a business outcome tied to held line 8. The successful Db2 INSERT is SQL execution evidence that the held or rejected occurrence was stored. The successful SQL operation supplies no reason to lift the business hold.

## 8. Predict both control rows

List the expected input, acceptance and rejection totals and SQL decision for HELD and CLEAN. Explain what a zero-row decision update means in either case.

**Self-check**

HELD is 12, 4, 8, HOLD. CLEAN is 4, 4, 0, CANDIDATE. Each decision update must affect one intended CHECK row. A zero count leaves the gate unresolved. Capture the first discrepancy and test counts and the lineage predicates before a new authorized attempt.

## 9. Detect a same-count substitution

In an isolated rehearsal, suppose the raw card on clean line 4 changes while the four accepted statuses and line count remain. Identify the two directions of verification most useful for tracing the error.

**Self-check**

The clean row must match the independent clean input by its feed and held positions and raw card, and it must match an accepted held occurrence by held position and raw card. The reverse query will also find the accepted held line 11 without its original clean counterpart. Ordinary accepted counts alone still show four.

## 10. Split the accepted transfer into signed legs

For accepted event 00000003 write the two ledger effects for each proposal case, identify the gross transfer value and show the net portfolio effect.

**Self-check**

For one case the origin leg is 10001 −200.00 and the receiver leg is 20002 +200.00. Gross transfer is 200.00, net portfolio movement from the transfer is 0.00. Generate the two legs independently inside each case. They may contribute to a held-for-review proposal and the separately identified clean candidate.

## 11. Prove the proposal in two ways

Compute the three balances and the portfolio total. Give an example of a wrong result that would still pass a portfolio-only check.

**Self-check**

10001 becomes 900.00, 20002 becomes 650.00 and 30003 becomes 123.45. The portfolio is 1500.00 + 223.45 − 50.00 = 1673.45. If a mistake gives 910.00 to 10001 and 640.00 to 20002, the same total masks two wrong account rows. Compare by account key as well.

## 12. Review the actual JCL evidence before signing off

Name the four application DD outputs to retain from each PAY run. Give the expected normal return code and notice for each case, and say how to document the zero-reject case.

**Self-check**

Keep ACCTOUT, REPORT, REJECTS and AUDIT tied to the actual job, build and PAY step. HELD expects RC 4 and HOLD. CLEAN expects RC 0 and CANDIDAT, eligible for review. Verify zero logical REJECTS records before representing the clean stream as empty. Save actual messages separately from supplied expected results.

## 13. Recover from a blocked control phase

Lab 1 reached a confirmed commit. Lab 2 records an unexpected decision-update count before its COMMIT. Describe what you can roll back, what remains durable and how to resume analysis.

**Self-check**

Capture the diagnostic and count, then roll back Lab 2’s current unit. The previously committed M16_ACCOUNT and M16_STAGE remain durable. Verify what actually exists in the same schema and investigate the count and raw identity evidence. Use a fresh authorized scratch instance for a full new run if needed.

## 14. Assemble the module handoff

List the four M16 tables and the held/clean evidence that must accompany them. A colleague says matching the six account proposal rows should authorize both cases for posting. Give the correct handoff description.

**Self-check**

Retain M16_ACCOUNT, M16_STAGE, M16_CONTROL and M16_PROPOSAL along with both input identities and original PAY and COBOL output evidence. HELD stays HOLD despite agreeing balances. CLEAN is a verified candidate for Module 17, which rehearses release and posting in separate private tables under its own gates.
