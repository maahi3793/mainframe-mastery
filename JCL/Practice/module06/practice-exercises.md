# JCL Module 06: exercises and self-checks

Try each learning task before reading the self-check. These are lesson exercises; interview preparation is reserved for Module 18.

## 1. Expand three DD requests

Fill in the status, normal action and abnormal action for an ordinary permanent DD with DISP omitted, DISP=SHR and DISP=(,CATLG,DELETE).

**Self-check**

Omitted is NEW/DELETE/DELETE. SHR expands to SHR/KEEP/KEEP. The leading comma in the last example gives NEW/CATLG/DELETE.

## 2. Preserve an existing input

You need a cataloged snapshot for one read-only report. Select a status and two explicit retention actions. Explain where the read-only behavior comes from.

**Self-check**

Use DISP=(SHR,KEEP,KEEP) if the owner allows shared access. The program's use of the DD as input determines the OPEN mode.

## 3. Choose exclusive control

A report uses an existing DSN with SHR in its first step and a later utility updates that same DSN using OLD. Predict the initial ENQ strength and the effect on other jobs.

**Self-check**

The initiator normally requests exclusive control at the start because a later step requests OLD. Other jobs can wait. A downgrade requires applicable job and site rules after all exclusive use has finished.

## 4. Read the commas

On paper, expand DISP=(OLD,,DELETE) for an existing permanent data set. Identify what could happen at a normal RC 8, and when an abend occurs after allocation. Assume there is no applicable ABDISPCC.

**Self-check**

Normal RC 8 selects the implied KEEP. An abend selects the explicit DELETE. The first value requests an existing allocation with exclusive control.

## 5. Review catalog intent

Explain why a permanent DD with DISP=(NEW,CATLG) can leave a discoverable data set after failure. Compare a catalog lookup to a readback.

**Self-check**

An omitted third value inherits CATLG. Normal nonzero completion also requests CATLG by default. A catalog lookup verifies name resolution, while a readback verifies that records can be read and compared.

## 6. Compare retention actions

For an eligible non-SMS sequential data set, contrast UNCATLG and DELETE after catalog-based allocation. Then identify the SMS qualification for UNCATLG.

**Self-check**

UNCATLG removes the catalog reference and keeps data when permitted. DELETE requests removal of the data and ordinarily clears its catalog entry on the catalog-resolved path. SMS-managed data sets treat UNCATLG as KEEP.

## 7. Trace the J06P01 handoff

Identify the producer DD, receiver DD, temporary label, expected two visible records and last-use action. List the host evidence you would save.

**Self-check**

MAKE SYSUT2 passes &&M06WORK to SHOW SYSUT1. SHOW SYSUT2 should show CREATE JOB-LOCAL WORK then READ RECORDS BEFORE RELEASE. The receiving DD requests DELETE. Save both step results plus the matching allocation and disposition messages and output.

## 8. Analyze an abended temporary writer

On paper, give a temporary DD the tuple DISP=(NEW,PASS,DELETE) and suppose the writer abends after allocation. Identify the effective step action and the control used to restrict a consumer.

**Self-check**

The second position still gives PASS. The third value is ignored for temporary data. An explicit step-result guard keeps a consumer from using partial work after the abend. Job-end cleanup normally removes unreceived temporary data.

## 9. Check a bypassed receiver

In J06P01, suppose MAKE returns 0 and the SHOW guard is edited to require MAKE.RC = 1. Predict step results, payload visibility and work lifetime.

**Self-check**

MAKE can still write and pass the two records. SHOW is bypassed, so its SYSUT2 supplies no readback. The unreceived work remains temporary and normally reaches job-end cleanup.

## 10. Explain a normal warning path

For J06P02, describe what WARN should return, which conditions permit SHOW, and what evidence distinguishes normal RC 4 from an abend.

**Self-check**

WARN should finish normally with 0004. The guard requires WARN to have started, completed without abend and returned 4. Use the host step result and WARN SYSPRINT. SHOW SYSUT2 verifies the branch readback from SEED.

## 11. Verify order after MOD

Predict all four J06C01 records in order. Explain how an additional run of the append against the same already extended data set could affect that order.

**Self-check**

The account and transaction lengths are first, the proposal marker is second, the counts/totals/rejects review is third and PROPOSAL ONLY is fourth. Repeating TAIL against the same existing output could add the last pair again. Starting a full training run creates fresh job-local work.

## 12. Distinguish allocation and initialization

A permanent PS data set appears in the catalog after an IEFBR14 allocation step. State two additional checks needed before treating it as a valid empty input.

**Self-check**

Verify an appropriate writer opened and initialized the intended sequential output. Then read it using the agreed record attributes and confirm that the reader sees zero records without errors.

## 13. Diagnose from spool

MAKE appears as normal RC 0, SHOW has no SYSUT2 payload, and a test variant was submitted. State how to distinguish a bypass from a failed or empty readback.

**Self-check**

Check converted JCL for the actual guard and confirm SHOW's step outcome. If bypassed, look for unreceived temporary cleanup. If SHOW ran, inspect allocation, IEBGENER SYSPRINT and the output DD. Confirm whether input was empty or a read failed using the host's messages.

## 14. Design a proposal handoff

Sketch an allocation and retention plan for the later banking flow. Identify inputs, transient work, evidence for review and the artifact the separate review job should read.

**Self-check**

Use validated account and transaction snapshots with owner-approved read access. Pass job-local work only to guarded steps. Publish the authorized account proposal under a fresh cataloged review name with counts, totals, rejects and reconciliation evidence. Review decides whether the proposal can proceed under the separate release process.
