# JCL Module 01 practice: Introduction to JCL

The lesson introduces jobs, steps, programs, DD statements and the path from submission to output. It has two topic jobs and one cumulative job. Interview preparation is reserved for JCL Module 18.

## Files and expected behavior

| Job | Download | Suggested z/OS member | What it teaches | Expected result when accepted and executed |
| --- | --- | --- | --- | --- |
| J01FIRST | [J01P01_FIRST.jcl](../../jobs/module01/J01P01_FIRST.jcl) | `J01P01` | A JOB starts the job; an EXEC selects a program | FIRST runs IEFBR14 and returns zero; no application text is produced |
| J01COPY | [J01P02_COPY.jcl](../../jobs/module01/J01P02_COPY.jcl) | `J01P02` | IEBGENER's input, output, messages and control DDs | COPYTXT copies three supplied text records to SYSUT2 |
| J01BANK | [J01C01_BANKBRIEF.jcl](../../jobs/module01/J01C01_BANKBRIEF.jcl) | `J01C01` | Two steps under one JOB and DDs belonging to the current step | FIRST returns zero; BRIEF copies five supplied banking-brief records to SYSUT2 |

The `expected-*-text.txt` files contain **expected visible text**, not captured mainframe output. These jobs have not been submitted to JES or executed on z/OS in this workspace. No job IDs, elapsed times, utility messages or completion logs have been fabricated. The local checks validate source structure, line coverage and expected-text consistency; they do not certify JCL conversion, allocation, execution or installation authorization.

For the copy jobs, compare these files to the copied records in the relevant step's **SYSUT2** spool data set. Viewer headings, page formatting and trailing record padding may differ. Read IEBGENER's **SYSPRINT** for utility diagnostics, and the job's system messages for execution evidence. A copied success sentence is still only input text; it cannot establish that some other business process succeeded.

## Prepare an installation-specific copy

1. Use your authorized training z/OS environment and its prescribed job-card template. `ACCT` is a literal accounting-information placeholder, not a working account and not a JCL symbolic parameter. Replace it with the value and syntax your installation requires; also apply required job-name, programmer-name, CLASS, MSGCLASS, NOTIFY and other local rules. The provided names are examples and may need your user-ID prefix.
2. Transfer or paste the sources into an appropriate JCL library member with normal text/code-page conversion. These local files are ASCII-compatible text. Do not submit their PC bytes as though they were already the required mainframe character encoding. Follow the site's transfer procedure; do not copy file-system newline bytes into the logical records.
3. Keep `//` in columns 1–2 of JCL statements, `//*` in columns 1–3 of comments, and `/*` in columns 1–2 of each input delimiter. The supplied lines stay within column 72; use an editor without tabs, smart quotes or a byte-order mark. A common training library is a PDS/PDSE with fixed 80-byte members, but use the data-set attributes required at your site.
4. Retain the original jobs, and edit your own practice copies. No examples allocate, catalog, overwrite or delete named bank data sets; the copy jobs produce system output on spool.

`MSGLEVEL=(1,1)` requests a detailed JCL listing and allocation/termination messages. The omitted CLASS and MSGCLASS use installation defaults unless your job card supplies them. `SYSOUT=*` takes the job's message output class; it does not mean “write to my terminal.” Choose an authorized output class if the default is held or routed somewhere unsuitable for the lab.

## Submit and inspect one job at a time

1. Open a single job member in ISPF Edit and use `SUBMIT` if that is your site's normal process. Alternatively, use TSO/E `SUBMIT 'YOURID.JCL(J01P01)'` after replacing the example data-set and member names. The local `.jcl` filename may exceed the usual eight-character library-member name, so choose a valid short member name when transferring.
2. Record the actual job name and JES job ID reported by the system. Submission means the work entered JES; it does not prove that any program ran.
3. Open SDSF, or the site's approved spool viewer, and locate your job by its actual identity. Use the relevant status, active or output view available at your installation. A held, waiting or purged job needs a different explanation from an executed job with an error.
4. Examine the submitted/resolved JCL, job log and allocation/execution messages. Common JES2 spool names are JESJCL, JESMSGLG and JESYSMSG; views and naming can vary. Distinguish a conversion/JCL error from an allocation failure and from an executed program's completion result.
5. For J01FIRST, confirm that FIRST executed and returned zero. There is no SYSUT2 or application “hello” text to look for.
6. For J01COPY, inspect COPYTXT's SYSPRINT and SYSUT2. Confirm three copied records against [expected-copy-text.txt](expected-copy-text.txt).
7. For J01BANK, confirm both steps separately, then compare BRIEF's five copied records against [expected-bankbrief-text.txt](expected-bankbrief-text.txt). Its DD statements belong to BRIEF because they follow that EXEC.

