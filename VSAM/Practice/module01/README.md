# VSAM Module 01 · Create & Load a KSDS

[Open the lesson](../../modules/module-01-create-load.html) for the source and line-by-line explanations.

## Prepare and run

Run the three JCL jobs in order with fresh private data set names. Check each named step and compare the logical records before continuing.

[Banking data and run guide](../banking/README.md)

- Have the three Module 01 JCL members open beside the original COBOL Module 15 account fixture and the expected evidence in this module's practice pack.
- Use an authorized z/OS training prefix. Set the JOB card and storage options for your installation and reserve an unused version qualifier for this run.
- Confirm access to IDCAMS, DFSORT and ICETOOL, IEBCOMPR, IEBGENER, and the JES spool. Preserve fixed-width positions when transferring the deck to the host.
- Set aside a place to capture each job ID, exact target DSN, step return code and output DD. Run the three members in sequence.
- Adjust the JOB and storage values for the training host. Substitute an authorized prefix and a fresh run version consistently in all three JCL members.
- Run V01L01 and compare both step outcomes and catalog evidence with Lab 1's checklist.
- Run V01L02 only after verifying the empty version. Check the DFSORT written count and the IDCAMS processed count. Retain .SEED and both logs.
- Run V01L03 against the successfully loaded version. Read UNLOAD, COUNT, MATCH and SHOW evidence in order and compare .CHECK with both .SEED and the original expected file.
- Record the accepted version and DSNs for the Module 02 read tests. Use a separate initialized KSDS for changes.

## Define the private accounts KSDS and inspect its catalog entry

Create a fixed-record KSDS with a five-byte prime key and verify the cluster and component names before loading any data.

[V01L01_DEFINE.jcl](../../labs/module01/V01L01_DEFINE.jcl) · [Expected output](expected-define.txt)

DEFBASE and CATALOG finish with RC 0. The catalog entry matches the expected properties and identifies the two named components. No accounts have been loaded at this stage.

- Set the JOB accounting and classes to your site's training values. Replace ZUSER consistently with your permitted catalog prefix. Use a fresh V001 qualifier or replace it in all three decks for a new attempt.
- Confirm that your host permits allocation of a small indexed VSAM cluster and that storage selection and catalog routing work for your training prefix. Adapt storage operands according to the local allocation standard for that prefix.
- Translate the text deck through your standard ASCII-to-EBCDIC path and preserve card positions. Start job 02 only after you have verified the catalog evidence for this job.
- Read the IDCAMS messages for both steps. Compare DSNs and key/record attributes with the expected checklist. Display labels, dates, internal statistics and assigned volumes may vary by host.
- The cluster name is the name used by the copy commands. The DATA and INDEX names identify its associated implementation components.
- If DEFBASE fails or is bypassed, the catalog-check branch does not establish a successful definition. Review the failure before selecting the next private version.

## Stage the banking account records and perform the initial load

Build an ordered FB 34 sequential seed and copy its three unique records into the newly defined KSDS.

[V01L02_LOAD.jcl](../../labs/module01/V01L02_LOAD.jcl) · [Expected output](expected-load.txt)

STAGE and LOAD finish with RC 0. DFSORT writes three records and the successful IDCAMS copy processes three records. The expected file gives the exact FB 34 record images for the seed.

- Use the same qualified private cluster as Lab 1. Start with a successful definition and a cluster known to be empty. Reserve a new .SEED DSN under that version.
- Preserve literal spaces in the three banking payload lines. Keep the first account digit in column 1 and line endings outside the record bytes.
- Set the site JOB parameters and sequential allocation options consistently. The utility names assume standard z/OS DFSORT and IDCAMS entry points.
- Review SYSOUT for STAGE and SYSPRINT for LOAD. Record both step return codes and the respective output and processed counts.
- Check that the source is in ascending key order and that .SEED has RECFM FB and LRECL 34. A repeated key would remain present after this SORT because it does not remove duplicates.
- If LOAD reports a failure, treat the target contents as uncertain until you inspect them. Retain its evidence and repeat the sequence on an unused training version when restarting this lab.

## Unload the KSDS and verify count and contents independently

Read back the training KSDS in key order, check its exact cardinality and compare every sequential record with the intended seed.

[V01L03_CHECK.jcl](../../labs/module01/V01L03_CHECK.jcl) · [Expected output](expected-check.txt)

UNLOAD, COUNT, MATCH and SHOW finish with RC 0. COUNT sees exactly three records, MATCH reports equal sequential content, and the logical SHOW records equal the three rows in the expected file.

