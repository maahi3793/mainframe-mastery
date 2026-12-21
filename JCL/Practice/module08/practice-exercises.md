# JCL Module 08: exercises and self-checks

Try each learning task before reading the self-check. These are lesson exercises; interview preparation is reserved for Module 18.

## 1. Draw the direct handoff

Trace J08P01 from its in-stream input to the spool. Label each step, input and output DD, the disk resource and the readiness condition.

**Self-check**

MAKE reads three records on its in-stream SYSUT1 and writes &&M08PASS on SYSUT2. GOODMAKE requires MAKE.RC = 0. SHOW receives &&M08PASS on its own SYSUT1 and writes the visible copy to SYSUT2.

## 2. Identify the temporary name

Locate the temporary disk identifier and both its appearances in J08P01. Explain how a second submission and an attempted CATLG would affect its lifetime.

**Self-check**

The source label &&M08PASS appears on MAKE.SYSUT2 and SHOW.SYSUT1. Each submission is a separate job with its own generated resource identity. For ordinary temporary DASD, CATLG is treated as PASS and the work is removed by the end of that job.

## 3. Insert an intermediate reader

On paper, insert a PREVIEW step before SHOW in J08P01. Write the receiving DD for PREVIEW and the final receiving DD for SHOW. State how PREVIEW's gate and outcome affect the final read.

**Self-check**

PREVIEW reads &&M08PASS with DISP=(OLD,PASS) and SHOW uses DISP=(OLD,DELETE). Each receipt needs an available pass. If PREVIEW is a required stage, put it under MAKE's check and gate SHOW on PREVIEW's allowable outcome as well.

## 4. Separate availability from validity

Assume MAKE writes one row and returns code 8 normally. Predict the likely data availability, the branch outcome and what you would inspect to verify the resulting cleanup.

**Self-check**

Normal termination can leave &&M08PASS available to a receiving step even with an unusable payload. GOODMAKE rejects code 8 and SHOW is bypassed. Inspect MAKE's diagnostics and available JES disposition messages for the unreceived temporary work.

## 5. Plan a handoff to another job

The consumer now runs tomorrow in a separate job. Describe the data set identity, creation policy, release check and receiving DD status in a design note without changing the practice member.

**Self-check**

Use an authorized, uniquely identified cataloged permanent version and an agreed creation and retention policy. Record the exact name and producer run, validate the contents and mark its eligibility for the downstream job. The receiver names that version and can use DISP=SHR when permitted for the intended read.

## 6. Read the unnamed DD

Find SHOW's input concatenation in J08P02. Underline the operation on the unnamed DD and explain which DD name the program opens and which record proves the second source was present.

**Self-check**

SHOW opens SYSUT1. The unnamed adjacent line has a DD operation with independent DSN and DISP keywords for &&M08BODY. DETAIL 002 READY is the first body record and appears immediately after the two packet rows in a successful copy.

## 7. Predict the reversed concatenation

In a separate scratch member, put &&M08BODY on the named DD and &&M08HEAD on the unnamed DD. List all five expected rows in order and say whether the body details would be sorted.

**Self-check**

The rows are DETAIL 002 READY, DETAIL 001 READY, DETAIL 003 READY, PACKET FIRST SOURCE and PACKET TRAINING RUN 08. Order within each component is preserved. A result sorted by identifier would differ from the expected unedited copy.

## 8. Check record and block compatibility

Explain why FB80 with BLKSIZE=800 is compatible across both J08P02 inputs. Calculate how many 80-byte records fit in a full block and assess a proposed FB120 body with BLKSIZE=1200.

**Self-check**

Both base inputs use FB, LRECL=80 and the same block size, with 800 divided by 80 yielding ten records in a full block. The FB120 proposal also fits ten records per full block but changes LRECL. IEBGENER requires like record format and length across the concatenation.

## 9. Trace both backward references

Resolve both of STAGE's references to PREP.SYSUT2 in J08C01. Then say which DSN REVIEW receives and how it obtains the input's record attributes.

**Self-check**

STAGE.SYSUT1 uses DSN to receive &&BANKCTL. STAGE.SYSUT2 names new &&BANKREV and uses DCB to copy PREP's PS, FB, LRECL=80 and BLKSIZE=800. REVIEW receives &&BANKREV via DSN and opens it using its recorded attributes.

## 10. Diagnose a chained DCB reference

A learner proposes DCB=*.STAGE.SYSUT2 on REVIEW.SYSUT1 to copy the format. Evaluate the reference and identify the input attribute source already in use.

**Self-check**

STAGE.SYSUT2 itself has a DCB backward reference, so it cannot serve as the explicit source of another DCB reference. The received &&BANKREV already carries the recorded output attributes, which REVIEW can use at OPEN.

## 11. Diagnose a producer abend

Suppose HEAD allocates its work, writes one record and abnormally terminates during execution. Explain why an error path that forces a later step to run needs a separate rule for accepting or ignoring the data.

**Self-check**

The temporary work can be passed even after an execution abend, so a later step explicitly eligible after failure could see partial data. The base job requires two zero RCs before SHOW. Record the actual abend, any skipped steps and the cleanup evidence, and leave diagnostics separate from data acceptance.

## 12. Locate a viable rerun boundary

J08C01 has ended and its REVIEW output needs to be generated again. Trace the dependencies of REVIEW backward and identify the steps required in a fresh submission.

**Self-check**

REVIEW needs &&BANKREV and STAGE's successful result, while STAGE needs &&BANKCTL and PREP's result. The original temporary resources no longer exist. Resubmit the full chain from PREP so both files and gate outcomes are produced in the same job.

## 13. Build a run evidence note

List what to capture from a target run of J08P02, where to find it, and what the expected text comparison can establish.

**Self-check**

Record the JES job ID, HEAD/BODY/SHOW outcomes, relevant JES allocation and cleanup messages and the utility SYSPRINT diagnostics. Compare SHOW SYSUT2 with all five rows in order. The comparison supports visible content and order. Separate evidence is required for stored attributes, padding, encoding and any suppressed host messages.

## 14. Set the bank review boundary

Describe what J08C01 copies and plan how a later Module 17 run would preserve the sample's input identity, duplicate evidence, proposal isolation and code-4 decision.

**Self-check**

J08C01 stages six documentation rows with IEBGENER. The later target build must bind the exact 34-character and 28-character original inputs, preserve every original transaction, produce separate proposal, report, rejects and audit, and reconcile those results. The Module 15 sample has four accepted and eight rejected of twelve transactions. RC 4 means hold its proposal for review.
