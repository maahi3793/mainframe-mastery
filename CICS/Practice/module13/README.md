# CICS Module 13 · Debugging and Production Triage

[Open the lesson](../../modules/module-13-debugging-triage.html) for the line-by-line explanations.

## Prepare and run

Use the opening BQACCT and BKACCT in an isolated local training region. Reserve BQ13, the optional owner-controlled BF13 route and the missing FILE name. Bring the matching object listing and arrange the private four-card batch replay. Use the supplied desk case when live debugging is unavailable.

[Banking data and host guide](../banking/README.md)

- Reuse the Module 07 private read-only opening image, FILE BQACCT and BKACCT from its COPYLIB. Bring the host source, JCL and release libraries from Module 02.
- Ask the instructor to reserve the private diagnostic routes, arrange the CICS COBOL build and authorize one 3270 EDF demonstration. A supplied trace supports the desk alternative.
- Collect the opening controls. Assemble the Lab 1 build record, have the private group installed and run the four requests on clear screens.
- Trace each command boundary. Use the extra region-owner route only under the worksheet preconditions. Retire the alternate definition when finished.
- Work the older-release incident excerpt and run the batch replay with four fixed cards. Preserve the two evidence streams separately.

## Prove the last working inquiry

Build an instrumented copy of the read-only inquiry. Check the installed transaction and distinguish three terminal outcomes before tracing commands.

[Instrumented one-turn inquiry](../../labs/module13/BNKQ13.cbl) · [Online build and evidence member](../../labs/module13/C13L01_BUILD.jcl) · [Initial release worksheet and baseline](../../labs/module13/C13L01_HOST.txt) · [Expected result](expected-01.txt)

One task receives the request, at most one keyed read occurs, and the final screen contains either the selected record or a single message. Read the sample after trimming right padding only.

- Use the private Module 02 libraries with the Module 07 file and BKACCT. Allocate the new group and program names with the instructor. Keep the opening image locked to this test generation.
- Upload the COBOL member in host text and stage C13L01 as a JCL member. Check the JOB card, DFHZITCL equivalents and local names. Ask for an integrated CICS translation with EDF support, SOURCE, MAP and OFFSET plus the binder map using the approved procedure controls.
- In ISPF submit the build. In SDSF locate the actual job ID. Check JESJCL, the translator and compiler messages, effective options, COPY expansion, binder RC and output identity before the owner promotes the private object. Follow the host worksheet with approval in the serving region.
- Save the three account outcomes, the original five input positions on the validation case and one map-to-program release correlation. Record any host-specific step RCs individually.
- Use Lab 2 to establish the actual READ counts rather than inferring a command solely from its screen.

## Catch the first failure before SEND replaces it

Compare a missing ID with an undefined local FILE. Record task and response evidence before advancing to the next command.

[Owner setup and observation sequence](../../labs/module13/C13L02_TRACE.txt) · [Simulated task cards for response reconstruction](../../labs/module13/C13L02_CASES.txt) · [Expected result](expected-02.txt)

The normal route treats absence as a business outcome. The controlled route saves an infrastructure response before its next successful terminal command.

- Use the accepted Lab 1 program and save its build ID. Reserve the missing name and BF13 only with the instructor in an isolated local region. Keep BQACCT enabled under the original mapping.
- For a host run the operator controls EDF access, routes, diagnostic output and cleanup. For a desk run follow the second file as a timeline. Mark your evidence source in both cases.
- Use a clear screen between requests. Advance using the displayed EDF controls. If EDF access is restricted, annotate the supplied command snapshots and request a trainer demonstration.
- Compare the invalid-input path and the valid miss. Explain why a MOVE or PERFORM has no separate EXEC command boundary at which EDF must stop.
- Hand off the command name, response pair and resource for task 4813. Identify the task that proves ordinary access still works without modifying an installed file.

## Match an ASRA to the correct listing and test the guard

Use a synthetic program check to choose a source statement. Run a separate batch replay that demonstrates the safe conversion boundary without updating the online master.

