# JCL Module 14: Advanced DFSORT & ICETOOL

Open the [lesson](../../modules/module-14-icetool.html). This module has two topic jobs and one cumulative job, full source explanations and fourteen practice exercises. Interview questions remain in Module 18.

## Jobs and expected behavior

| Job | Download | Suggested member | Source records | Expected behavior |
| --- | --- | --- | ---: | --- |
| J14SPLT | [J14P01_OUTFIL.jcl](../../jobs/module14/J14P01_OUTFIL.jcl) | `J14P01` | 21 | After normal SPLIT RC 0, ACCEPT contains lines 1–2 of expected-outfil-text.txt and REVIEW contains lines 3–4. The DDs are distinct spool streams, with nine data bytes per record. |
| J14JOIN | [J14P02_JOIN.jcl](../../jobs/module14/J14P02_JOIN.jcl) | `J14P02` | 27 | After normal JOINRUN RC 0, MATCHED contains lines 1–2 of expected-join-text.txt and UNMATCH contains lines 3–4. In UNMATCH, the F1-only row precedes the F2-only row because of the main-task composite sort. |
| J14COUNT | [J14C01_COUNTS.jcl](../../jobs/module14/J14C01_COUNTS.jcl) | `J14C01` | 47 | SEED returns 0 and RECON returns normal 4 when the sample reject predicate is met. READTOT, ACCTOT and REJTOT each contain one record, respectively lines 1, 2 and 3 of expected-bank-counts-text.txt. The counts reconcile as 12 = 4 + 8, and the lab records a hold. |

Expected text is supplied for comparison; it is not captured JES output. No target execution, job ID or utility log is fabricated. Compare the job-specific record contract and allow for documented fixed-record padding and spool presentation. Keep actual system diagnostics separate from application text.

## Prepare your practice copies

1. Use your installation’s approved training job card and library. ACCT and other marked values are literal placeholders; replace them according to site rules.
2. Transfer ASCII source using the appropriate target text conversion and record handling. Keep columns, straight quotes and source boundaries intact.
3. Use the short member names in the table. A downloaded filename and the job name inside it are different identities.
4. Preserve the original examples. Make the intended changes in separate training copies.
5. Confirm PGM=SORT invokes IBM DFSORT under your approved training setup, and ICETOOL and IEBGENER are available. Apply approved accounting, output-class and temporary disk choices.
6. Use the tiny fixed-width samples as supplied. Keep spaces, punctuation, the DFSORT comma continuation, the ICETOOL hyphen continuation and each in-stream delimiter intact.
7. Review authorized storage and dynamic sort work requirements. Only the cumulative job creates a named temporary disk data set.

## Submit and inspect

1. Predict the output of each DD in J14P01. Submit and compare ACCEPT and REVIEW independently with their documented ranges.
2. Submit J14P02 with the unsorted in-stream inputs and compare MATCHED and UNMATCH, including the indicator, key positions and order.
3. Submit J14C01 and record SEED and RECON results. Compare READTOT, ACCTOT and REJTOT and verify which operation accounts for normal RC 4.
4. Retain the job ID, listing, individual output identities and diagnostic DDs in the run evidence worksheet.

### J14P01: Split one transformed stream with OUTFIL

Initialize a review tag, overwrite it for a known status, then route the selected and leftover rows into separate fixed-width records.

After normal SPLIT RC 0, ACCEPT contains lines 1–2 of expected-outfil-text.txt and REVIEW contains lines 3–4. The DDs are distinct spool streams, with nine data bytes per record.

[Expected text](expected-outfil-text.txt).

**Before running**

- On your authorized training system, replace ACCT and use a browsable message class. Confirm PGM=SORT resolves to IBM DFSORT.
- Preserve the eight data bytes in each SORTIN row, the two independent in-stream boundaries and the comma that continues OUTREC.

**Inspect**

