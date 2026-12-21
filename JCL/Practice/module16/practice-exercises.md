# JCL Module 16: exercises and self-checks

Try each learning task before reading the self-check. These are lesson exercises; interview preparation is reserved for Module 18.

## 1. Separate the JES and utility evidence

An alert shows only `J16TRIAG` and code 8. Name four specific pieces of evidence you need to identify the actual check and its dependent consumer. Include the step name and the output DD that proves the notice payload.

**Self-check**

Get the exact JES job ID and run identity rather than trusting the repeated job name. Check the expanded statement listing for READY, the execution messages for CHECKIN and USEGOOD, and CHECKIN SYSPRINT for the IDCAMS command. NOTICE SYSUT2 carries the three expected records if the alternate branch ran.

## 2. Trace a bad JCL continuation

A converter diagnostic points at a DD continuation containing a valid-looking SPACE value. The preceding operand line ends with no comma. Describe what you would change and what a subsequent TYPRUN=SCAN could establish.

**Self-check**

Correct the preceding line's continuation in the actual submitted source if it is the defect. Recheck the converter listing and the corrected resolved JCL. A clean converter scan supports syntactical progress but cannot demonstrate allocation, utility execution or correct content.

## 3. Resolve an unavailable input identity

A consumer reports IEF212I on `ACCTIN`. Its expanded DD resolves to `TEAM.BANK.INPUT(-1)`. The previous run used `(0)`. Give an investigation sequence before changing the DD.

**Self-check**

Record the exact expanded DD and determine which absolute generation belongs to the intended cycle. Check the producing run's evidence, current available generations and the permissions or ownership boundaries. Validate that the right artifact exists and matches its record contract. A generic change from `(-1)` to `(0)` could select another cycle.

## 4. Classify a partial output after B37

An output DD had already written records when IEC030I reports B37. The catalog still has an entry for the target. Specify what to check before raising the allocation and submitting again.

**Self-check**

Use the message's DD, reason and volume information to assess the failed extension and confirm actual disposition. Inventory the incomplete result, whether the reader saw it, and where recovery should write. Check record volume and storage rules. A catalog entry establishes neither completeness nor permission to reuse or append to the file.

## 5. Locate a numeric format defect

A DFSORT step abends 0C7 during SUM after an INREC transformation. Its input layout says the amount begins at 22. Write a short sequence that finds the defective boundary.

**Self-check**

Read the first actionable DFSORT diagnostic and confirm the exact controls and sample input. Trace the amount into its post-INREC position and verify the SUM coordinates and the actual ZD or PD byte format there. Use the relevant listing or approved diagnosis and a small representative record to prove the mismatch before editing the rule.

## 6. Trace the supplied triage deck

For J16P01 make a four-row record for CHECKIN, USEGOOD, NOTICE and AFTER. Specify whether each ran and whether it has a normal return code. Identify the file expected to contain three rows.

**Self-check**

CHECKIN runs and returns 8 normally. USEGOOD is bypassed and has no return code. NOTICE is eligible and normally returns 0 with the three lines in `NOTICE SYSUT2`. AFTER normally returns 0 outside the branch. A displayed job-level code cannot replace the four-row trace.

## 7. Predict a controlled branch change

Change `SET MAXCC=8` to `SET MAXCC=0` on paper for J16P01. Identify which marker runs and whether an expected notice data set exists in this altered run.

**Self-check**

USEGOOD becomes eligible and normally returns 0. NOTICE is bypassed, so there is no NOTICE SYSUT2 from that run. AFTER is still eligible. The supplied expected-triage-text.txt applies to the original variant with CHECKIN normal 8.

## 8. Compare restart and full execution

Trace ORIGIN and RESUME in the supplied J16P02, then in a training copy that omits `RESTART=RESUME`. Identify every change in the results and the output that stays the same.

**Self-check**

ORIGIN is interpreted without execution in the supplied restart, so this run never creates &&ORIGIN. In the full run ORIGIN executes and writes its scratch record, which RESUME does not use. RESUME reads its inline two records in both runs. Verify step messages in addition to checking the unchanged output.

## 9. Reject a restart with two missing dependencies

A finished run ended after `MAKE` passed `&&TEMP`. A colleague resubmits with `RESTART=USE` and the caller's `IF (MAKE.RC EQ 0) THEN`. Explain what is missing and give a justified recovery entry.

**Self-check**

The new job cannot recover MAKE's earlier normal code through that comparison. It also cannot use the earlier submission's ordinary job-local temporary data set. Start at MAKE when it can safely rebuild an isolated exact input, or use a separately designed path with a verified persisted artifact and reestablished prerequisite evidence.

## 10. Recover the exact GDG input

The correct bank snapshot was created as `(+1)` in the original JOB-biased job. It was later the current `(0)`, and another writer has since created a newer snapshot. State how you would prove the original identity before replay.

**Self-check**

Use the original absolute generation and cycle mapping from the manifest and producing-run evidence. Check that the exact entry remains available and matches the expected layout and controls. A new `(0)` follows the current catalog sequence and can reference the other writer's version.

## 11. Choose a restart method from the evidence

A step stopped during a long write. There is no saved application checkpoint. Distinguish a fresh run of the step, a deferred checkpoint restart, and site-controlled automatic step restart.

**Self-check**

A deferred step restart reenters the beginning of the step and needs a safe input and output state. A checkpoint restart requires an actual checkpoint produced through a supported method and compatible saved state. Automatic step restart requires eligibility and site control. None of these can establish whether earlier shared outputs were committed.

## 12. Protect against duplicate effects

The same source is submitted twice. The report DD uses DISP=MOD on an existing sequential file, and the later publication creates a new generation each time. Identify two effects and redesign the staging portion for another attempt.

**Self-check**

The report can receive rows twice, and each publication can create a new generation even for the same business cycle. Hold publication while identifying prior outcomes. Use a fresh attempt-specific staging target and an unchanged verified source. Consult the publication history and approval before releasing any candidate.

## 13. Explain the late-failure drill

For J16C01 identify how REVIEW obtains its evidence, why RELMARK has no program result, and why a deferred restart at REVIEW on the same submitted member is a poor recovery action.

**Self-check**

STAGE creates and passes &&R16EVID to later steps of the same job. RECON completes normally with 8, so RELMARK is bypassed and REVIEW receives the scratch file, prints four rows and requests deletion. A fresh deferred restart cannot supply the old job-local file or the earlier return codes. Recreate the manifest from STAGE in a new attempt.

## 14. Prepare the bank recovery handover

The original COBOL fixture completed normally with 4. The training reconciliation action ended normally with 8. Draft the decision record using the expected counts and amount equation, and name the evidence needed before a real fresh attempt.

**Self-check**

Keep the proposal held. The original results show `12 = 4 + 8` and `1500.00 + 223.45 - 50.00 = 1673.45`. The training RC 8 belongs to separate reconciliation simulation. Record the two source identities, build and actual job IDs, prior output and publication state, approval owner and isolated target for the next attempt. Run the genuine reconciliation rather than treating these expected totals as captured proof.