- Verify the preceding load evidence. Use the original unchanged .SEED, the matching private .ACCTS, and a fresh .CHECK name under the same version.
- Keep the cluster unchanged during the read-back. Set local JOB and allocation options. The host needs IDCAMS, DFSORT ICETOOL, IEBCOMPR and IEBGENER.
- Interpret the expected output as logical records. Retain job IDs, step return codes and diagnostics in addition to the record data.
- Separate UNLOAD copy messages and COUNT evidence from MATCH and SHOW. A successful copy or a correct count alone cannot establish equality with the seed.
- The COUNT step uses NOTEQUAL as a failure criterion. Exactly three records make the criterion false. The matching check is then allowed to run after a successful count operation.
- A spool viewer can add columns, print controls or formatting. Compare the original .CHECK logical records and use the SHOW stream as readable evidence after all gates pass.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The three FB 34 account records come from COBOL Module 15's original bank-accounts.txt, also used in the JCL Module 17 banking capstone. This module preserves the original inputs through an indexed load and a verified read-back. The KSDS is the read-only reference for Module 02, whose mutation lab uses a new private copy, and the verified sequential image models the baseline used in recovery exercises.

## Technical references

- How to define, load and verify a VSAM data set. [IBM z/OS 3.2 - Defining VSAM data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=files-defining-vsam-data-sets)
- Cluster and component names, space allocation and related requirements. [IBM z/OS 3.2 - DEFINE CLUSTER required parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dcp-required-parameters)
- INDEXED, KEYS and RECORDSIZE syntax and semantics. [IBM z/OS 3.2 - DEFINE CLUSTER optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dcp-optional-parameters)
- Example of an indexed cluster with explicitly named components. [IBM z/OS 3.1 - DEFINE a key-sequenced cluster in a catalog](https://www.ibm.com/docs/en/zos/3.1.0?topic=dce-define-key-sequenced-cluster-in-catalog-example-7)
- Listing catalog entries and associated attributes. [IBM z/OS 3.2 - LISTCAT](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-listcat)
- Testing the named step's return code with IF, THEN, ELSE and ENDIF. [IBM z/OS 3.2 - JCL relational-expression keywords](https://www.ibm.com/docs/en/zos/3.2.0?topic=field-relational-expression-keywords)
- Sorting and reformatting phases in DFSORT. [IBM z/OS 3.2 - DFSORT processing](https://www.ibm.com/docs/en/zos/3.2.0?topic=works-dfsort-processing)
- Extracting a positional field with BUILD when constructing an output record. [IBM z/OS 3.2 - OUTREC control statement](https://www.ibm.com/docs/en/zos/3.2.0?topic=statements-outrec-control-statement)
- IDCAMS command syntax for copying sequential or VSAM data sets. [IBM z/OS 3.2 - REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro)
- Source and destination DD selection and ascending key requirements for a fresh KSDS. [IBM z/OS 3.1 - REPRO required parameters](https://www.ibm.com/docs/en/zos/3.1.0?topic=rp-required-parameters)
- NOREPLACE handling and other options for a REPRO copy. [IBM z/OS 3.2 - REPRO optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=rp-optional-parameters)
- Copy direction, sequential destinations and record handling. [IBM z/OS 3.2 - Using REPRO to copy a VSAM data set](https://www.ibm.com/docs/en/zos/3.2.0?topic=set-using-repro-copy-vsam-data)
- Record counting, NOTEQUAL and the default return code when the criterion is met. [IBM z/OS 3.2 - ICETOOL COUNT operator](https://www.ibm.com/docs/en/zos/3.2.0?topic=icetool-count-operator)
- Comparing logical records in sequential data sets. [IBM z/OS 3.2 - IEBCOMPR (Compare Data Sets) program](https://www.ibm.com/docs/en/zos/3.2.0?topic=utilities-iebcompr-compare-data-sets-program)
- IEBCOMPR status for equal comparisons, inequalities and utility errors. [IBM z/OS 3.2 - DFSMSdfp Utilities return codes](https://www.ibm.com/docs/SSLTBW_3.2.0/pdf/idau100_v3r2.pdf#page=356)
- Copying records from a sequential input to a system output DD. [IBM z/OS 3.2 - DFSMSdfp Utilities IEBGENER print example](https://www.ibm.com/docs/SSLTBW_3.2.0/pdf/idau100_v3r2.pdf#page=170)