[Synthetic fault summary and two candidate builds](../../labs/module13/C13L03_CASE.txt) · [Private batch replay of the post-READ format guard](../../labs/module13/BK13PLAY.cbl) · [Offline compile, link and four-image test](../../labs/module13/C13L03_PLAY.jcl) · [Expected result](expected-03.txt)

The old instruction range points to an unsafe edit. The standalone test accepts the three opening rows and holds the fourth card. The host result is a predicted logical comparison.

- Work the supplied case on paper. Its older BNKQ13 is an invented incident revision. The current Lab 1 program already contains the numeric guard. No real task needs to abend for this exercise.
- Stage SOURCE(BK13PLAY) and submit a private copy of C13L03 with the approved batch procedure. Confirm COPYLIB(BKACCT), GO.SYSIN and compile procedure overrides. Preserve the first 34 positions of the three original cards and the one deliberately damaged control.
- In SDSF locate C13PLAY by job ID, examine the expanded steps, save the compiler listing, then compare the GO display with the raw card positions. Keep the offline listing and the illustrative incident listing separately identified.
- Mark which part of the cause is demonstrated by bytes and which part is still an upstream hypothesis. Explain why offset 29A in tag 819B is irrelevant to task 4811 in LABB.
- Write a handoff with impact, containment, first failure, release identity, evidence from the replay, owner of the next check and criteria to reopen. Include one zero-amount control.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The COBOL Module 15 opening records, JCL Module 17 account contract and CICS Module 07 lookup give the same positive controls. The diagnostic exercise reads only opening rows. Preserve the confirmed version, first failing command and replay results for the release review in Module 14 and the operational handover in Module 15.

## Technical references

- Use the mode, screen prompts and exit keys documented for EDF on your host. [IBM · CEDF, CEDG, CEDX and CEDY](https://www.ibm.com/docs/en/cics-ts/6.x?topic=transactions-cedf-cedg-cedx-cedy)
- Check input length and the bytes delivered to the terminal program. [IBM · RECEIVE for logical 3270 input](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-receive-3270-logical)
- Review the send length, erase, keyboard and completion options. [IBM · EXEC CICS SEND TEXT](https://www.ibm.com/docs/en/cics-ts/5.6.0?topic=summary-send-text)
- Look up 13/80 and 12/1 for this local, full-key VSAM request. [IBM · EXEC CICS READ](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-read)
- Determine how to test command success and when a secondary response carries meaning. [IBM · RESP and RESP2 options](https://www.ibm.com/docs/en/cics-ts/6.x?topic=conditions-resp-resp2-options)
- Find saved definitions by name and group with the owner. [IBM · CEDA DISPLAY](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-display)
- Check file attributes and the active mapping in the executing region. [IBM · INQUIRE FILE](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-inquire-file)
- Look up the live starting program and the current state of the ID. [IBM · CEMT INQUIRE TRANSACTION](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-cemt-inquire-transaction)
- Identify runtime fields to correlate with the active release manifest. [IBM · INQUIRE PROGRAM](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-inquire-program)
- Read the region evidence available after a program check and work with the offset reported for the correct release. [IBM · DFHSR0001](https://www.ibm.com/docs/en/cics-ts/6.x?topic=messages-dfhsr0001)
- Understand how the site captures, suppresses and retains diagnostic evidence. [IBM · Taking CICS transaction dumps](https://www.ibm.com/docs/en/cics-ts/6.x?topic=dumps-taking-cics-transaction)
- Locate the offset and statement map in an Enterprise COBOL compiler listing. [IBM · OFFSET](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=ecco-offset)
- Check which debugging aids and listing combinations apply at your compiler level. [IBM · Debugging using compiler options](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=debugging-using-compiler-options)
- Compare IGYWCLG step and override names with the local catalog procedure. [IBM · COBOL compile, link and run procedure](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=procedure-compile-link-edit-run-igywclg)
- Find per-step results and isolate the right output group in SDSF. [IBM · Jobs, steps, output groups and SYSOUT](https://www.ibm.com/docs/en/zos/3.1.0?topic=psf-jobs-job-groups-output-groups-sysinsysout-data-sets)
