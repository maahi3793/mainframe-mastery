# CICS Module 08 · Browse and Page Through Accounts

[Open the lesson](../../modules/module-08-browse-accounts.html) for the line-by-line explanations.

## Prepare and run

Keep the Module 07 read-only account file open for browsing. Assemble B08SET and compile the matching program against its generated map before deployment. Capture each page on a 24×80 screen.

[Banking data and host guide](../banking/README.md)

- Repeat BQ07 for the opening accounts. Have the file owner confirm the private BQACCT mapping, browse permission and read-only operating window for the three-record fixture.
- Reserve B08SET, BNKQ08, BQ08 and BNKD08 in the development region. Identify the Module 02 libraries, matching BKACCT and BQSTATE, the site's map and COBOL procedures and a 24 by 80 training terminal.
- Assemble B08SET in Lab 1 and compare the symbolic field lengths with the two physical row positions.
- Build BNKQ08 in Lab 2, check the compile and binder listings and have the region owner activate the accepted map and program together.
- Follow Lab 3 on a fresh BQ08 terminal. Record the keys, responses, saved next key, rows and end of each browse. Recheck BQ07 and exit.

## Build the two-row account map

Give a range request one editable starting ID and two protected lines with enough space for full account balances.

[Range and paging map source](../../labs/module08/B08SET.bms) · [Two-pass BMS build](../../labs/module08/C08L01_MAP.jcl) · [Expected result](expected-01.txt)

One build supplies the physical display and the interface needed by BNKQ08. The generated field names are checked in the listing.

- Verify the BQACCT load and browse permission from Module 07. Reserve B08SET and stage the macro cards as SOURCE(B08SET) with no tab expansion.
- Submit the site-adjusted map job in ISPF, then use SDSF to check both DFHMAPS passes, assembler messages and the physical link step.
- Compare the initial cursor attribute, input stop and two protected output positions with your map listing.
- Record the physical member and symbolic copybook as one release. The screen becomes visible when Lab 2 installs its consumer.

## Build a bounded browse per terminal task

Read at most three records, save a five-byte continuation and release the browse before sending the panel.

[Integrated translation, compile and bind](../../labs/module08/C08L02_BUILD.jcl) · [Online COBOL program](../../labs/module08/BNKQ08.cbl) · [Region owner deployment worksheet](../../labs/module08/C08L02_DEPLOY.txt) · [Expected result](expected-02.txt)

The opening task displays two rows and retains the first undisplayed key for the next task.

- Use Module 02 private FB 80 libraries, approved JOB parameters and site procedure names. Transfer source as host text once, retaining columns and case.
- Review every expanded step in SDSF, including procedure overrides, diagnostics and binder output. Record the accepted version and release ticket.
- Compile SOURCE(BNKQ08) with B08SET from Lab 1, BKACCT from Module 07, BQSTATE and site DFHAID. Install B08SET and BNKQ08 together in the private development group.
- Compare the active BQACCT with Module 07 and ensure READ and BROWSE are enabled. Submit C08L02 and use the region owner sheet after release.
- Compare the compiler COPY listing with the actual record and screen layouts and verify the binder target is in the approved LOAD path.
- Have the owner verify the initial program, file, map and transaction in the serving region. Save the promotion evidence with the smoke result.
- Verify the third key in the outgoing state at RETURN and the matching request ID on all browse commands.

## Page, seek and inspect the browse lifetime

Use an approved execution trace to relate PF actions to task boundaries and returned keys.

[Terminal paging and trace cards](../../labs/module08/C08L03_PAGE.txt) · [Expected result](expected-03.txt)

A fresh task repositions for each page. Exhaustion, a gap and input rejection have different command sequences.

- Start from an empty screen. Where allowed, use CEDF on your own terminal to inspect the CICS calls, then run the same sequence at normal speed.
- Record the task number, requested bound, returned keys including lookahead, ENDBR and seven bytes at RETURN for each page.
- For 15000 count two good reads plus ENDFILE. At 40000 record whether positioning already returned NOTFND or a started browse exhausted on the first read.
- Check that ENDBR runs once per successful STARTBR and that an extra PF8 after exhaustion issues no file command.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

A teller can now find an account by range and verify its exact ID in BQ07. In Module 09, the transfer program works against private recoverable files and reads each selected account again for update. A balance observed during a browse may have changed before a transfer starts.

## Technical references

- Compare the exact-key inquiry with positioning at a lower bound. [IBM · Direct reading](https://www.ibm.com/docs/en/cics-ts/6.x?topic=records-direct-reading-using-read-command)
- Review full-key positioning, GTEQ, REQID and the conditions raised when starting. [IBM · EXEC CICS STARTBR](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-startbr)
- Confirm browse permission on the installed training resource. [IBM · FILE resource definitions](https://www.ibm.com/docs/en/cics-ts/6.x?topic=attributes-file-resource-definitions)
- Match the complete RIDFLD area to the KSDS prime key. [IBM · Identifying VSAM records](https://www.ibm.com/docs/en/cics-ts/6.x?topic=rrds-identifying-vsam-records)
- Trace the lifetime of a browse and the consequences of changing its position. [IBM · Sequential reading (browsing)](https://www.ibm.com/docs/en/cics-ts/6.x?topic=records-sequential-reading-browsing)
- Check how the next transaction and its COMMAREA are associated with a terminal. [IBM · EXEC CICS RETURN](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-return)
- Follow the physical and symbolic map generation paths. [IBM · Installing map sets and partition sets](https://www.ibm.com/docs/en/cics-ts/6.x?topic=applications-installing-map-sets-partition-sets)
- Verify the map object selected at run time. [IBM · Installing physical map sets](https://www.ibm.com/docs/en/cics-ts/6.x?topic=sets-installing-physical-map)
- Review output areas, erase and keyboard control. [IBM · EXEC CICS SEND MAP](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-send-map)
- Compare the supplied COBOL procedure with the site's build job. [IBM · Sample JCL to install COBOL application programs](https://www.ibm.com/docs/en/cics-ts/6.x?topic=programs-sample-jcl-install-cobol-application)
- Check which group members are installed together. [IBM · The CEDA INSTALL command](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-install)
- Inspect input length, no-data keys and MAPFAIL. [IBM · EXEC CICS RECEIVE MAP](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-receive-map)
- Check returned keys, record areas and end-of-file behavior. [IBM · EXEC CICS READNEXT](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-readnext)
- Validate the fixed record and receiving capacity. [IBM · Using CICS commands to read records](https://www.ibm.com/docs/en/cics-ts/6.x?topic=operations-reading-records)
- Identify a browse for cleanup and inspect its independent responses. [IBM · EXEC CICS ENDBR](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-endbr)
- Preserve the initial failure before testing cleanup. [IBM · RESP and RESP2 options](https://www.ibm.com/docs/en/cics-ts/6.x?topic=conditions-resp-resp2-options)
- Study repositioning within an active request. [IBM · EXEC CICS RESETBR](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-resetbr)
- Explore the requirements of backward traversal. [IBM · EXEC CICS READPREV](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-readprev)
- Inspect application commands and responses in an authorized test session. [IBM · CEDF](https://www.ibm.com/docs/en/cics-ts/6.x?topic=cedy-cedf)
