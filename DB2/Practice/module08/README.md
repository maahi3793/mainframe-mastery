# Db2 Module 08 · Compile, Bind & Run

[Open the lesson](../../modules/module-08-compile-bind-run.html) for the full source and physical-line explanations.

## Prepare and run

1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.
2. Run the build, bind and execution jobs in order. Use approved private libraries and Db2 names. Verify the artifacts and step results at each handoff before submitting the next job.
3. Review the execution diagnostics and compare the expected application records or build evidence.

[COBOL source for DB07L01](../../labs/module07/DB07L01.cbl)

### Module preparation

- Use an approved Db2 for z/OS training subsystem, private source/DBRM/program libraries, and distinct authorized collection and plan names. Record site substitutions before submission.
- Use source DB07L01.cbl from Module 07 and the unchanged original banking fixture from COBOL Module 15 and JCL Module 17.
- Ask the training installation which compiler, Db2, and Language Environment libraries, device unit, job card settings, and user identities apply to each step.

### Module run steps

- Run DB08L01 only after the private libraries and verified source are ready. Require normal RC 0 for CBL and LKED and retain the two generated members from this build.
- After checking the Lab 1 artifacts, run DB08L02. Require normal RC 0 for PKG and PLAN, confirm the actual qualifier, DBRM input, subsystem, package and package list from the listings and authorized evidence.
- After both checks, run DB08L03. Compare APPLOG with the reference and inspect RUNDB step status, SYSTSPRT and SYSOUT separately.

## Create a matched DBRM and program object

Feed the Module 07 DB07L01 banking lookup to one Enterprise COBOL compile with the Db2 coprocessor. Bind its passed object with the TSO language interface using IEWL.

[Lab source](../../labs/module08/DB08L01_BUILD.jcl) · [Expected evidence](expected-build.txt)

Compare the compile and binder listings and the two named members against the checklist. CBL and LKED should each end normally at RC 0, with both members tied to this build.

### Before you run

- Replace the JOB settings, example data set names and authorized library placeholders with their approved training equivalents.
- Upload the Module 07 file DB07L01.cbl into the private source PDS or PDSE as DB07L01. Use approved ASCII-to-host text conversion with FB 80 source records and preserve all fixed-format columns.
- Use the installation’s Enterprise COBOL compiler, Db2 coprocessor and defaults libraries, Language Environment runtime and binder libraries, and approved disk unit. Match the site’s effective memory and library requirements.
- Use your installation’s Enterprise COBOL compiler, Db2 coprocessor and defaults libraries, LE binder library and approved disk unit. Follow the installation’s requirements for compatible maintenance and encoding.

### Inspect

- Read CBL SYSPRINT for the actual source member, SQL coprocessor and OUTDD option evidence, return code and SQL/COBOL diagnostics. Confirm creation of the DBRM from this submission.
- LKED should run only after CBL RC 0. Verify its listing contains the DSNELI include and the DB07L01 output and has no unresolved-external diagnostics.
- Retain job ID, submitted deck, source revision, both generated members and their build identity. Treat a missing member, a bypassed step or a nonzero return as an incomplete pair. The reference file is a checklist.

## Bind the package and its plan in order

Consume the checked DBRM from Lab 1 and build a private package, then establish the package-list entry for a separately named local application plan.

[Lab source](../../labs/module08/DB08L02_BIND.jcl) · [Expected evidence](expected-bind.txt)

Expect PKG RC 0 followed by PLAN RC 0 on the chosen training subsystem. Verify the acted-on DBRM library/member, qualifier, package and plan package list using the listings and authorized catalog evidence.

### Before you run

- Replace the JOB settings, example data set names and authorized library placeholders with their approved training equivalents.
- Use only the checked Lab 1 DBRM from the same build as the retained program object. Replace DBT1 consistently in both DSN commands and in Lab 3.
- Provision the original banking tables in the approved training schema and use that schema for QUALIFIER. The approved package owner needs the appropriate rights for the static statements. Obtain the site’s authorization for the designated private package and plan names.
- Select unused collection B08C001 and plan B08P001 or replace both consistently with site-approved unique training names. Keep ACTION(ADD) for a create-only rehearsal.

### Inspect

- Read PKG SYSTSPRT and bind diagnostics for the actual subsystem, DBRM, package name and qualification. Verify policy and identity with the submitted/processed deck and authorized catalog evidence when available. A return code alone cannot prove that the intended qualifier or member was used.
- Read PLAN SYSTSPRT for success of the intended plan and its exact PKLIST. A package addition can have succeeded even when its later plan creation failed. Record each resulting artifact separately.
- If PKG did not finish normally at RC 0, PLAN must stay bypassed. If either stage or evidence is incomplete, hold Lab 3. Check the actual persisted objects before a fresh attempt using authorized names. The reference file describes milestones rather than command output.

## Run the banking lookup using the checked plan

Attach the compiled Module 07 program to the approved Db2 subsystem and run its found/missing lookups through the plan established in Lab 2.

[Lab source](../../labs/module08/DB08L03_RUN.jcl) · [Expected evidence](expected-run.txt)

Expect RUNDB normal RC 0 and two logical COBOL records on APPLOG. The first proves the account lookup and the second shows the program handled the planned SQLCODE +100. Inspect DSN and LE diagnostics separately.

