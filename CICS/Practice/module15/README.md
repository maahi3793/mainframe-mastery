# CICS Module 15 · Security, Operations, and Handover

[Open the lesson](../../modules/module-15-security-operations-handover.html) for the line-by-line explanations.

## Prepare and run

Use private BQ15, the unchanged three opening records, an agreed training region and an approved role matrix. Arrange independent control and retest evidence with the operator. Use the supplied synthetic timeline when observation privileges are unavailable.

[Banking data and host guide](../banking/README.md)

- Have the Module 07 local training BQACCT opening KSDS, BKACCT, the private Module 02 libraries and the approved development build procedure. Confirm the 3270 clear-screen entry route.
- Arrange a region owner, an authorized operator, an instructor coordinating training personas and a restricted evidence destination. Each identity uses its assigned session. Use the supplied case file to study unavailable checks.
- Submit the private C15BLD1 build and compare the accepted listing and installed object. Ask the owner to confirm the local pair and obtain one BQ15 control result.
- Under the approved matrix, compare the training access outcomes or work through the four desk trace rows. Escalate the RECON discrepancy with the protected evidence reference.
- Have the operator supply the three installed inquiries. Rehearse the 09:15 UTC handoff, validate the owner decision and prove the four post-change outcomes. Reconcile the two incident durations.

## Build a private opening control

Have the application check the three held opening balances without exposing a holder or an amount on the terminal. Establish which transaction, executable, file and identity were actually used.

[Read-only opening control with a task reference](../../labs/module15/BNKQ15.cbl) · [Private COBOL translation, compile and link job](../../labs/module15/C15L01_BUILD.jcl) · [First install and security owner worksheet](../../labs/module15/C15L01_DEPLOY.txt) · [Expected result](expected-01.txt)

The accepted private program gives a service result and seven task digits. The only functional path to a pass is three successful direct reads against the approved opening image.

- In Module 07 prove that BQACCT is the original local read-only file. Use the original 34-byte BKACCT in COPYLIB. Ask the region owner to confirm the exact resource names, isolated group and host evidence destination.
- Use ISPF to stage BNKQ15 in SOURCE and the supplied build job in JCL(C15L01). Adapt the JOB card, procedure, DSNs, approved abnormal-end code and step overrides. Inspect the expanded JES listing, translation, compiler and binder results in SDSF.
- Arrange a local project region with effective attachment and resource checks and the approved training personas in Lab 2. The authorized owner controls installation, effective file permissions, log access and withdrawal.
- Compare Grace, Alan and Ada against the immutable controls on paper. Check the listing to prove the source compares each amount and the key independently.
- Record the build ID, owner acceptance, region, object revision and task reference. A read-only inquiry can still encounter a denied terminal or inaccessible program.

## Classify three refusals at the terminal

Observe one control and three refusal cases. Determine the two expected outcomes and the one service incident using the same release and file.

[Individually authorized access checks](../../labs/module15/C15L02_ROLES.txt) · [Synthetic case INC1507, joined event extracts](../../labs/module15/C15L02_EVENTS.txt) · [Expected result](expected-02.txt)

An attach refusal stops before an application response. Two other requests reach the first file command. Only the unexpected denial of an approved role enters the incident count.

- Retain the accepted Module 15 Lab 1 resources and positive control. Confirm an isolated local 3270 route, approved test accounts, effective role matrix, clock zone and permission for the owner to correlate evidence.
- Have each authorized tester execute their own worksheet entry. Where the site lacks the controlled identities or protected evidence, use C15L02_EVENTS as the desk trace for that branch. These event cards are training data.
- Apply the role contract before assigning incident impact. Copy only sample task references and approved resource evidence into the evidence worksheet.
- Write down which tester saw the region message, which saw an application result and which evidence proves that a READ was attempted. The task counter can include unrelated work.
- Give the service lead the incident count, start time, role, action, evidence ID and next review. Retain diagnostic detail in the restricted ticket.

## Hand over a live case and prove recovery

