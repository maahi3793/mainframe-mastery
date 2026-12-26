# VSAM Module 02 · KSDS with COBOL

Attempt each exercise before reading its self-check.

## 1. Trace the DD binding

In VS02GET and the shared run deck, identify the COBOL file name, ASSIGN target and cataloged baseline. Show which JCL setting selects a different approved copy without editing COBOL.

**Self-check**

ACCT-KSDS is the logical file, BANKKSDS is the ASSIGN target and run DD, and ZUSER.VS01.V001.ACCTS is the example baseline. BANKDS selects the cataloged cluster for the run. Keep KSDDIS=SHR for the read-only lab.

## 2. Map the record from positions to bytes

Annotate the source text for the original 20002 account. Mark each field's first and last one-based position, then state the IDCAMS zero-based key offset and the human-readable balance.

**Self-check**

Positions 1–5 contain 20002, 6–25 contain Alan Turing and nine trailing spaces, and 26–34 contain 000050000 cents, or 500.00. KEYS(5 0) specifies five bytes beginning at offset zero.

## 3. Distinguish an existing zero from an absent account

Run VS02GET and record the full output for 30003 and 99999. In the capstone reject trace, which of these lookups supports an unknown destination reason?

**Self-check**

The existing account gives READ|30003|00|Ada Lovelace|000000000. The absent account gives READ|99999|23. Only the lookup miss supports that unknown destination diagnosis. The account with zero cents can be retrieved successfully.

## 4. Catch a fixture drift case

In a copy of VS02GET, change its first requested key to 10002 without changing its status expectation. Keep the other two probes unchanged. Predict output and the step result.

**Self-check**

The first probe prints ERROR|READ|10002|23 because the stated expectation is 00. The second prints READ|30003|00|Ada Lovelace|000000000. The third prints READ|99999|23. The step returns 8 after CLOSE because the subsequent successful checks leave the earlier failure code in place.

## 5. Use a lower bound between keys

In a copy of VS02BRW, move 20001 to ACCT-KEY for the first START and update both matching display labels from 20002 to 20001. Predict the successful START and both delivered keys.

**Self-check**

START|20001|00 reports the supplied lower bound. The first two NEXT records have actual keys 20002 and 30003 in order. The next read returns 10. The separate START at 99999 still yields 23.

## 6. Switch from inclusive to exclusive

Keep the first VS02BRW bound at 20002 and change its relation to KEY IS GREATER THAN ACCT-KEY. Leave the second START comparison as supplied. Predict the first READ NEXT and the termination lines.

**Self-check**

START|20002|00 is followed by NEXT|30003|00|Ada Lovelace|000000000. The range then reports NEXT|EOF|10 and START|99999|23. The equality case 20002 is excluded under this changed first comparison.

## 7. Identify a safe path after failed positioning

Walk the original VS02BRW control flow after the high-bound START at 99999. Then sketch how you would constrain the first browse to return only keys through 20002.

**Self-check**

The high-bound START returns 23 and leads to CLOSE without another READ NEXT. For an upper bound of 20002, compare each successful returned key before emitting the row and stop when the result exceeds 20002. The first out-of-range key is 30003 and the stop reason is the supplied upper bound.

## 8. Verify the two modes on the right datasets

Write the BANKKSDS DD and COBOL OPEN combination for a baseline inquiry and for the mutation rehearsal. Identify the IDCAMS input used to seed the mutation copy.

**Self-check**

The inquiry uses //BANKKSDS DD DSN=ZUSER.VS01.V001.ACCTS,DISP=SHR and OPEN INPUT. The update uses //BANKKSDS DD DSN=ZUSER.VS02.R001.MUTKSDS,DISP=OLD and OPEN I-O. IDCAMS REPRO takes ZUSER.VS01.V001.CHECK as its FB34 input and loads the newly defined private cluster.

## 9. Investigate an OPEN error from the spool

The application prints ERROR|OPEN|39 and ends at RC 8. List the user-run evidence you would inspect before changing its COBOL record definition.

**Self-check**

Confirm the selected run step and resolved BANKKSDS DD in expanded JCL. Compare the cataloged organization's type, prime-key position and length, and record size with SELECT and FD. Verify the executed program member against its binder listing. Status 39 points to incompatible attributes, and the sourced OPEN guard prevents any record I/O in this case.

## 10. Explain which key a rewrite targets

As a tabletop exercise, assume a defect in VS02MUT places 10001 in ACCT-KEY immediately before REWRITE while Ada's name and 12345 cents are in the record area. What can happen if the rewrite is allowed on this private cluster?

**Self-check**

The primary key in the supplied record identifies 10001 as the replacement target. Grace's row could be overwritten with Ada's name and 000012345 cents. Validate the unchanged intended key and the whole retrieved before image before submitting a keyed replacement.

## 11. Prove the duplicate did not change stored bytes

In the original mutation result, identify the two lines that together prove why the duplicate attempt did not overwrite the revised balance. Explain which data is passed into WRITE.

**Self-check**

DUPLICATE-WRITE|30003|22 shows the existing key prevented insertion. AFTER-REWRITE|30003|000012345 is the independent read-back that confirms the revised value remains. The duplicate WRITE used the saved 34-byte before image containing key 30003 and zero cents.

## 12. Reconcile the final three records

After VS02MUT completes successfully, compare a logical unload of the private cluster with the baseline FB34 proof. Predict the final keys, cents and expected number of byte differences.

**Self-check**

The final keys are 10001, 20002 and 30003 with 000100000, 000050000 and 000000000 cents. All three 34-byte records, including name padding, should match their originals with zero differences. The RESTORED line proves the program's independent target read and complete target-record comparison.

## 13. Plan recovery after a reported deletion

Assume an interrupted update emitted DELETE|30003|00 and never reached the restoration messages. Write down the expected intermediate state and the evidence to collect before running again.

**Self-check**

The private cluster can be left with 10001 and 20002 and no 30003. Check its actual content and preserve the incomplete listing and private version. Seed a different fresh private cluster from the verified FB34 proof, compare all three original records and rerun using that new DSN. The program's working-storage before image is unavailable after termination.

## 14. Compare access results and release evidence

Explain how 99999 and 123.45 each connect this lesson with the COBOL banking capstone. State whether RC 0 in VS02MUT can determine the JCL banking release route.

**Self-check**

99999 is an unknown destination and can be evidenced by a keyed READ returning 23. The capstone deposit of 123.45 to Ada supplies the absolute amount used temporarily by VS02MUT. RC 0 proves this private rehearsal's planned operations and clean close. The JCL capstone checks its own batch return code and routes its own proposal.
