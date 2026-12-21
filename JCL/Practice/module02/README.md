# JCL Module 02 practice: JCL Syntax & Coding Rules

Open the [lesson](../../modules/module-02-syntax.html) for statement fields, naming, parameter order, punctuation, continuation, comments and data delimiters. It contains two topic jobs and one cumulative job. The [14 practice exercises](practice-exercises.md) have self-checks; interview questions remain reserved for JCL Module 18.

## Files and expected behavior

| Job | Download | Suggested z/OS member | Focus | Expected result after successful execution |
| --- | --- | --- | --- | --- |
| J02FIELD | [J02P01_FIELDS.jcl](../../jobs/module02/J02P01_FIELDS.jcl) | `J02P01` | Fields, quoted metadata and a continued JOB statement | COPYTXT copies 3 supplied records to SYSUT2 |
| J02DATA | [J02P02_DATA.jcl](../../jobs/module02/J02P02_DATA.jcl) | `J02P02` | DD DATA with a custom delimiter | COPYDATA copies 3 records, including their literal `//`, `/*` and punctuation |
| J02BANK | [J02C01_BANKDOC.jcl](../../jobs/module02/J02C01_BANKDOC.jcl) | `J02C01` | Two steps, continued JOB/DD statements and control-looking input data | FIRST executes IEFBR14; BANKDOC copies a 6-record documentation packet |

The sources contain 14, 13 and 19 physical records respectively: **46 records**, all explained in the lesson. Each file has one JOB; its continued JOB records do not introduce additional jobs. The cumulative job has two EXEC statements. Each IEBGENER step has four DD statements even when a DD occupies more than one physical record.

The expected files contain **expected visible text**, not captured JES output:

- [expected-fields-text.txt](expected-fields-text.txt): COPYTXT/SYSUT2, 3 records.
- [expected-data-text.txt](expected-data-text.txt): COPYDATA/SYSUT2, 3 records.
- [expected-bankdoc-text.txt](expected-bankdoc-text.txt): BANKDOC/SYSUT2, 6 records.

Compare the copied records while allowing for viewer headings and trailing record padding. Read SYSPRINT separately for utility diagnostics, and the system/job messages for actual execution evidence. No job ID, completion log or target-system run is supplied: these templates have not been submitted to JES or executed on z/OS here.

## Prepare your practice copies

1. Use the job-card template and training library prescribed by your installation. `ACCT` is a literal placeholder for accounting information, not a JCL symbol or an authorized account. Apply the required account, programmer-name, job-name, execution-class, output-class and notification conventions. Keep your permitted card's positional meaning and continuation syntax intact.
2. Transfer the source through your approved text conversion process. The local files are ASCII-compatible text; mainframe logical records require the target encoding and record handling. A common JCL library uses fixed 80-byte records, but its actual attributes and permissions come from your site.
3. Use the short member-name mapping above. A long downloaded `.jcl` filename is not a valid eight-character member name. The job name inside the member is a separate identity.
4. Inspect columns with an editor ruler. The supplied records fit within column 71, contain no tabs or byte-order mark, and use straight apostrophes. Ordinary continuation parameter text starts in column 16 in these examples. Preserve leading columns, separator commas and the completed quoted values rather than relying on visual word wrapping.
5. Retain the original files and edit separate practice copies. The examples produce spool text and do not allocate, catalog, change or delete the named bank data sets that appear inside the documentation packet.

## Follow control mode and data mode

In J02FIELD, the JOB statement occupies two records. Its programmer-name value represents `LEARNER'S LAB`; it is metadata, not a message copied to SYSUT2. The copied text comes from SYSUT1 after `DD *` and ends at the supplied `/*` record.

J02DATA uses `DD DATA,DLM='@@'`. J02BANK splits that DD across two physical records. Read the complete logical DD before treating subsequent records as payload. Within these custom-delimited DATA streams, the leading slashes in the examples remain text. The delimiter is not copied.

The cumulative packet contains proposed `ACCTIN` and `TXNIN` DD-looking lines. They are inside SYSUT1 data, so they do not allocate those resources. FIRST's IEFBR14 returns zero when executed but does not validate the packet or the banking application. BANKDOC is an IEBGENER copy, not an invocation of the COBOL banking program or a parser for banking control cards.

## Submit and inspect

1. Open one approved training member and submit through your site's usual ISPF or TSO/E route. For example, replace the library/member in `SUBMIT 'YOURID.JCL(J02P01)'` before using it.
2. Record the actual job name and JES job ID. Find that exact run in SDSF or the site's spool viewer; submission alone is not execution evidence.
3. Inspect the processed JCL, including continuation records and the step boundaries. Confirm the current source was selected and identify any JCL or setup diagnostics before reasoning about utility output.
4. For each IEBGENER step, inspect its SYSPRINT and its own SYSUT2. Compare the appropriate expected file without replacing expected content merely to conceal a difference.
5. Record both cumulative steps separately. A copied bank-documentation sentence is not proof of a banking run, accepted input or reconciled balances.

Use the [run evidence worksheet](run-evidence-template.md). Keep it marked **Not run** when studying without a target environment. Local source/content checks cannot certify JES conversion, resource allocation, runtime behavior or installation authorization.

## Practice and self-checks

Complete the [14 exercises](practice-exercises.md) before opening their self-checks in the lesson. They cover fields, names, positional slots, apostrophes, continuation, record/statement counts, blanks, comments, DATA boundaries, delimiters, physical columns and program/DD contracts.

Intentionally damaged examples are paper or editor exercises; they need not be submitted. Change one aspect at a time, predict the result, and retain observed evidence only for actual runs. The [exercise data](exercises.json) and [line-explanation data](jobs.json) are available for your own notes.

The [banking capstone connection plan](../capstone-bridge.md) remains the route to JCL Module 17. These introductory syntax examples preserve the distinction between a document describing a planned workflow and a job that actually executes it.

## Technical reading

These references explain syntax, not an execution of the supplied jobs. The lesson and `jobs.json` provide additional topic-specific links.

- [IBM: JCL character sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=parameters-character-sets) — punctuation and apostrophes in quoted values.
- [IBM: JCL name field](https://www.ibm.com/docs/en/zos-basic-skills?topic=jcl-coding-syntax-rules-name-field) — ordinary control-name syntax.
- [IBM: JCL Reference](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=62) — physical statement records and continuation forms.
- [IBM: DLM parameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=statement-dlm-parameter) — delimiter behavior, including the JES2 distinction between DD * and DD DATA.
