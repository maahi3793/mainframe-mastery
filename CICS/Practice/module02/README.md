# CICS Module 02 · Host Tools and Project Setup

[Open the lesson](../../modules/module-02-host-workflow.html) for the line-by-line explanations.

## Prepare and run

Use your training account and private qualifiers. Keep the original account source available and record the JES job ID for each submission.

[Banking data and host guide](../banking/README.md)

- Use authorized TSO/ISPF, JES and SDSF access on the training host. Record the assigned HLQ and deployment contact. The example qualifier is ZUSER.CICS.TRN.
- Use the instructor's approved FB34 copy of the three opening records, the verified VSAM Module 01 sequential .CHECK file if available, or run Lab 2 first to create .BANKIN. Earlier native VSAM execution is optional.
- Use an existing private JCL member or the site's approved submission route. If you need a new JCL library, allocate it using Lab 3 or have the instructor provision it first.
- Use Lab 1 to inspect the approved FB34 fixture. Run Lab 2 first if you need to create that work copy.
- Submit Lab 2 on z/OS, capture its JES ID, verify the step results and compare the full account payloads.
- Run Lab 3 if new private libraries are required, or inspect the four libraries provisioned by the site. Record the exact names for Module 03.

## Find the opening accounts and read the change ticket

Use the ISPF data set list and Browse to identify the input for an online account inquiry. Record the private work libraries and the future transaction mapping.

[C02L01_ISPF.txt](../../labs/module02/C02L01_ISPF.txt) · [Expected result](expected-ispf.txt)

Browse finds account 20002 in the three-row opening fixture. It shows Alan Turing and the nine-digit cents value 000050000. The change ticket records BQ03 as the transaction and BNKQ03 as its entry program.

- Use a TSO/ISPF login for the authorized training system. Substitute the actual qualifier of your verified sequential VSAM Module 01 .CHECK file or an approved FB34 training copy.
- If the input is unavailable, run Lab 2 first and browse the resulting .BANKIN. Use the expected output for an offline read-through. The action prefixes are instructions to perform one at a time.
- Check the fully qualified input name and record attributes in ISPF. The original KSDS cluster and the sequential read-back are distinct data sets.
- Observe all three original IDs in Browse and compare the entire found row. Keep the nine trailing name blanks distinct from the digits.
- In the ticket record the terminal region, transaction and program independently of the TSO login and working qualifier.

## Submit the banking fixture job and inspect JES evidence

Stage a private copy of the same opening account records using DFSORT, put them into an FB34 data set, and confirm each job step and payload in SDSF.

[C02L02_STAGE.jcl](../../labs/module02/C02L02_STAGE.jcl) · [Expected result](expected-stage.txt)

STAGE and VIEWACCT each finish at CC 0000. The new BANKIN is FB34 and holds the three opening rows exactly as shown in the expected file. VIEWACCT SYSUT2 holds the same record payloads.

- Use an existing authorized JCL member or the site's approved submission method. Lab 3 allocates a dedicated JCL library if you need one first. Adapt JOB accounting, classes, storage and the ZUSER.CICS.TRN training qualifier. Use a fresh BANKIN target.
- Keep the three input records identical to the original banking fixture. In the editor, preserve embedded blanks and avoid a sequence-number mode that changes input data.
- In SDSF find the submitted job by exact JES job ID, then open its DD list and identify JESJCL, JESMSGLG and JESYSMSG. Find STAGE SYSOUT and VIEWACCT SYSUT2 by step and DD rather than by row position.
- Capture counts and per-step completion. If STAGE fails, collect the first relevant JES allocation or DFSORT control message. VIEWACCT is gated. Use a new target after checking what was cataloged.
- Compare all 34 bytes and row order. A job's receipt, successful job code and expected record bytes are separate pieces of evidence.

## Allocate the private CICS development libraries

Create separate source, copybook, JCL and binder output libraries. Verify the properties that Module 03 will rely on.

[C02L03_ALLOC.jcl](../../labs/module02/C02L03_ALLOC.jcl) · [Expected result](expected-alloc.txt)

ALLOCLIB and CATCHECK each complete at CC 0000. The catalog contains the four requested PDSEs. ISPF data set information shows FB80 for SOURCE, COPYLIB and JCL, and RECFM U for LOAD.

