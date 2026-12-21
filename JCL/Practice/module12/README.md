# JCL Module 12: Essential Utilities

Open the [lesson](../../modules/module-12-utilities.html). This module has two topic jobs and one cumulative job, full source explanations and fourteen practice exercises. Interview questions remain in Module 18.

## Jobs and expected behavior

| Job | Download | Suggested member | Source records | Expected behavior |
| --- | --- | --- | ---: | --- |
| J12ALLOC | [J12P01_ALLOC.jcl](../../jobs/module12/J12P01_ALLOC.jcl) | `J12P01` | 26 | Expect normal RC 0 for ALLOC, FILL and SHOW on the supplied path. SHOW SYSUT2 contains three logical records in expected-alloc-text.txt. ALLOC issues no application copy and FILL sends its output to disk. |
| J12MEMBR | [J12P02_MEMBER.jcl](../../jobs/module12/J12P02_MEMBER.jcl) | `J12P02` | 48 | Expect normal RC 0 from SEED, ADDROW, COPYMEM and SHOW in a successful run. COPYMEM SYSPRINT identifies the selected copy to CHOSEN. The two SHOW SYSUT2 records match expected-member-text.txt. |
| J12REPRO | [J12C01_REPRO.jcl](../../jobs/module12/J12C01_REPRO.jcl) | `J12C01` | 36 | Expect BUILD, DUPLICAT and REVIEW to return normally with code 0 for a successful run. DUPLICAT SYSPRINT records the REPRO outcome. REVIEW SYSUT2 contains the five lines in expected-repro-text.txt. The written line about application RC 4 is manifest content. |

Expected text is supplied for comparison; it is not captured JES output. No target execution, job ID or utility log is fabricated. Compare the job-specific record contract and allow for documented fixed-record padding and spool presentation. Keep actual system diagnostics separate from application text.

## Prepare your practice copies

1. Use your installation’s approved training job card and library. ACCT and other marked values are literal placeholders; replace them according to site rules.
2. Transfer ASCII source using the appropriate target text conversion and record handling. Keep columns, straight quotes and source boundaries intact.
3. Use the short member names in the table. A downloaded filename and the job name inside it are different identities.
4. Preserve the original examples. Make the intended changes in separate training copies.

## Submit and inspect

1. Predict each producer, receiver and final output. Confirm the scratch names, actual training disk unit and approved job card.
2. Submit J12P01_ALLOC.jcl. Check that ALLOC reserved the allocation, FILL populated it, and SHOW SYSUT2 contains three logical records.
3. Submit J12P02_MEMBER.jcl. Record both source writers, the selected copied member and the two lines read back from the new name.
4. Submit J12C01_REPRO.jcl. Compare DUPLICAT SYSPRINT and the five records in REVIEW SYSUT2, then explain the meaning of the RC 4 written on one record.
5. Record job identity, step codes, diagnostic location, data attributes and output comparison in the run worksheet.

### J12P01: Allocate, populate and read a sequential file

Use IEFBR14 to reserve a private FB80 data set. Initialize it through an actual IEBGENER output operation, then read it back through a separate step.

Expect normal RC 0 for ALLOC, FILL and SHOW on the supplied path. SHOW SYSUT2 contains three logical records in expected-alloc-text.txt. ALLOC issues no application copy and FILL sends its output to disk.

[Expected text](expected-alloc-text.txt).

**Before running**

- Substitute your approved job fields and disk unit. Keep the temporary DSN and its two receiving references consistent.
- Never try to validate ALLOC by reading the uninitialized space. Compare record content only after FILL succeeds.

**Inspect**

- JES step allocation and completion messages identify the resource requested by BUFFER and ALLOC's normal return.
- FILL SYSPRINT shows any copy diagnostics. Read SHOW SYSUT2 for content and observe SHOW's final disposition separately.
- The expected text omits FB80 right-padding. Preserve leading characters, internal spaces and record order in your comparison.

### J12P02: Copy one library member under a new name

Create two text members in a scratch PDS. Use IEBCOPY to select TAKEIT and place it in a second scratch PDS as CHOSEN, without requesting replacement.

Expect normal RC 0 from SEED, ADDROW, COPYMEM and SHOW in a successful run. COPYMEM SYSPRINT identifies the selected copy to CHOSEN. The two SHOW SYSUT2 records match expected-member-text.txt.

[Expected text](expected-member-text.txt).

**Before running**

