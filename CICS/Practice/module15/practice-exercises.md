# CICS Module 15 · Security, Operations, and Handover

Attempt each exercise before reading its self-check.

## 1. Explain the opening contract

A colleague proposes checking only that the three balances add to 1500.00. Move 100.00 on paper from Grace to Alan. Predict the total and the first failing step of BNKQ15 against that private image.

**Self-check**

The new balances are 900.00, 600.00 and 0.00. Their total remains 1500.00. Check 1 succeeds at READ but detects an AMOUNT mismatch and sends CONTROL UNAVAILABLE. Reconcile which image the operator selected before deciding whether any data is actually wrong.

## 2. Predict an invisible change

A file owner changes only the holder name on 20002 in an isolated paper scenario. Everything else still agrees. Predict the three program checks and propose a second control for the omitted attribute.

**Self-check**

All three keys and opening amounts still match. BQ15 passes. Compare the full 34-byte images independently against the accepted opening input, including name padding in positions 6 to 25. Retain the comparison revision and generation date beside the task reference.

## 3. Separate the launch boundary

The VIEW tester supplies a message modeled on DFHAC2003. Support asks for the failed BQACCT READ pair. Explain which evidence exists and where the next request should go.

**Self-check**

With an owner-confirmed start-security rejection, BNKQ15 did not run for this attempt. Collect the time, region, training role and message reference, then ask the owner to reconcile the BQ15 launch decision. There is no application file response to attach. The approved VIEW control passes when this boundary is enforced.

## 4. Classify the first service command

The desk evidence says BNKQ15, TASK=0042003, READ N=1, RC=00000070, R2=00000101. State the response symbol, reached boundary, expected result for LIMITED and evidence needed for a RECON ticket.

**Self-check**

The condition is NOTAUTH with secondary 101 on READ FILE. This task reached the first protected read. LIMITED has launch only, so it met the restriction contract. For RECON collect the effective task identity decision and its signed read expectation, matched to its own task and time, before routing to access support.

## 5. Tell the operator why the panel failed

A teller’s BQ15 passes but their attempt to open an operations inquiry gets an authorization message. Is the account now at risk? Identify the appropriate next actor and information request.

**Self-check**

The bank task proved its three reads. A CEMT inquiry has its own attachment, command and possibly resource checks. Ask the authorized region operator for a filtered status view of the named objects and timestamp. A refusal on the administration route alone establishes no defect in the account amount or role assignment.

## 6. Compare a good READ with a failed check

An operator sees CONTROL UNAVAILABLE. Support reports READ N=2, primary zero and CLASS=FORMAT. Give the first three checks you would perform and one explanation that can be ruled out.

**Self-check**

Look at the length returned for the second row, the exact five-byte key and the nine balance digits through the authorized data-owner process. Compare the effective BKACCT revision as well. A normal read was returned for check 2, so a denial on that particular file request cannot explain this classification. Retain data details privately.

## 7. Resolve two matching task references

TRAIN1 and TRAIN2 each show task 0042004, 09:06 local time. The tester used a routed front end on a different time offset. Design an unambiguous request for historical evidence.

**Self-check**

Ask for the calendar date, UTC offsets and normalized interval, origin and application-owning region, terminal route, BQ15, actual program revision, effective role reference and the first failing operation. Join those fields to the corresponding region log and security record. A task number alone can identify two unrelated executions.

## 8. Decode a failed send

An owner sees READ N=1 RC=00000070 R2=00000101 and a subsequent SEND failure for the same region and task. The session presents no BQ15 panel. Describe both failures and the investigation sequence.

**Self-check**

The first READ was denied. The program recorded private file evidence and then attempted its generic reply. SEND failed during delivery, which takes the Q5SN branch. Preserve both response pairs with their operations. Correlate the access decision with security and the terminal issue with the region owner. A missing panel alone would have obscured the first event.

## 9. Reconcile an open file with a refused user

At 09:09 the installed file is open, enabled and readable. At 09:10 the control passes. RECON failed at 09:06:05. Give two statements supported by evidence and two questions that remain open at 09:10.

**Self-check**

The file was available for read at the observation and an eligible control succeeded on the accepted route. Whether the affected role now has effective authority and how many other users share the exception still need evidence. The later file snapshot also cannot reconstruct the exact earlier state. Continue the access review.

## 10. Count expected and unexpected failures

Count the first four attempts from the event extract. Calculate the fraction of successful attempts and the fraction of all cases consistent with the role design. Explain which number the shift lead should report.

**Self-check**

One pass out of four is 25 percent. Three expected results out of four are 75 percent because VIEW and LIMITED are required denials. Give both counts with their denominators in the training review. Report one observed failure among the two entitled attempts and one affected role in scope to the shift lead. Four exercise attempts cannot estimate regional availability.

## 11. Draft an honest 09:15 update

Write the outgoing shift message for INC1507 as of exactly 09:15 UTC. Include outcome, time, authority, owner, evidence, action and the next deadline without using later information.

**Self-check**

Example handoff. INC1507 TRAIN1 R15A, 09:06:05 RECON opening probe failed on first BQACCT READ, task 0042004, 70 and 101, evidence EV15-04. CTRL passed at 09:10. Reconciliation sign-off pending. Access owner reviewing TRN151. OPS-B please acknowledge, request the effective-policy check and run the authorized matrix after clearance. Next update due 09:20 UTC.

## 12. Challenge an overbroad recovery

Suppose RECON passes at 09:18:05 and LIMITED also passes 30 seconds later. The service owner wants to close. Choose the decision, evidence and next tests.

**Self-check**

Keep the scope review open and stop the private acceptance sequence. Preserve both new task IDs, the approved matrix and the actual operations. Report the unexpected success to security and the region owner. After the owner confirms an accepted correction, require fresh proof for CTRL, RECON, LIMITED and VIEW under their assigned roles before closure.

## 13. Calculate two proof intervals

Measure elapsed time from 09:06:05 to policy confirmation, affected-role success and closure respectively. How much time would be omitted by treating the policy event as functional proof?

**Self-check**

Policy confirmation at 09:17:20 arrived 11 minutes 15 seconds after the first observed unexpected failure. The affected role passed at 09:18:05 after 12 minutes. Closure at 09:19:40 took 13 minutes 35 seconds. Using the policy event as a functional pass would omit 45 seconds of unproved operation. The later acceptance interval lasted 95 seconds.

## 14. Close an inquiry while a posting remains uncertain

After BQ15 is restored, another shift asks whether it can repeat an online transfer whose reply was lost. Give an incident disposition for each issue and list the proof needed before any banking action.

**Self-check**

Close the opening inquiry only against its own completed acceptance record. Keep the transfer investigation open under the transfer owner. Match the durable request marker and source and target amounts on the recoverable transaction generation, inspect outstanding units of work and obtain independent reconciliation. A BQ15 opening pass reads the private baseline and cannot establish the outcome of an online post.
