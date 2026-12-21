# JCL Module 04: exercises and self-checks

Try each learning task before reading the self-check. These are lesson exercises; interview preparation is reserved for Module 18.

## 1. Draw the four bindings

For J04P01, draw COPY with its four DD names. Mark each DD as copied input, copied output, control input or utility messages, and add the separate job log.

**Self-check**

SYSUT1 is copied input; SYSUT2 is copied output; SYSIN is controls; SYSPRINT is utility messages. The JES log is system execution evidence rather than a fifth IEBGENER data DD.

## 2. Separate three names

Read //SYSUT1 DD DSN=TRAINING.COPYLIB(SEED),DISP=SHR as a reading-only example. Identify the ddname, library data-set name and selected member.

**Self-check**

The ddname is SYSUT1, the data-set name is TRAINING.COPYLIB, and SEED is the member. Naming the member SEED does not change the utility's expected SYSUT1 ddname.

## 3. Reject an arbitrary DD rename

A learner renames J04P01's SYSUT1 to INPUT because the word seems clearer. Explain why matching purpose in English does not preserve the IEBGENER interface.

**Self-check**

IEBGENER expects its documented SYSUT1 DD. INPUT is a different logical name; JCL does not infer a replacement from the records or the learner's intention. Restore SYSUT1.

## 4. Trace step ownership

In J04C01, list the four DD names owned by STAGE and then by SHOW. Explain why each step can have a DD named SYSUT1.

**Self-check**

Each step owns SYSPRINT, SYSUT1, SYSUT2 and SYSIN. STAGE/SYSUT1 is in-stream input; SHOW/SYSUT1 is &&BANKDOC. Repeated ddnames in separate steps are separate bindings.

## 5. Distinguish the asterisks

Compare SYSUT1 DD * with SYSUT2 DD SYSOUT=*. State what each asterisk requests and where the input delimiter belongs.

**Self-check**

The positional DD asterisk introduces in-stream data ended here by /*. The SYSOUT value requests the JOB MSGCLASS for spool output. It does not introduce an input stream or need that delimiter.

## 6. Review a control-looking input record

Plan a documentation copy whose payload contains a record starting with // and a record starting with /*. State which Module 02 technique to use, without rewriting the whole job.

**Self-check**

Use DD DATA with a chosen DLM that is absent from the payload, such as @@. Keep the final delimiter out of the expected copied records and apply the site's JES rules.

## 7. Explain two dummy inputs

Compare J04P01's SYSIN DD DUMMY with J04P02's SYSUT1 DD DUMMY. Explain why one job copies three records and the other copies none.

**Self-check**

SYSIN is the control DD; the simple copy needs no controls. SYSUT1 is the copied-data DD; making it dummy supplies end of data on its first read. The DD role changes the effect on this particular utility.

## 8. Check the empty-input attributes

Identify the explicit SYSUT1 RECFM, LRECL and BLKSIZE in J04P02. Explain why an empty source does not justify removing its DCB continuation.

**Self-check**

They are FB, 80 and 80. IBM's IEBGENER SYSUT1 requirements call for RECFM and LRECL on dummy input, and block-size information must be available. DUMMY does not remove OPEN-time attribute requirements.

## 9. Avoid a false success conclusion

A spool viewer shows no EMPTY/SYSUT2. List the evidence needed before recording the expected zero-record result.

**Self-check**

Check that EMPTY actually executed, inspect its completion information and SYSPRINT, and account for how the site displays empty spool DDs. Missing visible payload alone cannot distinguish success from a failed or unexecuted step.

## 10. Route output without merging its meaning

Assume the site's accepted MSGCLASS is H. Predict the class chosen by both SYSOUT=* DDs in J04P01, and explain what MSGLEVEL=(1,1) contributes.

**Self-check**

Both use class H while remaining different logical DDs. MSGLEVEL requests job-log statement and system-processing detail; it does not combine the payload with the utility diagnostic contract or define business success.

## 11. Follow the temporary handoff

Trace J04C01's five records through both steps. Identify the temporary name, creator, consumer and the normal cleanup request.

**Self-check**

STAGE reads in-stream SYSUT1 and writes SYSUT2 to &&BANKDOC with NEW/PASS. SHOW reads that temporary data set through SYSUT1 with OLD, writes spool SYSUT2 and requests DELETE. No permanent bank data set is created.

## 12. Keep disposition separate from processing

Explain why DISP=SHR on an existing input is not a promise that every application will only read it. Then state why this module avoids practice writes to named production data sets.

**Self-check**

DISP describes status, sharing and lifecycle handling; the program's OPEN mode and access rules determine operations. The exercises use spool and job-local temporary output so the binding lesson does not require a permanent application output allocation.

## 13. Preview ordered concatenation

Sketch two reading-only SYSUT1 DD records for compatible existing inputs named TRAINING.PART1 and TRAINING.PART2. Identify which DD name is omitted and the record order.

**Self-check**

The first line is //SYSUT1 DD DSN=TRAINING.PART1,DISP=SHR and the following line begins // followed by blanks and DD DSN=TRAINING.PART2,DISP=SHR. Only the second ddname is omitted. Records from PART1 precede PART2; attribute and utility compatibility still need checking in Module 08.

## 14. Protect the capstone boundary

Explain why adding ACCTIN and TXNIN DDs or PARM='POST' to J04C01 would not make it execute the COBOL Module 15 banking rules. Identify the later adaptation work.

**Self-check**

Both EXEC statements still select IEBGENER, which copies the manifest. Module 17 needs a compatible z/OS build and a target DD/file adapter aligned to Module 15's records, business rules and proposal contract. Parameters and DD labels alone do not implement that program or authorize publication.