- Confirm temporary PDS allocation and the example disk group are supported at your training site. Keep the two DSNs private and distinct.
- Use the supplied private temporary names for both uncataloged training libraries.

**Inspect**

- Use COPYMEM SYSPRINT and SHOW SYSUT2 together. The two expected rows prove CHOSEN is readable and came from TAKEIT. The selection controls and the copy listing establish what was selected.
- An IEBGENER read of CHOSEN cannot by itself inventory all destination directory entries. To independently confirm directory contents in a supervised variation, capture an approved directory listing before the scratch library is deleted.
- SHOW reads a single member and its DISP delete ends the lifetime of the entire temporary destination PDS.

### J12C01: Copy and verify a bank review manifest with REPRO

Prepare a five-record FB80 documentation manifest, copy it with IDCAMS REPRO from one private sequential data set to another, and read back the output.

Expect BUILD, DUPLICAT and REVIEW to return normally with code 0 for a successful run. DUPLICAT SYSPRINT records the REPRO outcome. REVIEW SYSUT2 contains the five lines in expected-repro-text.txt. The written line about application RC 4 is manifest content.

[Expected text](expected-repro-text.txt).

**Before running**

- Use the approved job card and direct-access unit. Both DD names in REPRO are resolved against this step's JCL.
- Use the supplied in-stream rows for the training manifest.

**Inspect**

- Compare the REPRO command completion and the actual copied-record count in DUPLICAT SYSPRINT to the five expected records. Separate AMS LASTCC/MAXCC, the JCL step code and the logged application RC 4 text.
- Use REVIEW SYSUT2 for the copied content. Compare the text after allowing for trailing fixed-record blanks.

## Notes and limits

- All data definitions use job-local work names, so the jobs leave no permanent copies to use as evidence after the job. Keep the appropriate spool outputs through the training site's approved workflow.
- Expected output files contain logical text in order and omit fixed-width right-padding. The JES log and utility messages are separate run evidence.
- The supplied exercise material uses record copies, a small text PDS and a non-VSAM REPRO command. VSAM and catalog actions need their own resources and installation procedures.
- Adapt JCL job fields and allocation parameters to a z/OS training environment. The files represent expected source-derived output.
- Use private scratch libraries and omit replacement options in the training decks.
- J12C01 copies the authored training manifest. Application posting, reconciliation and release require the later capstone's separate processing.

## Practice

Complete [the fourteen exercises](practice-exercises.md) and compare your explanation with their self-checks. Use the [run worksheet](run-evidence-template.md) for actual target evidence. Keep it marked Not run until execution occurs.

## Banking connection

J12C01 copies a five-record banking review manifest with IEBGENER and IDCAMS REPRO. Its details come from COBOL Module 15, where the 3-account, 12-transaction fixture expects 4 accepted and 8 rejected rows with a held proposal at application RC 4. The planned Module 17 job will keep actual records, outputs and reconciliation evidence in separately identified resources before any release gate.

[Read the Module 17 connection plan](../capstone-bridge.md).

## Technical references

