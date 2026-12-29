# CICS Module 08 · Browse and Page Through Accounts

Attempt each exercise before reading its self-check.

## 1. Choose the operator's transaction

A customer claims to own account 15000. A clerk wants to inspect the next two active training keys around that number. Choose a transaction for each request and predict the outcomes.

**Self-check**

BQ07 performs the exact inquiry and gives ACCOUNT NOT FOUND for 15000. BQ08 with 15000 and Enter lists 20002 and 30003. The two displayed balances belong to Alan and Ada. Never quote either one as a balance for 15000.

## 2. Reconcile the two lengths

Use Grace's original account to calculate the record length, key offset, numeric amount and width of one protected output row. Explain why a 37-byte file buffer is suspect.

**Self-check**

The five-byte key starts at offset zero, followed by 20 bytes of holder and nine digits of cents, for 34 bytes. 000100000 means 1000.00. The 37 display positions include two separators and ten edited amount positions. Pass the fixed 34-byte record length to READNEXT and build the display separately.

## 3. Diagnose a mismatched map build

SDSF shows a clean BNKQ08 bind, yet the second amount overlaps the next field. Identify three pieces of build evidence before authorizing a refresh.

**Self-check**

Compare Lab 1's physical B08SET assembly and binder target with its generated symbolic member. Check the BNKQ08 compiler listing for the included member, both 37-byte outputs and their offsets. Finally identify the active map and program versions in the running region. Promote a matched pair and repeat both the full and short page.

## 4. Predict the first command sequence

Start BQ08 from the opening data. Write the search value, three successful key returns, displayed keys and seven bytes passed to the next task.

**Self-check**

00000 with GTEQ positions the request. READNEXT returns 10001, 20002 and 30003. Grace and Alan occupy the screen. Ada's key becomes the first unseen position, so the outgoing version and key concatenate to 0830003. The program ends the browse before waiting for PF8.

## 5. Test a boundary on both sides

Predict the pages for three independent Enter requests at 20001, 20002 and 20003. Name the response that proves each has reached its last page.

**Self-check**

The first two starts both return 20002 and 30003, then ENDFILE on the lookahead. Starting at 20003 returns only 30003 and encounters ENDFILE on the second read. Each ends with a successful ENDBR, END OF ACCOUNTS and the five-dash end marker.

## 6. Reject bad input before positioning

Compare typing 20A02 with typing 40000. Record file activity, displayed rows, message and whether ENDBR is owed for each.

**Self-check**

20A02 fails the digit test and produces USE FIVE DIGITS before a file request. For 40000 the valid five-byte start is past the largest fixture key. STARTBR returns NOTFND and the status is NO ACCOUNTS IN RANGE. Both screens have blank rows. Neither case established a browse to close.

## 7. Read the PF8 trace

After seeing Grace and Alan, press PF8 twice with the input untouched. Count READNEXT calls after the first screen and state what the operator sees each time.

**Self-check**

The first PF8 starts inclusively at 30003. It retrieves Ada with 0.00, then ENDFILE. The second row is blank and END OF ACCOUNTS is visible. The next PF8 recognizes the end marker and returns NO MORE - PF7 FIRST with no extra browse. The two continuations together issue two READNEXT calls.

## 8. Exit when the field is empty

Your terminal sends a PF3 AID with MAPFAIL after the first page. A replacement program asks for a starting account. Explain the repair and the terminal retest.

**Self-check**

Recognize the no-data receive alongside EIBAID before demanding a field for Enter. PF3 exits by the closing path without another STARTBR or a successor BQ08. Start again and check PF8 and PF7 with unmodified input to prove those AIDs also reach the correct paths.

## 9. Prevent a repeated boundary

A two-page recording contains 10001, 20002, 20002, 30003. The first task sent 0820002. Explain the exact correction and show the new PF8 starting value.

**Self-check**

The first task saved its last visible account. With inclusive positioning the second task quite correctly repeats it. Save the key of the third successful READNEXT in WS-LAST. Task A passes 0830003 and task B uses 30003 with GTEQ. Ada is the only visible row on page two.

## 10. Detect a mismatched request

A trainer's trace shows STARTBR NORMAL followed by READNEXT INVREQ with RESP2 34. List the request evidence you would compare before investigating the record bytes.

**Self-check**

Match FILE, REQID and any routing context against the established request. Confirm that no syncpoint or task boundary has lost the position. The failed call supplies no valid customer data. Preserve the original response, run the program's cleanup for the established request and withhold the partial page.

## 11. Preserve an error through cleanup

In a paper trace the first read succeeds and the second returns LENGERR. ENDBR then returns NORMAL. Predict support evidence and the safe screen.

**Self-check**

Keep the READNEXT response pair, capacity, actual layout and row attempt before reusing the fields. Retain the separate ENDBR success. Compare the 34-byte BKACCT with the installed record definition. Clear the partial display, report BROWSE UNAVAILABLE and discard the continuation. A normal cleanup alone cannot validate the record.

## 12. Separate a terminal defect from a file defect

The second page shows Ada over Alan. The trace lists 30003, ENDFILE and a successful ENDBR. Which elements distinguish a stale field from an incorrect retrieval?

**Self-check**

Compare the two output areas immediately before SEND with the displayed screen. Old Alan bytes in row two indicate a missing initialization or erroneous copy. If storage is clear, inspect the complete ERASE send, generated offsets and matching physical version. Retest the transition from two populated rows to one and then to an empty range.

## 13. Predict the effect of concurrent change

On paper only, replace the original 30003 with 35000 and add 25000 between the first screen and PF8. State the next page and the first restart action that can expose 25000.

**Self-check**

The saved lower bound 30003 now finds 35000, followed by ENDFILE. The intervening key 25000 lies below the saved bound. Press PF7 to search from 00000 and then PF8 to see 25000 and 35000, or type 25000 directly as a new range. The two tasks read different file states.

## 14. Hand off the release evidence

Prepare an acceptance note covering a fresh BQ08, PF8, another PF8, PF7 and PF3. Include one independent regression check and a stop criterion.

**Self-check**

Record the map and program job IDs, revision, active region and FILE mapping. Expect Grace and Alan, Ada alone, NO MORE - PF7 FIRST, the opening pair again and a clean exit. Across these five turns expect three successful STARTBR and ENDBR pairs and eight READNEXT calls. Recheck BQ07 for 30003 at 0.00. Escalate an unmatched request, repeated key or stale second row with the first divergent task.
