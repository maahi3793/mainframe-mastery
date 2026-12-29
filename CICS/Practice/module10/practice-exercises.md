# CICS Module 10 · Program Structure and Data Passing

Attempt each exercise before reading its self-check.

## 1. Locate the next instruction

For BQ10 10001 identify who receives the line, who reads the KSDS, where BKR10 returns and who sends the reply.

**Self-check**

BNKQ10 receives the line. BKR10 issues the READ and returns to the instruction following the LINK. BNKQ10 checks the command result, edits the balance, sends the line and returns to CICS.

## 2. Correct an input count

Compare BQ10 1000, BQ10:10001 and BQ10 10A01. Which branches reject each and how many reads occur?

**Self-check**

The first has nine bytes and the second has a colon in byte five. Both select SY in BNKQ10. The third has accepted structure, reaches BKR10 and returns IV. None issues a READ.

## 3. Rebuild the copybook from a dump

Write the image for Alan Turing. Calculate holder padding and the start of the final field.

**Self-check**

Concatenate 01, 20002, OK, Alan Turing, nine spaces and 000050000. Alan Turing takes 11 positions including its internal space. Q-BAL begins at byte 30 and ends at 38.

## 4. Detect a release mismatch

A caller supplies seven bytes with version 01. A second supplies 38 with version 02. Which can receive VR?

**Self-check**

The seven-byte invocation fails at the EIBCALEN guard with A1LN. Writing a status could reach beyond its allocation. The 38-byte packet permits status access. The reader rejects version 02 as VR before file control.

## 5. Preserve leading zeroes

For BQ10 00001 predict the key at file control and the reply against the original rows.

**Self-check**

The five bytes remain 00001 throughout the request. They pass the numeric class test. An exact READ returns NOTFND, the service sets NF and the screen shows ACCOUNT NOT FOUND.

## 6. Separate money from status

Compare Ada with 15000. Both have zero result digits in the buffer. Decide which to display and why.

**Self-check**

Ada has OK and a matching 30003. Edit 000000000 as 0.00. The failed lookup status NF prevents display of the initial numeric zero. A miss cannot establish an account balance.

## 7. Triage a failed route

The trace shows BNKQ10 LINK BKR10 PGMIDERR with no BKR10 entry. State the next two checks and the safe screen.

**Self-check**

Capture LINK READ and the original responses, then inspect the active program definition and the promoted executable library and routing with the owner. FAULT clears the result and selects INQUIRY UNAVAILABLE. A FILE inquiry alone cannot explain the missing program entry.

## 8. Find the terminal owner

Predict the sender for BQ1X 20002 and BQ1X 15000, including the number of sends per task.

**Self-check**

The hit reaches BKT10 through XCTL and emits one HANDOFF line. NF on 15000 stays with BNKQ10 and emits one ACCOUNT NOT FOUND line. A successful XCTL has no ordinary continuation in the old program.

## 9. Break a control-flow assumption

A colleague wants to replace the XCTL with LINK and leave the following PERFORM FAULT untouched. Predict the result.

**Self-check**

BKT10 would run one logical level lower and RETURN to the controller. The controller would execute FAULT even after success and could issue a second SEND. Redesign the single display owner before changing the command.

## 10. Draw the channel levels

Trace BQ1C 30003. Give the program names, local logical levels, incoming EIBCALEN for each called program and number of reads.

**Self-check**

BNKQ10 runs at one. BKC10 enters at two via CHANNEL with EIBCALEN zero. BKR10 enters at three via COMMAREA with EIBCALEN 38. It reads once and returns through the adapter to BNKQ10.

## 11. Check independent capacities

A programmer moves 7 to WS-FULL before GET ANSWER. Explain the defect and repair.

**Self-check**

A response requires 2 + 20 + 9 = 31 bytes. A seven-byte receiving limit can trigger LENGERR. Set WS-FULL from LENGTH OF Q-OUT immediately before GET. Require both a normal response and an actual length of 31.

## 12. Follow a missing reply

A valid seven-byte request reaches BKR10, which returns OK. The PUT ANSWER fails. What evidence should the operator retain?

**Self-check**

Keep BKC10 ANSWER and its response pair, then the caller’s GET ANSWER failure under the same task ID. A fresh BANK10 has no previous answer. The caller shows INQUIRY UNAVAILABLE. Reissuing the account read cannot repair a container failure.

## 13. Prepare a safe deployment

The listing for BKR10 shows a 22-byte holder but BNKQ10 still shows 20. Calculate both lengths and decide whether to activate.

**Self-check**

The reader expects 40 bytes and the controller sends 38. Hold the release. Compare expanded COPY versions, rebuild every consumer and coordinate one accepted contract. A deliberate change also needs a new version and channel-size review.

## 14. Prove all three routes

Prepare an acceptance grid for 10001, 15000 and 12A45 through all three transactions. Count the total READs and successful handoffs.

**Self-check**

Nine separate tasks produce three successful inquiries at 1000.00, three NF outcomes and three IV outcomes. Hits and misses each issue one READ, for six reads total. Only BQ1X 10001 performs a successful XCTL. Count nine terminal sends for the ordinary paths.
