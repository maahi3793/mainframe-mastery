# CICS Module 13 · Debugging and Production Triage

Attempt each exercise before reading its self-check.

## 1. Correct a misleading incident title

The first report says “night interest broke online banking.” You have a screen with ACCOUNT NOT FOUND, local time 09:41 and no release information. Write two requests for evidence and a narrower working title.

**Self-check**

Request the original route, key format and ID through the approved masked test channel. Ask support for the serving region, task, first READ response and current generation in that window. Use “One unconfirmed BQ13 account miss around 09:41” until those facts establish the impact. A screen alone provides no causal link to the night job.

## 2. Prove the command count

The teller enters BQ13 10001, BQ13 12A45, BQ13 15000 and BQ13 30003. Assuming successful terminal commands, count the tasks, logical receives, reads and sends. Which check isolates the validation branch?

**Self-check**

Four clear-screen starts produce four tasks, four RECEIVE operations, three READ requests and four SEND operations. The second request has ten positions, but 12A45 fails the digit test. Its command path jumps from RECEIVE to SEND, so the private FILE state cannot explain that result.

## 3. Find the shifted request

An operator inserts two spaces after BQ13 before typing 10001. Predict the logical length, the first rejected rule and whether a five-digit input error or syntax prompt appears.

**Self-check**

The length is four plus two plus five, which equals eleven. The controller checks the exact ten-byte layout before the digit test. It issues USE TRANSID SPACE FIVE DIGITS. Record the actual returned terminal length and the inserted separator in a private trace. No READ follows the malformed layout.

## 4. Check an unexpected balance

Grace appears with 900.00 at BQ13 immediately after an earlier transfer drill. The READ returned NORMAL and the five digits match. Give three separate checks in the order you would make them.

**Self-check**

Confirm the serving region and selected transaction and program version. Inspect the effective BQACCT mapping and actual DSNAME against the accepted read-only generation. Finally reconcile the opening control and nearby keys against the three Module 07 records. A match to the later drill is a mapping clue. It supplies no basis for adjusting an online amount.

## 5. Rescue a pair after SEND

Saved values show READ, 12 and 1 on BF13. The latest response is zero and WS-STEP now contains SEND. What should the ticket say? What would clear the infrastructure question?

**Self-check**

Record that the controlled READ failed on the intentionally absent BQ13MISS and the error text was subsequently delivered. Confirm that the owner reserved the name in this local region and that the alternate route selected the approved missing resource. Keep 12 and 1 attached to READ. The later zero confirms a different operation.

## 6. Interpret the opening controls

Compare BQ13 15000 with BQ13 30003. Someone suggests treating either an all-zero balance or a blank name as a missing account. Write the acceptance decision for each.

**Self-check**

On 15000 a local exact READ returns 13/80. Display ACCOUNT NOT FOUND and disregard the record buffer. On 30003 the primary response is zero, the returned length is 34, ID matches and amount is numeric. Format Ada’s 0.00. Use record status and independent validation for both cases. A holder display is not the lookup predicate.

## 7. Choose between CEDA and CEMT

A colleague finds no BQ13MISS in the named teaching group. CEMT on the private serving region returns an installed FILE under that name. May BF13 be run? Name the next evidence source.

**Self-check**

Hold the alternate drill. A different group, dynamic resource or earlier region activity could explain the installed name. Ask the owner for the live mapping, install history, routing and resource creation rules. Continue with the supplied desk cards. The training exercise does not require removing a real FILE definition.

## 8. Read two independent diagnostics

Suppose a task has already logged READ 12/1 and its SEND fails too. State the two pieces of evidence and the expected controller branch. Why might the terminal capture be missing?

**Self-check**

The first diagnostic is the saved READ failure. A second snapshot records SEND and the actual terminal response before the private B1SN abend. Terminal delivery itself failed, so the message might never arrive. Use the approved support stream and available region evidence in task order. The last in-memory snapshot can now describe SEND.

## 9. Decide whether the build was active

SDSF shows compile 0, binder 0 and a target library ending in LOAD. The region owner finds an earlier program object in a LIBRARY that precedes that destination. What must be proved before accepting the diagnostic route?

**Self-check**

Trace the promoted object, library precedence, runtime program evidence and accepted compilation ID for the serving task. The listed job proves that a candidate exists. Ask the release owner to resolve the private activation path and repeat a known positive test before interpreting diagnostic snapshots from that object.

## 10. Use the right task number

Compare LABA task 004811 at 09:41 with LABB task 004811 at 10:22. List the separate first symptoms and identify the evidence that would prove a relationship.

**Self-check**

LABA reports an expected business miss under READ 13/80. LABB contains the synthetic ASRA after READ 0 on tag 713A. Keep those two records distinct. A common distributed request would need a verified correlation or routing reference and matching time and program context. Repeated task numbers alone cannot supply that connection.

## 11. Check the statement interval

The owner hands you mapped relative offset X’29A’. Choose between the two listing excerpts, calculate the distance from the candidate start in decimal and name the next item you would examine.

**Self-check**

LABB identifies tag 713A. X’294’ through the byte before X’2AC’ covers the supplied offset. X’29A’ minus X’294’ is six bytes. Statement 00191 is the amount edit. Inspect the nine amount positions in the matching buffer and the expanded copy layout. Tag 819B belongs to a separate build.

## 12. Translate byte positions and cents

A colleague points to the last byte at displacement 33 in the account image. Derive its one-based position, the amount bytes, the valid control amount and the consequence of E7 in the last byte.

**Self-check**

The final position is 34. Columns 26–34 start after five key and twenty name bytes. In the training EBCDIC image, F0 F0 F0 F1 F0 F0 F0 F0 F0 represent 000100000, or 1000.00. Replacing the final F0 with E7 introduces X. Reject that image before converting it. Actual zero digits on the Ada row are safe.

## 13. Challenge the replay acceptance

Someone moves the damaged nibble from the fourth control to Grace’s original first card and restores the fourth to a clean duplicate of Grace. Would the aggregate acceptance gate alone catch the change? How can the operator detect it?

**Self-check**

The counters can still show three valid and one held. Even the same account ID can appear in the hold message. Compare GO display order to the prescribed sequence and match each card to its saved input position and expected result. If order changes are permitted, include a stable control-card sequence in the review record. Stop until both the ordering and control totals agree.

## 14. Write the next-shift handoff

Prepare a five-point support note for the simulated ASRA after the batch guard succeeds. Include one fact that remains unknown and the gate before accepting a private correction.

**Self-check**

Record one affected LABB inquiry and task time. Identify R13OLD tag 713A with statement 00191 after a clean 34-byte read. Document offset 33 and its invalid E7 plus the private three-valid, one-held replay. Assign the load owner to prove record generation and source correspondence. Require a matching accepted object, protected numeric guard, clean opening controls and a retained negative case before reopening the route.
