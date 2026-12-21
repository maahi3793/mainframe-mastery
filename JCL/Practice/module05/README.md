# JCL Module 05: Data Sets & Record Formats

Open the [lesson](../../modules/module-05-datasets.html). This module has two topic jobs and one cumulative job, full source explanations and fourteen practice exercises. Interview questions remain in Module 18.

## Jobs and expected behavior

| Job | Download | Suggested member | Source records | Expected behavior |
| --- | --- | --- | ---: | --- |
| J05FB80 | [J05P01_FB80.jcl](../../jobs/module05/J05P01_FB80.jcl) | `J05P01` | 21 | After a successful target run, MAKEFB writes three FB80 records and SHOWFB sends their visible text to SYSUT2. Each disk record is 80 bytes, including trailing blanks. The supplied text oracle omits those blanks and is not a host log. |
| J05VB84 | [J05P02_EMPTYVB.jcl](../../jobs/module05/J05P02_EMPTYVB.jcl) | `J05P02` | 18 | After an accepted target run, INITVB initializes a zero-record VB84 data set and CHECKVB encounters no data records. LRECL=84 would allow up to 80 payload bytes in a nonspanned record, but this job writes no such record. Inspect actual step and utility diagnostics; an empty SYSUT2 may have no displayed spool item. |
| J05PDSE | [J05C01_PDSE.jcl](../../jobs/module05/J05C01_PDSE.jcl) | `J05C01` | 27 | After a successful SMS-capable target run, BUILDLIB creates a temporary PDSE containing BANKFMT with five FB80 documentation records. READMEM copies those visible records to SYSUT2. No bank fixture or banking executable is read, validated or posted. |

Expected text is supplied for comparison; it is not captured JES output. No target execution, job ID or utility log is fabricated. Compare the job-specific record contract and allow for documented fixed-record padding and spool presentation. Keep actual system diagnostics separate from application text.

## Prepare your practice copies

1. Use your installation’s approved training job card and library. ACCT and other marked values are literal placeholders; replace them according to site rules.
2. Transfer ASCII source using the appropriate target text conversion and record handling. Keep columns, straight quotes and source boundaries intact.
3. Use the short member names in the table. A downloaded filename and the job name inside it are different identities.
4. Preserve the original examples. Make the intended changes in separate training copies.
5. Use a z/OS training environment authorized for job submission; these jobs have not been run on a host here.
6. Replace the literal ACCT job accounting placeholder and use the site-approved JOB name, message class and other required card fields.
7. Confirm UNIT=SYSDA and the small track allocation are accepted. For J05C01, confirm SMS support and the storage class needed for a temporary PDSE; add only site-approved class parameters.
8. Transfer each JCL member as text with correct host translation and record boundaries. Keep source records at most 71 columns, with no tabs or BOM.
9. Read each job and its physical-line explanations before submission. All storage names beginning && are temporary work belonging to this job.

## Submit and inspect

1. Submit J05P01_FB80.jcl after applying site edits. Inspect MAKEFB and SHOWFB and compare SHOWFB SYSUT2 with the three expected visible records.
2. Submit J05P02_EMPTYVB.jcl. Verify INITVB and CHECKVB diagnostics; expect zero copied data records and retain evidence even if JES does not show an empty SYSUT2 spool item.
3. Submit J05C01_PDSE.jcl only in the confirmed SMS training environment. Inspect BUILDLIB controls and READMEM output, comparing its five documentation records.
4. Capture actual job IDs, step results, relevant messages and observation notes. Distinguish what was observed from what the example predicted.

### J05P01: Write and read temporary FB80 records

Create a physical-sequential FB80 data set from in-stream text, then consume it in a second step without restating its DCB.

After a successful target run, MAKEFB writes three FB80 records and SHOWFB sends their visible text to SYSUT2. Each disk record is 80 bytes, including trailing blanks. The supplied text oracle omits those blanks and is not a host log.

