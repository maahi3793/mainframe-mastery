# JCL Module 12: exercises and self-checks

Try each learning task before reading the self-check. These are lesson exercises; interview preparation is reserved for Module 18.

## 1. Choose the operation before its utility

Assign a utility and a verification signal to each task. Reserve a new training data set, copy its ordinary sequential records, select one PDS member for a second library, then inspect a separately named catalog entry.

**Self-check**

Use IEFBR14 with allocation and disposition evidence, IEBGENER with separate output and message streams, IEBCOPY with selection and target-member evidence, and IDCAMS LISTCAT with the exact entry named in its resulting listing.

## 2. Explain what ALLOC actually did

On paper remove FILL from J12P01 and assume ALLOC returned 0. Should you point SHOW directly at the reserved data set and expect an empty stream? Identify the missing operation.

**Self-check**

ALLOC ran IEFBR14 and reserved space without opening the allocation for application output. Opening it for input as an initialized file can give unpredictable results. A writer must initialize the file, then the consumer needs a fresh result gate before reading.

## 3. Trace the two passes and one cleanup

For the supplied J12P01, trace U12SEQ at the 3 steps. Name the status at each DD and explain why a deferred restart in a new job cannot simply start at SHOW.

**Self-check**

ALLOC requests NEW,PASS. FILL receives under OLD,PASS and initializes the contents. SHOW receives under OLD,DELETE and displays the actual records before cleanup. The original job-local scratch file is unavailable to a new submission, and the earlier FILL return code is absent from the new run.

## 4. Identify the four IEBGENER roles

In FILL and SHOW, record which DD is the data source, which one accepts the output, which stream contains utility controls, and where the programmer should look for diagnostics. Which two DDs can both use SYSOUT and remain separate?

**Self-check**

SYSUT1 is the source, SYSUT2 is the copy target, SYSIN is the utility-control input and SYSPRINT is the diagnostic stream. SHOW sends its copy and its messages to SYSOUT under SYSUT2 and SYSPRINT, which are identified independently even under the same class.

## 5. Check the fixed-record comparison

Given FILL's 80-byte records and a block size of 800, decide how many logical records fit in a full block. A downloaded view of SHOW has three visible lines with no trailing blanks. Decide what that view verifies and what allocation evidence you would still inspect.

**Self-check**

A full block holds ten FB80 records. Compare the display with the expected three logical rows in order after accounting for permitted right-padding. Use actual data set or spool attributes to verify record format and blocking. Printed appearance alone does not establish either field.

## 6. Follow the two member writers

In J12P02, use the two IEBGENER controls to predict the names in the input directory just after ADDROW. Explain why both invocations use MAXNAME=1 and why skip-processing the second writer would leave the example incomplete.

**Self-check**

SEED creates TAKEIT and ADDROW adds SKIPIT to the same library. Each invocation supplies exactly one MEMBER statement, so each MAXNAME requirement is one. Without ADDROW the fixture would no longer demonstrate exclusion of a known second input member, and the supplied guards would skip the intended copy.

## 7. Resolve a selection and rename

Translate J12P02's COPY and SELECT controls into two library identities and one member-level change. Predict what SHOW reads and how to confirm that a different source member was omitted.

**Self-check**

The COPY reads the library bound to SYSUT1 and writes the library bound to SYSUT2. SELECT copies TAKEIT under the name CHOSEN and omits SKIPIT. SHOW reads CHOSEN and should reveal TAKEIT's two rows. Confirm scope from the effective control and copy evidence, or separately list the target directory before cleanup.

## 8. Spot an existing target collision

Suppose someone points COPYMEM at an authorized existing training library with an older CHOSEN already present. The incoming selector stays the same and they see CHOSEN through a browser. Decide what this evidence proves, and what you need before a planned replacement.

**Self-check**

A member browser confirms only that an entry named CHOSEN exists. The supplied controls have no replace operand, so the old target can remain. Use the IEBCOPY log, existing library inventory and expected content together. Replacement needs the exact member identity, site authorization and a recovery path.

## 9. Find the real cleanup scope

SHOW names `&&J12DST(CHOSEN)` and codes `DISP=(OLD,DELETE)`. A teammate wants to adapt this to a shared library to delete just CHOSEN. Explain the error and the correct scope for this example.

**Self-check**

The member qualifier targets a read within a library, while the DISP action applies to the allocated data set. The final delete in the supplied job is suitable for the entire private lab PDS. A real member delete uses an authorized member operation and must not reuse this cleanup pattern.

## 10. Read the REPRO DD bindings

In J12C01, name the actual data sets under INFILE and OUTFILE. Predict what can go wrong if a maintainer rewrites OUTFILE(RECOUT) as OUTDATASET(RECOUT) without other changes.

**Self-check**

INFILE(RECIN) binds the passed manifest &&J12MNF and OUTFILE(RECOUT) binds the separate fresh &&J12CPY. OUTDATASET takes a data set name for dynamic allocation, so that rewrite stops referring to the DD and can address the wrong or missing cataloged resource.

## 11. Follow LASTCC, MAXCC and the JCL gate

On paper an IDCAMS functional command returns 8 and a later command in the same invocation returns 0. There is no SET command. Identify LASTCC, MAXCC, and the expected result of a following JCL IF testing the IDCAMS step's RC EQ 0.

**Self-check**

LASTCC is 0 from the latest command. MAXCC retains 8 and is the normal result available to the later JCL step test, so that zero test is false. Inspect the earlier failing command before considering a narrowly justified handling rule.

## 12. Select a catalog check

You are given the exact authorized name of a separately retained training VSAM cluster. You need to confirm it is defined, then establish whether intended records were loaded. Identify a suitable check for each requirement and explain why one is not sufficient.

**Self-check**

Use a scoped LISTCAT inquiry to inspect the exact cluster entry and applicable associations or attributes. Inspect REPRO load evidence and use an authorized record inspection or reconciliation to confirm the contents. Catalog metadata cannot by itself confirm the intended loaded records.

## 13. Locate the missing readback

Assume J12C01's BUILD returns 0, DUPLICAT returns 8 normally and REVIEW SYSUT2 is absent. State why REVIEW was skipped and which evidence to open first. Would RC 4 printed in the training input explain the result?

**Self-check**

DUPOK tests the normal result of DUPLICAT, so 8 makes the comparison false and REVIEW is bypassed. Open DUPLICAT SYSPRINT and its allocation or command diagnostics. The input row mentioning application RC 4 is copied text and has no effect on the IDCAMS step.

## 14. Design a bank evidence copy

For Module 17, choose which information belongs in a retained manifest when the COBOL proposal returns 4. Identify two things a utility copy can verify and two things the application or its release procedure must verify.

**Self-check**

Record exact input versions, job identity, program build, outcome, and where audit, reject and proposed outputs are kept. A utility copy can establish the intended destination and compare copied contents. Reconciliation must verify business counts and totals, and release authorization must observe the held-proposal policy instead of using utility success as approval.
