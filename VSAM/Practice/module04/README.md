# VSAM Module 04 · VSAM Refresher

[Open the lesson](../../modules/module-04-refresher.html) for the source and line-by-line explanations.

## Prepare and run

Use a fresh private qualifier for the three short jobs. Complete Module 01 first and retain its verified FB 34 account copy for the alternate index lab.

[Banking data and run guide](../banking/README.md)

- Complete VSAM Modules 01–03 and retain the verified FB34 account export from Module 01 Lab 3. Its three rows are the input to the alternate index lab.
- Use your approved private SMS-managed training namespace and replace the job-card values and example qualifiers. Keep the Module 01 master and its export intact.
- Run Lab 1 and match the three organization entries to the expected catalog attributes.
- Run Lab 2 with the verified Module 01 source. Check the private base and the AIX and path associations, then compare the path order and account records.
- Run Lab 3 against that private base. Keep the diagnostic report and separate it from the logical record evidence.

## Recognize ESDS, fixed RRDS and LDS in the catalog

Define three empty training objects and compare the catalog evidence for entry sequence, numbered slots and linear storage.

[V04R01_ORGS.jcl](../../labs/module04/V04R01_ORGS.jcl) · [Expected output](expected-organizations.txt)

DEFORGS and CATORGS finish at RC 0. The three definitions identify a NONINDEXED ESDS, a NUMBERED fixed RRDS and a LINEAR data set. Both record-oriented examples have a 34-byte layout. The expected file is a checklist of catalog properties.

- Use an authorized test catalog prefix and a fresh version qualifier. Adapt the JOB accounting, spool classes and storage operands to the host policy. The deck assumes locally assigned storage for this training prefix.
- Run this catalog exercise against the three new names. Treat 34 bytes as a familiar size from the banking file. Leave all three clusters empty.
- Read all three DEFINE command messages and both step completion codes. Check each organization in the corresponding catalog entry. Generated component names, physical allocation and display labels can vary by host.
- The equal average and maximum lengths make this NUMBERED example fixed-length. A variable-length RRDS uses different average and maximum lengths.
- A failed definition can leave earlier definitions from the same step in the catalog. Retain the messages and choose a fresh version for a full rerun.

## Print the banking KSDS through an alternate-name path

Load the three opening records into a new base cluster, build an alternate index on account name and display the original rows in alternate-key order.

[V04R02_PATH.jcl](../../labs/module04/V04R02_PATH.jcl) · [Expected output](expected-path.txt)

All five steps finish at RC 0. LOADBASE copies three rows and LISTCAT shows the alternate index and path. The PRINT records appear as Ada Lovelace, Alan Turing and Grace Hopper, with the same keys and balances as the Module 01 baseline.

- Use Module 01's verified 34-byte FB .CHECK file as BANKIN. Substitute its actual qualified name there. Keep its three records in ascending prime-key order.
- Use a fresh private Module 04 version for the base, alternate index and path. They must resolve to the same catalog. Check the host's approved IDCAMS, storage allocation and sort-work policy for BLDINDEX. The three-row index build can fit in ordinary sort storage.
- Lab 1 creates different objects. You can run this deck directly once the Module 01 input and private names are ready.
- Check each build step and distinguish the empty AIX definition from BLDINDEX, which populates it. NOREUSE here means a rerun should use a new empty AIX and fresh names.
- The account number stays the unique prime key. The fixed 20-byte name can repeat under NONUNIQUEKEY. Provision AIX maximum record length for the actual largest duplicate group when sizing another workload.
- Compare the three PRINT payloads byte for byte with the fixture in name order. IDCAMS headings, record counters and display formatting can vary. This banking fixture has three different names, so it supplies no tie-order result.

## Separate catalog evidence from KSDS structural evidence

Inspect the private base cluster's recorded attributes with LISTCAT, then ask EXAMINE to check its index and data components.

[V04R03_DIAG.jcl](../../labs/module04/V04R03_DIAG.jcl) · [Expected output](expected-diagnostics.txt)

CATBASE and EXAMINE finish at RC 0 for the normally closed fixture. The catalog shows the original record and prime-key settings. EXAMINE reports no errors for the index and data tests.

- Use the populated private base KSDS from the completed Lab 2, with the same version name and normal close. Wait until people and jobs have finished using the training file.
- Use the host's normal IDCAMS authorization and allocation procedures. Review the results from this healthy fixture. If the previous run was interrupted, retain its output and work with the host's recovery procedure.
- In CATBASE SYSPRINT, confirm the exact DSN, RECORDSIZE values, key length and offset, and the associated data and index components.
- In EXAMINE SYSPRINT, check both structural tests and record the step result and explanatory messages. Use Lab 2's expected record images to verify the business data separately.
- Retain any nonzero result with the corresponding command messages. EXAMINE measures structure and is distinct from catalog repair, VERIFY RECOVER, REPRO and the batch recovery procedure from Module 03.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

