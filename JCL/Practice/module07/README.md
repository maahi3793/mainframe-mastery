# JCL Module 07: Space & Storage Allocation

Open the [lesson](../../modules/module-07-space.html). This module has two topic jobs and one cumulative job, full source explanations and fourteen practice exercises. Interview questions remain in Module 18.

## Jobs and expected behavior

| Job | Download | Suggested member | Source records | Expected behavior |
| --- | --- | --- | ---: | --- |
| J07TRK | [J07P01_TRACKS.jcl](../../jobs/module07/J07P01_TRACKS.jcl) | `J07P01` | 23 | After a successful host run, READTRK SYSUT2 contains the three visible records in expected-tracks-text.txt. Use any available allocation or release message to assess capacity separately. |
| J07AVG | [J07P02_AVGREC.jcl](../../jobs/module07/J07P02_AVGREC.jcl) | `J07P02` | 23 | After a successful run, READAVG SYSUT2 contains three visible records. With SMS active and the DD space request in effect, primary and secondary each represent an estimate of 1,024 80-byte records. |
| J07DIR | [J07C01_DIRECTORY.jcl](../../jobs/module07/J07C01_DIRECTORY.jcl) | `J07C01` | 27 | After a successful host run, READPLAN SYSUT2 contains the four PLAN documentation records in expected-directory-text.txt. The source requests one 256-byte PDS directory block in addition to the member-area estimate. |

Expected text is supplied for comparison; it is not captured JES output. No target execution, job ID or utility log is fabricated. Compare the job-specific record contract and allow for documented fixed-record padding and spool presentation. Keep actual system diagnostics separate from application text.

## Prepare your practice copies

1. Use your installation’s approved training job card and library. ACCT and other marked values are literal placeholders; replace them according to site rules.
2. Transfer ASCII source using the appropriate target text conversion and record handling. Keep columns, straight quotes and source boundaries intact.
3. Use the short member names in the table. A downloaded filename and the job name inside it are different identities.
4. Preserve the original examples. Make the intended changes in separate training copies.
5. Use a z/OS training system where you can submit jobs and allocate small temporary DASD data sets.
6. Replace ACCT and set the site-approved job name, accounting fields and message class. Confirm SYSDA is an approved disk group or use the approved alternative.
7. Confirm SMS is active and the selected data class permits the coded request for J07P02. Confirm local storage policy permits a temporary PDS for J07C01.
8. Transfer the JCL as text with host translation and record boundaries. Preserve leading spaces, use no tabs or BOM and keep source within column 71.

## Submit and inspect

1. Submit J07P01_TRACKS.jcl after site preparation. Inspect MAKETRK and READTRK, then compare READTRK SYSUT2 with the three expected rows.
2. Submit J07P02_AVGREC.jcl on the confirmed SMS system. Inspect MAKEAVG allocation and READAVG SYSUT2, then compare the three expected rows.
3. Submit J07C01_DIRECTORY.jcl where a scratch PDS is permitted. Review MAKELIB diagnostics and compare READPLAN SYSUT2 with the four expected PLAN records.
4. Record each actual job ID, the producer and reader step results, the relevant allocation and utility messages, and your payload comparison. Include effective space and release figures when the host exposes them.

### J07P01: Write and read track-allocated scratch data

Use a small primary and secondary track request, request RLSE, and verify three FB80 records in a separate copy step.

After a successful host run, READTRK SYSUT2 contains the three visible records in expected-tracks-text.txt. Use any available allocation or release message to assess capacity separately.

[Expected text](expected-tracks-text.txt).

**Before running**

- Use a z/OS training system where you can submit jobs and allocate small temporary DASD data sets.
- Replace ACCT and set the site-approved job name, accounting fields and message class. Confirm SYSDA is an approved disk group or use the approved alternative.
- Confirm SMS is active and the selected data class permits the coded request for J07P02. Confirm local storage policy permits a temporary PDS for J07C01.
- Transfer the JCL as text with host translation and record boundaries. Preserve leading spaces, use no tabs or BOM and keep source within column 71.

**Inspect**

- Inspect the real job listing and the producer and reader step results. Compare READTRK SYSUT2 with the supplied visible text.
- Report any actual allocation or release message separately from payload readback. The three records alone cannot establish the retained track count.

