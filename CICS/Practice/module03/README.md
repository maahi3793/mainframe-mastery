# CICS Module 03 · First COBOL CICS Build

[Open the lesson](../../modules/module-03-first-build.html) for the line-by-line explanations.

## Prepare and run

Use the site's COBOL CICS build procedure, private build libraries and authorized deployment workflow. The region owner can perform the privileged installation steps.

[Banking data and host guide](../banking/README.md)

- Complete Module 02 or arrange the corresponding authorized source and build libraries. Ask the region owner for the learner's approved runtime library, resource names and deployment path.
- Set the JOB accounting and library prefixes to the approved values. Confirm a 24x80 default training display and the local cataloged CICS compilation procedure.
- Read each walkthrough line before performing it. Lines marked NOTE are instructions to the learner, and the owner bootstrap assets serve Module 01.
- Submit C03L01_BUILD.jcl for BNKQ03 and keep the accepted executable and listings.
- Follow C03L02_DEPLOY.txt in the authorized region after approved promotion. Verify BQ03 and its original three balances.
- Follow C03L03_REPAIR.txt in a separate scratch member, then promote the revised BNKQ03 through the approved refresh procedure.
- Record the positive transaction capture, the scratch compile diagnostic and the post-refresh screen as evidence of the complete flow.

## Compile and link the first CICS COBOL program

Submit a real integrated CICS translation and COBOL compilation, use the binder to create the executable member, and establish an auditable release candidate.

[Learner build job](../../labs/module03/C03L01_BUILD.jcl) · [Fixed-format COBOL program](../../labs/module03/BNKQ03.cbl) · [Instructor-only Module 01 bootstrap build](../../labs/module03/C03BOOT.jcl) · [Expected result](expected-build.txt)

The approved DFHZITCL procedure reports a successful COBOL step and LKED step. The example normal-path result is RC 0000 at each. Capture the actual step names, severities and load member from your host.

- Allocate the learner's source and private build libraries using Module 02 and the site's policy. Upload BNKQ03.cbl as SOURCE(BNKQ03), preserving source columns.
- Confirm DFHZITCL or the site's cataloged equivalent and confirm its library symbol and DD override names before transferring the job. Use an authorized learner qualifier and private PROGLIB.
- The two bootstrap assets are for the instructor or region owner. Use them to provide Module 01 only when needed.
- Confirm the CICS compiler option and preview the translator or compiler diagnostics. Check which copy library and LE or CICS interfaces the site procedure supplies.
- Find the binder listing, verify executable BNKQ03, and identify the output library from the expanded PROC and DD allocations. Capture the spool job ID and build time.
- Apply the site's acceptance rule to each step. A spool end message, allocation success, or a prior executable alone is insufficient proof of this build.

## Install the transaction and verify the first screen

Promote the verified artifact, install the private CICS definitions, check live state and run the first terminal transaction.

[Authorized 3270 deployment session](../../labs/module03/C03L02_DEPLOY.txt) · [Instructor-only Module 01 bootstrap installation](../../labs/module03/C03BOOT_RDO.txt) · [Expected result](expected-deploy.txt)

A standard 24x80 training display shows the opening title and the three accounts. The expected transcript omits the invisible line attributes and trailing spaces. Site-specific CEDA and CEMT panels are separate evidence.

- Confirm the target development region and allocate unique names if another user already owns these sample resource identifiers. Verify the exact region search path and arrange approved promotion before installation.
- Only execute the CEDA or CEMT commands you are authorized to run in the training region. If the site uses a resource package or an owner-operated procedure, provide the proposed definitions and observe their installed state there.
- Treat NOTE as an instruction in the walkthrough. Submit each subsequent CICS input as its own command, leaving the previous utility panel as needed.
- Observe that the active resource definition is separate from both the CSD record and the executable stored on disk.
- Record the enabled transaction to program association and the available program resource. Confirm the screen with the original balances and capture the running version evidence.
- Keep the owner bootstrap separate from the learner transaction. BQ01 and BQ03 use the same screen data under different program resources.

## Diagnose a failed compile and refresh a repaired version

Create a contained syntax failure, prove the recovery from JES listings, and use a deliberate display change to prove which program CICS loads.