Lab 2 uses the original 34-byte opening records from COBOL Module 15, verified by VSAM Module 01 before loading the private base. The three balances remain 1000.00, 500.00 and 0.00. The alternate path changes retrieval order only. The snapshot comparison from the JCL and VSAM recovery labs stays the way to establish business completeness.

## Technical references

- Compares all five organization variants and their access methods. [IBM z/OS DFSMS · VSAM data set types](https://www.ibm.com/docs/en/zos/3.2.0?topic=types-summary-vsam-data-set)
- Maps file organizations and record access into Enterprise COBOL. [IBM Enterprise COBOL · VSAM files](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=files-vsam)
- Shows full and generic keys in a supported VSAM interface. [IBM CICS · Identifying VSAM records](https://www.ibm.com/docs/en/cics-ts/6.x?topic=rrds-identifying-vsam-records)
- Explains control intervals and index structure. [IBM z/OS Basic Skills · What is VSAM?](https://www.ibm.com/docs/en/zos-basic-skills?topic=set-what-is-vsam)
- Relates buffer selection, space, CI sizing and splits to performance. [IBM Enterprise COBOL · Improving VSAM performance](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-improving-vsam-performance)
- The organization, record size and space allocation operands used in the first lab. [IBM DFSMS DEFINE CLUSTER parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dcp-optional-parameters)
- Describes the relationship between alternate indexes and base records. [IBM z/OS DFSMS · Access to records through alternate indexes](https://www.ibm.com/docs/en/zos/3.1.0?topic=sets-access-records-through-alternate-indexes)
- Explains key-pointer pairs and the BLDINDEX operation. [IBM z/OS DFSMS · Building an alternate index](https://www.ibm.com/docs/en/zos/3.2.0?topic=dai-building-alternate-index)
- Explains the upgrade set and the alternate index attributes. [IBM z/OS DFSMS · DEFINE ALTERNATEINDEX optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dap-optional-parameters-1)
- Printing the full base records through a path in alternate-key sequence. [IBM DFSMS printing the contents of data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-printing-contents-data)
- Sets out the non-RLS sharing choices and constraints on mixed access. [IBM z/OS DFSMS · Cross-region share options](https://www.ibm.com/docs/en/zos/3.2.0?topic=sharing-cross-region-share-options)
- Describes record-level serialization and caching in a Parallel Sysplex. [IBM z/OS DFSMS · VSAM record-level sharing](https://www.ibm.com/docs/en/zos/3.2.0?topic=sharing-vsam-record-level)
- Documents how system-managed buffering applies to NSR requests. [IBM z/OS DFSMS · Defining volume and data set attributes for data class](https://www.ibm.com/docs/en/zos/3.1.0?topic=attributes-defining-volume-data-set-data-class)
- Differentiates LISTCAT, PRINT, EXAMINE and other VSAM utilities. [IBM z/OS DFSMS · Checking for problems in catalogs and data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-checking-problems-in-catalogs-data)
- Explains VERIFY and the scope and access requirements of VERIFY RECOVER. [IBM z/OS DFSMS · Using VERIFY for improperly closed data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=recovery-using-verify-process-improperly-closed-data-sets)
- Documents the logical copy command used for VSAM loading and readback. [IBM z/OS DFSMS · REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro)
- Summarizes SMS classes, routines and policy. [IBM z/OS DFSMS · Using the Storage Management Subsystem](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-using-storage-management-subsystem)
- Surveys logical copies and installation-managed backup and recovery methods. [IBM z/OS DFSMS · Backing up and recovering data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-backing-up-recovering-data)
- How DEFINE ALTERNATEINDEX, DEFINE PATH, BLDINDEX and PRINT work together. [IBM DFSMS alternate index and path commands](https://www.ibm.com/docs/en/zos/2.5.0?topic=paths-commands)
- Base cluster restrictions, including the prohibition on a reusable base. [IBM DFSMS defining alternate indexes](https://www.ibm.com/docs/en/zos/3.1.0?topic=sets-defining-alternate-indexes)
- EXAMINE's separate index and data tests and its prerequisites. [IBM DFSMS Access Method Services Commands, EXAMINE](https://www.ibm.com/docs/en/SSLTBW_2.4.0/pdf/idai200_v2r4.pdf#page=281)