Prepare a read-only region assessment, transfer responsibility before resolution and reconcile both sides of a narrowly scoped restoration.

[Authorized view-only operations sequence](../../labs/module15/C15L03_REGION.txt) · [Timed incident register and handover fields](../../labs/module15/C15L03_CASE.txt) · [Expected result](expected-03.txt)

The region evidence points to a narrow access decision, the receiving shift accepts the case and four independent rechecks support closure. Keep the initial service restoration time separate from the final approval.

- Carry INC1507 and the original role ledger from Lab 2. Use the normalized desk case in C15L03_CASE or have the operator collect analogous authorized inquiries and actual timestamps. Keep the two evidence sets separate.
- One participant acts as outgoing support, one as the incoming owner. A designated security reviewer supplies the approved access disposition and private reference. Use a new, eligible test session for each actual proof.
- Pause at the 09:15 line before looking at the later events. Write the handoff now and ask the incoming analyst to state what must be proved before closure.
- Mark each statement as observed, owner-confirmed or still unknown at the time of handoff. Preserve the original service interval independently from the later acceptance interval.
- If a negative check unexpectedly succeeds or an approved positive control fails, stop the exercise, preserve the isolated evidence and keep the restricted case open with the owner.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

Carry the same discipline into the transfer capstone. Relate each online task to the durable request, distinguish original opening data from the independently posted generation, and require both application proof and owner reconciliation before a shift releases monetary work.

## Technical references

- Check whether transaction-start security is enabled and how the external class is selected. [IBM · XTRAN system initialization parameter](https://www.ibm.com/docs/en/cics-ts/6.x?topic=parameters-xtran)
- Identify the resource security setting for the local CICS file. [IBM · XFCT system initialization parameter](https://www.ibm.com/docs/en/cics-ts/6.x?topic=parameters-xfct)
- Interpret the exact READ result, including NOTAUTH 70 with secondary 101 for the file resource check. [IBM · EXEC CICS READ](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-read)
- Identify a transaction invocation rejected for the terminal user at the attachment boundary. [IBM · DFHAC2003](https://www.ibm.com/docs/en/cics-ts/6.x?topic=messages-dfhac2003)
- Separate command authority from resource authority when examining system commands. [IBM · Security checking](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-security-checking)
- Check the life and representation of EIBTASKN and the command response fields. [IBM · EIB fields](https://www.ibm.com/docs/en/cics-ts/6.x?topic=reference-eib-fields)
- Review the immediate response branching used by the terminal control. [IBM · Designing your application to handle authorization failures](https://www.ibm.com/docs/en/cics-ts/6.x?topic=conditions-designing-your-application-handle-authorization-failures)
- Check the operator role and terminal interaction before the authorized inquiries. [IBM · CEMT main terminal transaction](https://www.ibm.com/docs/en/cics-ts/6.x?topic=transactions-cemt)
- Choose an approved inquiry for current resources or request a redacted export from operations. [IBM · CEMT INQUIRE commands](https://www.ibm.com/docs/en/cics-ts/6.x?topic=cemt-inquire-commands)
- Inspect active transaction status and the program selected by the installed route. [IBM · CEMT INQUIRE TRANSACTION](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-cemt-inquire-transaction)
- Interpret availability and usage fields for the installed program. [IBM · CEMT INQUIRE PROGRAM](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-cemt-inquire-program)
- Interpret installed open, enabled and read status when working with a region owner. [IBM · INQUIRE FILE](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-inquire-file)
- Compare the read-only file model, fixed record size and expected VSAM data set reference. [IBM · FILE resource definitions](https://www.ibm.com/docs/en/cics-ts/6.x?topic=attributes-file-resource-definitions)
- Review RESSEC, CMDSEC and initial program on the training definition. [IBM · TRANSACTION resource definitions](https://www.ibm.com/docs/en/cics-ts/6.x?topic=attributes-transaction-resources)
- Identify when the operator needs command authority for an inquiry. [IBM · Commands subject to command security](https://www.ibm.com/docs/en/cics-ts/6.x?topic=reference-commands-subject-command-security)