### J07P02: Use AVGREC to size temporary FB80 work

Ask for capacity in thousands of average 80-byte records with SMS active, then verify the three records actually produced.

After a successful run, READAVG SYSUT2 contains three visible records. With SMS active and the DD space request in effect, primary and secondary each represent an estimate of 1,024 80-byte records.

[Expected text](expected-avgrec-text.txt).

**Before running**

- Use a z/OS training system where you can submit jobs and allocate small temporary DASD data sets.
- Replace ACCT and set the site-approved job name, accounting fields and message class. Confirm SYSDA is an approved disk group or use the approved alternative.
- Confirm SMS is active and the selected data class permits the coded request for J07P02. Confirm local storage policy permits a temporary PDS for J07C01.
- Transfer the JCL as text with host translation and record boundaries. Preserve leading spaces, use no tabs or BOM and keep source within column 71.

**Inspect**

- Verify SMS is active and distinguish the coded estimate from effective allocation and observed record count.
- Inspect MAKEAVG and READAVG results and compare READAVG SYSUT2 against expected-avgrec-text.txt.

### J07C01: Size a scratch PDS and verify its PLAN member

Use an average-block space request with one directory block, write a single PLAN member with IEBGENER controls, and verify its staging notes in a second step.

After a successful host run, READPLAN SYSUT2 contains the four PLAN documentation records in expected-directory-text.txt. The source requests one 256-byte PDS directory block in addition to the member-area estimate.

[Expected text](expected-directory-text.txt).

**Before running**

- Use a z/OS training system where you can submit jobs and allocate small temporary DASD data sets.
- Replace ACCT and set the site-approved job name, accounting fields and message class. Confirm SYSDA is an approved disk group or use the approved alternative.
- Confirm SMS is active and the selected data class permits the coded request for J07P02. Confirm local storage policy permits a temporary PDS for J07C01.
- Transfer the JCL as text with host translation and record boundaries. Preserve leading spaces, use no tabs or BOM and keep source within column 71.

**Inspect**

- Check the effective library type and utility messages before interpreting the directory request. Compare READPLAN SYSUT2 with the four supplied PLAN records.
- Treat PLAN as a design record for the later capstone. This utility job reads and writes documentation.

## Notes and limits

- Expected files show visible FB80 text with trailing blanks omitted. They are hand-authored comparison text.
- The IF condition checks the producer return code before its reader runs. If the condition skips the reader, review the producer result and account for the missing readback.
- All examples use data sets temporary to the job. A complete resubmission recreates them from in-stream source.
- Diagnose sample x37 messages on paper. The runnable jobs use small scratch requests and ordinary successful reads and writes.
- The examples were source-checked and require a z/OS training host for allocation, utility and spool evidence.
- Exact device capacity, effective classes and emitted messages depend on the installation. The worksheet track count uses a stated hypothetical packing factor.
- The scope is small non-VSAM DASD scratch work. Specialized allocation, production storage administration and format conversion require their own procedures.

## Practice

Complete [the fourteen exercises](practice-exercises.md) and compare your explanation with their self-checks. Use the [run worksheet](run-evidence-template.md) for actual target evidence. Keep it marked Not run until execution occurs.

## Banking connection

The Module 17 plan pairs the COBOL Module 15 record layouts with measured input counts, host record contracts, independently sized stage outputs and an explicit verification step before publication. J07C01 stores that plan in a temporary PLAN member for readback.

[Read the Module 17 connection plan](../capstone-bridge.md).

## Technical references

