# CICS Module 10 · Program Structure and Data Passing

[Open the lesson](../../modules/module-10-program-structure-data-passing.html) for the line-by-line explanations.

## Prepare and run

Use the installed read-only BQACCT from Module 07, COPYLIB(BKACCT), the supplied BK10REQ and private Module 02 libraries. Reserve all three terminal routes before installing. Retain each accepted program for the next lab.

[Banking data and host guide](../banking/README.md)

- Verify BQACCT against the opening accounts in the Module 07 region and retain the agreed BKACCT member.
- Reserve three terminal IDs and four program names in the private region. Use a clear unformatted 3270 with an approved translation and binding route.
- Stage the shared copybook and two programs, submit C10L01 and prove the direct LINK path first.
- Add the Lab 2 formatter and alternate route. Compare the task exit after a hit and after a miss.
- Install the Lab 3 adapter and inspect the returned container length. Repeat Grace, Alan and Ada through the accepted routes.

## Call a read-only service using LINK

Split the inquiry into a terminal controller and a local file reader. Prove exactly which calls reach BQACCT.

[Shared terminal controller](../../labs/module10/BNKQ10.cbl) · [Shared 38-byte inquiry layout](../../labs/module10/BK10REQ.cpy) · [Read-only account service](../../labs/module10/BKR10.cbl) · [Host build for BKR10 and BNKQ10](../../labs/module10/C10L01_BUILD.jcl) · [First-install and terminal worksheet](../../labs/module10/C10L01_HOST.txt) · [Expected result](expected-01.txt)

Compare logical output with these training results. A valid account and a missing account both reach file control. A malformed key takes the validation exit.

- Retain Module 07 BQACCT and COPYLIB(BKACCT), using the original balances. Reserve BNKG10A, BQ10, BNKQ10 and BKR10 with the region owner.
- Stage BK10REQ as a COPYLIB member, both COBOL files under SOURCE by stem, and the build in JCL(C10L01). Transfer as host text once with fixed columns. Adapt the JES card, DSNs and procedure overrides before submission.
- Use SDSF to inspect both expanded procedure invocations. Confirm the effective translator and compiler options, expanded 38-byte groups, both binder names and accepted return codes. Have the owner release the accepted pair together.
- Observe from a clear terminal in the approved region. Enter each whole line on its own clear screen and capture the program, task and actual response using an instructor-approved tool.
- At the LINK inspect 01 and 10001. At the BKR10 entry record EIBCALEN 38. On its return compare Q-STATUS OK, the padded name and 000100000 before editing. Check that both programs have the same local task number.
- For the syntactically short line and the letter in the key, mark the last operation reached. Check the fresh 30003 image to distinguish a zero amount from a miss.
- Use the inability-to-link desk case in Exercise 7 when an owner cannot provide an isolated negative test. Keep the accepted pair installed for the next two labs.

## Give display control to another program

Hand a verified result to a top-level formatter with XCTL. Locate the task exit for a hit, a business miss and a failed transfer.

[Terminal owner after a successful transfer](../../labs/module10/BKT10.cbl) · [Host build for BKT10](../../labs/module10/C10L02_BUILD.jcl) · [First-install and terminal worksheet](../../labs/module10/C10L02_HOST.txt) · [Expected result](expected-02.txt)

The successful transfer prints HANDOFF. BNKQ10 still owns the miss and validation paths. The rejected-transfer trace is a desk case.

- Require the accepted Lab 1 release and the same BK10REQ. Reserve BNKG10B, BQ1X and BKT10. The controller already contains the additional route selected by EIBTRNID.
- Stage SOURCE(BKT10) and JCL(C10L02), inspect expanded DFHZITCL and submit with private prefixes. Verify the COPY offsets and executable in SDSF. Release BKT10 before activating BQ1X.
- Observe from a clear terminal in the approved region. Enter each whole line on its own clear screen and capture the program, task and actual response using an instructor-approved tool.
- Use approved CEDF or trace records to locate the caller just after LINK. Follow the transfer into BKT10 and count exactly one terminal send for the hit.
- Compare a miss and a valid key on the two IDs BQ10 and BQ1X. Record which program displays each answer and which tasks actually issue XCTL.
- Leave the normal definitions installed. Work through the rejected transfer from the supplied trace without withdrawing shared programs.

