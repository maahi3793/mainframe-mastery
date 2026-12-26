# CICS Module 03 · First COBOL CICS Build

Attempt each exercise before reading its self-check.

## 1. Decode Ada's source record

Copy the source literal for account 30003 and mark the three data ranges. Trace the source amount into the edited screen field.

**Self-check**

Columns 1 through 5 are 30003, columns 6 through 25 hold Ada Lovelace and the right padding, and columns 26 through 34 are 000000000. The implied decimal definition gives a zero amount and the edited screen field displays 0.00.

## 2. Calculate the exact SEND TEXT length

Calculate the size of one displayed account row's text payload, including its padding, and the length passed to SEND TEXT for the full screen.

**Self-check**

The five-byte identifier, one separator, 20-byte name and seven-byte edited amount use 33 bytes. Padding contributes another 46, for 79 bytes. The heading is also 79, so the halfword holds 316. The 80-column display uses the extra position for the line attribute.

## 3. Map the host build inputs and output

Name the procedure, source override, binder override and target data set and member used in Lab 1. Identify where the job gets your host-specific options.

**Self-check**

DFHZITCL is the IBM example. COBOL.SYSIN selects SOURCE(BNKQ03). LKED.SYSIN carries NAME BNKQ03(R). PROGLIB selects the private LOAD library. Use the expanded job and compiler/binder listing to verify the effective procedure parameters.

## 4. Check which translation path runs

A colleague gives you a standard batch compiler card whose effective options omit CICS. Trace which part of this source needs the translator and identify the corrected workflow.

**Self-check**

SEND TEXT, ABEND, RETURN and DFHRESP(NORMAL) depend on CICS translation. Use the supported integrated CICS compiler option or the approved separate translation job followed by compilation and binding. Inspect the effective options and archived listing.

## 5. Investigate a binder naming mistake

Suppose a successful private build used NAME BNKQ30(R), with all other names still as supplied. Trace the mismatch and decide how to correct it before deployment.

**Self-check**

The executable is in the directory under BNKQ30. The BQ03 transaction definition still expects PROGRAM(BNKQ03). Reconcile the ticket, correct the binder control and recheck source, artifact and runtime names. An old BNKQ03 member can otherwise continue to run.

## 6. Separate build success from runtime visibility

You successfully built to your personal PROGLIB but the region cannot load BNKQ03. Use the course tools to identify which evidence to collect next.

**Self-check**

Confirm the exact region, executable member, installed PROGRAM and intended region library search path. Follow the approved promotion or make the library visible through the owner. Check the new artifact's actual identity and ensure the test uses the authorized region.

## 7. Distinguish CSD definition from installation

After CEDA DEFINE, another learner successfully displays the stored definitions. Which additional actions and checks establish that BQ03 can run?

**Self-check**

Install the assigned private group through the authorized path. Verify the live transaction and program association with CEMT or the site's equivalent. Ensure the runtime search path can resolve the executable. Then enter BQ03 and check the terminal screen.

## 8. Compare the two banking transactions

Create a table of the program IDs, transaction names and definition groups for the owner demonstration and learner deployment. Explain why an authorized BQ03 program refresh does not alter BQ01's program copy.

**Self-check**

The instructor example is BQ01, BNKQ01 and BNKD01. The learner example is BQ03, BNKQ03 and BNKD03. The compiled members and resource entries are distinct even though the data and initial display logic are shared.

## 9. Reason through a SEND failure

Trace the branch after an unexpected SEND TEXT response. Identify the response and diagnostic information you would retain in the authorized training region.

**Self-check**

Check WS-RESP against DFHRESP(NORMAL). The program uses controlled abend code BQER with NODUMP for a nonnormal response. Retain the region, task or incident identity when available, operation, main response, meaningful RESP2, build version and observed system messages.

## 10. Read the deliberate scratch diagnostic

Perform or walk through the BNKQBAD MVOE exercise. Describe how the source, output names and deployment boundary protect the working transaction.

**Self-check**

Both the member and PROGRAM-ID are BNKQBAD, and the separate scratch binder control also names BNKQBAD. Inspect the compiler listing for the first relevant error at the edited statement, record downstream step disposition and withhold the scratch member from the CICS runtime path.

## 11. Verify the source repair before refresh

After restoring MOVE in the scratch program, prove that the scratch fix is separate from the accepted BNKQ03 caption change.

**Self-check**

Check a successful scratch compile and binder outcome under BNKQBAD. Back up the accepted BNKQ03, edit its caption under the controlled source, rebuild under BNKQ03 and verify the specific accepted candidate. Promote that version through the region owner's process.

## 12. Recognize when to stop a refresh

Your training owner sees BNKQ03 in use, or installed as a resource owned by a bundle. Choose the next action before issuing a refresh.

**Self-check**

Consult the owning deployment procedure. For the practice NEWCOPY request the locally installed CSD-managed program must be in the authorized, idle state. Handle a held, active or bundle-owned program through the applicable owner workflow.

## 13. Prove version change and data equivalence

Compare the first BQ03 output with expected-repair.txt. Identify the exact change and the assertions that protect the intended data behavior.

**Self-check**

The title changes from BANKING TRAINING - OPENING BALANCES to BANKING TRAINING - VERIFIED BALANCES. All three ID, name and balance combinations are consistent. 10001 is 1000.00, 20002 is 500.00 and 30003 is 0.00.

## 14. Prepare a deployment handover

Fill a short release evidence record with the data needed for another learner or maintainer to verify your result and use the approved backout path.

**Self-check**

Include the source identity and revision, JES job ID, compiler and binder results, built and promoted member, region, transaction and program resource, install or refresh evidence, expected and observed screen, and the named known-good version and owning approval route.
