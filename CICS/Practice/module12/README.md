# CICS Module 12 · COBOL, CICS, and Db2

[Open the lesson](../../modules/module-12-cobol-cics-db2.html) for the line-by-line explanations.

## Prepare and run

Use the held Db2 bank fixture, the matched Module 04 B04SET release and an approved training CICS Db2 attachment. Reserve private build, collection and plan names. Obtain resource and bind reviews before releasing BQ12.

[Banking data and host guide](../banking/README.md)

- Bring the approved physical B04SET and its matching COPY member from CICS Module 04, along with the terminal workflow from Modules 05 and 08.
- Use the Db2 Module 01 bank fixture and review Db2 Modules 07–09 for embedded SQL, JCL and cursor basics. Arrange private program and package names with the region and Db2 owners.
- Record the control totals, three per-account source sequences and route sheet before compilation.
- Inspect the expanded compile, binder, package and plan results. Record the DBRM revision and approved executable as one release.
- Have the owner install the matched runtime route. Run the 3270 acceptance sequence and the three desk incidents. Attach operator and database evidence separately.

## Build an independent history control

Turn the original 12 input records into an answer sheet for the online inquiry. Identify exactly which SQL objects and CICS route the program will need.

[Read-only fixture and history controls](../../labs/module12/C12L01_CHECK.sql) · [Deployment and access worksheet](../../labs/module12/C12L01_ROUTE.txt) · [Expected result](expected-01.txt)

The opening control has three accounts. A one-to-one join returns nine history rows for Grace. The source line identifies each occurrence, including both copies of 00000008.

- Open DB2/Practice/bank-fixture/README.md at the course root. If a private fixture is missing, follow its instructor-approved setup.sql workflow once in a fresh schema and confirm the accepted load is committed.
- Use an authorized SPUFI session or equivalent in Db2 for z/OS. Verify the current schema before running these unqualified statements. Enter the CEMT inquiries only in the approved training region.
- Execute each statement, save the results separately and compare keys before comparing screen labels. Preserve the original schema and rows.
- Write down the rejected reason on lines 6, 7, 8, 9 and 12. Explain the self-transfer, the duplicate pair and the difference between a zero and an unparseable amount.
- Repeat the last query with both literals set to 20002 and then 30003. Save the returned source lines for Lab 3. Stop if the screen target and control target represent different fixture snapshots.

## Compile one online program and bind the matching SQL

Prepare BNKQ12 with the integrated translator and coprocessor, then prove which runtime SQL the binder and Db2 jobs selected.

[CICS COBOL history inquiry with static SQL](../../labs/module12/BNKQ12.cbl) · [Integrated COBOL, CICS and Db2 build](../../labs/module12/C12L02_BUILD.jcl) · [Static package and plan in an unused namespace](../../labs/module12/C12L02_BIND.jcl) · [Expected result](expected-02.txt)

One accepted translation produces a DBRM and its companion program. The package binds in the agreed schema and the new plan includes that exact member.

- Use the private SOURCE, COPYLIB and LOAD allocations from Module 02. Add a fresh DBRM PDS or PDSE with FB 80 members per Db2 Module 08. Match the B04SET copy from Module 04 to its installed physical map. Supply DFHAID from the current CICS release.
- Upload the COBOL member as BNKQ12 with columns 1 to 6 blank and no sequence numbers past column 72. Save the two jobs in separate JCL members, for example C12MAKE and C12BIND. Check compiler and binder DD names with the site procedure.
- Check that no unrelated package already uses these labels. Submit C12MAKE in ISPF. In SDSF inspect JESJCL and both listings. After the owner accepts the build, have the authorized binder submit C12BIND. Stop and resolve any bypassed step or nonzero code before deploying.
- Capture both build identifiers, binder cross-reference lines, collection, program, application plan, qualifier, version and package consistency token. Compare them with the promotion manifest.
- On paper, let the compiler fail while a prior object remains in LOAD. Explain how the build gate, separate bind approval and release identity prevent an old executable from passing as the new build.

