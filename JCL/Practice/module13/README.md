# JCL Module 13: DFSORT Fundamentals

Open the [lesson](../../modules/module-13-dfsort.html). This module has two topic jobs and one cumulative job, full source explanations and fourteen practice exercises. Interview questions remain in Module 18.

## Jobs and expected behavior

| Job | Download | Suggested member | Source records | Expected behavior |
| --- | --- | --- | ---: | --- |
| J13KEY | [J13P01_KEYMAP.jcl](../../jobs/module13/J13P01_KEYMAP.jcl) | `J13P01` | 22 | KEYMAP SORTOUT contains five fixed 17-byte records in the supplied expected order. Reference R101 precedes R102 on the amount tie. The status N row is absent. |
| J13MERG | [J13P02_MERGESUM.jcl](../../jobs/module13/J13P02_MERGESUM.jcl) | `J13P02` | 23 | COMBINE SORTOUT contains four FB9 records, with A01 totaling 20 and B02 totaling 25. Six eight-byte input payloads become four summaries. The total input and output quantity is 92 units. |
| J13BANK | [J13C01_BANKORDER.jcl](../../jobs/module13/J13C01_BANKORDER.jcl) | `J13C01` | 37 | COPYRAW stages twelve records. If it returns zero, ORDER SORTOUT contains all twelve FB28 records in ID order. The two 00000008 rows remain deposit then withdrawal, and the invalid amount ending X remains evidence. |

Expected text is supplied for comparison; it is not captured JES output. No target execution, job ID or utility log is fabricated. Compare the job-specific record contract and allow for documented fixed-record padding and spool presentation. Keep actual system diagnostics separate from application text.

## Prepare your practice copies

1. Use your installation’s approved training job card and library. ACCT and other marked values are literal placeholders; replace them according to site rules.
2. Transfer ASCII source using the appropriate target text conversion and record handling. Keep columns, straight quotes and source boundaries intact.
3. Use the short member names in the table. A downloaded filename and the job name inside it are different identities.
4. Preserve the original examples. Make the intended changes in separate training copies.
5. Use an authorized z/OS training system with IBM DFSORT available through the PGM=SORT entry. Use a site-approved work disk setting and spool class. Replace the training accounting and disk unit values according to local rules.
6. Use the approved path for converting ASCII source to target text. Preserve the fixed positions, leading zeroes, straight quotation marks, control records and data delimiters.
7. Retain the supplied expected text files for comparison and trace the controls before submitting. The three files show logical output records; utility logs are produced on the target.

## Submit and inspect

1. Submit J13P01_KEYMAP.jcl. Inspect KEYMAP SYSOUT and compare the five FB17 records in KEYMAP SORTOUT, including the two equal-amount references.
2. Submit J13P02_MERGESUM.jcl. Inspect COMBINE SYSOUT, compare its four SORTOUT records and reconcile six source quantities to 92.
3. Submit J13C01_BANKORDER.jcl. Inspect COPYRAW and ORDER outcomes. Compare the twelve 28-byte ORDER SORTOUT records and verify the duplicate pair and the raw ending X.
4. Record the actual job ID, product, each step result and record count, the expected versus observed output, and any allocation or data conversion differences.

### J13P01: Select, reformat and sort by three keys

Trace a selection on the original position, a shorter working layout, an ascending account with descending amount and a final display layout.

KEYMAP SORTOUT contains five fixed 17-byte records in the supplied expected order. Reference R101 precedes R102 on the amount tie. The status N row is absent.

[Expected text](expected-keymap-text.txt).

**Before running**

- Apply the approved training JOB card and message class. Confirm that PGM=SORT resolves to IBM DFSORT and that SYSDA is an approved work unit. Keep the in-stream columns fixed.
- Record the three WORK fields before reading the SORT specification. The original and working offsets differ.

**Inspect**

- Compare the five records in KEYMAP SORTOUT with the expected file. Identify the N row that was excluded, and trace R101 and R102 through the key hierarchy.
- Inspect KEYMAP SYSOUT separately for the DFSORT banner, controls and record counts. The successful path reads six records and produces five output records.

### J13P02: Merge ordered sources and summarize quantities

Combine two presorted training inventory streams and use equal-key summation to produce one positive quantity per location code.

COMBINE SORTOUT contains four FB9 records, with A01 totaling 20 and B02 totaling 25. Six eight-byte input payloads become four summaries. The total input and output quantity is 92 units.

[Expected text](expected-mergesum-text.txt).

**Before running**

- Apply the approved training JOB card and message class. Keep each numbered input in ascending order by its three-byte key and supply IBM DFSORT at PGM=SORT.
- Reconcile source quantities independently before reading the merged results. A smaller record count is intended only for this synthetic summary.

**Inspect**

- Compare COMBINE SORTOUT against all four expected records. Reconcile input quantities 39 and 53 with output quantity 92.
- Inspect COMBINE SYSOUT for records read and written, the merge/sum messages and any code or conversion warnings. If an input is out of sequence, check that individual numbered DD before changing output logic.

### J13C01: Make an ordered banking review copy without dropping rows

Use the exact twelve-transaction training fixture from COBOL Module 15 to copy an FB28 snapshot and order a review view with ties preserved.

COPYRAW stages twelve records. If it returns zero, ORDER SORTOUT contains all twelve FB28 records in ID order. The two 00000008 rows remain deposit then withdrawal, and the invalid amount ending X remains evidence.

[Expected text](expected-bank-order-text.txt).

**Before running**

