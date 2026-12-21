# JCL Module 13: exercises and self-checks

Try each learning task before reading the self-check. These are lesson exercises; interview preparation is reserved for Module 18.

## 1. Choose an operation for each input

Pick SORT, MERGE or COPY for three tasks. Put an unsorted file in ID order. Interleave two files already sorted by the same customer key. Keep only input records flagged Y while retaining their sequence.

**Self-check**

Use SORT for the first, MERGE with independently numbered inputs for the second, and OPTION COPY with INCLUDE for the third. Confirm the operation from what the input guarantees and what sequence the consumer expects.

## 2. Bind each DD to evidence

In J13P01 identify the input, control-card, result and diagnostic DDs. If the job has a normal RC 0 but the spread of rows looks wrong, name the two specific spool streams you will compare.

**Self-check**

SORTIN supplies six data rows, SYSIN supplies the DFSORT controls, SORTOUT contains the expected five output rows, and SYSOUT contains utility diagnostics. Compare KEYMAP SORTOUT with the expected file and use KEYMAP SYSOUT to confirm product, controls and counts.

## 3. Map fixed and variable positions

The source account starts at payload byte 1 and the amount starts at payload byte 6. Write the two start positions for equal payloads stored in FB and VB. For a VB record, calculate the minimum length including RDW to contain the full six-byte amount.

**Self-check**

FB starts are 1 and 6. VB starts are 5 and 10 because the RDW occupies bytes 1 through 4. The amount occupies bytes 10 through 15 in VB, so any record whose logical length including the RDW is under 15 bytes cannot contain that complete field.

## 4. Pick the correct numeric format

Assign a DFSORT format and source length to a five-character account ID, a six-digit unsigned DISPLAY amount and a seven-digit signed COMP-3 total. Explain which other field positions can change when a DISPLAY total becomes packed.

**Self-check**

Use CH length 5 for the ID, ZD length 6 for the DISPLAY amount and PD length 4 for the seven signed packed digits. The six-digit example occupies six bytes as display data. Packing a field changes stored width and can move all following fields in the record.

## 5. Tell INCLUDE apart from OMIT

Compare INCLUDE status EQ C'Y' with OMIT status EQ C'N' for three rows labelled Y, N and X. On which record do the equivalent-looking controls differ, and which location is tested in J13P01?

**Self-check**

Both keep Y and discard N. The positive INCLUDE discards X, while OMIT N retains it. J13P01 tests original position 12 before the working build. A test at a supposed post-INREC location is not a substitute.

## 6. Derive the INREC destination map

For the input 10002001420YR203 compute the result of INREC BUILD=(6,6,1,5,13,4). Give positions used for the downstream account, amount and reference comparisons.

**Self-check**

The working row is 00142010002R203. Amount is 1–6, account is 7–11 and reference is 12–15. Status is absent from that working record. The primary key is account even though amount occupies the first bytes.

## 7. Predict the tertiary key

Explain the order of R101 and R102 at account 10001 and amount 050000 in J13P01. On paper remove the reference key and specify OPTION EQUALS. Which arrives first in the new order?

**Self-check**

The original sort has an ascending reference tie-break, so R101 precedes R102. With reference removed both rows have equal keys. EQUALS preserves their input order so R102 precedes R101 in that variant. The account and amount key policy still applies to other rows.

## 8. Compute a result record width

Expand the OUTREC of J13P01 for account 10001, amount 004000 and reference R103. Compute its exact length and say where the reference starts. If the receiving step still expects FB15, what needs to be corrected?

**Self-check**

The record is 10001 004000 R103, which occupies 17 bytes. Reference starts at 14. Align the output allocation and receiving program contract with the logical result. A shorter data set or reader contract can cause loss, padding-related confusion or a failed handoff according to the mismatch and options.

## 9. Check a merge input boundary

Take the two supplied J13P02 inputs. Describe the result of treating them as one concatenated six-row input to MERGE instead of two numbered input streams. Identify the first falling key across the concatenation boundary.

**Self-check**

The inputs were independently ascending. In the concatenated stream B02 ends the first part and A01 begins the second, so the sequence falls from B02 to A01. The original merge requires separate SORTIN01 and SORTIN02. If either source is unordered, sort it first or change the design to sort the combined compatible detail.

## 10. Reconcile the merge quantities

Calculate each location quantity for J13P02 and reconcile input row count, output row count and total units. State the function of ZDPRINT in this example.

**Self-check**

Six rows become four groups. A01 = 20, A02 = 40, A03 = 7 and B02 = 25. The input totals 39 and 53 equal the 92 output units. ZDPRINT gives positive summed zoned values a printable sign representation, so the final digit displays as a digit when copied.

## 11. Plan for a summary overflow

Assume A01 instead supplies two quantities 99999 and 00002. Explain why the current five-byte field cannot hold the result and which evidence should inform the follow-up.

**Self-check**

Their result is 100001, which needs six digits. Under a continue policy, an overflowing pair can remain unchanged. Inspect the overflow message and OVFLO setting, and reconcile counts and totals before consuming the result. Widen or convert the working field explicitly before SUM when the authorized input range permits such sums.

## 12. Trace a copy and its dependency

Follow COPYRAW in J13C01 and say what its OUTREC removes. Explain the intended ORDER behavior if COPYRAW instead returns a normal RC 4. Would an RC 4 alone identify why?

**Self-check**

It removes the known transport padding beyond position 28, keeping all twelve 28-character payloads in input order. ORDER is skipped because the gate requires qualified RC 0. Inspect COPYRAW SYSOUT for the actual utility message and option context. The banking program uses its own separate RC meanings.

## 13. Protect duplicate evidence

Predict the effect of adding SUM FIELDS=NONE to the banking ORDER step while retaining the current eight-byte key. Use ID 00000008 to explain the potential downstream business error.

**Self-check**

Only one of the two rows with ID 00000008 would survive a successful equal-key reduction, shrinking the total from twelve to eleven. COBOL Module 15 rejects every member of a repeated-ID group. The loss of a row could conceal the group and produce a different proposal or audit result.

## 14. Write an evidence note for Module 17

List evidence that an operator should retain when using the sorted bank review view alongside the COBOL proposal. Include evidence that the invalid last amount and the duplicate group survived without changing counts.

**Self-check**

Record the original input identity, the utility step results, COPYRAW and ORDER counts of twelve in and twelve out, the pair for 00000008 in arrival order and ID 00000011 with its ending X. Keep source order and provenance for the original input and track actual COBOL acceptance, rejection and reconciled balances separately.