[Expected text](expected-fb80-text.txt).

**Before running**

- Use a z/OS training environment authorized for job submission; these jobs have not been run on a host here.
- Replace the literal ACCT job accounting placeholder and use the site-approved JOB name, message class and other required card fields.
- Confirm UNIT=SYSDA and the small track allocation are accepted. For J05C01, confirm SMS support and the storage class needed for a temporary PDSE; add only site-approved class parameters.
- Transfer each JCL member as text with correct host translation and record boundaries. Keep source records at most 71 columns, with no tabs or BOM.

**Inspect**

- Use actual host step results and utility diagnostics; do not copy a predicted return code into the evidence record.
- The work resource is temporary and is consumed within this job. Confirm copied records through the readback step.

### J05P02: Initialize and read empty VB84 work

Create a readable zero-record VB data set through IEBGENER with matching dummy-input and output attributes, then observe the empty readback.

After an accepted target run, INITVB initializes a zero-record VB84 data set and CHECKVB encounters no data records. LRECL=84 would allow up to 80 payload bytes in a nonspanned record, but this job writes no such record. Inspect actual step and utility diagnostics; an empty SYSUT2 may have no displayed spool item.

[Expected text](expected-empty-vb-text.txt).

**Before running**

- Use a z/OS training environment authorized for job submission; these jobs have not been run on a host here.
- Replace the literal ACCT job accounting placeholder and use the site-approved JOB name, message class and other required card fields.
- Confirm UNIT=SYSDA and the small track allocation are accepted. For J05C01, confirm SMS support and the storage class needed for a temporary PDSE; add only site-approved class parameters.
- Transfer each JCL member as text with correct host translation and record boundaries. Keep source records at most 71 columns, with no tabs or BOM.

**Inspect**

- Use actual host step results and utility diagnostics; do not copy a predicted return code into the evidence record.
- The work resource is temporary and is consumed within this job. Confirm copied records through the readback step.

### J05C01: Store and retrieve a banking format note in a PDSE

Combine temporary storage, partitioned organization, explicit utility controls and member selection while preserving the future bank contract as documentation.

After a successful SMS-capable target run, BUILDLIB creates a temporary PDSE containing BANKFMT with five FB80 documentation records. READMEM copies those visible records to SYSUT2. No bank fixture or banking executable is read, validated or posted.

[Expected text](expected-pdse-member-text.txt).

**Before running**

- Use a z/OS training environment authorized for job submission; these jobs have not been run on a host here.
- Replace the literal ACCT job accounting placeholder and use the site-approved JOB name, message class and other required card fields.
- Confirm UNIT=SYSDA and the small track allocation are accepted. For J05C01, confirm SMS support and the storage class needed for a temporary PDSE; add only site-approved class parameters.
- Transfer each JCL member as text with correct host translation and record boundaries. Keep source records at most 71 columns, with no tabs or BOM.

**Inspect**

- Use actual host step results and utility diagnostics; do not copy a predicted return code into the evidence record.
- The work resource is temporary and is consumed within this job. Confirm copied records through the readback step.

## Notes and limits

- Expected text files illustrate visible payload and omit FB trailing blanks. They are not raw EBCDIC data sets or captured spool logs.
- J05P02 contains zero records by design. It illustrates initialization and attributes, not nonempty VB record construction or format conversion.
- Temporary data sets disappear with job completion; a post-job ISPF browse is not part of these labs. The second steps provide the readback observation.
- Changing a library DCB can affect all members. Read existing recorded attributes before considering an override.
- The jobs are source-reviewed training examples, not executed z/OS evidence. Site policy, JES behavior, SMS selection and utility substitutions may alter messages or required edits.
- This module covers ordinary non-VSAM, nonspanned record contracts. VSAM, spanned formats, carriage-control variants, whole-library copy details and production tuning require their own rules.
- DISP, SPACE and temporary data-set lifetimes appear only as needed for these examples and are developed in Modules 06-08.
- Visible text readback does not independently prove encoding, physical blocking or packed-byte correctness.