If your job does not run, retain the actual messages and identify the stage that failed. A correct utility name cannot compensate for a rejected job card, an unavailable utility or an output-routing rule. Do not change unrelated resource settings just to make a symptom disappear.

## Guided practice

Complete these tasks in your practice copies. They are lesson exercises, not interview questions.

1. **Annotate the first job.** Mark the job name, operation, accounting placeholder, programmer description, step name and selected program. Explain the separate job and step identities in your own notes.
2. **Trace responsibility.** Draw `J01COPY -> COPYTXT -> IEBGENER` and place SYSUT1, SYSUT2, SYSPRINT and SYSIN around the program. Check that you labelled SYSPRINT as messages, not copied text.
3. **Change the data.** Replace the three in-stream text records in J01COPY with three short records of your own. Predict the visible output before submitting, then compare it to SYSUT2.
4. **Rename only the step.** Change COPYTXT to another valid step name. Confirm that the selected program and copied data are unchanged, while the step identity in the actual spool reflects your edit.
5. **Compare the two asterisks.** Annotate the different roles of the asterisk in `DD *` and `SYSOUT=*`. Locate where each input data set ends.
6. **Inspect an empty input.** In a separate J01COPY copy, place `/*` directly after `//SYSUT1 DD *`. Predict an empty copied stream; use the actual diagnostics to verify whether the utility completed successfully in your environment.
7. **Diagnose before submission.** On paper, remove one leading slash from an EXEC, or move a `/*` delimiter to the wrong position. Explain why it no longer has the intended role, then restore the valid source. Intentionally invalid examples need not be submitted.
8. **Inspect DD ownership.** In J01BANK, draw a boundary at each EXEC and assign every DD to its step. Confirm that FIRST has no DDs and BRIEF has four.
9. **Prove the banking boundary.** Find the three-account and twelve-transaction fixtures in COBOL Module 15. Explain why BRIEF's matching text does not prove those files were present, valid or processed by this job.
10. **Keep a run record.** For each real submission, retain the actual job identity, accepted job card, each step's result, relevant diagnostics and your comparison notes. Leave the evidence marked “not run” until you have an actual mainframe run.

### Self-check notes

- Changing a job or step label changes identity, not the utility implementation. IEFBR14 returns zero when executed; it does not print the input records from another program.
- `DD *` introduces data records for a program to read. `SYSOUT=*` routes a system-output data set using the job's message class. `/*` ends the supplied input data.
- SYSIN is a program-convention DD name, not a universal name for all input. These IEBGENER examples read the copied text from SYSUT1; SYSIN is DUMMY because no utility transformation control statements are supplied.
- Job/step execution and complete application output are different pieces of evidence. A brief saying that a banking file contains twelve records is not a count performed by this JCL.

## Link to the banking capstone

[COBOL Module 15](../../../modules/module-15-integration.html) owns the local banking logic, fixture layouts, accepted/rejected transaction rules, audit and proposal outputs. Its sample master has three accounts and its transaction fixture has twelve rows. J01BANK prints those descriptive fixture counts only.

JCL Module 17 is planned to build a batch workflow around the same banking application: resource bindings, execution, outcome gates, reconciliation, publication decisions and recovery. That later work will need a compatible z/OS build and adapted data-set/DD bindings; the current GnuCOBOL executable and local filenames are not automatically runnable through these introductory jobs. The local capstone produces proposals and has explicit durability limits that the orchestration design must respect.

## Technical references

Research checked 12 December 2026. These references verify JCL and utility behavior, not an execution of the supplied templates.

- [IBM: IEFBR14](https://www.ibm.com/docs/en/zos-basic-skills?topic=utilities-iefbr14-utility-do-almost-nothing) — the utility's completion behavior and the separate work performed by system components.
- [IBM: IEBGENER](https://www.ibm.com/docs/en/zos-basic-skills?topic=utilities-iebgener-utility-generate-copy-sequential-data-set) — the utility's four DD conventions.
- [IBM: JOB parameters](https://www.ibm.com/docs/en/zos/3.1.0?topic=d-parameter-field-7) — positional parameters and installation requirements.
- [IBM: JOB statement parameters and MSGLEVEL](https://www.ibm.com/docs/en/zos-basic-skills?topic=do-jcl-job-statements-positional-frequently-used-parameters) — job-card output-listing controls.
- [IBM: JCL statement fields](https://www.ibm.com/docs/en/zos/3.1.0?topic=statements-jcl-statement-fields) — identifier, name and operation fields.
- [IBM: DD asterisk parameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=statement-parameter) — in-stream records and delimiters.
- [IBM: DD positional parameters](https://www.ibm.com/docs/en/zos-basic-skills?topic=do-jcl-dd-statements-positional-frequently-used-parameters) — DD DUMMY and in-stream input.
- [IBM: SYSOUT data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=files-sysout-data-sets) — output-class routing, including SYSOUT=*.
