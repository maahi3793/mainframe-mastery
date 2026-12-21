# Db2 Module 09 · Cursors & Batch Processing

[Open the lesson](../../modules/module-09-cursors.html) for the full source and physical-line explanations.

## Prepare and run

1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.
2. Use the Db2 SQL coprocessor or approved precompiler, bind the resulting DBRM, and run on the training subsystem. The package needs the qualifier for the shared banking tables. Compare the application DISPLAY records and the program outcome separately.
3. Review the execution diagnostics and compare the expected application records or build evidence.

[Build, bind and run guide](../../modules/module-08-compile-bind-run.html)

### Module preparation

- Provision the original shared banking fixture with all 3 accounts and 12 source rows, plus their saved outcomes.
- Use the native preparation and run route from Modules 07 and 08 and bind static names with the approved qualifier for the fixture.
- Retain separate output per run and preserve fixed-format source through column 72.

### Module run steps

- Build, link and bind a single source member, then record the actual executable, collection, plan, schema and Db2 location.
- Run each program in a private training session and compare the DISPLAY evidence and actual run status with its practice guide.
- Compare the final controls with the COBOL held-run report and the SQL reconciliation from Module 06.

## Read the opening account roster with a row cursor

Walk DECLARE, OPEN, one-row FETCH, EOF and CLOSE while displaying the three original opening balances.

[Lab source](../../labs/module09/DB09L01.cbl) · [Expected evidence](expected-01.txt)

The application emits three roster rows in account order and END|00003. The zero balance on 30003 appears as 0.00. An approved normal run should reach COBOL return code 0.

### Before you run

- Translate the downloaded fixed-format COBOL to the approved FB 80 source data set with the site’s text transfer settings. Keep source through column 72.
- Use the authorized training build, bind and run route from Module 08. Use a distinct DBRM, load member and private package for this program. Bind the unqualified table references to the schema containing the shared banking fixture.
- Retain the build and run identifiers and compare the ordered DISPLAY rows separately from Db2 command messages and JES step completion.
- Verify the three original master rows with Db2 Module 01 before running this member.

### Inspect

- The first fetch delivers account 10001 and the final successful fetch delivers 30003.
- A fourth fetch normally yields +100. It adds no row and does not reuse the old contents of the host variables.
- The END marker is written after CLOSE succeeds. A SQL-ERROR line or a missing END marker requires investigation even when some account rows were written.

## Review duplicate and nullable transaction inputs

Read four original physical arrivals and use an output indicator to distinguish numeric zero from a missing parsed amount.

[Lab source](../../labs/module09/DB09L02.cbl) · [Expected evidence](expected-02.txt)

Source lines 7, 8, 9 and 12 appear in arrival order. The two 00000008 rows remain separate, and line 12 has NULL. END reports four rows and one null.

### Before you run

- Translate the downloaded fixed-format COBOL to the approved FB 80 source data set with the site’s text transfer settings. Keep source through column 72.
- Use the authorized training build, bind and run route from Module 08. Use a distinct DBRM, load member and private package for this program. Bind the unqualified table references to the schema containing the shared banking fixture.
- Retain the build and run identifiers and compare the ordered DISPLAY rows separately from Db2 command messages and JES step completion.
- Confirm all twelve arrivals are present. Use the held fixture, which carries the two duplicates and the malformed amount.

### Inspect

- The cursor key is SOURCE_LINE, so the two repeated business IDs appear at ordinals 8 and 9.
- A zero amount has indicator zero. The malformed amount is stored as SQL NULL and yields indicator -1 on the clean single-row fetch.
- If a nullable amount leaves its host buffer unchanged, the indicator branch still prints NULL and bypasses formatting that buffer.

## Reconcile the held batch through a cursor

Use a read-only cursor and one COBOL unit of work to count held input and sum accepted movements without changing any bank balance.

[Lab source](../../labs/module09/DB09L03.cbl) · [Expected evidence](expected-03.txt)

One control line reports 12 arrivals, 4 accepted, 8 rejected, 223.45 deposits, 50.00 withdrawals, 200.00 internal transfers and net +173.45. Normal output contains no SQL-ERROR or DATA-ERROR line.

