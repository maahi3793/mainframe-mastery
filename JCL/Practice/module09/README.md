# JCL Module 09: Generation Data Groups

Open the [lesson](../../modules/module-09-gdg.html). This module has two topic jobs and one cumulative job, full source explanations and fourteen practice exercises. Interview questions remain in Module 18.

## Jobs and expected behavior

| Job | Download | Suggested member | Source records | Expected behavior |
| --- | --- | --- | ---: | --- |
| J09JOB | [J09P01_JOBBIAS.jcl](../../jobs/module09/J09P01_JOBBIAS.jcl) | `J09P01` | 31 | DEFINE, WRITE and SHOW should complete with code 0 on an accepted run. SHOW SYSUT2 contains the three rows in the supplied expected file. Use the disk messages and a separate post-job LISTCAT to establish the actual full generation DSN. |
| J09STEP | [J09P02_STEPBIAS.jcl](../../jobs/module09/J09P02_STEPBIAS.jcl) | `J09P02` | 44 | DEFINE, FIRST, SECOND and SHOW should complete with code 0 on an accepted run. SHOW SYSUT2 prints the two DAY TWO records followed by the two DAY ONE records, in the supplied order. The catalog should list two active generations after completion. |
| J09BANK | [J09C01_ARCHIVE.jcl](../../jobs/module09/J09C01_ARCHIVE.jcl) | `J09C01` | 43 | DEFINE, PREP, ARCHIVE and REVIEW should complete with code 0 on an accepted run. REVIEW SYSUT2 lists six manifest records in source order. PREP's temporary data is released; the eligible cataloged archive can be identified independently after the job. The manifest describes the COBOL banking fixture and contains no executed banking results. |

Expected text is supplied for comparison; it is not captured JES output. No target execution, job ID or utility log is fabricated. Compare the job-specific record contract and allow for documented fixed-record padding and spool presentation. Keep actual system diagnostics separate from application text.

## Prepare your practice copies

1. Use your installation’s approved training job card and library. ACCT and other marked values are literal placeholders; replace them according to site rules.
2. Transfer ASCII source using the appropriate target text conversion and record handling. Keep columns, straight quotes and source boundaries intact.
3. Use the short member names in the table. A downloaded filename and the job name inside it are different identities.
4. Preserve the original examples. Make the intended changes in separate training copies.
5. Use an authorized z/OS training environment and choose a fresh private base name for each job submission. Substitute it consistently in IDCAMS NAME and every affected DD.
6. Verify the exact scratch name and its catalog alias, the site's approved accounting and spool class, the disk allocation requirements and availability of IDCAMS and IEBGENER.
7. Transfer with the site's approved code page and preserve fixed record boundaries, including IDCAMS continuation hyphens and in-stream delimiters. Keep source at most 71 columns.
8. Review which output will persist for separate post-job read-only inspection and record the cleanup responsibility for the lab-created base and generations.

## Submit and inspect

1. Submit J09P01_JOBBIAS.jcl on its fresh base. Check DEFINE, WRITE and SHOW, compare the three rows of SHOW SYSUT2, and record the absolute GDS.
2. Submit J09P02_STEPBIAS.jcl on a different fresh base. Record both absolute writer identities and compare four SHOW rows in current-then-prior order.
3. Submit J09C01_ARCHIVE.jcl on a third fresh base. Trace the temporary handoff, compare the six REVIEW rows, and identify its archived manifest.
4. After each job, inspect only its exact base and GDS entries using a site-approved read-only catalog inquiry. Record job ID, step results, observed allocation names, catalog states and actual SYSUT2 observations.

### J09P01: Create and reread a generation with job-level bias

Define a fresh catalog base, create its first generation and read that same relative request in a later step with GDGBIAS=JOB.

DEFINE, WRITE and SHOW should complete with code 0 on an accepted run. SHOW SYSUT2 contains the three rows in the supplied expected file. Use the disk messages and a separate post-job LISTCAT to establish the actual full generation DSN.

[Expected text](expected-jobbias-text.txt).

**Before running**