- Compare SPLIT/ACCEPT with lines 1–2 and SPLIT/REVIEW with lines 3–4. Read per-DD records in displayed order and ignore the spool viewer properties outside the data.
- Check SPLIT/SYSOUT for four input rows and the output evidence for two rows in each result. The X flag remains visible as a review record.

### J14P02: Expose paired records and both missing sides

Join two unsorted keyed fixtures, create an explicit missing-side marker and order the paired and unpaired output streams by the joined layout.

After normal JOINRUN RC 0, MATCHED contains lines 1–2 of expected-join-text.txt and UNMATCH contains lines 3–4. In UNMATCH, the F1-only row precedes the F2-only row because of the main-task composite sort.

[Expected text](expected-join-text.txt).

**Before running**

- Use an approved training JOB card, browsable message class, and IBM DFSORT with JOINKEYS support. The small example relies on the site handling memory and dynamic work allocation for the main task and subtasks.
- Keep the literal hyphen fill and the two originally unsorted input streams. Confirm that the default binary CH comparisons are available for this fixed-layout lab without a site alternate collating sequence.

**Inspect**

- Compare JOINRUN/MATCHED with lines 1–2 and JOINRUN/UNMATCH with lines 3–4. Each row is eleven bytes. Marker 1 means F1 only, marker 2 means F2 only, and B means both sides matched.
- Read JOINRUN/SYSOUT, and the join subtask messages if supplied by the site, to confirm both inputs contain three rows and four joined rows are routed across the two outputs.

### J14C01: Count the banking outcomes and signal a held proposal

Stage one status row for each original banking transaction, count the full and filtered populations with ICETOOL, and make rejected-record presence observable as normal RC 4.

SEED returns 0 and RECON returns normal 4 when the sample reject predicate is met. READTOT, ACCTOT and REJTOT each contain one record, respectively lines 1, 2 and 3 of expected-bank-counts-text.txt. The counts reconcile as 12 = 4 + 8, and the lab records a hold.

[Expected text](expected-bank-counts-text.txt).

**Before running**

- Use an approved browsable class and the site disk unit in place of SYSDA if required. IBM ICETOOL and IEBGENER must be available.
- The in-stream fixture represents the published COBOL Module 15 sample outcomes. Both occurrences of transaction 00000008 are present with different source ordinals. Keep the byte-11 classification and FB80 staging contract intact.

**Inspect**

- Observe the SEED completion and confirm RECON/READTOT is line 1, RECON/ACCTOT is line 2, and RECON/REJTOT is line 3 of the expected file. Inspect logical payload records separately from message spools.
- Use RECON/TOOLMSG to identify the exact count operators and the final NOTEMPTY criterion returning RC 4. The threshold operation can stop early. Take the full reject count from REJTOT and compare the step result with DFSMSG before recording the hold.

## Notes and limits

- The expected files combine several separately identified spool streams in a fixed comparison order. The expected line ranges identify the per-DD payloads. A spool browser can display those DDs in another order.
- Source fixtures are ASCII for download. Transfer using the installation-approved text conversion for target EBCDIC source and data.
- The exercises use the IBM DFSORT and ICETOOL contracts. They assume a training system with the approved implementation and work allocation available.
- An observed COUNT RC 4 records the met training predicate only after checking the operator messages. Release at the banking capstone also requires identity, amount reconciliation and authorization.
- No z/OS job result is supplied as captured evidence.

## Practice

Complete [the fourteen exercises](practice-exercises.md) and compare your explanation with their self-checks. Use the [run worksheet](run-evidence-template.md) for actual target evidence. Keep it marked Not run until execution occurs.

## Banking connection

The J14C01 status fixture preserves the three-account, twelve-transaction scenario from COBOL Module 15 and represents both rejected occurrences of transaction 00000008. Its ICETOOL counts and hold signal train a check that Module 17 can apply to the output of a compatible banking run. The planned release decision also needs original source identity, accepted and rejected row evidence, account and amount reconciliation, and authorization.