### Before you run

- Translate the downloaded fixed-format COBOL to the approved FB 80 source data set with the site’s text transfer settings. Keep source through column 72.
- Use the authorized training build, bind and run route from Module 08. Use a distinct DBRM, load member and private package for this program. Bind the unqualified table references to the schema containing the shared banking fixture.
- Retain the build and run identifiers and compare the ordered DISPLAY rows separately from Db2 command messages and JES step completion.
- Read the held COBOL summary and ensure the training input has all twelve rows and their original outcomes.
- Use a stable, dedicated training snapshot for the full read. Leave committing and posting to later modules.

### Inspect

- A left join preserves physical arrivals. A missing outcome would receive ? and cause a controlled failure with the original source line.
- Only accepted D, W and T records contribute money. Raw rejected line 12 carries NULL and increments only the reject count.
- The controls match Module 06 and prior COBOL reports. Add net 173.45 to opening total 1500.00 for the proposal 1673.45. The SQL program emits no balance changes.

## Notes and boundaries

- The COBOL examples use single-row fetching, explicit SQLCA checks and a fixed training snapshot.
- Review SQL diagnostics and batch run status separately from the output rows.
- The examples do not issue COMMIT during their read or verify host attachment behavior locally.
- Their five-digit row-count fields and precision are scoped to the fixed training fixture.
- A native run is needed to capture real Db2 messages and validate your package and plan settings.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

DB09L03 uses the same source-line key, accepted and rejected outcomes, and original amounts as the COBOL Module 15 held proposal and the JCL Module 17 held run. Its cursor reproduces the batch-level monetary controls, then provides a read-only comparison point for Module 06 per-account reconstruction and the later Db2 capstones.

[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Technical references

- Specifies how OPEN executes a static cursor query and uses inputs. [IBM Db2 for z/OS · Static invocation of a SELECT statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=invoked-static-invocation-select-statement)
- Defines cursor name, attributes, select options and scope. [IBM Db2 for z/OS · DECLARE CURSOR statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-declare-cursor)
- Documents cursor state and where execution errors can appear. [IBM Db2 for z/OS · OPEN statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-open)
- Documents row fetch syntax, host targets and positioning. [IBM Db2 for z/OS · FETCH statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-fetch)
- Walks the row cursor execution lifecycle. [IBM Db2 for z/OS · Executing SQL statements by using a row cursor](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=cursor-executing-sql-statements-by-using-row)
- Describes SQLCODE +100 and SQLSTATE 02000 for end of data. [IBM Db2 for z/OS · Specifying the action at the end of the data](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=adburpc-specifying-action-that-row-cursor-is-take-when-it-reaches-end-data)
- Defines how to end an open cursor. [IBM Db2 for z/OS · CLOSE statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-close)
- Explains SQLCODE and the warning field used in the loops. [IBM Db2 for z/OS · Handling SQL error codes](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=programming-handling-sql-error-codes)
- Explains native preparation options and diagnostics storage. [IBM Db2 for z/OS · Defining SQLCA, SQLSTATE and SQLCODE in COBOL](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=catiss-defining-sql-communications-area-sqlstate-sqlcode-in-cobol)
- Explains indicator pairing, nulls and warning cases. [IBM Db2 for z/OS · Host variables](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=v-host-variables)
- Covers supported host and indicator declarations for COBOL. [IBM Db2 for z/OS · Declaring host and indicator variables in COBOL](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-declaring-host-variables-indicator-variables-in-cobol)
- Documents NULL assigned without an output indicator. [IBM Db2 for z/OS · SQLCODE -305](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-305)
- Describes commit cursor state, positioning and exceptions. [IBM Db2 for z/OS · Held and non-held cursors](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=cursors-held-non-held)
- Connects read-only result tables, isolation settings and locking. [IBM Db2 for z/OS · Isolation clause](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statement-isolation-clause)
- Explains preserving the left input when the right match is missing. [IBM Db2 for z/OS · Outer joins](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=table-outer-joins)
- Explains ORDER BY and result order. [IBM Db2 for z/OS · Ordering the result rows](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=table-ordering-result-rows)