- [IBM — Data set utilities](https://www.ibm.com/docs/en/zos-basic-skills?topic=programs-data-set-utilities) — Program choice by resource kind.
- [IBM — What the DD statement does](https://www.ibm.com/docs/en/zos-basic-skills?topic=concepts-jcl-statements-what-does-dd-statement-do) — Step-local program and allocation bindings.
- [IBM — The IEFBR14 utility](https://www.ibm.com/docs/en/zos-basic-skills?topic=utilities-iefbr14-utility-do-almost-nothing) — Separation of return code, allocation and disposition.
- [IBM — MVS JCL User's Guide, considerations when using IEFBR14](https://publib.boulder.ibm.com/epubs/pdf/iea2b510.pdf#page=114) — Allocations made without initializing the data set through a writer.
- [IBM — MVS JCL Reference, temporary data set disposition](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=206) — Temporary data set processing during and after the creating or receiving step.
- [IBM — Bypassing or executing steps based on return codes](https://www.ibm.com/docs/en/zos/3.2.0?topic=execution-bypassing-executing-steps-based-return-codes) — Meaning and scope of step execution controls.
- [IBM — Using libraries](https://www.ibm.com/docs/en/epfz/6.1.0?topic=facilities-using-libraries) — Data set disposition scope when the DD names a library member.
- [IBM — IEBGENER program](https://www.ibm.com/docs/en/zos/3.2.0?topic=utilities-iebgener-sequential-copygenerate-data-set-program) — Sequential copy, partitioned potential targets and ICEGENER alternative.
- [IBM — IEBGENER input and output](https://www.ibm.com/docs/en/zos/3.2.0?topic=iscdsp-input-output) — Required data and message interfaces and supported file structures.
- [IBM — IEBGENER SYSUT1 DD statement](https://www.ibm.com/docs/en/zos/3.2.0?topic=statements-sysut1-dd-statement) — Input data attributes, concatenation and in-stream JCL records.
- [IBM — In-stream data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=files-in-stream-data-sets) — In-stream payload delimiters and fixed width.
- [IBM — Reusable JCL, copying a sequential data set](https://www.ibm.com/docs/en/zos-basic-skills?topic=sample-reusable-jcl-copying-sequential-data-set) — Writing ordinary records into an existing sequential allocation.
- [IBM — IEBGENER GENERATE statement](https://www.ibm.com/docs/en/zos/3.1.0?topic=statements-generate-statement) — Required MAXNAME for MEMBER controls.
- [IBM — IEBGENER RECORD statement](https://www.ibm.com/docs/SSLTBW_3.2.0/pdf/idau100_v3r2.pdf#page=167) — Record groups, no-editing behavior and member names.
- [IBM — IEBCOPY COPY statement](https://www.ibm.com/docs/en/zos/3.1.0?topic=statements-copy-statement) — Input and output DD operand roles and replacement scope.
- [IBM — IEBCOPY SELECT statement](https://www.ibm.com/docs/en/zos/3.1.0?topic=ucs-select-statement) — Member selection, rename tuple and difference from replacement.
- [IBM — IEBCOPY job control statements](https://www.ibm.com/docs/en/zos/3.1.0?topic=c-job-control-statements-1) — Library DDs, SYSIN and spill data set purposes.
- [IBM — IEBCOPY SYSIN and spill data sets](https://www.ibm.com/docs/SSLTBW_3.2.0/pdf/idau100_v3r2.pdf#page=87) — Optional spill resources and when a control stream may be omitted.
- [IBM — IEBCOPY SYSPRINT DD statement](https://www.ibm.com/docs/en/zos/3.2.0?topic=statements-sysprint-dd-statement) — Copy controls and action log.
- [IBM — IEBCOPY examples of copy and replacement](https://www.ibm.com/docs/SSLTBW_3.2.0/pdf/idau100_v3r2.pdf#page=101) — Existing member collisions with or without replacement.
- [IBM — Compressing a partitioned data set](https://www.ibm.com/docs/en/zos/3.2.0?topic=program-compressing-partitioned-data-set) — PDS in-place compression and reclaimed space.
- [IBM — IEBCOPY Library Copy Program](https://www.ibm.com/docs/en/zos/3.1.0?topic=utilities-iebcopy-library-copy-program) — Library operations and special sequential unload format.
- [IBM — Using Access Method Services](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-using-access-method-services) — IDCAMS invocation and functional versus modal commands.
- [IBM — IDCAMS condition codes](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-condition-codes) — Command severity and the condition returned to the operating system.
- [IBM — IDCAMS modal command sequences](https://www.ibm.com/docs/en/SSLTBW_3.2.0/pdf/idai200_v3r2.pdf#page=49) — LASTCC and MAXCC tests and DD allocation timing.
- [IBM — IDCAMS SET command](https://www.ibm.com/docs/en/SSLTBW_3.2.0/pdf/idai200_v3r2.pdf#page=52) — Control of command condition codes.
- [IBM — IDCAMS REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro) — VSAM and non-VSAM copy, general operands and limits.
- [IBM — IDCAMS REPRO required parameters](https://www.ibm.com/docs/en/zos/3.1.0?topic=rp-required-parameters) — DD names versus data set names and separate sequential input and output.
- [IBM — Access Method Services functions for catalogs](https://www.ibm.com/docs/en/zos/3.2.0?topic=catalogs-using-access-method-services) — Purpose and scope of LISTCAT, DEFINE, ALTER and DELETE.
- [IBM — Using LISTCAT in examples](https://www.ibm.com/docs/en/zos/3.2.0?topic=catalog-using-listcat-in-examples) — Read-only inquiry for explicitly named entries.
- [IBM — Defining VSAM data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=files-defining-vsam-data-sets) — Definition, loading and verification as distinct tasks.
- [IBM — IDCAMS DEFINE NONVSAM](https://www.ibm.com/docs/en/zos/2.5.0?topic=commands-define-nonvsam) — Difference between catalog state and physical allocation of sequential data.