## Practice

Complete [the fourteen exercises](practice-exercises.md) and compare your explanation with their self-checks. Use the [run worksheet](run-evidence-template.md) for actual target evidence. Keep it marked Not run until execution occurs.

## Banking connection

The banking plan preserves 34-character account and 28-character transaction payloads. A future z/OS adapter must deliberately choose compatible FDs, DD bindings, record validation and encoding. BANKFMT stores that plan as documentation only; no banking build or posting runs in Module 05.

[Read the Module 17 connection plan](../capstone-bridge.md).

## Technical references

- [IBM: Types of data sets](https://www.ibm.com/docs/en/zos-basic-skills?topic=set-types-data-sets) — Sequential records, partitioned libraries, members and the catalog location service.
- [IBM: What is a PDSE?](https://www.ibm.com/docs/en/zos-basic-skills?topic=sets-what-is-pdse) — PDSE directory growth, member addressing and automatic reuse of released member space.
- [IBM: Data set names](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-data-set-names) — Catalog-compatible qualifier syntax, the 44-character limit and catalog validation.
- [IBM: Data set name for temporary data set](https://www.ibm.com/docs/en/zos/3.1.0?topic=definition-data-set-name-temporary-data-set) — Temporary names and the supported &&name(member) syntax for PDS and PDSE members.
- [IBM: LISTCAT command operands](https://www.ibm.com/docs/en/zos/3.2.0?topic=command-listcat-operands) — Command-specific generic names; this is not arbitrary wildcard support in a DD DSN.
- [IBM: JCL statements: What does the DD statement do?](https://www.ibm.com/docs/en/zos-basic-skills?topic=concepts-jcl-statements-what-does-dd-statement-do) — DD names connect program references with the actual data set described by DSN.
- [IBM: Completing the data control block](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-completing-data-control-block) — Attributes can come from the program, DD, data class and existing data set label; OPEN completes the DCB.
- [IBM: ABCs of z/OS System Programming, Volume 3](https://www.redbooks.ibm.com/redbooks/pdfs/sg246983.pdf) — Data set organization: PS is sequential; both PDS and PDSE use PO, with DSNTYPE distinguishing the library types.
- [IBM: Data set record formats](https://www.ibm.com/docs/en/zos-basic-skills?topic=set-data-record-formats) — The basic F, FB, V, VB and U formats; traditional data set records do not require CR/LF delimiters.
- [IBM: Fixed-format records](https://www.ibm.com/docs/en/zos/3.1.0?topic=SSLTBW_3.1.0%2Fcom.ibm.zos.v3r1.cbcpx01%2Frecfmf.html) — Fixed unblocked and fixed blocked distinctions; FB blocks can contain fewer records than other blocks.
- [IBM: Mapping C types to fixed format](https://www.ibm.com/docs/en/zos/3.1.0?topic=SSLTBW_3.1.0%2Fcom.ibm.zos.v3r1.cbcpx01%2Fcfix.html) — Fixed records are full length; padding is a producer/runtime policy, not a universal character implied by FB.
- [IBM: Variable-format records](https://www.ibm.com/docs/en/zos/3.1.0?topic=SSLTBW_3.1.0%2Fcom.ibm.zos.v3r1.cbcpx01%2Frecfmv.html) — Four-byte RDW and BDW overhead, maximum payload LRECL minus four, and the nonspanned block-size relationship.
- [IBM: DASD data sets and system-determined block size](https://www.ibm.com/docs/en/zos/3.1.0?topic=size-dasd-data-sets) — The system can choose a suitable block size when supported attributes and a zero block size request are supplied.
- [IBM: System assignment of space](https://www.ibm.com/docs/en/zos/3.1.0?topic=definition-system-assignment-space) — PDS directory entries occupy 256-byte directory records; a PDSE directory grows dynamically.
- [IBM: Defining a PDSE](https://www.ibm.com/docs/en/zos/3.1.0?topic=pdse-defining) — DSNTYPE=LIBRARY plus DSORG=PO or a positive directory quantity identifies a new PDSE.
- [IBM: DSNTYPE parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=statement-dsntype-parameter) — PDSE allocation depends on SMS; DSNTYPE is ignored when SMS is inactive.
- [IBM: IEBGENER utility](https://www.ibm.com/docs/en/zos-basic-skills?topic=utilities-iebgener-utility-generate-copy-sequential-data-set) — SYSUT1 input, SYSUT2 output, SYSPRINT diagnostics and the unedited sequential copy.
- [IBM: IEBGENER SYSUT1 DD statement](https://www.ibm.com/docs/en/zos/3.2.0?topic=statements-sysut1-dd-statement) — A dummy input needs explicit record format and record length; matching characteristics avoid an unintended default.
- [IBM: IEBGENER SYSUT2 DD statement](https://www.ibm.com/docs/en/zos/3.1.0?topic=statements-sysut2-dd-statement) — Copying output attributes and the risk of overriding DCB attributes on an existing nonempty data set or library.
- [IBM: IEBGENER GENERATE statement](https://www.ibm.com/docs/en/zos/2.5.0?topic=statements-generate-statement) — GENERATE precedes partitioned-output utility controls; MAXNAME covers all supplied member names.
- [IBM: Example 2: Create a partitioned data set from sequential input](https://www.ibm.com/docs/en/zos/3.1.0?topic=ie-example-2-create-partitioned-data-set-from-sequential-input) — A final MEMBER without a following RECORD boundary receives the remaining input records.
- [IBM: IMS System Definition](https://www.ibm.com/docs/en/SSEPH2_15.1.0/pdf/IMS_15_System_Definition.pdf) — The RDDS allocation discussion distinguishes initialization with IEBGENER from IEFBR14, which does not place an EOF mark.
- [IBM: DUMMY parameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=statement-dummy-parameter) — No storage or disposition processing is requested for the dummy DD; BSAM/QSAM I/O is suppressed.
- [IBM: TYPE subcommand: Set the data transfer type](https://www.ibm.com/docs/en/zos/3.1.0?topic=subcommands-type-subcommandset-data-transfer-type) — Text translation and image/binary transfer have different byte-preservation behavior.
- [IBM: Computational items](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=clause-computational-items) — Binary and packed decimal are storage representations rather than printable digit strings.
- [IBM: DFSORT RECORD control statement](https://www.ibm.com/docs/en/zos/3.2.0?topic=statements-record-control-statement) — DFSORT sees an RDW in variable record positions 1-4, with data beginning at position 5.
- [IBM: ICE024A](https://www.ibm.com/docs/en/zos/3.1.0?topic=messages-ice024a) — VSAM RECORDSIZE and non-VSAM LRECL are distinct; DFSORT can prepend an RDW for its variable VSAM processing.
- [IBM: IEC141I](https://www.ibm.com/docs/en/zos/3.1.0?topic=messages-iec141i) — OPEN diagnostics identify the affected step and DD; the reason code determines which attribute or resource condition applies.
- [IBM: ALLOCATE optional parameters](https://www.ibm.com/docs/en/zos/3.1.0?topic=parameters-optional) — Fixed blocking requires integral record counts; variable blocking allows additional descriptor overhead.
- [IBM: FILE SECTION entries](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-file-section-entries) — FD and SELECT association, byte-based record sizes, and agreement with JCL or recorded data set attributes.
- [IBM: Processing existing files](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=program-processing-existing-files) — For QSAM variable records, the COBOL maximum data length excludes the four-byte RDW represented in the data set length attribute.
- [IBM JCL Reference · Temporary disposition example](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=206) — Rules for passing and deleting job-local temporary data sets.