- Apply the approved training JOB card and substitute the approved disk unit consistently in UNIT and DYNALLOC. Keep the exact training fixture, including both duplicate-ID rows and the bad final amount byte.
- Read this as a copy plus sort trace on already confirmed 28-character practice payloads. Validate lengths before normalizing other sources and retain the untouched inbound data under the Module 17 plan.

**Inspect**

- Inspect COPYRAW and ORDER separately. Compare ORDER SORTOUT with the supplied twelve expected rows and record each step’s input and output counts.
- Inspect both 00000008 records and the final amount ending X. A zero sort result shows the key/order operation completed. The real COBOL fixture still yields business rejections.
- If ORDER did not run, inspect COPYRAW SYSOUT and the gate before diagnosing any missing payload.

## Notes and limits

- The examples assume the usual 80-byte in-stream data records, the IBM DFSORT control language and the stated fixed result widths. Retain field bytes and order after target text conversion.
- J13P02 performs a numeric training inventory summary. J13C01 retains the full banking population without applying summary or duplicate elimination controls.
- The expected records and step behavior are derived from the training decks. Target classes, resource allocation and z/OS execution require verification.
- The cumulative lab uses known 28-character practice rows and preserves their contents. It does not validate external input, execute the COBOL banking program or produce a release decision.

## Practice

Complete [the fourteen exercises](practice-exercises.md) and compare your explanation with their self-checks. Use the [run worksheet](run-evidence-template.md) for actual target evidence. Keep it marked Not run until execution occurs.

## Banking connection

The exact Module 15 transaction fixture powers the COPYRAW and ORDER stages of J13C01. The ordered review view preserves all twelve rows, both repeated-ID records and malformed fields for later analysis. Module 17 will bind the approved target build to identified original inputs and gate proposal release on application results and reconciliation.

[Read the Module 17 connection plan](../capstone-bridge.md).

## Technical references

- [IBM — DFSORT overview](https://www.ibm.com/docs/en/zos/3.2.0?topic=dfsort-overview) — Operation selection and sorted-input contract for merging.
- [IBM — Summary of DFSORT control statements](https://www.ibm.com/docs/en/zos/3.1.0?topic=jobs-summary-dfsort-control-statements) — Purpose of SORT, MERGE, OPTION, INCLUDE, OMIT, INREC, OUTREC and SUM.
- [IBM — JCL for sorting data sets directly](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-jcl-sorting-data-directly) — Direct IBM DFSORT invocation, DD roles, SORT control and work allocation.
- [IBM — Using DD statements](https://www.ibm.com/docs/en/zos/3.1.0?topic=language-using-dd-statements) — Data set, disposition and DCB declarations used by DFSORT.
- [IBM — MVS JCL Reference, DD * parameter](https://publibz.boulder.ibm.com/epubs/pdf/iea1b620.pdf#page=120) — In-stream data delimiters and the normal 80-byte transport length.
- [IBM — DFSORT Getting Started, record starting positions](https://publibfp.boulder.ibm.com/epubs/pdf/ice1cg60.pdf#page=40) — Fixed and variable byte positions, RDW and short control fields.
- [IBM — DFSORT formats for COBOL data types](https://www.ibm.com/docs/en/zos/3.2.0?topic=descriptions-dfsort-formats-cobol-data-types) — Field formats and lengths for common COBOL representations.
- [IBM — Where DFSORT formats can be used](https://www.ibm.com/docs/en/zos/3.1.0?topic=descriptions-where-dfsort-formats-can-be-used) — The applicable data formats for control statements and operands.
- [IBM — Specifying the sorting field](https://www.ibm.com/docs/en/epfz/6.2.0?topic=sort-specifying-sorting-field) — Ordering keys by priority and comparing their stored formats.
- [IBM — DFSORT OPTION control statement](https://www.ibm.com/docs/en/zos/3.1.0?topic=statements-option-control-statement) — COPY, dynamic allocation, EQUALS and positive zoned sum display.
- [IBM — DFSORT processing](https://www.ibm.com/docs/en/zos/3.2.0?topic=works-dfsort-processing) — Execution order for selection, builds, main operation and output.
- [IBM — DFSORT Getting Started, reformatting before and after processing](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/iceg200_v3r1.pdf#page=86) — Original offsets, post-INREC offsets and output fields.
- [IBM — DFSORT Installation and Customization, SOLRF installation option](https://www.ibm.com/docs/SSLTBW_3.2.0/pdf/icei100_v3r2.pdf#page=116) — Reformatted logical record length and the effect of SOLRF.
- [IBM — JCL for merging data sets directly](https://www.ibm.com/docs/en/zos/3.1.0?topic=sets-jcl-merging-data-directly) — Individually sorted inputs and numbered SORTINnn statements.
- [IBM — DFSORT Application Programming Guide, SORTINnn DD](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/icea100_v3r1.pdf#page=96) — Input record formats and fixed-length requirements for merge.
- [IBM — SUM control statement](https://www.ibm.com/docs/en/zos/3.1.0?topic=statements-sum-control-statement) — Equal-key accumulation and printable positive zoned sums.
- [IBM — DFSORT Messages, Codes and Diagnosis Guide, ICE152I](https://www.ibm.com/docs/SSLTBW_3.2.0/pdf/icem100_v3r2.pdf#page=74) — Overflow during summation and conditional continuation.
- [IBM — DFSORT messages and return codes](https://www.ibm.com/docs/en/zos/3.1.0?topic=dfsort-messages-return-codes) — Documented normal, conditional and failure return codes.
- [IBM — DFSORT message ICE054I](https://www.ibm.com/docs/en/zos/3.2.0?topic=messages-ice054i) — The meaning and limits of reported input and output record counts.
