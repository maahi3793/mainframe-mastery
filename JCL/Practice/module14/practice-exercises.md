# JCL Module 14: exercises and self-checks

Try each learning task before reading the self-check. These are lesson exercises; interview preparation is reserved for Module 18.

## 1. Locate the routing byte

Build a map for 0003Y075 before OUTREC and after both IFTHEN clauses in J14P01. Give the positions and values of identifier, source flag, measure and routing tag. Determine which part of the job can first see the new tag.

**Self-check**

Positions 1–4 are 0003, byte 5 is Y and 6–8 are 075 throughout. Initialization sets byte 9 to R and the condition then sets it to A. OUTFIL sees A after OUTREC. An ordinary main INCLUDE runs earlier and would see the original input at byte 9.

## 2. Trace a replacement layout

On paper, replace the two OUTREC clauses with OUTREC BUILD=(1,4,C':',5,1,6,3). For 0001Y120, write all output bytes. Locate the source flag and check what the existing byte-9 OUTFIL test would see.

**Self-check**

The nine bytes are 0001:Y120. Byte 6 now holds Y, and byte 9 holds 0, the last measure digit. The existing byte-9 test for A is false. Restore a routing field or align the predicates with the new working layout before treating the two spool records as a partition.

## 3. Predict overlapping IFTHEN clauses

Draw a working layout for 0001Y120 and 0002N050. Initialize byte 9 to R. Add a Y clause that overlays A, followed by a second logical expression that tests byte 9 for A and overlays byte 10 with M. For both rows, compare what happens if HIT=NEXT is present on the Y clause or omitted.

**Self-check**

The Y row ends with tag A. With HIT=NEXT the next expression can read that revised byte and set byte 10 to M. Without it the matched Y clause ends the conditional processing for that row, leaving byte 10 unchanged. The N row retains R and never satisfies the A test.

## 4. Compute SAVE after adding a group

Keep the two original J14P01 output statements and add a third named OUTFIL group that writes all four rows. Predict ACCEPT, REVIEW, and the added group. Give one selection change that can keep the intended review records while retaining the extra whole-population stream.

**Self-check**

ACCEPT still gets two rows. The third group gets all four and REVIEW gets none, because SAVE sees every OUTFIL input selected by another group. An explicit predicate for R on REVIEW preserves the intended two review rows in addition to the full audit copy. The combined DD total then deliberately exceeds four.

## 5. Frame a separate count report

Sketch the OUTFIL controls and output DD contract for a separate one-record summary of three detail rows. The receiving program expects a plain six-digit count starting at byte 1. State what happens to detail output, printer control and record width.

**Self-check**

Use a separate FNAMES group with NODETAIL, REMOVECC and TRAILER1=(COUNT=(M11,LENGTH=6)). The one logical data record is 000003. NODETAIL omits the details for that group, and REMOVECC yields a plain data record without the ANSI byte. Keep a separate destination for detail records if needed.

## 6. Read the whole joined layout

Using the original J14P02 source rows, list the four joined records and assign each to its result DD. Mark the positions that hold the join indicator and both key fields, and explain the order of the two unmatched records.

**Self-check**

MATCHED receives B0001A0001J then B0004D0004M. UNMATCH receives 10002B----- then 2-----0003L. Indicator is at position 1, F1 key at 2–5, and F2 key at 7–10. The main task sorts on marker then F1 key then F2 key, so marker 1 precedes 2.

## 7. Compare join retention modes

For the original fixtures, predict the row count for default inner join, JOIN UNPAIRED,F1, JOIN UNPAIRED,F2, JOIN UNPAIRED,F1,F2, and JOIN UNPAIRED,F2,ONLY. Identify the F2 key in the final case.

**Self-check**

The respective counts are 2, 3, 3, 4 and 1. Key 0003 stands alone on the F2 side. Both outer modes named for one side keep the two matches and that side’s unmatched row. The ONLY form excludes paired rows.

## 8. Calculate duplicate expansion

In a paper variant of J14P02 add one extra F1 row with key 0001 and two extra F2 rows with key 0001. Calculate how many pairs come from that key, how many matched rows the whole job writes, and whether the unpaired count is affected.

**Self-check**

Key 0001 has two F1 occurrences and three F2 occurrences, giving six pairs. Key 0004 still contributes one pair, for seven MATCHED rows. The two unmatched keys are unchanged. Retain row identities or extend the output sort keys if deterministic order among new equal-key combinations is required.

## 9. Verify a SORTED claim

Consider someone adding SORTED to both J14P02 JOINKEYS statements to improve performance. Trace the first descending pair seen in each original input and decide how to make a tested optimized variant.

**Self-check**

F1 begins 0004 then 0001 and F2 begins 0003 then 0001, violating ascending order immediately on both sides. Keep the original subtask sorts or prepare and verify ascending input for both exact keys before using SORTED. Retain sequence checking while proving the ordering contract.

## 10. Identify a filtered count operation

For J14C01, trace the binding from COUNT FROM(STATUS) USING(ACC1) WRITE(ACCTOT) to the input data set, the filter and the result DD. Write the filter coordinates and the full expected output record.

**Self-check**

STATUS receives passed &&STATUS. USING(ACC1) invokes the INCLUDE in ACC1CNTL, testing one CH byte at position 11 against A. WRITE points to ACCTOT, whose count payload is ACCEPT=004. TOOLIN describes the operator, and TOOLMSG and DFSMSG preserve its diagnostics.

## 11. Compare met and unmet thresholds

Trace the last J14C01 COUNT for the supplied status rows and for a separate valid fixture with no R rows. Give the threshold operation code in both cases and choose the result DD that contains the full number of rejected rows.

**Self-check**

The supplied sample meets NOTEMPTY and requests normal RC 4. For no R rows the predicate is false and this operator returns 0 if it processes successfully. REJTOT contains the full count written by a preceding exact-count operator. The threshold pass can stop early once its yes/no result is known.

## 12. Detect a balanced but wrong population

Imagine status row 08 has been removed and row 09 appears twice, with both records still coded R. Recompute the three COUNT outputs and name the extra check that detects the corruption. Explain why matching only the transaction ID cannot distinguish these rows.

**Self-check**

READ=012, ACCEPT=004 and REJECT=008 remain the same. Compare the source ordinals for the same run against the original transaction list. Both rows carry transaction ID 00000008, so an ID-only comparison may treat them as interchangeable or produce a many-to-many join.

## 13. Handle an unknown status flag

In a copy of the banking status input, change the classification of one original R row to X. Calculate the three result records and the last predicate result for the other seven R rows. Decide what evidence an operator should preserve.

**Self-check**

READ=012, ACCEPT=004 and REJECT=007 expose a one-row gap. The final threshold still returns 4 for the remaining rejects. Preserve the original ordinal and X row for investigation, the filter definitions, the job ID, and the three counts. The difference requires classification or integrity review alongside the existing hold.

## 14. Design the banking release evidence

Sketch the observations needed after a target-compatible banking run for the RC-4 sample and for a separate clean case. Include input identity, reconciliation counts and amounts, per-account verification and the point at which release can occur.

**Self-check**

For the sample, record exact input identities, 12 = 4 + 8, the separate accepted and rejected evidence and the two occurrences of 00000008. Check opening 1500.00 plus deposits 223.45 minus withdrawals 50.00 against proposed closing 1673.45, including expected balances for each account. Keep the proposal on hold for RC 4. For a separate clean case, normal zero makes it a candidate after independent reconciliation, identity checks and approval.
