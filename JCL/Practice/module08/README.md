# JCL Module 08: Passing Data Between Steps

Open the [lesson](../../modules/module-08-passing-data.html). This module has two topic jobs and one cumulative job, full source explanations and fourteen practice exercises. Interview questions remain in Module 18.

## Jobs and expected behavior

| Job | Download | Suggested member | Source records | Expected behavior |
| --- | --- | --- | ---: | --- |
| J08PASS | [J08P01_PASS.jcl](../../jobs/module08/J08P01_PASS.jcl) | `J08P01` | 22 | After an accepted target run with both utility copies successful, SHOW SYSUT2 contains three visible rows in original order. Each disk payload record is 80 bytes. The supplied comparison file presents visible text without padding. |
| J08CONC | [J08P02_CONCAT.jcl](../../jobs/module08/J08P02_CONCAT.jcl) | `J08P02` | 33 | After an accepted target run with HEAD, BODY and SHOW successful, SHOW SYSUT2 holds both packet rows followed by the detail rows 002, 001 and 003. The five-row oracle preserves the detail rows in their supplied order. |
| J08BANK | [J08C01_BANKSTAGE.jcl](../../jobs/module08/J08C01_BANKSTAGE.jcl) | `J08C01` | 35 | After an accepted target run with all three utility copies successful, REVIEW SYSUT2 displays six planning rows in their original order. The RC 4 sentence describes the COBOL Module 15 fixture's application policy. The running programs here are IEBGENER invocations. |

Expected text is supplied for comparison; it is not captured JES output. No target execution, job ID or utility log is fabricated. Compare the job-specific record contract and allow for documented fixed-record padding and spool presentation. Keep actual system diagnostics separate from application text.

## Prepare your practice copies

1. Use your installation’s approved training job card and library. ACCT and other marked values are literal placeholders; replace them according to site rules.
2. Transfer ASCII source using the appropriate target text conversion and record handling. Keep columns, straight quotes and source boundaries intact.
3. Use the short member names in the table. A downloaded filename and the job name inside it are different identities.
4. Preserve the original examples. Make the intended changes in separate training copies.
5. Use an authorized z/OS training environment. These jobs have been reviewed as source and require target execution for host evidence.
6. Replace the ACCT accounting placeholder, confirm site JOB fields and MSGCLASS=H, and confirm an accepted disk UNIT in place of SYSDA where required.
7. Transfer text with the site's approved code-page translation and record boundaries. Keep source at most 71 columns and use neither tabs nor BOM.
8. Keep writes and deletes confined to these && work names. Review each output's attributes and each consumer's gate before submission.

## Submit and inspect

1. Submit J08P01_PASS.jcl. Inspect MAKE and SHOW, and compare SHOW SYSUT2 with the three expected rows.
2. Submit J08P02_CONCAT.jcl. Inspect HEAD, BODY and SHOW, compare its five rows in order, and explain which DD controls that order.
3. Submit J08C01_BANKSTAGE.jcl. Trace PREP, STAGE and REVIEW and compare the six manifest rows in REVIEW SYSUT2.
4. Capture the job ID, actual step results, relevant diagnostics and SYSUT2 observations. Record any skipped step or site alteration and its effect on the comparison.

### J08P01: Pass a temporary file by name

Create a sequential FB80 data set, pass it under its temporary name, gate the read on the producer's return code and request cleanup after receipt.

After an accepted target run with both utility copies successful, SHOW SYSUT2 contains three visible rows in original order. Each disk payload record is 80 bytes. The supplied comparison file presents visible text without padding.

[Expected text](expected-pass-text.txt).

**Before running**

- Use an authorized z/OS training system. The supplied comparison is source-derived.
- Set site JOB fields in place of the ACCT placeholder and confirm MSGCLASS=H and the requested SYSDA disk unit.
- Transfer the member as text with correct translation and record boundaries. Keep source at most 71 columns, with neither tabs nor BOM.

**Inspect**

- Locate the producer outcome, the consumer outcome and the allocation and cleanup messages when available.
- Compare SHOW SYSUT2 with the expected three visible rows. Use SYSPRINT for utility messages. The show step supplies the readback while the temporary file is still in the job.

### J08P02: Read two inputs as one ordered stream

Create two compatible temporary FB80 files, then present them through a named and an adjacent unnamed DD under the consumer's single input name.

After an accepted target run with HEAD, BODY and SHOW successful, SHOW SYSUT2 holds both packet rows followed by the detail rows 002, 001 and 003. The five-row oracle preserves the detail rows in their supplied order.

[Expected text](expected-concat-text.txt).

**Before running**

- Use an authorized z/OS training system and site-approved JOB fields and SYSDA equivalent.
- Keep the unnamed second DD immediately after the named SYSUT1, including the DD operation.
- Transfer text with correct host translation and record boundaries. Keep both temporary components PS, FB, LRECL=80 and BLKSIZE=800 for the base run.

**Inspect**

- Compare one logical output to the ordered five-row oracle and record which DD supplied each part.
- Capture HEAD, BODY and SHOW outcomes and any available allocation or cleanup messages. If SHOW is bypassed, record the skip and the absence of that step's SYSUT2.

### J08C01: Prepare, stage and review a bank handoff manifest

Practice a three-step guarded chain using real temporary files, a DSN backward reference for each receipt and a DCB backward reference for a distinct staged output.