### Before you run

- Replace the JOB settings, example data set names and authorized library placeholders with their approved training equivalents.
- Confirm the checked Lab 1 program member and DBRM are a pair and that Lab 2 completed both expected binds on the run subsystem. Use your approved execution identity with authority for the selected plan.
- Use the same private LOAD library and plan name recorded from the preceding jobs. Match the Db2 and Language Environment runtime libraries to the installation. Follow site policy for private STEPLIB concatenation or system runtime placement.
- The program reads the original training master. Verify account 10001 and the absent key 99999 in the schema bound with QUALIFIER before submission.

### Inspect

- Compare the two expected APPLOG records in order after host text conversion. Preserve the leading zeros, separators and the name’s internal space. The expected file contains only program output.
- Retain RUNDB step completion, DSN SYSTSPRT and LE SYSOUT separately. A submit acknowledgement, an available plan or an allocated spool DD does not prove application execution.
- If the run errors or the lines differ, capture SQLCODE or loader/attachment evidence and the actual subsystem, selected plan, package list, load member and build identity before any rerun.

## Notes and boundaries

- The JOB, device, schema, subsystem and library names are training placeholders. Their approved replacements and commit/authorization policies come from the target installation.
- Preserve the three separate run identities because JES state is not shared across submissions.
- Listings and success checklists specify expected behavior. Host program and package generation, authorization and execution require an approved Db2 for z/OS training target.
- The programs read the supplied banking master snapshot. The qualification and package examples apply to this static SQL and TSO attachment route.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The run deck compiles and executes the Module 07 lookup against the original accounts from COBOL Module 15 and JCL Module 17. It proves that host and database artifacts are ready to read the same opening snapshot. Modules 09 and later use the preparation chain for cursor scans and reconcile the original twelve physical transactions against their known outcomes.

[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Technical references

- Program preparation, SQL processing and the application-loading path. [Preparing an application to run on Db2 for z/OS](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=zos-preparing-application-run-db2)
- Integrated SQL processing and DBRM output. [Processing SQL statements by using the Db2 coprocessor](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=preparation-processing-sql-statements-by-using-db2-coprocessor)
- Where to specify the COBOL SQL coprocessor options. [Db2 SQL processing options](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=preparation-options-sql-statement-processing)
- Nested apostrophes in a JCL PARM. [IBM Enterprise COBOL SQL coprocessor PARM quoting](https://www.ibm.com/support/pages/what-correct-syntax-sql-coprocessor-option-exec-parm-statement-using-ibm-enterprise-cobol)
- Compiler load module and required DD examples. [Writing JCL to compile Enterprise COBOL programs](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=jcl-writing-compile-programs)
- SYSUT1 through SYSUT15 and temporary SYSMDECK with NOMDECK. [Enterprise COBOL 5 and 6 JCL and packaging changes](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=6-jcl-packaging-changes-enterprise-cobol-5)
- Naming and explicit replacement behavior in the binder output library. [IBM Binder NAME control statement](https://www.ibm.com/docs/en/zos/3.1.0?topic=reference-name-statement)
- The sample COBOL batch application uses DSNELI. [Db2 sample applications in TSO](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=zos-sample-applications-in-tso)
- Package creation from a DBRM and required authorization. [BIND PACKAGE subcommand](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=commands-bind-package-dsn)
- Static schema qualification when SQL is bound. [Db2 unqualified object name resolution](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=elements-unqualified-object-name-resolution)
- Local object and privilege validation at bind or run. [VALIDATE bind option](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=services-validate)
- Package creation policy when SQL errors occur. [SQLERROR bind option](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=services-sqlerror)
- Static SQL authorization and bind validation. [Validating authorization to execute plans or packages](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=ownership-validating-authorization-executing-plans-packages)
- Authoritative package-list evidence when catalog access is available. [SYSPACKLIST catalog table](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=tables-syspacklist)
- Package qualifiers, identity, consistency token and options. [SYSPACKAGE catalog table](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-syspackage)
- Plan add and explicit package-list setup. [BIND PLAN subcommand](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=commands-bind-plan-dsn)
- Conditional execution of subsequent job steps. [JCL IF/THEN/ELSE/ENDIF statement constructs](https://www.ibm.com/docs/en/zos/3.1.0?topic=steps-using-ifthenelseendif-statement-construct)
- DSN attaches to a subsystem and runs a named program, plan and library. [Running TSO application programs](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=db2-running-tso-application-programs)
- IKJEFT1B termination and return-code behavior. [TSO/E EXEC statement and TMP entry points](https://www.ibm.com/docs/en/zos/3.1.0?topic=execution-exec-statement)
- DSN attachment and returned status of commands and RUN applications. [The DSN command processor](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=zos-dsn-command-processor)
- COBOL DISPLAY routed to the OUTDD destination. [Displaying COBOL values using DISPLAY](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=data-displaying-values-screen-in-file-display)
- Missing package diagnosis, token and plan evidence. [SQLCODE -805](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-805)
- SCEERUN and SCEERUN2 at compile when outside system library search scope. [Enterprise COBOL compiler library requirements](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=compilers-changes-in-enterprise-cobol-zos-51)
- Required fixed record layouts for SYSIN and the compiled object deck. [COBOL compiler data set record lengths and block sizes](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=zos-logical-record-length-block-size)
