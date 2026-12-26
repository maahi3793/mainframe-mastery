# CICS Module 01 · CICS from Zero

[Open the lesson](../../modules/module-01-introduction.html) for the line-by-line explanations.

## Prepare and run

Use your authorized CICS training region and the banking demonstration installed by its owner. Record the region and transaction with each observation.

[Banking data and host guide](../banking/README.md)

- Use the 80-column 3270 display profile supplied for the assigned nonproduction CICS region. Keep the site's sign-on, region identifier, and Clear-key mapping available.
- Have the region owner confirm that transaction BQ01 starts enabled program BNKQ01 in the lab region. The Module 03 bootstrap setup supplies the demonstration's COBOL build and the resource definitions.
- Ask which read-only CEMT inquiries the training account can use. A trainer can supply the two named inquiries if the student role lacks visibility.
- For paper practice, use the sample output and mark all evidence as reference or trainer-observed until you can validate the exercise in CICS.

## Open 3270 and run the first banking transaction

Run a prepared display transaction from a cleared training terminal, then reconcile its screen with the original bank-account fixture.

[C01L01_SIGNON.txt](../../labs/module01/C01L01_SIGNON.txt) · [Expected result](expected-sign-on.txt)

The prepared BQ01 transaction displays the opening-balances heading and accounts 10001, 20002 and 30003. The expected file contains the logical display text. Sign-on pages, cursor positions and terminal framing vary by site.

- Obtain the emulator connection and assigned nonproduction region from the trainer. Ask the region owner to confirm that BQ01 and its initial program BNKQ01 are installed and enabled. Module 03 supplies the bootstrap build and resource instructions.
- Select the approved 80-column 3270 profile, use the site's sign-on, and learn which key is mapped to 3270 Clear. Start from a CICS screen available for transaction entry. Each line is a terminal action or observation. Type only the text following a TYPE marker.
- Without a host login or a prepared transaction, use the expected panel to practise fixture comparison and label the evidence as a reference.
- A mainframe sign-on menu or TSO READY prompt alone does not identify the CICS region. Use the connection or site-specific region indication assigned for the lesson.
- Read the key, name and amount together. All three rows must match the opening fixture. The screen's leading attribute column looks blank and is omitted in the expected text. The amount 0.00 is the starting balance for account 30003.
- Keep the message as seen, including any message ID. For a live capture retain the region identifier, session time and time zone. Exclude credentials from evidence.

## Trace the live transaction and its initial program

Use two narrowly scoped runtime inquiries to connect a transaction ID with an installed program and distinguish their state from the banking response.

[C01L02_INQUIRE.txt](../../labs/module01/C01L02_INQUIRE.txt) · [Expected result](expected-resource-inquiry.txt)

The transaction inquiry gives BQ01 and its enabled state. Its detailed fields identify BNKQ01 as the initial program in the prepared region. The program inquiry identifies BNKQ01 as enabled. Use the expected file as a normalized checklist.

- Use the same region as Lab 1. Confirm that your training role permits both CEMT INQUIRE operations before entering them.
- If CEMT is unavailable to your role, ask the trainer for approved read-only evidence of those two named resources. Record the evidence as trainer-observed.
- Position the cursor against the transaction entry and press Enter to expand it when needed. Leave the fields as displayed. Labels can be abbreviated, so retain the exact displayed labels in the run notes.
- A broader installed group and a particular past task are outside these two inquiries. An enabled program row gives runtime resource state, while Lab 1 provides the screen behavior.
- If the prepared transaction names differ in your training region, use the owner-supplied values consistently in both inquiries and your notes.

## Capture a controlled terminal failure and a good rerun

Document a successful run before and after a training-only unrecognized transaction example. Classify the middle response by the actual evidence.

[C01L03_EVIDENCE.txt](../../labs/module01/C01L03_EVIDENCE.txt) · [Expected result](expected-operator-evidence.txt)

Both BQ01 runs display the same three opening records. The approved live BQ00 trial reports unrecognized transaction in the prepared test, with wording subject to site handling. Use the labelled reference for the middle step when live permission is absent.

- Confirm BQ01 is working. Use BQ00 only when the training owner confirms it is uninstalled, will not be routed to another application, and is approved for the controlled negative case.
- For an offline comparison or a region without an approved negative, use the expected message as the middle example. Follow the BQ01 steps at the host if available.
- Keep the exact wording of a live BQ00 response. A security or routing message is a distinct outcome. Record it and stop the negative trial at that point.
- A wrong balance on the good path is an application observation independent of the negative request. Reconcile to the opening records and include the mismatching field if one appears.
- Record the order of the tests and timestamps with a time zone. Add a task number only when an approved trace or owner-supplied record identifies it.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The screen reuses the three opening account records from COBOL Module 15 and the JCL, Db2 and VSAM banking tracks. This prepared fixture-based panel establishes a terminal reference. Later CICS modules will load the same account layout into a private runtime file and trace inquiry and update evidence back to the bank reconciliation.

## Technical references

- Build, install, test and debug flow for a CICS application. [IBM CICS TS – Application development workflow](https://www.ibm.com/docs/en/cics-ts/6.x?topic=development-cics-application-workflow)
- Transaction identifiers, definitions and associated runtime information. [IBM CICS TS – TRANSACTION resource definitions](https://www.ibm.com/docs/en/cics-ts/6.x?topic=attributes-transaction-resources)
- Terminal user identity, site configuration, and the sign-on and sign-off functions. [IBM CICS TS – How 3270 security works](https://www.ibm.com/docs/en/cics-ts/6.x?topic=3270-how-it-works-security)
- Use the cleared CICS screen and enter the transaction identifier. [IBM CICS TS – Starting or stopping a transaction](https://www.ibm.com/docs/en/cics-ts/5.6.0?topic=transactions-starting-stopping-transaction)
- CSD definitions and installation into the running CICS region. [IBM CICS TS – Resource definition online](https://www.ibm.com/docs/en/cics-ts/6.x?topic=components-resource-definition-online-rdo)
- Read current installed resource information through CEMT and related Operations views. [IBM CICS TS – CEMT INQUIRE commands](https://www.ibm.com/docs/en/cics-ts/6.x?topic=cemt-inquire-commands)
- Installed transaction details, associated initial program and state. [IBM CICS TS – CEMT INQUIRE TRANSACTION](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-cemt-inquire-transaction)
- Installed program attributes and runtime status. [IBM CICS TS – CEMT INQUIRE PROGRAM](https://www.ibm.com/docs/en/cics-ts/5.5.0?topic=commands-cemt-inquire-program)
- CICS supplies the current transaction identifier and task number in execution context. [IBM CICS TS – EIB fields](https://www.ibm.com/docs/en/cics-ts/6.x?topic=reference-eib-fields)
- Task identity and the scope of runtime task inquiries. [IBM CICS TS – INQUIRE TASK](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-inquire-task)
- Examples of unrecognized-transaction processing and routing-dependent results. [IBM CICS TS – Parameters passed to the dynamic routing program](https://www.ibm.com/docs/en/cics-ts/6.x?topic=program-parameters-passed-dynamic-routing)
- Text line treatment, space preservation, and the 3270 attribute column. [IBM CICS TS – Formatting text lines](https://www.ibm.com/docs/en/cics-ts/6.x?topic=output-text-lines)
