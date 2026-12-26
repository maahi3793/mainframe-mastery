# VSAM Module 03 · KSDS Banking Batch & Recovery

[Open the lesson](../../modules/module-03-batch-recovery.html) for the source and line-by-line explanations.

## Prepare and run

Check the upstream clean run, freeze the verified 34-byte proposal, and keep the partial and rebuilt clusters under different private names.

[Banking data and run guide](../banking/README.md)

- Complete the first two VSAM modules. Use an approved private z/OS workspace with IDCAMS, DFSORT, IEBCOMPR, IEBGENER and JES output access.
- Review COBOL Module 15's original and proposed files. Follow the JCL Module 17 banking bridge to build and observe the mixed and clean training jobs.
- Retain the upstream job identities and compare every application output before selecting the clean export.
- Replace job-card and high-level qualifiers with approved values. Reserve a fresh run version and keep every original, partial and recovery data set separately identifiable.
- Record the clean 4/4/0 and held 12/4/8 evidence from JCL Module 17. Capture only the verified clean PAY/ACCTOUT to the private input data set.
- Run Lab 1 to create REF34, compare CLEANOUT and freeze the verified 34-byte snapshot. Retain MKREF, CHKIN and FREEZE results with the actual upstream job ID.
- Run Lab 2 to create PART.KSDS and preserve its one-row PART.ROWS readback. Record the intentionally missing keys and keep the partial version isolated.
- Run Lab 3 to compare the frozen source, build RETRY.KSDS, unload RETRY.ROWS and compare every row with the reference. Reconcile balances and collect review evidence.

## Stage the verified clean banking snapshot

Use the JCL Module 17 run evidence to approve only the independent clean export, then compare its complete 34-byte rows with the capstone reference before freezing it.

[V03P01_STAGE.jcl](../../labs/module03/V03P01_STAGE.jcl) · [Expected output](expected-frozen.txt)

If the clean export is approved and exactly matches, MKREF, CHKIN and FREEZE complete with RC 0. FROZEN contains three ordered 34-byte output rows.

- Use the same banking records and authorized private training HLQ throughout. Replace ZUSER and the job-card placeholders. Use a fresh run qualifier consistently if B001 is already occupied.
- Record the actual upstream clean job ID, PAY step RC 0, CANDIDAT notification, input/accepted/rejected 4/4/0, all four audit rows and empty reject output. Compare the held job evidence PAY RC 4, 12/4/8, its eight rejects and HOLD disposition.
- From the approved clean job, use your site's record-aware copy from PAY/ACCTOUT into ZUSER.VS03.B001.CLEANOUT as sequential FB34. Preserve all 34 data positions and verify that the export has exactly three records and retains its run identity. Keep CLEANOUT under read-only custody from the moment the copy is verified so that both CHKIN and FREEZE read the same version.
- Match the physical and logical format of CLEANOUT to REF34. These decks assume private SMS-managed DASD. Add your site's approved allocation overrides if required. Confirm REF34 and FROZEN are new before submission.
- In JES and the utility print DDs, look for MKREF, CHKIN and FREEZE running successfully. Check FROZEN against the raw expected-frozen.txt rows. Keep the step outputs with the clean input provenance.
- The mixed run's proposal has the same three records. A compare can pass on the wrong run's proposal, so retain the separately verified job ID, route, audit and rejects as a hard prerequisite.
- The presence of FROZEN alone gives no proof of a successful copy. After verifying it, preserve the snapshot and REF34 under site-approved read-only custody throughout the remaining labs.

## Write and preserve an intentional one-row partial version

Create a distinct empty KSDS, copy the first absolute balance row and unload the incomplete cluster as evidence of a simulated stop.

[V03P02_PARTIAL.jcl](../../labs/module03/V03P02_PARTIAL.jcl) · [Expected output](expected-partial.txt)

On the intended successful utility path, LOADONE processes one record and READPART returns one row, 10001 with 900.00. Keys 20002 and 30003 are absent. The candidate is incomplete even when every executed step has RC 0.

