# JCL Module 09: exercises and self-checks

Try each learning task before reading the self-check. These are lesson exercises; interview preparation is reserved for Module 18.

## 1. Distinguish the catalog base from its payload

You successfully defined COURSE.JCL09.JOBBASE and have run no writer. In J09P01, identify the catalog object, the program that will create a data file, and where its record layout is set. Can a separate read of (0) currently succeed?

**Self-check**

IDCAMS defines the GDG base. WRITE runs IEBGENER and opens SYSUT2 to create the first GDS. Its DCB sets PS, FB, LRECL=80 and BLKSIZE=800. The fresh base has no active GDS; (0) cannot identify one yet.

## 2. Resolve relative and absolute names with a gap

Two active cataloged members are G0050V00 and G0052V00, in that chronological order. With no changes to history, identify (0) and (-1), and code the DSN and DISP to reread the older member by exact identity under COURSE.JCL09.JOBBASE.

**Self-check**

(0) represents G0052V00 and (-1) represents G0050V00. Use DSN=COURSE.JCL09.JOBBASE.G0050V00,DISP=SHR. Check that the catalog and run evidence identify this full name before using it.

## 3. Predict active history at capacity

A LIMIT(3) base has A, B and C active from oldest to newest. D enters the group. List the active order and newest relative position after each case, NOEMPTY and EMPTY. Does this calculation say which disk data is erased?

**Self-check**

NOEMPTY keeps B, C and D active, with D=(0), C=(-1) and B=(-2). EMPTY leaves D=(0) as the only active member. Physical disk handling depends on SCRATCH or NOSCRATCH and applicable expiration rules.

## 4. Compare two NOSCRATCH outcomes

The oldest file rolls off two otherwise equivalent NOEMPTY NOSCRATCH bases. One GDS is SMS-managed and the other is non-SMS disk. What can an active-relative reader retrieve and what would you check to locate the old files?

**Self-check**

Neither rolled-off file remains in active relative history. The SMS-managed file is recataloged with rolled-off status as a non-VSAM entry. For non-SMS DASD, disk contents can remain even without the catalog association. Capture actual absolute names and use site-approved catalog and volume evidence to determine availability.

## 5. Trace the job-level writer and reader

In J09P01, identify the two DDs that use (+1). Predict why changing only SHOW to (0) fails on a successful run with a fresh base. What is the corresponding nonpositive relative position in a later job if no one has written again?

**Self-check**

WRITE.SYSUT2 requests a new GDS with DISP=(NEW,CATLG,DELETE), and SHOW.SYSUT1 uses the job-level (+1) mapping with SHR. In this original JOB mapping the fresh base has no initial (0). After normal completion and activation the new GDS is usually (0) for the next job.

## 6. Redo the pair using different bias

On paper, convert J09P02 from STEP to JOB while retaining two distinct newly created files and newest-first readback. Change only GDGBIAS and relative numbers. List the four replacement DD requests.

**Self-check**

With GDGBIAS=JOB, FIRST.SYSUT2 remains (+1), SECOND.SYSUT2 becomes (+2), SHOW.SYSUT1 becomes (+2), and the adjacent unnamed DD becomes (+1). Keep the normal DISP and success conditions. The mapping remains job-wide.

## 7. Read the pair in the opposite order

In a copy of the source, change only the relative numbers of SHOW's two input statements in J09P02 so that the first-created snapshot is shown first. State the exact expected visible record sequence.

**Self-check**

Use (-1) on the named SYSUT1 and (0) on the immediately following unnamed DD. The four records are STEP BIAS DAY ONE, PREVIOUS VERSION - BLUE, STEP BIAS DAY TWO, CURRENT VERSION - RED, in that order. IEBGENER copies rather than sorting across the two inputs.

## 8. Choose a whole-history read

A read-only utility is to process all active members of COURSE.JCL09.STEPBASE in oldest-to-newest order. Assume identical organization and DCB attributes. Write the JCL for SYSUT1 and explain why the same single DD can read more than two generations.

**Self-check**

Use //SYSUT1 DD DSN=COURSE.JCL09.STEPBASE,DISP=SHR,GDGORDER=FIFO. The bare base requests GDG ALL. At allocation it concatenates all applicable generations, using the current active catalog history and the selected FIFO order.

## 9. Diagnose an empty spool

An instructor intentionally submits a throwaway job copy with a base name that already exists in their private namespace. DEFINE reports a nonzero result and SHOW has no SYSUT2. Which output explains the failure first, and how would you run the original experiment again?

**Self-check**

Read DEFINE.SYSPRINT and the named step result first. The DEFINE.RC gate keeps WRITE and SHOW from entering the job path. Choose a wholly new authorized base name, confirm its absence, replace all matching references and rerun the complete member. Preserve prior catalog entries for comparison.

## 10. Separate return code, catalog and contents

Suppose J09P01 WRITE terminates normally with RC 8 after output has been allocated and partially written. Identify the coded DISP selected in the usual case, the SHOW eligibility and the minimum evidence needed before another job can trust the output.

**Self-check**

Normal termination requests CATLG because this EXEC has no ABDISPCC override. WRITE.RC = 0 is false, so SHOW is skipped. Establish which full name exists, the cause of RC 8, expected versus actual records or controls, and an explicit verified eligibility decision before consuming a snapshot for the same cycle.

## 11. Plan a read-only replay after a newer run

A completed job under JOB bias created G0091V00 as (+1), and another writer has since added G0092V00. The original run's readback failed. Design a read-only rerun and explain why blindly retaining the old producer gate and (+1) would fail to reproduce the run.

**Self-check**

Verify G0091V00 is accessible and complete enough to inspect, then make a separate IEBGENER copy with its full DSN on SYSUT1, DISP=SHR, SYSUT2 to spool and SYSIN DD DUMMY. The original positive mapping and original executed producer result belong to that execution. The new catalog history would give (0) to G0092V00.

## 12. Explain a deferred entry

Following an interruption, LISTCAT reports an SMS-managed GDS with a full name in deferred roll-in state. The next job uses (0). Describe what can be concluded and the safe read-only investigation.

**Self-check**

Deferred means the GDS has yet to become an active part of its group. The current relative reference does not identify that deferred entry. Record its full name and the job that produced it, check the writer outcome and allocation and catalog messages, and inspect the actual content by approved absolute reference if it can be located.

## 13. Write a catalog evidence record

Create a worksheet row for each J09P02 writer and for the SHOW step. Include fields that allow another trainee to decide whether the copies used two intended snapshots, without assuming a particular first G-number.

**Self-check**

Include job ID, exact base, declared GDGBIAS, actual step and DD, relative request and resolved absolute DSN. Record each executed step result, final active member status, and the observed SHOW SYSUT2 order and row count. The two writers should have distinct identities, and the two read DDs should match SECOND then FIRST.

## 14. Pin both banking inputs before release

A Module 17 test member reads the current account and transaction generations from two independently advancing bases. Describe how to prevent a mixed-cycle result and list the evidence to retain for the supplied code-4 sample.

**Self-check**

Pin the two full input DSNs to one verified business cycle, record 34- and 28-character layouts and original counts, and retain the executable version, isolated proposal outputs and job results. For the local fixture, capture 12 = 4 + 8 and 1500.00 + 223.45 − 50.00 = 1673.45. Transfers preserve the total. Application RC 4 places the proposal on hold for review.
