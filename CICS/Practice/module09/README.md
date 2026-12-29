# CICS Module 09 · Updates, Locks, and Recovery

[Open the lesson](../../modules/module-09-updates-locks-recovery.html) for the line-by-line explanations.

## Prepare and run

Use a pair of fresh local training clusters. Get the owner’s confirmation of effective backout protection on both files and of the transaction settings before PF6 or PF5. Record the reference and independent before and after images.

[Banking data and host guide](../banking/README.md)

- Bring the Module 02 BANKIN records, the approved B04SET map pair, BKACCT, BQSTATE and the site's DFHAID. Reserve BQ09, BNKQ09, BNKD09 and two fresh private clusters with the region owner.
- Confirm authorization for this one transfer, recoverable file control on both resources and a way to check the final records. Arrange a trainer trace when a second terminal is unavailable.
- Submit the private load job and preserve the SDSF record counts, request bytes and owner’s effective backout settings.
- Translate, compile and bind BNKQ09, release the accepted member and install its private group through the region owner. Capture a read-only baseline first.
- Run the PF6 drill, reconcile both files, then post once with PF5. Replay from a fresh task and verify the final private records. Use a second pair or a supplied trace to study overlap.

## Provision a recoverable account and request pair

Load an isolated generation and prove the recovery prerequisites for the two local FILE resources.

[Private cluster allocation and load](../../labs/module09/C09L01_SEED.jcl) · [Owner FILE definition and open worksheet](../../labs/module09/C09L01_FILES.txt) · [Expected result](expected-01.txt)

One pending instruction accompanies the same three opening balances in the new generation. Capture the effective runtime recovery on both files.

- Use the Module 02 input, two new SMS-managed names and site-approved LOG(UNDO) allocation. Keep BQACCT and the shared capstone master outside the update route.
- Submit C09L01 with your private qualifier, resolve every step in SDSF and compare both PRINTs with the controls below.
- Have the owner approve region logging, resource backout, the isolated transaction profile and data set pairing. Withhold update testing until all evidence agrees.
- Compare both catalog LOG values and effective FILE attributes. Save the owner confirmation of backout support and operational system log.
- Check bytes 19 through 27 equal 000010000 and byte 28 equals N. Preserve this pair and record the fresh names for every independent trial.

## Build the posting task and run the debit drill

Follow a protected request through its first two rewrites and an explicit rollback before credit.

[Integrated translation, compile and bind](../../labs/module09/C09L02_BUILD.jcl) · [Online COBOL program](../../labs/module09/BNKQ09.cbl) · [Region owner deployment worksheet](../../labs/module09/C09L02_DEPLOY.txt) · [Expected result](expected-02.txt)

The pending marker and provisional debit are backed out together on the drill. The expected trace stops before the credit.

- Use Module 02 private FB 80 libraries, approved JOB parameters and site procedure names. Transfer source as host text once, retaining columns and case.
- Review every expanded step in SDSF, including procedure overrides, diagnostics and binder output. Record the accepted version and release ticket.
- Reuse the Module 04 physical B04SET and its generated COPY, BKACCT, BQSTATE and the site DFHAID. Upload BNKQ09 to SOURCE and submit the build as C09L02.
- Have the owner review the fixed PF5 and PF6 routes, transaction backout facilities, program installation and file pairing. Use a single private terminal for the first trial.
- Test Enter inquiries first. With the approved baseline recorded, retype 10001 and press PF6 once. Obtain owner clearance and independently reread both accounts before Lab 3.
- Compare the compiler COPY listing with the actual record and screen layouts and verify the binder target is in the approved LOAD path.
- Have the owner verify the initial program, file, map and transaction in the serving region. Save the promotion evidence with the smoke result.
- Inspect an authorized trace of the private drill. Check the step sequence and obtain separate evidence of the N marker through the owner-approved read-only view or the Lab 3 offline deck after quiescence.
- If recovery is uncertain, stop entry and preserve task and unit-of-work information for the region owner.

## Reconcile the drill, post once and challenge a replay

Collect independent request and balance evidence at each boundary. Resolve an apparent lost response using the durable reference.