[Read the Module 17 connection plan](../capstone-bridge.md).

## Technical references

- [IBM — DFSORT processing](https://www.ibm.com/docs/en/zos/3.2.0?topic=works-dfsort-processing) — Shows the order of input selection, reformatting and output processing.
- [IBM — OUTFIL control statements](https://www.ibm.com/docs/en/zos/3.2.0?topic=statements-outfil-control) — Defines FNAMES, INCLUDE, SAVE and fixed-width output BUILD behavior.
- [IBM — Creating multiple output data sets and reports](https://www.ibm.com/docs/en/zos/3.2.0?topic=statements-creating-multiple-output-data-sets-reports) — Explains selection and distribution features from one stream.
- [IBM — OUTREC control statement](https://www.ibm.com/docs/en/zos/3.1.0?topic=statements-outrec-control-statement) — Defines BUILD, OVERLAY and conditional reformatting.
- [IBM — Reformatting records with IFTHEN](https://www.ibm.com/docs/en/zos/3.1.0?topic=fields-reformatting-records-ifthen) — Illustrates running initialization and applying conditional conditions.
- [IBM — DFSORT: Getting Started, OUTFIL reports and REMOVECC](https://publibfp.boulder.ibm.com/epubs/pdf/ice1cg60.pdf#page=117) — Covers writing a count record and removing print carriage control.
- [IBM — Trailers and statistics](https://www.ibm.com/docs/en/zos/3.2.0?topic=outfil-trailers-statistics) — Describes report trailers and summarized counts and totals.
- [IBM — JOINKEYS application processing](https://www.ibm.com/docs/en/zos/3.2.0?topic=overview-joinkeys-application-processing) — Describes the two input subtasks and main processing task.
- [IBM — JCL for a JOINKEYS application](https://www.ibm.com/docs/en/zos/3.2.0?topic=files-jcl-joinkeys-application) — Explains the default input DDs, control streams and output of the main task.
- [IBM — JOINKEYS statements](https://www.ibm.com/docs/en/zos/3.2.0?topic=files-joinkeys-statements) — Documents key fields, SORTED, NOSEQCK and subtask routing.
- [IBM — JOINKEYS overview](https://www.ibm.com/docs/en/zos/3.2.0?topic=files-overview) — Describes paired, outer and unpaired join choices.
- [IBM — REFORMAT statement](https://www.ibm.com/docs/en/zos/3.1.0?topic=files-reformat-statement) — Defines the indicator, output format and missing-side fill behavior.
- [IBM — Sample JOINKEYS applications](https://www.ibm.com/docs/en/zos/3.2.0?topic=overview-sample-joinkeys-applications) — Worked examples of joins with explicit input and result handling.
- [IBM — Using the ICETOOL utility](https://www.ibm.com/docs/en/zos/3.2.0?topic=icetool-using-utility) — Introduces the operators and how several operations share a job step.
- [IBM — ICETOOL Mini-User Guide, MODE operator](https://www.ibm.com/support/pages/sites/default/files/inline-files/%24FILE/sorttool.pdf#page=40) — Explains STOP, CONTINUE, and SCAN coverage.
- [IBM — ICETOOL COUNT operator](https://www.ibm.com/docs/en/zos/3.2.0?topic=icetool-count-operator) — Specifies count inputs, protected filtering, WRITE output and return-code criteria.
- [IBM — COUNT in output record](https://www.ibm.com/support/pages/system/files/inline-files/%24FILE/sortugpf.pdf#page=60) — Explains DIGITS, TEXT, WIDTH and output record attributes.
- [IBM — ICETOOL return codes](https://www.ibm.com/docs/en/zos/3.1.0?topic=icetool-return-codes) — Connects step results to COUNT options and utility messages.
- [IBM — ICETOOL SELECT operator](https://www.ibm.com/docs/en/zos/3.1.0?topic=icetool-select-operator) — Documents selecting records according to duplicate values or counts.