After an accepted target run with all three utility copies successful, REVIEW SYSUT2 displays six planning rows in their original order. The RC 4 sentence describes the COBOL Module 15 fixture's application policy. The running programs here are IEBGENER invocations.

[Expected text](expected-bankstage-text.txt).

**Before running**

- Use an authorized z/OS training system. Replace the literal ACCT value and apply the approved JOB and disk-unit settings.
- Keep PREP's DCB explicit because STAGE references those parameters. Keep the two output DSNs distinct and temporary.
- Transfer the job as text and confirm its record boundaries, nested IF blocks and backward-reference spelling.

**Inspect**

- Label PREP's and STAGE's allocations separately and record the three observed outcomes and final six visible rows.
- Treat the fixture counts and code-4 sentence as printed plan text. The job invokes three utility copies and supplies only the manifest records as input.

## Notes and limits

- The expected text is written from the source payload. Treat host spool records and observed step outcomes as separate evidence.
- For a supported run, compare visible records after accounting for display of trailing blanks. Use record attributes or byte-level observation to establish the actual FB layout.
- The labs consume all normal-path temporary inputs within the submitting job. A later ISPF browse does not serve as their readback method.
- The examples cover ordinary non-VSAM sequential disk work with IEBGENER. Partitioned concatenation, tape and unlike concatenation have additional rules.
- JES rules, SMS allocation, utility substitution and spool retention depend on the training site. No target run is supplied.
- J08C01 copies a training manifest. A separate target build and application adapter are required for the planned banking execution in Module 17.

## Practice

Complete [the fourteen exercises](practice-exercises.md) and compare your explanation with their self-checks. Use the [run worksheet](run-evidence-template.md) for actual target evidence. Keep it marked Not run until execution occurs.

## Banking connection

J08C01 demonstrates temporary handoffs and guarded readback through three utility steps using planning records. COBOL Module 15 supplies the account and transaction rules and its deliberate code-4 held-proposal sample. The Module 17 plan binds a suitable target build to the exact originals, stages proposal outputs, preserves reconciliation evidence and controls release.

[Read the Module 17 connection plan](../capstone-bridge.md).

## Technical references

- [IBM — Temporary data sets](https://www.ibm.com/docs/en/zos/3.1.0?topic=set-temporary-data-sets) — Generated names, same-job reuse, and job-end deletion.
- [IBM — Data set name for temporary data set](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=213) — Temporary name syntax and the system-generated qualified name.
- [IBM — Passing a data set](https://www.ibm.com/docs/SSLTBW_3.2.0/pdf/ieab500_v3r2.pdf#page=195) — Receiving a temporary handoff and handling the final disposition.
- [IBM — MVS JCL Reference, temporary data set disposition](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=206) — Disposition processing examples for temporary data, including ignored third subparameter.
- [IBM — Relationship of UNIT and VOLUME parameters](https://www.ibm.com/docs/en/zos/3.1.0?topic=ibdva-relationship-unit-volume-parameters-non-sms-managed-data-sets) — Receiving passed data sets without new unit and volume requests.
- [IBM — Normal termination disposition subparameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=definition-normal-termination-disposition-subparameter) — The DD normal disposition values including PASS and CATLG.
- [IBM — Types of data sets](https://www.ibm.com/docs/en/zos-basic-skills?topic=set-types-data-sets) — Temporary and permanent resources and catalog-based lookup.
- [IBM — Disposition processing of unreceived passed data sets](https://www.ibm.com/docs/en/zos/3.1.0?topic=set-disposition-processing-unreceived-passed-data-sets) — The implications of passing cataloged output and then skipping its consumer.
- [IBM — Concatenating data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=jcl-concatenating-data-sets) — DD order and record compatibility.
- [IBM — Concatenated data sets](https://www.ibm.com/docs/en/zos/3.1.0?topic=sets-concatenated-data) — The common DCB and access-method considerations for differing characteristics.
- [IBM — Block sizes for concatenated data sets](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=138) — When block size affects placement or the first DD's coded BLKSIZE value.
- [IBM — IEBGENER utility](https://www.ibm.com/docs/en/zos-basic-skills?topic=utilities-iebgener-utility-generate-copy-sequential-data-set) — Sequential copying and the utility's input and output DD roles.
- [IBM — IEBGENER SYSUT1 DD statement](https://www.ibm.com/docs/en/zos/3.2.0?topic=statements-sysut1-dd-statement) — The utility's specific sequential concatenation restrictions.
- [IBM — Completing the data control block](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-completing-data-control-block) — The OPEN process and where the program obtains effective attributes.
- [IBM — Data set name copied from earlier DD statement](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=215) — The DSNAME cross-step reference.
- [IBM — DCB subparameter definition](https://www.ibm.com/docs/en/zos/3.1.0?topic=dp-subparameter-definition-1) — The DCB cross-step reference and its restrictions.
- [IBM — Using IF/THEN/ELSE/ENDIF](https://www.ibm.com/docs/en/zos/3.1.0?topic=steps-using-ifthenelseendif-statement-construct) — Gating the consumer steps on producer outcomes.
- [IBM — Relational-expression keywords](https://www.ibm.com/docs/en/zos/3.2.0?topic=field-relational-expression-keywords) — Qualified RC expressions and system conditions that prevent clause execution.
- [IBM — Considerations for restarted jobs](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=415) — References and passed-data requirements at a deferred restart boundary.