- Finish the evidence review for Lab 1. Confirm FROZEN remains unchanged and lists 10001, 20002 and 30003 in ascending order.
- Verify PART.KSDS, PART.DATA, PART.INDEX and PART.ROWS do not exist under the run qualifier. Confirm the defined and readback data sets use the same private namespace.
- Simulate the application stopping early with COUNT(1). The deck closes its data sets normally and deliberately contains no abend or destructive action.
- Look for one row processed at LOADONE and one row at READPART. Compare PART.ROWS to expected-partial.txt, and record which expected keys have not been copied.
- An existing data set, nonzero utility result, missing step or unexpected row stops the rehearsal. Preserve tool diagnostics and label the scan incomplete.
- Leave both PART.KSDS and PART.ROWS as evidence for your lab notes. Record the data set names and keep consumers disconnected from the partial version.

## Rebuild all three rows in a fresh KSDS and reconcile

Confirm the frozen input, rebuild a different private cluster from the full absolute snapshot and compare its raw readback against the independent reference.

[V03P03_REBUILD.jcl](../../labs/module03/V03P03_REBUILD.jcl) · [Expected output](expected-retry.txt)

The intended path reaches CHKROWS with RC 0. RETRY.ROWS is exactly the same ordered set of three FB34 rows as REF34 and FROZEN, with a combined balance of 1673.45.

- Keep Lab 1 FROZEN and REF34 protected from edits. Keep Lab 2 partial data and its evidence isolated as well.
- Confirm RETRY.KSDS, RETRY.DATA, RETRY.INDEX and RETRY.ROWS are fresh under the same run qualifier. Verify each RETRY data set name carefully before submitting.
- Capture the eligibility evidence, original and partial counts and pre-run target checks in your lab notes. Use only this approved private training environment.
- Check CHKBASE, DEFRETRY, LOADALL, READALL and CHKROWS individually. Require three rows processed by LOADALL and READALL, a successful final IEBCOMPR and raw records matching expected-retry.txt.
- Check 10001=900.00, 20002=650.00 and 30003=123.45, and the aggregate 1673.45. Check that the partial readback still has one row and that the recovered version has its own names.
- Record the actual job ID and IDs of all evidence files. Treat a missing or skipped final compare as incomplete. The job ends with review evidence and contains no publish or routing step.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The COBOL Module 15 account rows and JCL Module 17 mixed and independent clean training runs provide the real data and application outcomes. Both proposed masters contain 10001 at 900.00, 20002 at 650.00 and 30003 at 123.45. The evidence from the clean PAY job governs entry into the private KSDS rehearsal.

## Technical references

- Shows the indexed base cluster, key offsets and named components. [IBM z/OS · Define a key-sequenced cluster](https://www.ibm.com/docs/en/zos/3.1.0?topic=dce-define-key-sequenced-cluster-in-catalog-example-7)
- Specifies the fixed-position starting byte and length used by BUILD. [IBM DFSORT · OUTREC control statement](https://www.ibm.com/docs/en/zos/3.2.0?topic=statements-outrec-control-statement)
- Documents comparing physical sequential data sets and the related DD statements. [IBM z/OS DFSMSdfp Utilities · IEBCOMPR](https://www.ibm.com/docs/SSLTBW_3.2.0/pdf/idau100_v3r2.pdf#page=61)
- Describes the input, output and control DDs for a straight copy. [IBM z/OS Basic Skills · Copy with IEBGENER](https://www.ibm.com/docs/en/zos-basic-skills?topic=utilities-iebgener-utility-generate-copy-sequential-data-set)
- Explains a JCL return-code test qualified by job step. [IBM z/OS · JCL relational-expression keywords](https://www.ibm.com/docs/en/zos/3.2.0?topic=field-relational-expression-keywords)
- Defines the data set names, count limits and record replacement options on REPRO. [IBM z/OS DFSMS · IDCAMS REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro)
- Describes using REPRO to keep a sequential copy or restore a VSAM data set. [IBM z/OS DFSMS · Using REPRO for backup and recovery](https://www.ibm.com/docs/en/zos/3.1.0?topic=sets-using-repro-backup-recovery)
- Describes a deferred JCL step or checkpoint restart. [IBM z/OS JCL Reference · RESTART parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=parameters-restart-parameter)
- Describes VERIFY and the access-method recovery activity the RECOVER option can perform. [IBM z/OS DFSMS · Using VERIFY with improperly closed data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=recovery-using-verify-process-improperly-closed-data-sets)
- Documents the ascending-key requirement and dynamic DISP=OLD allocation for INDATASET. [IBM z/OS DFSMS · REPRO required parameters](https://www.ibm.com/docs/en/zos/3.1.0?topic=rp-required-parameters)
