# CICS Module 06 · Command and Error Handling

Attempt each exercise before reading its self-check.

## 1. Classify four observations

Sort an empty Enter, 12A45, 99999 and an undefined laboratory FILE into the right diagnostic categories.

**Self-check**

The first is no mapped or usable field data, the second is format validation, the third is a well-formed business miss and the fourth is a technical resource problem. Only the READ result can support the missing-file diagnosis.

## 2. Choose response storage

Supply COBOL definitions for RESP and RESP2, then contrast those with the incoming EIBCALEN and map input length.

**Self-check**

The two response fields use signed fullword binary storage such as PIC S9(8) COMP. Terminal length and COMMAREA lengths use the documented halfword items in this exercise. Check the listing and avoid truncation when printing diagnostics.

## 3. Review an inherited branch

An old program establishes HANDLE CONDITION MAPFAIL and later adds RESP to RECEIVE. Predict where the new receive outcome is handled.

**Self-check**

RESP implies NOHANDLE for the command. The program must inspect the returned status and AID at the next statement. Check the existing label and any later commands that still depend on its scope.

## 4. Compare IGNORE and NOHANDLE

Explain the maintenance risk of putting IGNORE CONDITION MAPFAIL high in a large program and identify a local alternative for one command.

**Self-check**

The named condition remains ignored for applicable later commands at this level until changed. A local RESP on one RECEIVE gives that command a visible decision point. Review all other receives and restore the expected scope explicitly.

## 5. Exit without data

The emulator returns PF3 and the RECEIVE reports MAPFAIL. Determine the screen and successor actually required.

**Self-check**

The key branch precedes the empty-Enter prompt. FINISH-SESSION sends BANK INQUIRY ENDED and performs a plain RETURN. A mistaken reentry prompt would show that key precedence regressed.

## 6. Run the missing-resource case

The owner confirms BQ6MISS is undefined locally. Predict the operation, expected pair and displayed result of PF5 after 10001.

**Self-check**

The controlled READ returns DFHRESP(FILENOTFOUND), primary 12 and secondary 1 in this case. The user sees SERVICE UNAVAILABLE - REF BQ06F, the result clears and the history is 10001. Inspect trainer evidence for the saved pair.

## 7. Preserve the first failure

A listing shows a failed READ followed by a successful SEND. A debugger shows zero in WS-RC later. Explain how to prove the original command outcome.

**Self-check**

The screen command reused WS-RC. Check the original command response at its boundary and the saved WS-SAVED-STEP, WS-SAVED-RC and WS-SAVED-R2 fields or the authorized DISPLAY output. Align them with the observed task and time.

## 8. Distinguish NOTFND from FILENOTFOUND

An operator entered 99999 during BQ06. Decide whether the operator report proves a failed EXEC CICS READ and compare it with the PF5 check.

**Self-check**

The regular inquiry scans three opening records in BKSEED. A miss produces ACCOUNT NOT FOUND without a file control READ. PF5 issues the separate training READ. NOTFND concerns an absent record in a defined resource, while FILENOTFOUND concerns the logical file.

## 9. Investigate an access response

The reserved drill yields NOTAUTH. Choose your terminal outcome and the evidence that should follow.

**Self-check**

The generic exceptional READ branch issues BQ06X. Stop the drill and retain command, primary, documented secondary, region and time. Ask the authorized owner to confirm identity, policy and the reserved name before retrying.

## 10. Detect a wrong training region

The supposed unavailable FILE returns NORMAL. Explain what happens to the buffer and what to do with the session.

**Self-check**

The program discards the private receiving area, displays STOP TEST - ASK REGION OWNER and performs no update. Stop the drill, exit through PF3 where possible and have the owner verify the effective development region and definition.

## 11. Protect a failed SEND

Predict the event sequence when SEND MAP fails after a handled file issue. Explain how the support analyst distinguishes the two events.

**Self-check**

The READ branch has already emitted its own evidence. A failed SEND captures the SEND MAP outcome separately and issues B6SN under the site's approved training policy. No recursive SEND should follow. Correlate both command events with the same task.

## 12. Explain a fall-through after RETURN

An instrumented run reaches B6RT immediately after RETURN TRANSID. Identify which checks are appropriate before blaming the map.

**Self-check**

The continuation failed and returned through its explicit response options. Check the saved RETURN status, transaction name, terminal context, level, versioned area and halfword length. A successful SEND cannot establish the next-task association.

## 13. Prove later processing

Predict the evidence when 10001 is followed by PF5 under the approved missing-file condition, then 20002 and 30003. What recovery can be claimed?

**Self-check**

Grace displays 1000.00, the BQ06F branch retains 10001, and later fixture lookups show Alan's 500.00 and Ada's 0.00. The UI and original table remain usable across tasks. The separate missing definition still requires an owner decision.

## 14. Prepare the incident handoff

Write a six-part escalation for an unexpected technical error. Decide which data is appropriate for the handoff and who owns the final action.

**Self-check**

Provide release and region, task or authorized correlation and time, key action, failing command and response pair, visible reference and reproducible result, plus the next owner and stop condition. Use sanitized observations. The resource owner approves any live correction and the application team validates the next smoke test.
