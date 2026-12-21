# Db2 Module 14 · Utilities & Recovery

[Open the lesson](../../modules/module-14-utilities.html) for the full source and physical-line explanations.

## Prepare and run

1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.
2. Verify the private database, table space and data set names before submitting each utility job. Confirm the lab’s SQL prerequisites, accepted utility completion and application rows before moving on.
3. Retain each utility listing and compare the documented row checks before continuing.

### Module preparation

- Provision the original bank fixture, a fresh logged 4K UTS, and private SQL and utility authority. Use a single ordinary account table in the training space.
- Confirm the intended subsystem, data set naming, catalog and utility evidence access with your instructor. Use fresh utility IDs and output data sets.
- Work with exclusive control of the disposable target for the recovery rehearsal. Confirm whether host sorting is dynamically allocated or site-managed.

### Module run steps

- Run the Lab 1 SQL preparation one statement at a time and commit only after comparing the three rows. Run UNLOAD and cross-check SYSREC and SYSPUNCH.
- Capture Lab 2 SQL evidence before and after RUNSTATS, then compare catalog metadata and the live count and total.
- For Lab 3 use the four SQL sections and two JCL decks in the stated order. Verify the cataloged full copy, the committed private update, both recovery-step results and the restored rows.

## Export an account row stream and its reload map

Copy the original opening fixture into the private table, then use UNLOAD to extract its rows and a mapping for reload.

[Lab source](../../labs/module14/DB14L01_UNLOAD.jcl) · [SQL setup and baseline](../../labs/module14/DB14L01_SETUP.sql) · [Expected evidence](expected-unload.txt)

Expect three opening accounts and associated control cards. Inspect the expected logical rows by key after decoding.

### Before you run

- Ask the instructor to provision a fresh, empty, logged 4K UTS Z14BANK.ACCTTS and authorize its single table and unique index. Use Z14OWN for private SQL objects and substitute the authorized training fixture qualifier for ZTRAIN.
- Run the setup companion in a manual-commit session, one statement at a time. Compare the ordered three-row baseline before executing COMMIT. Stop on any deviation.
- Use fresh result data set names and replace the job settings, user qualifier, DBT1 and libraries with site values.

### Inspect

- Expect normal RC 0, a three-row utility count and the generated map. File existence alone does not establish the extract count.
- Use the generated map for record layout and the installed tool for decoding. Compare records by account key because UNLOAD does not promise query order.
- Keep SYSREC and SYSPUNCH together. Review the generated LOAD target before using it against a separately approved empty table.

## Refresh statistics on the private table space

Collect unsampled table and index statistics and compare the resulting catalog row with an independent live SQL count.

[Lab source](../../labs/module14/DB14L02_RUNSTATS.jcl) · [SQL verification before and after](../../labs/module14/DB14L02_VERIFY.sql) · [Expected evidence](expected-runstats.txt)

Expect a successful report, CARDF of three and live data of three rows totaling 1500.00. Save actual STATSTIME separately.

### Before you run

- Start with the verified private snapshot from Lab 1. Check utility authority and confirm the target is your UTS.
- Run both SQL verification queries before the utility. Agree on the training work window and keep other changes away from the private table.
- Choose a fresh utility ID and retain the actual phase report.

### Inspect

- Expect table and related index observations. Compare actual SQL COUNT(*) and SUM with the data baseline.
- CARDF reflects a collection. Check the run scope, sampling and update options before interpreting it.
- An EXPLAIN result is separate evidence. A scan can be reasonable for the three-row fixture.

## Restore a private opening snapshot from a full copy

Create a registered full image copy, commit a disposable 25.00 change, then restore the known baseline and synchronize the private index.

[Lab source](../../labs/module14/DB14L03_COPY.jcl) · [Recovery JCL after the committed change](../../labs/module14/DB14L03_RECOVER.jcl) · [Gated SQL evidence and change](../../labs/module14/DB14L03_VERIFY.sql) · [Expected evidence](expected-recover.txt)

Expect the original balances before COPY, a committed 1025.00 on 10001 before RECOVER, and all three original balances after RECOVER and REBUILD.

### Before you run

