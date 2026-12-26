# CICS Module 01 · CICS from Zero

Attempt each exercise before reading its self-check.

## 1. Sketch the first request

Draw from your emulator through the training region to the output. Label the four-character entry and the exact initial program name. Mark the point at which one execution becomes a task.

**Self-check**

The learner types BQ01 at the CICS terminal. The region attaches a BQ01 task and starts BNKQ01 in the prepared local configuration. The program sends the banking panel. A new invocation of BQ01 is a separate task.

## 2. Verify the destination before typing

The emulator opens a TSO READY prompt. Write what evidence you need before attempting Lab 1 and what you would ask the trainer for.

**Self-check**

READY identifies the TSO command context. Use the trainer's CICS application or connection procedure and confirm the assigned region indicator or profile. At an available CICS terminal use the mapped Clear key as instructed and invoke BQ01.

## 3. Read two different sign-on paths

Training A uses CESN. Training B signs on through a gateway and shows the assigned CICS panel after authentication. Record the steps you would follow in each environment without writing any secrets.

**Self-check**

Use the region's CESN flow in Training A when approved. Use the supplied gateway flow in Training B. Confirm the destination and reach a terminal ready for CICS input in both. The evidence log can retain the region and time without retaining a password.

## 4. Reconcile the three visible accounts

Read Lab 1's expected panel. Write the original nine display digits for each amount in order, sum the values in cents, and identify the key with the zero balance.

**Self-check**

10001 has 000100000 cents, 20002 has 000050000 cents and 30003 has 000000000 cents. The raw cents add to 150000, shown as 1500.00 in currency units. Ada Lovelace is the zero-balance account.

## 5. Identify the correct banking snapshot

An evidence note claims BQ01 should show 900.00, 650.00 and 123.45. Check it against the earlier course project and identify the right target for the welcome screen.

**Self-check**

Those three values are from the banking proposal. The BQ01 panel represents the original opening fixture and should show 1000.00, 500.00 and 0.00 for accounts 10001, 20002 and 30003.

## 6. Find a row error when the total matches

A screen shows 1001.00, 499.00, and 0.00 against the three keys in order. Decide what to write in the comparison even though the reported total is 1500.00.

**Self-check**

10001 is 1.00 high and 20002 is 1.00 low. 30003 matches. Retain the actual values by account and report a row-comparison failure. The total alone would miss the offsetting errors.

## 7. Map the two named inquiries

Write the two full CEMT commands for the approved training resources and label which output connects BQ01 to its initial program.

**Self-check**

CEMT INQUIRE TRANSACTION(BQ01) identifies the transaction and its initial program BNKQ01, with details as needed on the actual panel. CEMT INQUIRE PROGRAM(BNKQ01) gives the installed program attributes. Confirm permission first.

## 8. Prepare a handoff without CEMT permission

A trainee can run BQ01 but has no permission to enter CEMT. Write what they can verify themselves and what evidence the resource owner should supply.

**Self-check**

The trainee can record the real BQ01 display and compare it with the three expected account rows. The owner can provide observations for TRANSACTION BQ01 and PROGRAM BNKQ01 in the assigned region. Mark the owner observation as trainer-observed and include its time and region.

## 9. Recognize a task boundary

Two successful BQ01 screens appear ten seconds apart after separate terminal entries. Name three identifiers or values that can match and one identifier that belongs to the individual task.

**Self-check**

The region, transaction ID and initial program can match. The displayed bank data can also match. The CICS task number identifies the individual invocation and should be recorded only if supported by an approved observation.

## 10. Compare definition and installation

The trainer shows a saved BQ01 resource definition but BQ01 is absent from live inquiry in the assigned region. Identify which information is established and what to check with the resource owner next.

**Self-check**

The saved definition establishes the intended configuration only. Confirm the assigned region and the group's installation state with the owner and establish the runtime mapping before interpreting a terminal run. Retain the saved and live observations separately.

## 11. Decide whether to run BQ00

The new lab region uses dynamic routing and the trainer has supplied no reserved negative identifier. Choose how to complete the middle part of Lab 3 and describe the evidence to save.

**Self-check**

Use the unrecognized-transaction reference and label it as a sample. Use BQ01 for the permitted baseline runs. A live negative needs a trainer-approved transaction that is uninstalled and outside the application's routing for the test region.

## 12. Classify the actual message

A trainer-approved BQ00 trial returns a security authorization message, while the reference file shows an unrecognized transaction. Record the correct result and the next owner to contact.

**Self-check**

Log the actual security message with the transaction, region and time. Keep the supplied unrecognized example as separate reference evidence. Ask the training access or region owner to assess the authorization and end the negative trial there.

## 13. Write an independent reproduction note

Draft a short note for a second learner who needs to confirm that a BQ01 panel showed the wrong amount for account 20002. Include the minimal action and result evidence.

**Self-check**

State the assigned region, date and time zone, exact transaction BQ01, expected 500.00 for 20002, and the observed name and amount. Include the program mapping if it was observed and label actual versus reference evidence. Exclude credentials.

## 14. Plan proof for a rebuilt student copy

List one item of evidence from the source revision, one from the host build, one from deployment, and one from the terminal that you expect to collect in Module 03.

**Self-check**

Keep the intended source member and revision, build job ID with translator/compiler and binder outcomes, actual deployed target plus installed program and transaction mapping, and a terminal observation with the expected panel in the same region. Together they connect the edited source to what ran.
