# CICS Module 02 · Host Tools and Project Setup

Attempt each exercise before reading its self-check.

## 1. Choose the right host session

Your task has two actions. Open the COBOL source to inspect a change and then run BQ03. Decide which environment you need for each and what identity you will record before acting.

**Self-check**

Use the approved TSO/ISPF session and authorized source library for the first action. Use the assigned CICS training region and 3270 session for BQ03. Record the library and member for the edit, and the actual region and transaction for the run.

## 2. Navigate to the verified fixture

Use the Lab 1 instructions or its walkthrough. Explain why you put B next to the sequential .CHECK catalog entry, then locate account 20002 and record the full DSN used.

**Self-check**

Option 3.4 lists data sets by a name filter. B opens Browse. The exercise reads the original opening records from the verified sequential read-back or its approved equivalent. Explicitly record the selected DSN and the match for 20002.

## 3. Read a complete fixed record

Name the key, name, amount offsets and logical record length for Alan Turing's opening row. Calculate the amount displayed as normal currency.

**Self-check**

Positions 1 through 5 hold 20002. Positions 6 through 25 hold Alan Turing and nine blanks. Positions 26 through 34 hold 000050000. All three fields form one 34-byte record, and 50,000 cents display as 500.00.

## 4. Identify the assets in the first change ticket

List the COBOL member, binder target, transaction and entry program in the training example. Include the environment owner you would consult for the actual runtime load library.

**Self-check**

The example source is ZUSER.CICS.TRN.SOURCE(BNKQ03), and the binder target is ZUSER.CICS.TRN.LOAD(BNKQ03). The installed TRANSACTION BQ03 names PROGRAM BNKQ03. Ask the training region owner or the release team which library and installation path the assigned region uses.

## 5. Preserve the dataset and member identities

Parse ZUSER.CICS.TRN.JCL(C02L02) into the data set and the member. Explain what you would check before submitting a version of that member from a different personal library.

**Self-check**

The library is ZUSER.CICS.TRN.JCL. Its member is C02L02. Confirm the fully qualified name and revision, review site JOB values, and check that all resolved output names stay inside your private training namespace.

## 6. Predict the three staged payloads

Trace the Stage deck from SORTIN through SYSUT2. Work out the number, lengths, order and amounts of the logical records and explain why the output uses OUTREC BUILD=(1,34).

**Self-check**

SORTIN holds three opening rows. Copy keeps the order 10001, 20002, 30003. OUTREC takes the first 34 bytes and discards the trailing card padding. BANKIN and SYSUT2 carry the same amounts 000100000, 000050000 and 000000000, with the original padded names.

## 7. Follow one batch job from submit to content

Write the SDSF checks that connect a submitted C02L02 to its real output. Include job identity, both step results, and the output DD that holds the expected rows.

**Self-check**

Record the JES job ID from submission and select that exact job in SDSF. Use the job log and step messages to check STAGE and VIEWACCT each at CC 0000. Open VIEWACCT SYSUT2 and compare the three payloads and their order. Confirm the stored BANKIN attributes separately.

## 8. Find the cause of a skipped read-back

The data set list shows an existing .BANKIN and VIEWACCT never appears. List the evidence you would consult and explain how you would make a clean rerun.

**Self-check**

Find the correct JES job, inspect JESJCL and the allocation messages for the resolved SORTOUT name and the cause of the failed or unexecuted STAGE. The RC gate prevents the read-back step after a failed stage. Use a fresh private name in SORTOUT and SYSUT1 and submit after checking the correction.

## 9. Separate four completion signals

Describe what each item proves by itself. A JES job ID, a successful compiler step, a bound program object in the private load library, and a matching live 3270 response.

**Self-check**

A JES ID identifies an accepted submission to trace. A successful compiler step supports source translation and compilation. A bound object supports executable creation in its named destination. A matching live response in the assigned region supports runtime execution. Track each transition and its own evidence.

## 10. Choose storage for build inputs and outputs

For SOURCE, COPYLIB, JCL and LOAD, select FB80 or U and name the expected artifact. Explain why the 34-byte BANKIN fixture has a separate data set type and purpose.

**Self-check**

SOURCE contains editable COBOL members, COPYLIB contains copybooks and JCL contains job decks, all in FB80 text PDSEs. LOAD is the separate RECFM U binder target. BANKIN is sequential FB34 business data for preparation and evidence, rather than member-based source or binder storage.

## 11. Check a partly completed allocation

After an allocation error, ISPF shows SOURCE and COPYLIB, while JCL and LOAD are missing. Describe the evidence first and choose how to finish preparing the workspace.

**Self-check**

Capture the exact failing allocation and inventory the four names and actual attributes. If any exist, a full rerun of the same DISP=NEW deck is unsuitable. Use the approved procedure to allocate the missing libraries or use a fresh four-library namespace. Verify the resulting catalog and DCBs.

## 12. Translate the workflow to a graphical host client

Map ISPF data set/member browse, JCL submission and SDSF output review onto your approved IDz or IBM Z Open Editor/Zowe workflow. Say which evidence stays required.

**Self-check**

Find the data set and member in your approved remote project or Data Sets view. Submit the same site JCL to the remote host and find the resulting job in its Jobs or JES view. Collect the host job ID, step outcomes, effective program and library destinations, and a separate CICS invocation result.

## 13. Explain one line of a deployment handoff

Complete this evidence note after a successful private bind but before deployment. Give the source revision, actual binder output, target region and what remains to be demonstrated in the live environment.

**Self-check**

Identify the precise source and JCL revision and job ID, plus actual LOAD(BNKQ03) destination. Record the authorized region and controlled promotion or install route. Ask for installed resource and runtime version evidence, and capture the matching BQ03 response only after it is exercised there.

## 14. Separate a reference output from an observation

You have the three local expected files and no host login. Write two lines for a learning note that accurately state what you can verify now and what work you still need to do.

**Self-check**

You can verify the static JCL flow, three original rows, record width and reference artifacts. Live verification requires authorized TSO/JES/CICS access and actual SDSF messages, inspected data set attributes, installed resource state and terminal output.
