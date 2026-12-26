# CICS Module 05 · Pseudo-conversational Programming

Attempt each exercise before reading its self-check.

## 1. Predict the first entry

A user starts BQ05 on a clear terminal after PF3. List which values can be used before RECEIVE MAP and which screen rows should have account detail.

**Self-check**

EIBCALEN is zero for this direct start. The task supplies version 05 and history -----. It sends a ready prompt with blank ID, holder and amount. The initial request needs no mapped account data or address in DFHCOMMAREA.

## 2. Build the handoff image

Follow a first successful Enter for account 30003. Write the contents of all seven bytes and explain why the last five bytes have that value.

**Self-check**

The bytes are 0530003. Characters 1–2 hold 05, and the real zero-balance match places 30003 in positions 3–7. Balance does not determine the success of this search.

## 3. Protect the linkage area

A test harness provides a nonzero area of four bytes. Predict the branch, visible prompt and next bytes.

**Self-check**

The length test runs before the version test. The program displays STATE RESET - ENTER ACCOUNT ID, leaves the result empty and returns the seven bytes 05-----. No access to an undersized linkage item is needed.

## 4. Reject an old contract

An in-flight test supplies 0620002 to BQ05. Decide whether the length and signature pass and give the next history.

**Self-check**

The length passes. The two-byte signature is 06 and the current application expects 05. It displays the reset message with empty history. A new handoff uses 05-----.

## 5. Separate local typing and host work

Trace a fresh BQ05 followed by 30 seconds of typing and one Enter. Describe which task is active while the teller waits and which evidence proves the next entry.

**Self-check**

The first task has sent the map and returned to CICS. During the pause the 3270 holds the display. Enter starts the next task. Compare authorized task numbers and the incoming seven-byte length with the previous outgoing record.

## 6. Decode a blank Enter

On the newly sent screen an untouched Enter produces MAPFAIL. Another test reports NORMAL with KEYINL zero. Predict the two user outcomes.

**Self-check**

Both display ENTER AN ACCOUNT ID. Retain the distinct command observations. The first carries no mappable data and the second supplies an empty field. The validation branches converge on a single repair instruction.

## 7. Prioritize PF3

PF3 arrives with MAPFAIL and no account ID. Follow the EVALUATE and predict whether another BQ05 is armed.

**Self-check**

The first check permits NORMAL and MAPFAIL. The PF3 condition fires before the account prompt. It sends BANK INQUIRY ENDED and performs plain RETURN, ending the dialogue.

## 8. Validate malformed input

Run 12, 20A02 and 99999 separately from a fresh inquiry. Which attempts inspect the account table?

**Self-check**

The two-character request fails length. 20A02 fails the numeric class test. Both get USE FIVE DIGITS. Only 99999 reaches the three-row lookup and produces ACCOUNT NOT FOUND.

## 9. Explain the stale-result test

After 20002 succeeds, submit 99999. Which four fields must you inspect and how should they look?

**Self-check**

The result ID, holder and balance are blank. LASTOKO remains 20002. The program preserved the validated history and cleared B04MAPO before conditionally refilling the result.

## 10. Protect the search bound

The last comparison failed and the loop counter is now 4. Identify how the output code remains valid and suggest a check for an accidental unconditional MOVE.

**Self-check**

The message remains ACCOUNT NOT FOUND. Only the hit branch evaluates BANK-ID, BANK-NAME and BANK-AMOUNT using that subscript. Run the missing-key case with the site's checked-subscript test build and inspect its listing and screen.

## 11. Prove isolation

At terminal A select Grace and at terminal B select Ada. Send a miss on both terminals. Predict both returned COMMAREAs and explain what a swapped value would suggest.

**Self-check**

A retains 0510001 and B retains 0530003. The histories belong to distinct terminal conversations. A swap suggests a shared storage design or a session-routing problem. Compare release identity and terminal captures before changing the program.

## 12. Exercise a nonstandard key

Press PF7 on a panel whose input is untouched. Then press Clear before exiting. Predict both branches.

**Self-check**

PF7 gives USE ENTER OR PF3 even if there is no mapped input. Clear resets history to five hyphens and redraws with CLEARED - ENTER ACCOUNT ID. The conversation stays armed until PF3.

## 13. Review the host build

The new compile cannot resolve DFHAID but B04SET and BQSTATE expand correctly. Which part of the expanded job should the team correct?

**Self-check**

Inspect the COBOL.SYSLIB concatenation after the private COPYLIB and verify the correct release of SDFHCOB. Keep the private map and BQSTATE visible. Require the accepted compiler and binder listings before promotion.

## 14. Separate a first turn from a retry

The screen looks correct on startup but pressing Enter appears to start a new unrelated transaction. Prepare the evidence you would hand over.

**Self-check**

Record the initial BQ05 mapping and release, region and terminal, SEND outcome, top-level RETURN's TRANSID and seven-byte area, next AID and observed routing. Verify the successor transaction in the same permitted region and check the next task's entry length.
