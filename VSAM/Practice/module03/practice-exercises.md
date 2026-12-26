# VSAM Module 03 · KSDS Banking Batch & Recovery

Attempt each exercise before reading its self-check.

## 1. Trace the proposal to its source

Follow the original COBOL opening file into the JCL Module 17 PAY step and map its four result DDs. Write the opening balances, the three proposed amounts and the DD name that would feed Lab 1.

**Self-check**

Use 1000.00, 500.00 and 0.00 for the opening balances and 900.00, 650.00 and 123.45 for the proposal, in ascending account order. ACCTOUT is the candidate master. REPORT contains the counters and totals. AUDIT carries the four accepted events and REJECTS records the rejected source rows.

## 2. Compare held and clean provenance

Using the JCL Module 17 bridge, create a two-row record of the held and clean inputs, observed or expected PAY results, counts, notices and selected export. If you have actual host logs, enter their exact job IDs.

**Self-check**

The held case has PAY RC 4, 12/4/8 and HOLD. The clean case has PAY RC 0, 4/4/0 and CANDIDAT. Only the verified clean PAY/ACCTOUT can become CLEANOUT. A workstation expected result stays labeled expected.

## 3. Prove the input identities

List the clean source ordinals and their corresponding positions in the original mixed file. Record both occurrences of the repeated ID in the held reject evidence.

**Self-check**

Clean positions 1–4 map to original positions 1, 2, 3 and 11 in order. Both occurrences of ID 00000008 remain rejected at original positions 8 and 9. The two proposals happen to match across their three records.

## 4. Decode a complete record

Take the raw Ada Lovelace line from expected-frozen.txt. Extract the account, the name field with its padding and the balance without stripping the record before slicing it. Specify the equivalent key offset used by IDCAMS.

**Self-check**

Count a total of 34 positions. Positions 1–5 are 30003, 6–25 are Ada Lovelace followed by eight spaces, and 26–34 are 000012345, or 123.45. IDCAMS uses KEYS(5 0).

## 5. Plan fresh target names

Assume a previous attempt occupied B001. Write a full consistent set of names for a new run, including its incoming capture, reference, frozen copy, both clusters with components and both unloads.

**Self-check**

For example use the training HLQ with VS03.B002.CLEANOUT, REF34 and FROZEN. Under the same prefix name PART.KSDS, PART.DATA, PART.INDEX and PART.ROWS, and RETRY.KSDS, RETRY.DATA, RETRY.INDEX and RETRY.ROWS. Every referenced input is traceable to the new run and every output has its own unique name.

## 6. Apply an exact byte comparison

On a workstation, make a temporary copy of expected-frozen.txt, change one internal name character and preserve all line widths and all amounts. Predict the CHKIN result if that changed copy represented the exported input.

**Self-check**

The file still contains three 34-position rows and totals 1673.45, but the trusted reference comparison detects a different record payload. FREEZE stays gated by CHKIN.RC EQ 0. Keep the known course output unedited.

## 7. Check that provenance survives identical bytes

Imagine that an operator loads the held PAY/ACCTOUT into CLEANOUT and proposes relying on the final byte comparison. Explain why the procedure must stop and identify what information to recover.

**Self-check**

The held rows can compare equal all the way through CHKIN. The original PAY RC 4, HOLD decision and 12/4/8 results keep that job ineligible. Recover the actual clean job ID and its RC 0, 4/4/0 report, accepted audit and zero-reject evidence, then stage that job's captured output in a fresh run.

## 8. Capture the durable staging boundary

For Lab 1, identify the step that creates the reference, the comparison inputs and the step that creates the frozen copy. Write down what needs to be preserved for the next lab.

**Self-check**

MKREF creates REF34. CHKIN compares approved CLEANOUT to REF34. FREEZE makes FROZEN after CHKIN passes. Keep the full data set identifiers, upstream job identity, Lab 1 results and the three raw records. A catalog entry alone supplies no step verification.

## 9. Explain the partial run

Predict Lab 2's LOADONE and READPART counts, which record is present and which keys are absent. Explain what a normal RC 0 means for LOADONE in this case.

**Self-check**

Both count results are one. PART.ROWS has only 10001 with 900.00, with 20002 and 30003 absent. RC 0 confirms the requested COUNT(1) action for the exercise. Label the version incomplete and preserve its names as evidence.

## 10. Diagnose the first skipped step

Assume DEFPART fails on an existing component name. Identify which later steps are gated and where to look for the first diagnostic before another attempt.

**Self-check**

DEFPART SYSPRINT contains the catalog or definition details. LOADONE and READPART are skipped by the nested positive gating. Keep the existing cluster and component evidence, verify the names and choose a fresh consistent private run qualifier if starting again.

## 11. Find the frozen-source gate

Suppose someone changes one record in FROZEN after Lab 1. Identify the Lab 3 step that can detect this and the proof you would collect before selecting a clean rerun boundary.

**Self-check**

CHKBASE compares FROZEN to REF34 and withholds DEFRETRY on a mismatch. Collect the source and reference names, the CHKBASE output, upstream clean job provenance and the original course expected rows. Reestablish custody and choose a reviewed source.

## 12. Reconcile the aggregate and every row

Compute the combined balance from the opening total and the accepted deposit, withdrawal and transfer. Give two offsetting one-cent record changes that would escape a total-only check and identify the Lab 3 step that catches them.

**Self-check**

1500.00 plus 223.45 minus 50.00 is 1673.45. The 200.00 transfer nets to zero. For example, 900.01 for 10001 and 649.99 for 20002 preserve the total and give the wrong balances. CHKROWS compares the raw records and exposes both changed amount fields.

## 13. Choose the recovery method for two different incidents

Compare a normally closed one-record training cluster with an actually improperly closed cluster. Explain when to investigate IDCAMS VERIFY and why rebuilding the training version requires a complete absolute snapshot.

**Self-check**

The training partial is explained by COUNT(1). Use the frozen snapshot and fresh RETRY names to rebuild all three rows. For an actual improperly closed cluster, gather access-method diagnostics and follow approved host recovery procedures. VERIFY can address VSAM control information, with the RECOVER option handling certain internal interruptions. Verify business records separately.

## 14. Prepare a recovery handoff

Create a one-page handoff with the original, clean, partial and retry versions, exact run evidence, one incomplete variant and the review decision. Say what would happen if CHKROWS were skipped.

**Self-check**

Include both PAY job identities and reports, Lab 1 comparison and frozen file, PART one-row evidence, RETRY three-row evidence and the per-account and aggregate comparisons. Link all steps to the private data sets. Without executed CHKROWS RC 0, the result remains incomplete even if a three-row output data set exists.