- [IBM: SPACE parameter](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=294) — Purpose of SPACE for new direct access data sets.
- [IBM: System assignment of space](https://www.ibm.com/docs/en/zos/3.1.0?topic=definition-system-assignment-space) — Track and block units, primary and secondary quantities, directory space and RLSE.
- [IBM: Requesting system-assigned space](https://www.ibm.com/docs/en/zos/3.2.0?topic=space-requesting-system-assigned) — Whole-track allocation and block and record requests.
- [IBM: Primary and secondary space allocation](https://www.ibm.com/docs/en/zos/3.2.0?topic=asdav-primary-secondary-space-allocation-without-guaranteed-space-attribute) — Extent behavior for conventional data sets and common formats.
- [IBM: Attributes for space constraints](https://www.ibm.com/docs/en/zos/3.2.0?topic=attributes-specifying-handle-space-constraints-during-allocation) — Extent and volume limits and SMS relief options.
- [IBM: Allocating PDS space with SPACE and AVGREC](https://www.ibm.com/docs/en/zos/3.2.0?topic=pds-allocating-space-space-avgrec) — Fixed directory in the first extent and growth of the member area.
- [IBM: AVGREC parameter](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=152) — SMS requirement and the record-count multipliers.
- [IBM: Copying from tape](https://www.ibm.com/docs/en/zos/3.2.0?topic=set-copying-from-tape) — AVGREC applies with active SMS regardless of whether SMS manages the individual data set.
- [IBM: Releasing space](https://www.ibm.com/docs/en/zos/3.1.0?topic=set-releasing-space) — Partial release boundaries and management class interaction.
- [IBM: Sharing non-VSAM data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=files-sharing-non-vsam-data-sets) — Sharing and conditions relevant to partial release.
- [IBM: Positional and frequently used DD parameters](https://www.ibm.com/docs/en/zos-basic-skills?topic=do-jcl-dd-statements-positional-frequently-used-parameters) — Device group and volume selection on the DD.
- [IBM: VOLUME subparameter definition](https://www.ibm.com/docs/en/zos/3.1.0?topic=vp-subparameter-definition) — SMS-managed DASD and the Guaranteed Space exception.
- [IBM: Allocating system-managed data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=jcl-allocating-system-managed-data-sets) — SMS defaults, classes and DASD allocation.
- [IBM: Using Automatic Class Selection routines](https://www.ibm.com/docs/en/zos/3.2.0?topic=sms-using-automatic-class-selection-routines) — Site-specific class and storage group assignment.
- [IBM: Using the Storage Management Subsystem](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-using-storage-management-subsystem) — Purpose of each SMS class and its role in storage policy.
- [IBM: Defining data classes to simplify data set allocations](https://www.ibm.com/docs/en/zos/3.1.0?topic=users-defining-data-classes-simplify-data-set-allocations) — Allocation overrides and data class precedence.
- [IBM: SPACE overrides](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=300) — Explicit SPACE, class AVGREC and OVERRIDE SPACE exception.
- [IBM: DATACLAS parameter](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=171) — Data class precedence and models inherited through LIKE or REFDD.
- [IBM: DSNTYPE parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=statement-dsntype-parameter) — Allocation types and data class overrides.
- [IBM: Block size](https://www.ibm.com/docs/en/zos/3.2.0?topic=options-block-size-blksize) — Maximum block length and fixed record blocking.
- [IBM: System-determined block size](https://www.ibm.com/docs/en/zos/3.1.0?topic=blksize-system-determined-block-size) — Conditions for deriving a block size at allocation or OPEN.
- [IBM: IEC030I](https://www.ibm.com/docs/en/zos/3.1.0?topic=messages-iec030i) — B37 reason values and end-of-volume cases.
- [IBM: IEC031I](https://www.ibm.com/docs/en/zos/3.1.0?topic=messages-iec031i) — D37-04 and the missing secondary allocation case.
- [IBM: IEC032I](https://www.ibm.com/docs/en/zos/3.2.0?topic=messages-iec032i) — E37 reason values, including exhausted volumes and continuation errors.
- [IBM: CRRZI0277E and CRRZI0282E](https://www.ibm.com/docs/en/developer-for-zos/17.0.x?topic=client-crrzi0277e-crrzi0282e) — Extent exhaustion as a cause of E37-04.
- [IBM: Relational-expression keywords](https://www.ibm.com/docs/en/zos/3.2.0?topic=field-relational-expression-keywords) — Step-qualified RC expression for the reader gate.
- [IBM: IEBGENER creation of a partitioned data set](https://www.ibm.com/docs/en/zos/3.1.0?topic=ie-example-2-create-partitioned-data-set-from-sequential-input) — Creation of a named member using separate data and utility control streams.
- [IBM: Disposition of temporary data sets](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=206) — Job scope and disposition of temporary data sets.
- [IBM: Temporary data sets](https://www.ibm.com/docs/en/zos/3.1.0?topic=set-temporary-data-sets) — Temporary DSN syntax, job scope and allocation behavior.