- Confirm exclusive use of the isolated, logged, single-table private space during this exercise. Keep shared BANK_ACCOUNT and any linked objects out of the target scope.
- Run only section A of the SQL companion before the COPY deck. Require COPY RC 0, a cataloged copy data set and a matching section B recovery record.
- Run section C sequentially, checking the guarded update before committing. Read back 1025.00 and end the read unit. Obtain the approved private recovery go-ahead and reconcile the exact TOCOPY DSN with the catalog.
- Run the recovery companion deck and check both steps before running section D in a fresh read unit. Review actual restrictive states and site-required post-recovery actions.

### Inspect

- The REBUILD step is conditional on successful RECOVER. If either step is bypassed or fails, preserve the messages and stop the exercise.
- Final business evidence is each restored account and the 1500.00 control total. The later test update was committed and is absent after recovering to the earlier full image.
- Record actual copy point, member/job identities, utility RCs and settings. The reference files supply only the reproducible evidence contract.

## Notes and boundaries

- For a repeated exercise choose a fresh private target, utility IDs and output dataset names, or use the cleanup procedure approved by the training instructor.
- The private UTS and source table names are examples. Apply substitutions consistently in DDL, JCL, catalog filters and notes.
- The reference outputs are logical fixture evidence. Actual data set lengths, allocation, copy timestamps, utility messages, return codes and runtime effects require the authorized training host.
- The 25.00 recovery change is confined to the isolated training table. Use the full site recovery design for related objects and post-recovery return to service.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The lessons use the original 1500.00 banking opening state. Keep its recovery identity separate from the processed totals in the COBOL and JCL capstone before comparing a later run, unload or restored object.

[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Technical references

- Shows Db2 invocation through DSNUTILB and the standard printed output DDs. [IBM Db2 13 for z/OS · Invoking an online utility with DSNUPROC](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=idou-supplied-jcl-procedure-dsnuproc-invoking-db2-online-utility)
- Defines the scope, file mapping, selection fields and share level. [IBM Db2 13 for z/OS · UNLOAD control statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=unload-syntax-options-control-statement)
- Explains SYSIN, SYSPRINT, unload data and generated LOAD statements. [IBM Db2 13 for z/OS · UNLOAD utility data sets](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=utilities-unload)
- Describes input format, target options, state and logging choices. [IBM Db2 13 for z/OS · LOAD control statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=load-syntax-options-control-statement)
- Describes table and index scope, unsampled collection and update options. [IBM Db2 13 for z/OS · RUNSTATS TABLESPACE syntax and options](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=runstats-tablespace-syntax-options)
- Maps utility statistics to the updated catalog columns. [IBM Db2 13 for z/OS · Review of RUNSTATS output](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=runstats-review-output)
- Explains the use of catalog and real-time statistics. [IBM Db2 13 for z/OS · Statistics Db2 uses for access-path selection](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statistics-used-access-path-selection)
- Describes share levels, work phases and inline image-copy options. [IBM Db2 13 for z/OS · REORG TABLESPACE control statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tablespace-syntax-options-reorg-control-statement)
- Shows full versus incremental copies and local copy DD options. [IBM Db2 13 for z/OS · Sample COPY control statements](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=copy-sample-control-statements)
- Describes registered copy types, scope, share level and log identifiers. [IBM Db2 13 for z/OS · SYSIBM.SYSCOPY catalog table](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-syscopy)
- Defines TOCOPY, common point choices and valid recovery scope. [IBM Db2 13 for z/OS · RECOVER control statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recover-syntax-options-control-statement)
- Connects recovery-point selection, restrictive state and post-recovery activity. [IBM Db2 13 for z/OS · Point-in-time recovery](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recover-point-in-time-recovery)
- Shows rebuilding all indexes on a table space and dynamic sort-work options. [IBM Db2 13 for z/OS · Sample REBUILD INDEX control statements](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=index-sample-rebuild-control-statements)
- Explains consistent recovery and synchronizing indexes. [IBM Db2 13 for z/OS · Recovering a table space and all of its indexes](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=data-recovering-table-space-all-its-indexes)
- Explains restrictive states and why real-time statistics require attention. [IBM Db2 13 for z/OS · Effects of running RECOVER](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recover-effects-running)
- Summarizes the need to consider related objects, allocation and recovery scope. [IBM Db2 13 for z/OS · Before running RECOVER](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recover-before-running)