## Install the route and prove the held history

Follow the task through the region attachment, prove both transfer directions and isolate an apparent release failure using the actual program and package pair.

[Region activation and backout checklist](../../labs/module12/C12L03_DEPLOY.txt) · [3270 acceptance script and incident worksheet](../../labs/module12/C12L03_TEST.txt) · [Expected result](expected-03.txt)

The opening inquiry and PF8 visits reproduce all held input rows for each selected account. Duplicate IDs remain separate and a missing amount never reuses an earlier display.

- Obtain the owner’s approval for a local training region with its existing Db2 attachment and empty resource names. Match every identifier with the route sheet from Lab 1, and verify both Lab 2 jobs and security approvals.
- Use CEDA and CEMT with the region owner or the managed equivalents on your site. Send NOTE lines to the reviewer as actions. Reserve a 24 by 80 terminal for the walkthrough.
- Run the terminal script for a complete pass. The three exceptions are desk traces. Preserve service availability and keep troubleshooting separate from the accepted build.
- Compare source positions and statuses with the original control, then explain why the sum of the three screen row counts exceeds the number of input records by one.
- Save the first failing SQL operation, SQLCODE, SQLSTATE, warning byte, CICS task number, subsystem and loaded revision. Label simulated faults separately from region events.
- Give the release owner a pass or hold recommendation backed by one successful continuation, one known end of data and the matching package evidence.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

Use COBOL Module 15 and the JCL held input to prove what arrived. Db2’s original outcome table supplies the audit decision for each record. The Module 09 online transfer uses separate recoverable files. Its status is outside this history. At capstone handover, label each piece of evidence by business reference and run generation.

## Technical references

- Check the online preparation sequence for the language and translator installed at your site. [IBM · CICS Db2 program preparation](https://www.ibm.com/docs/en/cics-ts/6.x?topic=production-cics-db2-program-preparation)
- Check the compiler integration, release libraries and online interfaces. [IBM · Using the integrated CICS translator](https://www.ibm.com/docs/en/cics-ts/6.x?topic=translator-using-integrated-cics)
- Compare the order of the CICS interface and object deck with the private binder job. [IBM · Using your own job streams](https://www.ibm.com/docs/en/cics-ts/6.x?topic=programs-using-your-own-job-streams)
- Trace static SQL from the DBRM to a package and a plan. [IBM · Binding application packages and plans](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=zos-binding-application-packages-plans)
- Check the differing package and plan execution contexts. [IBM · Authorization checking for executing packages](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=applications-authorization-checking-executing-packages)
- Look up the installed entry, plan and thread settings. [IBM · CEMT INQUIRE DB2ENTRY](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-cemt-inquire-db2entry)
- Resolve an individual transaction association and understand routing to a dedicated entry. [IBM · DB2TRAN resource definitions](https://www.ibm.com/docs/en/cics-ts/6.x?topic=attributes-db2tran-resource-definitions)
- Check how terminal input length and the current attention key affect a new task. [IBM · EXEC CICS RECEIVE MAP](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-receive-map)
- Review how the next task receives the saved bytes after terminal output. [IBM · EXEC CICS RETURN](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-return)
- Follow the declaration, open, fetch and close sequence on Db2 for z/OS. [IBM · Row retrieval with a cursor](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=applications-row-retrieval-cursor)
- Check target order, indicators and end-of-data rules. [IBM · Db2 FETCH statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-fetch)
- Match external COBOL storage to SQL types and nullable values. [IBM · Db2 host variables](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=v-host-variables)
- Read statement status and the SQL warning byte before executing cleanup. [IBM · SQLCODE and warning conditions](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=conditions-sqlcode)
- Compare package resolution, collection, token and effective plan evidence. [IBM · Db2 message for SQLCODE -805](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-805)
- Interpret incompatible preparation timestamps when this code is reported. [IBM · Db2 message for SQLCODE -818](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=codes-818)
- Check why a nullable expression needs an indicator before displaying it. [IBM · Db2 message for SQLCODE -305](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=codes-305)
