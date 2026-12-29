# CICS Module 07 · Read the Banking KSDS

[Open the lesson](../../modules/module-07-read-ksds.html) for the line-by-line explanations.

## Prepare and run

Use the verified Module 02 BANKIN and private host libraries. Have the owner assign a fresh account cluster and a read-only FILE in the training region. Check the deployment against B04SET.

[Banking data and host guide](../banking/README.md)

- Retrieve the Module 02 BANKIN staging results. Verify all three FB 34 rows against the COBOL Module 15 account input and agree on an unused private cluster name such as ZUSER.CICS.TRN.V007.ACCTS.
- Reserve BQACCT and group BNKF07 for the private local FILE. Obtain BQ07, BNKQ07 and BNKD07 for the inquiry. Arrange region access to the cluster and the matched B04SET map pair, BQSTATE, DFHAID and BKACCT.
- Submit the private allocation and load job. Check the executed steps, the three records and the catalog attributes before handing the file to the region owner.
- Follow the FILE worksheet, build BNKQ07, review the expanded procedure and promote the accepted program object. Confirm installed resource routing in the target region.
- Run 10001, 20002, 15000, 12A45 and 30003 in order. Complete the Clear and PF3 checks, then attach the service trace analysis to your lab evidence.

## Load the account master and open BQACCT

Trace a display key through a fixed sequential record, the catalog and the installed read-only FILE.

[Private cluster allocation and load](../../labs/module07/C07L01_SEED.jcl) · [Owner FILE definition and open worksheet](../../labs/module07/C07L01_FILES.txt) · [Expected result](expected-01.txt)

The private cluster contains exactly three sorted 34-byte rows. The active local definition points at that generation.

- Confirm the three Module 02 BANKIN records in ISPF with COLS ON. If missing, run C02L02_STAGE once under a fresh assigned name.
- Reserve an unused SMS cluster, an isolated development group and the local resource BQACCT. Replace ZUSER and site options across the deck and owner sheet.
- Submit as C07L01, inspect the definition and load in SDSF, then give the region owner the accepted spool and DSNAME.
- Compare the three PRINT images character for character. Record the catalog name, data and index components and the active CICS DSNAME.
- If the load is partial, hold installation and request a fresh name after diagnosis. Keep the original evidence.

## Compile and deploy the keyed inquiry

Replace the compiled table with one file buffer, then connect the transaction to the installed read-only FILE.

[Integrated translation, compile and bind](../../labs/module07/C07L02_BUILD.jcl) · [KSDS account copybook](../../labs/module07/BKACCT.cpy) · [Online COBOL program](../../labs/module07/BNKQ07.cbl) · [Region owner deployment worksheet](../../labs/module07/C07L02_DEPLOY.txt) · [Expected result](expected-02.txt)

The initial task prompts for a key. A second task proves that the deployed program can reach Grace through file control.

- Use Module 02 private FB 80 libraries, approved JOB parameters and site procedure names. Transfer source as host text once, retaining columns and case.
- Review every expanded step in SDSF, including procedure overrides, diagnostics and binder output. Record the accepted version and release ticket.
- Stage COPYLIB(BKACCT), Module 05 BQSTATE and the generated Module 04 B04SET. Retain the matching physical map and site DFHAID. Upload SOURCE(BNKQ07) and the build member to JCL(C07L02).
- Submit the build and check the integrated translator, compiler and binder before using the deployment sheet. Reserve BNKD07, BNKQ07 and BQ07.
- Compare the compiler COPY listing with the actual record and screen layouts and verify the binder target is in the approved LOAD path.
- Have the owner verify the initial program, file, map and transaction in the serving region. Save the promotion evidence with the smoke result.

## Prove exact matches and safe misses

Compare a business miss with malformed input and a service exception. Capture the file request and the visible screen on each turn.

[3270 inquiry and trace worksheet](../../labs/module07/C07L03_KEYS.txt) · [Expected result](expected-03.txt)

Only matching rows populate the account panel. History survives a miss and Clear removes it.

- Begin on an empty screen with the accepted BQ07 revision. Use a private training terminal and an approved trace or instructor walkthrough.
- Read NOTE lines as actions. Use the supplied exception as a paper trace when a controlled fault environment is unavailable.
- Count four keyed READs for the five typed entries. Use the protected log to correlate a service event with READ, region, task and timestamp.
- Capture both a zero balance and an empty result to demonstrate the business difference.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The keyed inquiry gives the project a way to check one balance against the original COBOL opening data. Module 08 follows those same keys in order. The transfer exercise uses a separate recoverable copy so you can compare it with this read-only baseline.

## Technical references

- Compare an exact direct request with a generic key or a lower bound. [IBM · Direct reading using READ](https://www.ibm.com/docs/en/cics-ts/6.x?topic=records-direct-reading-using-read-command)
- Check command options, primary responses and documented secondary detail. [IBM · EXEC CICS READ](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-read)
- Review local VSAM operations, DSNAME, access mode and opening behavior. [IBM · FILE resource definitions](https://www.ibm.com/docs/en/cics-ts/6.x?topic=attributes-file-resource-definitions)
- Trace the accepted program into the library searched by the target region. [IBM · Installing application programs](https://www.ibm.com/docs/en/cics-ts/6.x?topic=applications-installing-application-programs)
- Verify key length, byte offset and fixed record size for the account master. [IBM · DEFINE CLUSTER options](https://www.ibm.com/docs/en/zos/3.1.0?topic=dcp-optional-parameters-1)
- Match the identifier presented to file control to the primary key. [IBM · Identifying VSAM records](https://www.ibm.com/docs/en/cics-ts/6.x?topic=rrds-identifying-vsam-records)
- Review input and output data sets and the restrictions for loading records. [IBM · IDCAMS REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro)
- Distinguish a saved group from the resources installed in the development region. [IBM · CEDA INSTALL](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-install)
- Read installed file status and reconcile the effective data set association. [IBM · CEMT INQUIRE FILE](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-cemt-inquire-file)
- Distinguish empty mapped input and ordinary input from exceptional receipt. [IBM · EXEC CICS RECEIVE MAP](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-receive-map)
- Keep the next inquiry turn tied to a compact versioned COMMAREA. [IBM · EXEC CICS RETURN](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-return)
- Compare fixed record length and the application receiving area. [IBM · Using CICS commands to read records](https://www.ibm.com/docs/en/cics-ts/6.x?topic=operations-reading-records)
- Capture a technical result before another command replaces the response fields. [IBM · RESP and RESP2 options](https://www.ibm.com/docs/en/cics-ts/6.x?topic=conditions-resp-resp2-options)
- Follow the complete output screen and its field reset behavior. [IBM · EXEC CICS SEND MAP](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-send-map)
- Compare the local procedure with the sample integrated translator and binder stages. [IBM · Sample JCL to install COBOL application programs](https://www.ibm.com/docs/en/cics-ts/6.x?topic=programs-sample-jcl-install-cobol-application)