[Recovery, retry and contention runbook](../../labs/module09/C09L03_PROVE.txt) · [Offline account and request proof](../../labs/module09/C09CHECK.jcl) · [Expected result](expected-03.txt)

A 100.00 posting changes two balances exactly once. The marker and all nine-digit balances agree after a new task tries the same reference.

- Complete the PF6 drill. For each offline inspection have the owner block entry, drain and check units of work, close and release both files, then run the read-only deck against the exact pair.
- The owner reopens and enables both private files after each accepted inspection and verifies their status before allowing a fresh task. Use only a controlled local training group.
- Run the optional contention branch on its own newly seeded pair under instructor control. Submit C09CHECK only after owner release.
- Record both account deltas, unchanged Ada, total and the full request. A balanced total alone would allow duplicate transfers to pass unnoticed.
- Compare the transient lock evidence and stable final rows. For a lost screen capture the task and reference and check the completed outcome before proceeding.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

COBOL Module 15 supplies the opening rows. The JCL Module 17 proposal includes other accepted activity. BQ09 isolates one online transfer on fresh copies and adds a recoverable replay check. Carry the before and after images, request ID and unit-of-work decision into the banking capstone.

## Technical references

- Check the key, update request and mode-specific read integrity. [IBM · EXEC CICS READ](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-read)
- Relate the replacement image to its update read and preserve the VSAM key. [IBM · EXEC CICS REWRITE](https://www.ibm.com/docs/en/cics-ts/5.6.0?topic=summary-rewrite)
- Identify when a pending update read can be released. [IBM · EXEC CICS UNLOCK](https://www.ibm.com/docs/en/cics-ts/5.6.0?topic=summary-unlock)
- Check the decision, exception conditions and limits of the response. [IBM · EXEC CICS SYNCPOINT](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-syncpoint)
- Review explicit backout and the phase-two qualification. [IBM · EXEC CICS SYNCPOINT ROLLBACK](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-syncpoint-rollback)
- Trace the end of a terminal task and the next transaction request. [IBM · EXEC CICS RETURN](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-return)
- Determine how a terminal error can follow a completed file change. [IBM · EXEC CICS SEND MAP](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-send-map)
- Identify the recovery boundary and work that CICS can shunt for later resolution. [IBM · Unit of work recovery](https://www.ibm.com/docs/en/cics-ts/6.x?topic=processing-unit-work-recovery)
- Check which earlier changes can be restored. [IBM · Transaction backout](https://www.ibm.com/docs/en/cics-ts/6.x?topic=recovery-transaction-backout)
- Compare access, update capability and recovery attributes with catalog values. [IBM · FILE resource definitions](https://www.ibm.com/docs/en/cics-ts/6.x?topic=attributes-file-resource-definitions)
- Identify the before-images used for backout. [IBM · VSAM files accessed in non-RLS mode](https://www.ibm.com/docs/en/cics-ts/6.x?topic=resources-vsam-files-accessed-in-non-rls-mode)
- Inspect the installed file after opening it. [IBM · CEMT INQUIRE FILE](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-cemt-inquire-file)
- Compare control-interval access and recoverable record locking. [IBM · READ request processing](https://www.ibm.com/docs/en/cics-ts/6.x?topic=overview-read-request-processing)
- Trace a circular wait and review consistent resource order. [IBM · Transaction deadlocks](https://www.ibm.com/docs/en/cics-ts/6.x?topic=control-transaction-deadlocks)
- Connect the translation, compilation and binder listings to the promoted member. [IBM · Sample JCL to install COBOL application programs](https://www.ibm.com/docs/en/cics-ts/6.x?topic=programs-sample-jcl-install-cobol-application)
- Inspect the resources activated by a group installation. [IBM · The CEDA INSTALL command](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-install)
- Recognize a failed backout and retained locks. [IBM · CICS recovery processing following a transaction failure](https://www.ibm.com/docs/en/cics-ts/6.x?topic=processing-cics-recovery-following-transaction-failure)
- Identify the unit and the resource involved in a recovery exception. [IBM · CEMT INQUIRE UOW](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-cemt-inquire-uow)
- Verify the LOG setting for the SMS-managed KSDS pair. [IBM · DEFINE CLUSTER optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dcp-optional-parameters)
