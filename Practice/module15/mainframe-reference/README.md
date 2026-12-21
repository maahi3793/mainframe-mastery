# Mainframe reference material

These files are **unexecuted reference templates**. They are separate from the three GnuCOBOL exercises. They need site-specific resources, appropriate translators/precompilers, compiler/link options, packages/plans where applicable, authorization, and an actual target environment.

- [Batch JCL](bank-batch.jcl) shows DD allocation and an RC0-only downstream gate. Adapt the local file bindings and program build first. The downstream program is a placeholder.
- [Db2 DDL](account-schema.sql) sketches an account table and an event-key constraint. It does not implement transfer orchestration or select an idempotency policy for a real system.
- [Db2 COBOL example](db2-account-example.sqb) illustrates SELECT INTO, a VARCHAR host group, a null indicator, SQLCA and result classification. It has not been precompiled or bound.
- [CICS skeleton](cics-transfer-example.cbl) illustrates LINK, COMMAREA length, RESP/RESP2 and a wrapper-owned syncpoint. Its BANKPOST service and 100-byte contract are placeholders, distinct from the local M15POST helper.
- [IMS call flow](ims-call-flow.txt) explains the PCB/SSA and status boundary without inventing a runnable database layout.

The local text files use ASCII-compatible digits and newline delimiters. Mainframe FB/VB data sets, EBCDIC text, packed decimal, runtime interfaces and program objects need deliberate mapping. Transferring a `.cbl` file or setting a DD name does not perform those conversions.

For two balance updates, a production design must coordinate the ledger event and both updates in one recoverable unit of work, with an agreed duplicate key, appropriate locking, and a defined recovery policy. The local banking capstone proves per-transaction calculations and proposals in one process; it does not supply database commit, crash recovery, concurrency control, or durable cross-run idempotency.

The examples paraphrase these primary references:

- [Db2 SQLCA and host status](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=catiss-defining-sql-communications-area-sqlstate-sqlcode-in-cobol)
- [Db2 build stages](https://www.ibm.com/docs/en/db2/12.1.x?topic=sql-building)
- [Db2 environment-dependent deadlock handling](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=locks-lock-contention-suspension-deadlock-timeout)
- [CICS SYNCPOINT](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-syncpoint)
- [CICS response conditions](https://www.ibm.com/docs/en/cics-ts/6.x?topic=applications-dealing-exception-conditions)
- [IMS database-call statuses](https://www.ibm.com/docs/en/ims/15.6.0?topic=codes-database-calls-dli-status)