[Private scratch build and controlled refresh session](../../labs/module03/C03L03_REPAIR.txt) · [Expected result](expected-repair.txt)

The scratch compiler points at the deliberate error. The corrected source passes the site's build checks. On the accepted refresh BQ03 presents the revised caption and the same three opening balances.

- Run this exercise after accepting Lab 2. Preserve its build and screen evidence, use a scratch build copy and do not define a transaction for BNKQBAD.
- Use a CSD-managed, locally installed and idle training program for NEWCOPY, or execute the site's approved equivalent with the owner. Check the active member and the backout copy before refreshing.
- The NOTE lines are instructions. Execute only marked CICS input lines after confirming the immediately preceding prerequisites.
- Find the scratch compiler diagnostic at the edited statement. Wording, numeric severity and downstream step disposition depend on the proc and compiler.
- Compare the corrected scratch outcomes with the final BNKQ03 outcomes. Preserve target identifiers, prior-version evidence and the approved promotion record.
- Verify the live post-refresh caption and all three account values. If the old caption remains, trace the actual loaded member, runtime region and resource mapping before attempting another refresh.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

This program formats the original three 34-byte account records used by the COBOL, JCL, Db2 and VSAM tracks. The account key, name and implied-cent layout carry into the later CICS banking inquiry, where the same values come from the private KSDS. It also establishes the build and deployment evidence that will accompany the capstone's recovery tests.

## Technical references

- Survey of compiling, installing and debugging a CICS application. [IBM CICS TS · Application development workflow](https://www.ibm.com/docs/en/cics-ts/6.x?topic=development-cics-application-workflow)
- IBM's DFHZITCL example, compiler options and binder control stream. [IBM CICS TS · Sample JCL to install a COBOL application](https://www.ibm.com/docs/en/cics-ts/6.x?topic=programs-sample-jcl-install-cobol-application)
- Role of the binder interface, output library and procedure steps. [IBM CICS TS · Using your own job streams](https://www.ibm.com/docs/en/cics-ts/6.x?topic=programs-using-your-own-job-streams)
- Command options, data types, terminal controls and CICS conditions. [IBM CICS TS · EXEC CICS SEND TEXT](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-send-text)
- Screen attribute position, line width and text wrapping. [IBM CICS TS · BMS text lines](https://www.ibm.com/docs/en/cics-ts/6.x?topic=output-text-lines)
- RDO, CEDA, DFHCSDUP, CICS Explorer and bundles. [IBM CICS TS · How you can define CICS resources](https://www.ibm.com/docs/en/cics-ts/6.x?topic=resources-how-you-can-define-cics)
- How definition and installation affect CSD and live resources. [IBM CICS TS · Resource definition online](https://www.ibm.com/docs/en/cics-ts/6.x?topic=components-resource-definition-online-rdo)
- Compilation, library visibility and installed program resources. [IBM CICS TS · Installing application programs](https://www.ibm.com/docs/en/cics-ts/6.x?topic=applications-installing-application-programs)
- Program state, use, and the runtime program search path. [IBM CICS TS · CEMT INQUIRE PROGRAM](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-cemt-inquire-program)
- Runtime changes and authorized program refresh operations. [IBM CICS TS · CEMT SET commands](https://www.ibm.com/docs/en/cics-ts/6.x?topic=cemt-set-commands)
- NEWCOPY, PHASEIN and deployment caveats for PROGRAM resources. [IBM CICS TS · Developing CICS Applications, program refresh](https://www.ibm.com/docs/en/SSJL4D_6.x/pdf/application-programming_pdf.pdf#page=737)
- Using job listings, source and debugging tools to identify faults. [IBM z/OS · Conducting a debugging session](https://www.ibm.com/docs/en/zos-basic-skills?topic=mainframe-conducting-debugging-session)
- Application abend codes and the NODUMP option. [IBM CICS TS · EXEC CICS ABEND](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-abend)
- Returning control to the next higher logical level or to CICS. [IBM CICS TS · EXEC CICS RETURN](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-return)
- Using Zowe to submit and follow host builds with the same job and listing evidence. [IBM Developer for z/OS · Submitting JCL to compile, link and run](https://www.ibm.com/docs/en/developer-for-zos/16.0.x?topic=tutorial-submitting-jcl-compile-link-run-jobs)
