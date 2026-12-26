# CICS Module 06 · Command and Error Handling

[Open the lesson](../../modules/module-06-command-errors.html) for the line-by-line explanations.

## Prepare and run

Keep the same BMS map and private account fixture. Record the command, primary response, secondary detail where defined, and the next action. Use the controlled training tests below.

[Banking data and host guide](../banking/README.md)

- Confirm a known-good BQ05, the matched B04SET release and the Module 05 copy libraries. Reserve BQ06, BNKQ06 and BNKD06 for the diagnostic build.
- Agree with the region owner on the deliberately absent BQ6MISS test definition and the authorized diagnostic destination. Use the supplied offline trace when a live incident exercise is unavailable.
- Classify the existing BQ05 screen outcomes on the authorized 3270 and review the handler alternatives.
- Compile and link-edit BNKQ06, promote the accepted member and install BQ06 through the owner. Prove a normal bank inquiry and exit.
- Use the approved PF5 drill or the reference trace. Correlate the saved READ condition with the terminal response and check the next account request.

## Classify four kinds of input evidence

Run the existing BQ05 inquiry and compare two exception-handling patterns. Build a short incident record for an empty Enter, invalid characters, a business miss and a deliberate exit.

[Classify inputs on the installed BQ05 release](../../labs/module06/C06L01_TRACE.txt) · [Two alternative receive patterns for listing review](../../labs/module06/C06L01_SCOPE.txt) · [Expected result](expected-classify.txt)

The operator can repair empty and malformed requests. A valid missing account has its own business result and PF3 ends cleanly.

- Complete Module 05 and use its known-good map. Confirm access to the training terminal and, where permitted, a command-level trace or a trainer observation.
- Use the A and B fragments for code review. The executable role for this lab is the installed BQ05.
- Identify which result requires SYSOUT evidence and which can be proven by screen behavior. Use a response trace only when permitted.
- Find the IF or EVALUATE responsible for each result in the installed BQ05 source. Record when the last successful ID changes.
- Trace a PF3 with no modified field in each review pattern, including the AID check needed at a branch target.

## Compile, install and prove the diagnostic version

Compile BNKQ06, promote the approved member and install BQ06. Trace how immediate diagnostics preserve a failed command before another CICS call.

[Host compile and binder job](../../labs/module06/C06L02_BUILD.jcl) · [COBOL inquiry with command diagnostics](../../labs/module06/BNKQ06.cbl) · [Initial install of the diagnostic inquiry](../../labs/module06/C06L02_DEPLOY.txt) · [Expected result](expected-diagnostic-build.txt)

The new program identifies the diagnostic version and retains a normal inquiry and clean exit. The map set and its matching generated definition come from Module 04.

- Retain the physical B04SET installed in Module 04. Stage SOURCE(BNKQ06) and check the matching B04SET, BKSEED, BQSTATE and site DFHAID copybooks.
- Get the owner-approved training name BQ6MISS reserved as undefined in a private local region for the PF5 exercise. Confirm no alternate routing. The region owner handles resource changes and diagnostic access.
- Review the JOB card, compiler procedure, site copy concatenation and private binder destination. Reserve unused group BNKD06, program BNKQ06 and transaction BQ06.
- Inspect the compiler listing for the procedure expansion, COPY members and separate fullword fields. Check the binder identity and promotion record.
- Record the effective terminal region and installed route. Prove the BQ06 heading and PF5 instruction belong to this revision.
- Compare both the zero result and version with the reference, then record the separate exit observation.

## Capture a controlled file failure and prove the next turn

Reproduce the reserved read-only failure, preserve the response pair and demonstrate that later terminal tasks can still query the original three opening rows.

[Authorized service check and recovery run](../../labs/module06/C06L03_RECOVER.txt) · [Expected result](expected-recovery.txt)

The approved missing FILE case returns FILENOTFOUND with secondary value 1. BQ06F appears on the terminal, followed by a successful fixture inquiry when the operator enters 20002.

- Use only the development region and constant resource name cleared by the owner in Lab 2. A trainer can demonstrate the command or supply its evidence for review.
- Ask which service log receives a COBOL DISPLAY in this installation and who can correlate the event using job, terminal and time. Select an authorized, controlled test interval.
- Follow the decision at the stop line before continuing. Retain both the simulated result and any actual incident record under distinct labels.
- Compare the actual READ command and status with the saved pair before using any matching numeric code. Capture one correlated diagnostic from the trainer if your role lacks log access.
- Distinguish the missing training resource from a missing key. A later account hit proves the in-program snapshot works. The owner verifies file-service readiness separately.
- For a failed installation or incorrect build, stop new BQ06 starts through the owner's process, restore the approved prior member or withdraw only the private release, then retest the known-good BQ05 inquiry.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

BQ06 distinguishes the original account fixture from a dependency response. This is the first step toward Module 07, where file access and an actual missing account become separate support decisions. Future transfer work will also require verifiable recovery boundaries.

## Technical references

- Read a command's primary and optional secondary condition information in fullword fields. [IBM · RESP and RESP2 options](https://www.ibm.com/docs/en/cics-ts/6.x?topic=conditions-resp-resp2-options)
- Check mapped input, field length and the MAPFAIL condition. [IBM · EXEC CICS RECEIVE MAP](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-receive-map)
- Compare inline checks with the default command exception action. [IBM · Handling exception conditions by inline code](https://www.ibm.com/docs/en/cics-ts/6.x?topic=conditions-handling-exception-by-inline-code)
- Distinguish local response testing, scoped handlers and suppression of handling. [IBM · CICS error-handling commands](https://www.ibm.com/docs/en/cics-ts/6.x?topic=programs-cics-error-handling-commands)
- Recognize how AID handling interacts with response options on terminal input. [IBM · Using the HANDLE AID command](https://www.ibm.com/docs/en/cics-ts/6.x?topic=identifier-using-handle-aid-command)
- Check complete output, erase behavior, keyboard release, field tags and exception conditions. [IBM · EXEC CICS SEND MAP](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-send-map)
- Identify the command-specific distinction between an undefined file, an unmatched key and other exceptional responses. [IBM · EXEC CICS READ](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-read)
- Choose an application abend code and understand the scope of the dump option. [IBM · EXEC CICS ABEND](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-abend)
- Check the plain closing message, terminal behavior and halfword length. [IBM · EXEC CICS SEND TEXT](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-send-text)
- Review the top-level TRANSID, COMMAREA and LENGTH options and their conditions. [IBM · EXEC CICS RETURN](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-return)
- Match the integrated CICS compiler procedure, source override and binder controls to the local job. [IBM · Sample JCL to install COBOL application programs](https://www.ibm.com/docs/en/cics-ts/6.x?topic=programs-sample-jcl-install-cobol-application)
- Check which definitions become active on a group install. [IBM · The CEDA INSTALL command](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-install)
- Connect the accepted executable, active CICS region and program definition. [IBM · Installing application programs](https://www.ibm.com/docs/en/cics-ts/6.x?topic=applications-installing-application-programs)
- Locate COBOL DISPLAY output under CICS with the installation's Language Environment configuration. [IBM · Displaying values on a screen or in a file](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=data-displaying-values-screen-in-file-display)
