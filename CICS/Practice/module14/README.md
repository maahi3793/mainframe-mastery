# CICS Module 14 · Enterprise Change and Release

[Open the lesson](../../modules/module-14-change-release.html) for the line-by-line explanations.

## Prepare and run

Reserve BQ14, BNKQ14 and two isolated private release routes. Stage each version of BK14VIEW under the correct member name and confirm the owner has an entry gate, a drain check and a backout path before admitting test traffic.

[Banking data and host guide](../banking/README.md)

- Complete Module 07 and retain the unchanged opening BQACCT and BKACCT. Bring the Module 02 allocation approach and Module 03 translation, compilation and binding practice. Revisit Module 10 for unformatted terminal input.
- Arrange an isolated CSD-managed region with private release libraries, an authorized owner, an independent admission gate and a named smoke-test user. Reserve BQ14, BNKQ14, BNKG14, B14BASE and B14CAND.
- Inspect the opening inquiry and compare the two format COPY members. Sign the scope and sample evidence sheet.
- Submit the independent build decks to empty private targets. Review the expanded listings and assign each accepted object an identity.
- Copy the approved pair with the owner. Observe A1, rehearse B2 and restore A1 using the same five terminal inputs on each pass.

## Review the impact of a teller display change

Introduce thousands separators on a new training transaction. Establish which objects must change and calculate a reliable business control before compiling.

[Shared COBOL for both releases](../../labs/module14/BNKQ14.cbl) · [Baseline copy member to stage as BK14VIEW in A only](../../labs/module14/BK14A.cpy) · [Candidate copy member to stage as BK14VIEW in B only](../../labs/module14/BK14B.cpy) · [Impact worksheet and owner checks](../../labs/module14/C14L01_SCOPE.txt) · [Expected result](expected-01.txt)

The opening value for Grace is the acceptance discriminator. Both release copies fit a 60-byte output line while the input length and stored account bytes remain identical.

- Keep the original read-only BQACCT and BKACCT from Module 07. Reconcile the opening balances using BQ07. Retain the matching 34-byte copy member for both builds.
- Use the Module 02 ISPF workflow and arrange two fresh private release paths. Reserve unused program, transaction, group and library resource names with the instructor. Use a single isolated application region.
- Read the source and both format copies side by side in ISPF. Treat NOTE lines as actions for the named person. Capture the agreed changes and expected values in the change ticket.
- Count 3 bytes for tag and space, 6 for ID and space, and 21 for padded name and space. Adding 10 or 12 gives 40 or 42 bytes. Save the remaining display margin.
- Record the matched resource inquiries and confirm the modules have private routes and no application writes. List the two compile inputs whose physical member names differ from the download filenames.

## Produce two identifiable program objects

Compile the same controller with two isolated symbolic settings. Determine the actual behavior of each load member from the compiler listing and binder output.

[Build the fallback in its own staging PDSE](../../labs/module14/C14L02_MAKEA.jcl) · [Build the candidate in its own staging PDSE](../../labs/module14/C14L02_MAKEB.jcl) · [Release manifest and independent review](../../labs/module14/C14L02_CHECK.txt) · [Expected result](expected-02.txt)

Each approved staging library contains BNKQ14. A1 uses a ten-character amount and B2 uses twelve characters with conditional grouping. Both listings use the identical opening layout.

- Use empty private training libraries named ZUSER.CICS.R14A and ZUSER.CICS.R14B with separate SOURCE and COPYLIB FB 80 members plus a site-standard executable STAGE PDSE under each prefix. Assign your own approved names throughout.
- Complete the Lab 1 staging sheet. In ISPF submit the two decks from independent JCL members, for example C14A and C14B. Use the Module 03 integrated build model and compare each DD override with the expanded procedure before accepting output.
- Use SDSF for both jobs. Keep the supplied comparison sheet beside the COBOL COPY expansions and binder maps. The sample lab expects a clean build at every required phase.
- Compare the compiler expansion of VIEW-TAG to the JES job identity and the amount mask. Prove A and B came from different copy libraries even though the program member name is the same.
- Record the actual load object IDs and name the owner who can prevent further writes. A failed build or a skipped binder leaves the release on hold.

## Promote, switch and prove backout

Move an accepted pair, establish A1, route to B2 and recover the original behavior after a controlled acceptance window.