- Replace COURSE consistently in this member with the approved, private training qualifier. Use a fresh literal base for every submission. Verify its absence and exclusive lab ownership before defining it.
- Confirm the JOB accounting and output class, use the site's approved disk UNIT and verify IDCAMS and IEBGENER availability.

**Inspect**

- Record the DEFINE result before looking for WRITE or SHOW. The named input and output resolve to the same generation within this job's mapping.
- After completion use a separate read-only LISTCAT ENTRIES for the exact base and compare the listed active DSN with the allocation messages. The comparison fixture contains data copied by SHOW, without spool headers or trailing blank padding.

### J09P02: Compare current and previous snapshots with step-level bias

Create two cataloged generations in separate steps. Give each writer a fresh +1 request under GDGBIAS=STEP, then concatenate current and previous into one ordered readback.

DEFINE, FIRST, SECOND and SHOW should complete with code 0 on an accepted run. SHOW SYSUT2 prints the two DAY TWO records followed by the two DAY ONE records, in the supplied order. The catalog should list two active generations after completion.

[Expected text](expected-stepbias-text.txt).

**Before running**

- Replace COURSE in the IDCAMS NAME and all four generation DDs. Use a fresh private STEPBASE with no other writers, regardless of whether you have run J09P01.
- Choose an authorized JOB card and disk allocation, then confirm support for GDGBIAS=STEP and that the two sequential copies will have matching FB80 attributes.

**Inspect**

- Trace the full DSN used in FIRST and SECOND. Both output DDs ask for +1, but each step resolves the branch against its own current history.
- SHOW is a named SYSUT1 followed by an unnamed DD. Compare the four rows only in SHOW SYSUT2. Confirm that the first logical source was (0) and the second (-1).

### J09C01: Version a banking review manifest

Prepare a temporary FB80 manifest, archive it in a private GDG and confirm that the archived rows are identical. Use the catalog identity as part of a replay worksheet.

DEFINE, PREP, ARCHIVE and REVIEW should complete with code 0 on an accepted run. REVIEW SYSUT2 lists six manifest records in source order. PREP's temporary data is released; the eligible cataloged archive can be identified independently after the job. The manifest describes the COBOL banking fixture and contains no executed banking results.

[Expected text](expected-archive-text.txt).

**Before running**

- Use a newly named private BANKBASE. Replace COURSE in the DEFINE control data and both relative DDs. Keep BANKBASE separate from any proposal or ledger data sets.
- Check the site JOB fields, IEBGENER/IDCAMS and DASD UNIT. Keep the in-stream payload as plain training text and transfer with approved encoding.

**Inspect**

- Follow PREP's temporary NEW/PASS allocation to ARCHIVE's OLD/DELETE read and track the new generation separately. Record writer and reader results together with the archive's full DSN.
- Compare REVIEW SYSUT2 with the six visible text rows. Keep those expected documentation records separate from a future reconciliation record, the real banking program's result and any release authorization.

## Notes and limits

- The supplied comparison files contain source-derived visible records. Catalog listings are separate observations and vary by target.
- Normal return codes, allocation, active catalog status and output acceptance are independent facts. Record the evidence for each before using that generation in another job.
- Any authorized cleanup applies only to the verified objects made by the lab and follows the site's retained-data procedure. Each rerun uses a fresh private base.
- The jobs use non-VSAM sequential disk generations. Tape, mixed organization, installation retention policy and individual restart modes have additional behavior.
- The lessons assume isolated fresh training bases. They do not trigger retention roll-off or supply a captured host run.
- The banking job archives descriptive text from the local training contract. The proposed Module 17 adaptation and release controls are separate.

## Practice

Complete [the fourteen exercises](practice-exercises.md) and compare your explanation with their self-checks. Use the [run worksheet](run-evidence-template.md) for actual target evidence. Keep it marked Not run until execution occurs.

## Banking connection

J09C01 versions a six-record training manifest and confirms it can be reread as one recorded object. COBOL Module 15 defines the two original banking inputs and the code-4 held proposal. JCL Module 17 will need an exact pair of input identities, the target program build, independently verified proposal and reconciliation evidence, and a separate release decision.