## Carry a named request and reply through a channel

Adapt the fixed reader to a two-container interface, then compare a zero balance with a missing reply.

[Channel adapter for the existing account service](../../labs/module10/BKC10.cbl) · [Host build for BKC10](../../labs/module10/C10L03_BUILD.jcl) · [First-install and terminal worksheet](../../labs/module10/C10L03_HOST.txt) · [Expected result](expected-03.txt)

The named request reaches the same read-only service. A returned OK with nine zeroes displays 0.00. Missing output selects the technical response.

- Use the accepted Lab 1 controller and reader, BK10REQ and the assigned resource names BNKG10C, BQ1C and BKC10. The adapter uses the existing FILE through BKR10.
- Stage SOURCE(BKC10) and JCL(C10L03). Review the translation listing for the channel commands, compare the expanded 7 and 31 byte lengths, and release the accepted member before installing the private group.
- Observe from a clear terminal in the approved region. Enter each whole line on its own clear screen and capture the program, task and actual response using an instructor-approved tool.
- Record the adapter entry EIBCALEN of zero on this local channel call. Show the seven input bytes in ASK and the nested BKR10 entry length of 38. Verify the reply occupies 31 bytes before numeric editing.
- Repeat 10001 through BQ10 and BQ1C. Compare the key, holder, amount and read count. Only the route identifier differs on a successful inquiry.
- For the two desk faults record where detection occurs and which downstream command is suppressed. Preserve the status evidence and remove the private routes through the owner once testing ends.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

Reuse the same opening amounts from COBOL Module 15 and CICS Module 07 across all three routes. This service gives the next banking screens a consistent way to ask for an account. A later posting design must retain the Module 09 recovery and replay rules across program boundaries.

## Technical references

- Review initial input, byte counts and the capacity of the receiving area. [IBM · RECEIVE for a logical 3270](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-receive-3270-logical)
- Check the screen erase, keyboard and WAIT options. [IBM · SEND TEXT](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-send-text)
- Trace the suspended caller, logical program level and parameter choices. [IBM · LINK](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-link)
- Follow the change of program at the current logical level. [IBM · XCTL](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-xctl)
- Distinguish a return to a caller from a top-level return to CICS. [IBM · RETURN](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-return)
- Review area ownership and the possibility of a copy during transfer. [IBM · Communication areas](https://www.ibm.com/docs/en/cics-ts/6.x?topic=transaction-commarea-in-link-xctl-commands)
- Review binary length formats, capacity and the actual data definition. [IBM · Lengths of areas passed to CICS commands](https://www.ibm.com/docs/en/cics-ts/6.x?topic=applications-lengths-areas-passed-cics-commands)
- Apply an exact primary-key inquiry to the private account file. [IBM · Direct reading using READ](https://www.ibm.com/docs/en/cics-ts/6.x?topic=records-direct-reading-using-read-command)
- Check the effect of a terminal contract failure with no application abend handler. [IBM · ABEND](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-abend)
- Identify when a task creates a channel and its first named object. [IBM · Creating a channel](https://www.ibm.com/docs/en/cics-ts/6.x?topic=channels-creating-channel)
- Check the data type, name, source group and fullword size. [IBM · PUT CONTAINER for a channel](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-put-container-channel)
- Compare the INTO capacity and returned length. Examine the missing-container conditions. [IBM · GET CONTAINER for a channel](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-get-container-channel)
- Review owner-managed resource activation before running the terminal exercises. [IBM · CEDA INSTALL](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-install)