[Controlled promotion to two fresh private libraries](../../labs/module14/C14L03_COPY.jcl) · [Owner actions and 3270 change rehearsal](../../labs/module14/C14L03_ROUTE.txt) · [Complete five-case acceptance sequence for each revision](../../labs/module14/C14L03_TEST.txt) · [Expected result](expected-03.txt)

Expect one copy to each isolated target, an A1 opening panel, a B2 panel with the grouped amount and a restored A1 result. Match display, owner inquiries and accepted object identity independently.

- Ask the owner to allocate two fresh, empty, standalone PDSE program libraries under R14A.LOAD and R14B.LOAD. Confirm neither is open to CICS during the batch copy. Check both staging members against Lab 2 and agree the change stop time.
- Use only a private region with dynamic LIBRARY support and an existing steady read-only BQACCT. A named owner operates Explorer and the CSD panels. Require a classic local program with no bundle ownership, HOLD load, alternative caller or preexisting duplicate.
- Submit C14MOVE only after the entry gate. Inspect both copy reports and identities. The owner completes the route worksheet using a separate control terminal, pausing after each result. Run the entire five-case test on each of the three passes.
- Hold the test route closed on an unexpected result. If the object cannot be refreshed or the fallback cannot be identified, stop and have the owner use the approved regional recovery process.
- Write down the program resource, library DSNAME, release time, effective selection and purpose of each change. Keep the first observation after every switch.
- For every pass compare all five responses, including release markers on successes and clean failures. A key miss does not independently identify the serving revision.
- Finish with a rollback duration, the effective B14BASE route, owner acknowledgment and a private cleanup appointment. The injected cases are desk decisions only.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The inquiry reuses the three opening records from COBOL Module 15 and JCL Module 17 through the unchanged Module 07 KSDS. Keep its release manifest beside the Module 12 binder and Db2 package evidence. The later capstone needs both the correct runtime release and a reconciliation of any committed business work.

## Technical references

- Check how an initial command line, returned length and maximum size interact on this terminal. [IBM · RECEIVE for a logical 3270](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-receive-3270-logical)
- Check the private account lookup, record length and key contract. [IBM · Direct reading using READ](https://www.ibm.com/docs/en/cics-ts/6.x?topic=records-direct-reading-using-read-command)
- Identify where the last task relinquishes control and why the next smoke case is a fresh invocation. [IBM · RETURN](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-return)
- Inspect the translator, compiler and language support required by the approved procedure. [IBM · Using the integrated CICS translator](https://www.ibm.com/docs/en/cics-ts/6.x?topic=translator-using-integrated-cics)
- Check selected member copying between program libraries and the processing report. [IBM · IEBCOPY library copy program](https://www.ibm.com/docs/en/zos/3.1.0?topic=utilities-iebcopy-library-copy-program)
- Rehearse the first private group install separately from later program object changes. [IBM · Installing resource definitions](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-install)
- Check the enabled search path, DSNAME positions and numeric ranking. [IBM · LIBRARY definitions in CICS](https://www.ibm.com/docs/en/cics-ts/6.x?topic=definitions-library-libdef)
- Ask the region owner to demonstrate the active library order, inclusion or exclusion and enable failures. [IBM · LIBRARY view, including DFHRPL](https://www.ibm.com/docs/en/cics-ts/6.x?topic=views-librarys-including-dfhrpl-library)
- Review runtime program information and use counts on the local terminal. Compare the expanded display with the installed release. [IBM · CEMT INQUIRE PROGRAM](https://www.ibm.com/docs/en/cics-ts/5.5.0?topic=commands-cemt-inquire-program)
- Review the NEWCOPY and PHASEIN conditions, restrictions on held programs and bundle management. [IBM · SET PROGRAM](https://www.ibm.com/docs/en/cics-ts/6.x?topic=sc-set-program)
- Check the terminal command forms for the two copy policies and the restrictions that change the release route. [IBM · CEMT SET PROGRAM](https://www.ibm.com/docs/en/cics-ts/5.6.0?topic=commands-cemt-set-program)
- Inspect the actual entry program and routing before testing. [IBM · CEMT INQUIRE TRANSACTION](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-cemt-inquire-transaction)
- Review how a transaction admission change affects future starts and work already in progress. [IBM · CEMT SET TRANSACTION](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-cemt-set-transaction)
- Locate equivalent owner views for transaction, program and physical resource evidence. [IBM · CICS Explorer views for CEMT users](https://www.ibm.com/docs/en/cics-ts/6.x?topic=cemt-cics-explorer-views-users)