[Read the Module 17 connection plan](../capstone-bridge.md).

## Technical references

- [IBM — What is a generation data group?](https://www.ibm.com/docs/en/zos-basic-skills?topic=vtoc-what-is-generation-data-group) — Base, individual generations and the purpose of relative names.
- [IBM — Data set and UNIX file naming conventions](https://www.ibm.com/docs/en/zos/3.1.0?topic=pages-zos-data-set-unix-file-naming-conventions) — Qualifier syntax and the length and range limits for relative requests.
- [IBM — z/OS system programming guide, generation and version numbers](https://www.redbooks.ibm.com/redbooks/pdfs/sg246983.pdf#page=61) — Absolute format, generation numbers and version numbers.
- [IBM — DEFINE GENERATIONDATAGROUP required parameters](https://www.ibm.com/docs/en/SSLTBW_2.4.0/pdf/idai200_v2r4.pdf#page=211) — Command syntax, NAME, LIMIT and eligibility of non-VSAM data.
- [IBM — DEFINE GENERATIONDATAGROUP optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dgp-optional-parameters) — Roll-off, SMS and non-SMS NOSCRATCH, expiration, order and defaults.
- [IBM — GDGBIAS parameter](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=450) — JOB-level and step-level reference mapping.
- [IBM — MVS JCL User's Guide, creating an SMS-managed generation](https://www.ibm.com/docs/en/SSLTBW_2.4.0/pdf/ieab500_v2r4.pdf#page=256) — Creation parameters, same-job reuse with JOB bias and the catalog update with STEP bias.
- [IBM — Creating a non-SMS-managed generation data set](https://www.ibm.com/docs/en/zos/2.5.0?topic=sets-creating-non-sms-managed-generation-data-set) — Allocation fields and the same-job readback rules for both bias settings.
- [IBM — MVS JCL User's Guide, generation data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=guide-generation-data-sets) — The mapping point and concurrent job considerations.
- [IBM — Retrieving a generation data set](https://www.ibm.com/docs/en/zos/3.1.0?topic=sets-retrieving-generation-data-set) — Relative input, full generation identity and deferred roll-in access.
- [IBM — Rolling In a Generation Data Set](https://www.ibm.com/docs/en/zos/2.5.0?topic=generation-rolling-in-data-set) — SMS deferred roll-in and active history.
- [IBM — MVS JCL User's Guide, retrieving all generation data sets](https://www.ibm.com/docs/en/SSLTBW_2.4.0/pdf/ieab500_v2r4.pdf#page=260) — GDG ALL, like formats and selection of concatenation order.
- [IBM — List GDG catalog entries](https://www.ibm.com/docs/en/SSLTBW_2.4.0/pdf/idai200_v2r4.pdf#page=319) — Separately inspecting the base and generation entries with LISTCAT.
- [IBM — Deferred step restart requirements](https://www.ibm.com/docs/en/zos/2.5.0?topic=restart-jcl-requirements-restrictions-deferred-step) — Revised relative mapping after restart and prerequisites from earlier steps.
- [IBM — IEF286I allocation message](https://www.ibm.com/docs/en/zos/3.1.0?topic=messages-ief286i) — Distinguishing invalid relative requests, duplicate allocations and deferred roll-in.
- [IBM — IEBGENER utility](https://www.ibm.com/docs/en/zos-basic-skills?topic=utilities-iebgener-utility-generate-copy-sequential-data-set) — Utility copy and standard DD paths.
- [IBM — MVS JCL Reference, normal termination disposition subparameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=definition-normal-termination-disposition-subparameter) — CATLG and the distinction between normal disposition and data acceptance.
- [IBM — MVS JCL Reference, ABDISPCC parameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=statement-abdispcc-parameter) — Explicit selection of abnormal disposition based on normal step completion code.
- [IBM — DEFINE GENERATIONDATAGROUP](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-define-generationdatagroup) — Cataloging the GDG base and specifying retention attributes.
