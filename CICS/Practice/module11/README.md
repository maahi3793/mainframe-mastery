# CICS Module 11 · Temporary and Transient Data Queues

[Open the lesson](../../modules/module-11-data-queues.html) for the line-by-line explanations.

## Prepare and run

Start with the unchanged BQ07 accounts, BKACCT and owner-reserved private queue names. Have the owner confirm local TS routing, the two intrapartition destinations, trigger levels and effective recovery before testing dequeue or rollback.

[Banking data and host guide](../banking/README.md)

- Complete the read-only BQ07 inquiry. Bring the three unchanged BANKIN rows, BKACCT, host library names, SDSF access and a clear training 3270. Use the read-only opening generation throughout.
- Ask the region owner for an isolated local window, fresh private transaction IDs, two dedicated intrapartition destinations and a private main-storage queue name. Arrange access to approved queue counts and unit-of-work evidence.
- Build BNKQ11, complete the five-action installation and compare TS position two with the read-only master before cleanup.
- Build BNKD11 and confirm BD11 is empty, nonrecoverable and untriggered. Produce the two tickets once, then run the consumer three times.
- Build BNKR11. Confirm effective logical recovery on BC11 and perform the committed seed, rollback, second read with commit and final empty read.

## Stage and annotate a private inquiry list

Read three real BQACCT rows, redisplay a chosen item, replace its local name, test a boundary and release the entire TS queue.

[Host compile and bind](../../labs/module11/C11L01_BUILD.jcl) · [Temporary storage account list](../../labs/module11/BNKQ11.cbl) · [Owner deployment and 3270 actions](../../labs/module11/C11L01_RUN.txt) · [Expected result](expected-01.txt)

An indexed read is repeatable. Item two changes only in the list, and an inquiry after deletion reports the list is absent.

- Use the Module 07 read-only BQACCT opening copy and COPYLIB(BKACCT). Confirm all three opening images with BQ07 and have the owner reserve the private TS name and five unused actions.
- Stage the FB 80 source as SOURCE(BNKQ11) and its build JCL in your Module 02 libraries. Preserve Area A, the column 7 indicator and all literal bytes. Substitute the approved job card, private qualifiers, CICS release and your site's procedure and DD overrides.
- Use ISPF SUBMIT. In SDSF inspect JESJCL and the translation, compile and binder listings. Verify integrated CICS translation, the site's reentrant COBOL options, binder resolution and the named replacement object. Release only accepted step codes through the owner’s private library route.
- Use the matching RUN worksheet after promotion. A NOTE is an instruction for the region owner or learner. Enter individual four-character actions at a clear 3270 and record the task and region each time.
- Compare the two BV11 records byte for byte. Capture the raw amount 000050000 and reconcile it with 500.00 on BQ07.
- Record the two different outcomes from BE11 and the last BV11. Leave a failed or unknown partially staged list under owner control.

## Deliver two tickets in arrival order

Create one local nonrecoverable TD destination, send two opening-account tickets and observe two successful reads followed by an empty response.

[Host compile and bind](../../labs/module11/C11L02_BUILD.jcl) · [Nonrecoverable ticket producer and reader](../../labs/module11/BNKD11.cbl) · [Owner deployment and 3270 actions](../../labs/module11/C11L02_RUN.txt) · [Expected result](expected-02.txt)

Two read tasks receive different tickets. The third read finds a defined, empty queue.

- Reserve private BD11 with its owner. Check the verified FB 34 records and the two expected ticket images. Use one writer submission, one terminal consumer and no competing tasks.
- Stage the FB 80 source as SOURCE(BNKD11) and its build JCL in your Module 02 libraries. Preserve Area A, the column 7 indicator and all literal bytes. Substitute the approved job card, private qualifiers, CICS release and your site's procedure and DD overrides.
- Use ISPF SUBMIT. In SDSF inspect JESJCL and the translation, compile and binder listings. Verify integrated CICS translation, the site's reentrant COBOL options, binder resolution and the named replacement object. Release only accepted step codes through the owner’s private library route.
- Use the matching RUN worksheet after promotion. A NOTE is an instruction for the region owner or learner. Enter individual four-character actions at a clear 3270 and record the task and region each time.
- Compare the balance digits on each 16-byte row with its opening account. Take counts between completed tasks in this idle window.
- Explain why submitting BW11 twice would create two copies of each sequence. If an append fails midway, identify accepted work through the owner before retrying.

## Prove a recoverable dequeue by redelivery

Observe the same 16 bytes after intentional rollback, then commit the read and prove the queue is empty from another task.