- Use the approved SMS-managed private qualifier. Substitute the site job card and storage values. All four target names must be fresh. If your team already provisions development libraries, inspect and record its assigned names and characteristics instead of allocating duplicates.
- Submit from an existing authorized JCL library or through the approved local-to-host job submission tool. Your personal .LOAD is a binder staging library. The runtime library is identified separately by the region owner.
- Use the CATCHECK SYSPRINT to find four exact catalog entries. Use ISPF data set information to check the data set name type and DCB characteristics. This is stronger evidence than the IEFBR14 step RC alone.
- Keep the three FB80 text libraries distinct from the RECFM U program library. For the next lab record the source as SOURCE(BNKQ03) and the binder destination as LOAD(BNKQ03) using your actual names.
- Do not rerun unchanged against any names created by a partly completed job. Record the first diagnostic, inventory the entries and use fresh names or the preauthorized per-library correction.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The Lab 2 account images are the same original opening records that the COBOL and VSAM lessons use. Their five-byte IDs, padded 20-byte names and nine-byte cents values are kept byte for byte. The batch staging and recovery tracks have later account proposals. Module 03 uses the opening fixture for a small terminal build demonstration, and future CICS file-control work will use an authorized training copy of the banking master.

## Technical references

- Connects source, dependencies, builds, resource definition, debugging and deployment. [IBM CICS application development workflow](https://www.ibm.com/docs/en/cics-ts/6.x?topic=development-cics-application-workflow)
- Explains the data set list filter and actions including Browse and Edit. [IBM z/OS ISPF Data Set List utility](https://www.ibm.com/docs/en/zos-basic-skills?topic=ispf-data-set-list-utility)
- Explains PDSE allocation and the separate use of a PDSE as a program library. [IBM z/OS allocating system-managed data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=jcl-allocating-system-managed-data-sets)
- Demonstrates IEFBR14 and cataloging via JCL dispositions. [IBM z/OS reusable JCL for data set creation](https://www.ibm.com/docs/en/zos-basic-skills?topic=sample-reusable-jcl-creating-data-set)
- Shows COBOL build JCL for integrated and separate CICS translator paths. [IBM CICS sample JCL to install COBOL application programs](https://www.ibm.com/docs/en/cics-ts/6.x?topic=programs-sample-jcl-install-cobol-application)
- Explains how bound executables and program resources reach a CICS region. [IBM CICS installing application programs](https://www.ibm.com/docs/en/cics-ts/6.x?topic=applications-installing-application-programs)
- Compares online definitions, Explorer, deployment bundles and batch CSD updates. [IBM CICS resource definition options](https://www.ibm.com/docs/en/cics-ts/6.x?topic=resources-how-you-can-define-cics)
- Explains copying and reformatting logical records with the OUTREC control statement. [IBM z/OS DFSORT Getting Started · reformatting fixed fields](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/iceg200_v3r1.pdf#page=57)
- Explains simple sequential copy with SYSUT1, SYSUT2 and SYSIN DD DUMMY. [IBM z/OS IEBGENER sequential copy utility](https://www.ibm.com/docs/en/zos-basic-skills?topic=utilities-iebgener-utility-generate-copy-sequential-data-set)
- Introduces the job and output data set views used to check job results. [IBM z/OS SDSF overview](https://www.ibm.com/docs/en/zos-basic-skills?topic=sdsf-what-is-system-display-search-facility)
- Documents the ST panel, filters, job identifiers and return-code fields. [IBM z/OS SDSF Status panel](https://www.ibm.com/docs/en/zos/3.2.0?topic=sp-status-panel-st)
- Describes the types of job output files and their information sources. [IBM z/OS JES2 system data sets](https://www.ibm.com/docs/en/zos/3.1.0?topic=punches-jes2-system-data-sets)
- Shows job generation, submission and output access in IBM Developer for z/OS. [IBM Developer for z/OS track a submitted JCL job](https://www.ibm.com/docs/en/developer-for-zos/17.0.x?topic=jcl-generating-submitting-tracking-viewing-output)
- Shows VS Code-based job submission and retrieving z/OS job output. [IBM Z Open Editor and Zowe submit JCL](https://ibm.github.io/zopeneditor-about/Docs/zowe_submitjcl.html)
- Describes a build tool that integrates host application builds into Git-based workflows. [IBM Dependency Based Build](https://www.ibm.com/products/dependency-based-build)
