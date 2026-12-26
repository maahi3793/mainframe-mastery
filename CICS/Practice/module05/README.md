# CICS Module 05 · Pseudo-conversational Programming

[Open the lesson](../../modules/module-05-pseudo-conversational.html) for the line-by-line explanations.

## Prepare and run

Keep the approved Module 04 map set installed. Use the generated copybook from that same build. Record the input key, AID, returned state and screen for each turn.

[Banking data and host guide](../banking/README.md)

- Use the accepted B04SET and BKSEED from Module 04 and a region where BQ04 displays the known-good preview.
- Prepare private SOURCE and COPYLIB members and reserve BQ05, BNKQ05 and BNKD05. Check how the emulator sends actual 3270 PF keys and Clear.
- Review the previous preview, stage BQSTATE and trace the state contract.
- Submit C05L02_BUILD.jcl, check the copybook expansion and binder, and install the authorized BQ05 group.
- Perform the keyboard sequence and retain a before-and-after record for an unsuccessful request.

## Trace a one-shot screen and lay out seven bytes

Run the preview once. Identify exactly when the task finishes, then prepare a shared state layout for the inquiry.

[Trace the BQ04 baseline and prepare the next task](../../labs/module05/C05L01_STATE.txt) · [Shared seven-byte state layout](../../labs/module05/BQSTATE.cpy) · [Expected result](expected-state.txt)

A preview terminates after the display. The new state contract encodes a version and one remembered ID with a total length of seven bytes.

- Complete the Module 04 panel and obtain the B04SET listing and version. Use your development copy library and 3270.
- Use the read-only evidence supplied by the trainer for any restricted inquiry.
- Use the old source listing to establish the previous task's return behavior. Distinguish typing locally from sending an AID.
- Confirm BQSTATE has two elementary fields and seven display bytes. The handoff strings are predictions for the next lab.
- Check the three named copybooks in the private search path and note their revisions.

## Build, install and reattach the inquiry

Compile BNKQ05, install BQ05 with the existing B04SET and prove that Enter can start a new task and PF3 can finish the interaction.

[Host compile and binder job](../../labs/module05/C05L02_BUILD.jcl) · [Complete pseudo-conversational COBOL inquiry](../../labs/module05/BNKQ05.cbl) · [Authorized install and first task](../../labs/module05/C05L02_DEPLOY.txt) · [Expected result](expected-continuation.txt)

The installed inquiry shows a fresh prompt. Pressing PF3 on the untouched map ends it. The COMMAREA line represents the next-task contract and is visible in a permitted diagnostic session.

- Copy BNKQ05.cbl to SOURCE(BNKQ05). Retain the matching COPYLIB(B04SET), COPYLIB(BKSEED) and COPYLIB(BQSTATE) members from the previous labs.
- Use the private DFHZITCL build and verify the exact compiler, CICS copy and binder DDs against the expanded site procedure. Keep the same release of DFHAID.
- Arrange accepted member promotion before the RDO worksheet. Reserve BNKD05 for first installation of BNKQ05 and BQ05. The existing B04SET stays in its original group.
- Find the B04SET, BKSEED, BQSTATE and DFHAID expansions in the compile listing. Confirm the approved storage options, private target, binder result and member identity.
- Verify the live TRANSACTION and PROGRAM, start BQ05 and compare its READY heading with the BQ04 preview.
- Where the region owner permits command stepping, record separate task IDs and EIBCALEN on two turns. Keep task IDs and job IDs in separate worksheet cells.

## Prove the full keyboard and history sequence

Run a reproducible positive and negative regression through the installed program. Prove the difference between the current result, the last successful ID and a new inquiry.

[AID and banking regression session](../../labs/module05/C05L03_KEYS.txt) · [Expected result](expected-keys.txt)

All three opening accounts resolve. A missing or malformed request clears the result while preserving the last successful key. Clear resets the history and PF3 ends the inquiry.

- Use the same approved BQ05 release and B04SET layout from Lab 2. Confirm PF3, PF7, Enter and Clear mappings in the emulator profile.
- Start a fresh interaction. The keyboard worksheet describes operator actions and the expected file lists the logical result after each action.
- Compare every row with the displayed ID, name, amount, status and last-good field. Record the first divergence and the preceding input.
- Inspect the transition from 20002 to 99999. If the name remains visible, investigate the output reset and full SEND.
- If the terminal intercepts a key, identify the emulator or session mapping and repeat through the approved key profile.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The same five-byte banking key now drives an inquiry across successive tasks. A zero opening balance, a malformed request and a missing account take three different paths. Module 06 keeps this contract visible while introducing diagnostic handling for a separate service failure.

## Technical references

- Trace successive tasks and the period during which the operator thinks. [IBM · Pseudoconversational transactions](https://www.ibm.com/docs/en/cics-ts/6.x?topic=transactions-pseudoconversational)
- Trace the conversation maintained by a series of terminal tasks. [IBM · Processing dialogs with users](https://www.ibm.com/docs/en/cics-ts/6.x?topic=design-processing-dialogs-users)
- Review the top-level TRANSID, COMMAREA and LENGTH options and their conditions. [IBM · EXEC CICS RETURN](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-return)
- Review the data passed from the top-level program to the next invocation. [IBM · The COMMAREA](https://www.ibm.com/docs/en/cics-ts/6.x?topic=affinity-commarea)
- Relate linkage storage and the actual byte count to the data supplied. [IBM · Passing data to other programs by using COMMAREA](https://www.ibm.com/docs/en/cics-ts/6.x?topic=programs-commarea)
- Check mapped input, field length and the MAPFAIL condition. [IBM · EXEC CICS RECEIVE MAP](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-receive-map)
- Understand the terminal's modified data and its effect on BMS input. [IBM · Formatted screen input](https://www.ibm.com/docs/en/cics-ts/6.x?topic=data-formatted-screen-input)
- Decode the terminal action through EIBAID and the COBOL DFHAID definitions. [IBM · Using the attention identifier](https://www.ibm.com/docs/en/cics-ts/6.x?topic=data-using-attention-identifier)
- Recognize how AID handling interacts with response options on terminal input. [IBM · Using the HANDLE AID command](https://www.ibm.com/docs/en/cics-ts/6.x?topic=identifier-using-handle-aid-command)
- Check complete output, erase behavior, keyboard release, field tags and exception conditions. [IBM · EXEC CICS SEND MAP](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-send-map)
- Check the plain closing message, terminal behavior and halfword length. [IBM · EXEC CICS SEND TEXT](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-send-text)
- Match the integrated CICS compiler procedure, source override and binder controls to the local job. [IBM · Sample JCL to install COBOL application programs](https://www.ibm.com/docs/en/cics-ts/6.x?topic=programs-sample-jcl-install-cobol-application)
- Connect the accepted executable, active CICS region and program definition. [IBM · Installing application programs](https://www.ibm.com/docs/en/cics-ts/6.x?topic=applications-installing-application-programs)
- Compare owner-operated resource management, CSD groups and bundle-based deployment. [IBM · How you can define CICS resources](https://www.ibm.com/docs/en/cics-ts/6.x?topic=resources-how-you-can-define-cics)