[Host compile and bind](../../labs/module11/C11L03_BUILD.jcl) · [Recoverable queue and backout probe](../../labs/module11/BNKR11.cbl) · [Owner deployment and 3270 actions](../../labs/module11/C11L03_RUN.txt) · [Expected result](expected-03.txt)

The committed marker is visible again after a verified rollback and disappears on committed consumption. A further read reports QZERO.

- Obtain a fresh local BC11 destination. Require effective LOGICAL recovery, working CICS system log, transaction backout, no trigger and no concurrent readers. Keep the nonrecoverable BD11 unchanged.
- Stage the FB 80 source as SOURCE(BNKR11) and its build JCL in your Module 02 libraries. Preserve Area A, the column 7 indicator and all literal bytes. Substitute the approved job card, private qualifiers, CICS release and your site's procedure and DD overrides.
- Use ISPF SUBMIT. In SDSF inspect JESJCL and the translation, compile and binder listings. Verify integrated CICS translation, the site's reentrant COBOL options, binder resolution and the named replacement object. Release only accepted step codes through the owner’s private library route.
- Use the matching RUN worksheet after promotion. A NOTE is an instruction for the region owner or learner. Enter individual four-character actions at a clear 3270 and record the task and region each time.
- Compare the complete BY11 and BZ11 ticket images after checking that only one production occurred. Retain the evidence of the rollback and final queue inquiry.
- Stop entry on an unresolved backout, contention or missing terminal confirmation. Supply the destination, task ID, time, UOW and protected log evidence before deciding to repeat any action.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The account snapshot supplies the three original banking balances. A temporary teller selection can be rebuilt, while an accepted transfer notice needs a recoverable route and an independently checked posting reference. Carry the Module 09 replay test forward when designing a real downstream consumer.

## Technical references

- Check creation, append and the pairing of ITEM with REWRITE. [IBM · EXEC CICS WRITEQ TS](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-writeq-ts)
- Check receive length, one-based positions and failed item requests. [IBM · EXEC CICS READQ TS](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-readq-ts)
- Review whole-list deletion and absent-queue responses. [IBM · EXEC CICS DELETEQ TS](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-deleteq-ts)
- Check the configured prefix, location, recovery and sharing information. [IBM · INQUIRE TSMODEL](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-inquire-tsmodel)
- Inspect the actual queue and item count through the approved operator route. [IBM · CEMT INQUIRE TSQUEUE / TSQNAME](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-cemt-inquire-tsqueue-tsqname)
- Check the destination name and producer record boundary. [IBM · EXEC CICS WRITEQ TD](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-writeq-td)
- Interpret QZERO, QBUSY, NOSUSPEND and the length contract. [IBM · EXEC CICS READQ TD](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-readq-td)
- Trace the queue through the local region and its storage. [IBM · Intrapartition transient data queues](https://www.ibm.com/docs/en/cics-ts/6.x?topic=control-intrapartition-transient-data-queues)
- Review the owner’s recovery and trigger attributes. [IBM · Defining intrapartition transient data queues](https://www.ibm.com/docs/en/cics-ts/6.x?topic=resources-defining-intrapartition-transient-data-queues)
- Check how local, remote and indirect destinations expose different information. [IBM · INQUIRE TDQUEUE](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-inquire-tdqueue)
- Identify the effective recovery policy on the actual destination. [IBM · Transient data queue definitions](https://www.ibm.com/docs/en/cics-ts/6.x?topic=definitions-transient-data-queue-tdqdef)
- Check trigger cycling, empty handling and task scheduling. [IBM · Automatic transaction initiation](https://www.ibm.com/docs/en/cics-ts/6.x?topic=control-automatic-transaction-initiation-ati)
- Trace the completed unit of work and conditions reported by its coordinator. [IBM · EXEC CICS SYNCPOINT](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-syncpoint)
- Check what the controlled consumer asks the recovery manager to do. [IBM · EXEC CICS SYNCPOINT ROLLBACK](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-syncpoint-rollback)
- Distinguish restoration of a recoverable resource from other task effects. [IBM · Transaction backout](https://www.ibm.com/docs/en/cics-ts/6.x?topic=recovery-transaction-backout)
- Follow the authorized resource-definition route. [IBM · CEDA transaction](https://www.ibm.com/docs/en/cics-ts/6.x?topic=transactions-ceda)
- Check exact primary-key reads of the Module 07 training copy. [IBM · EXEC CICS READ](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-read)
- Review the single-turn 3270 reply after the queue action. [IBM · The SEND TEXT command](https://www.ibm.com/docs/en/cics-ts/6.x?topic=output-send-text-command)
