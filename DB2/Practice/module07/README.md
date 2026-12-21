# Db2 Module 07 · Embedded SQL in COBOL

[Open the lesson](../../modules/module-07-embedded-sql.html) for the full source and physical-line explanations.

## Prepare and run

1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.
2. Use the Db2 SQL coprocessor or approved precompiler, bind the resulting DBRM, and run on the training subsystem. The package needs the qualifier for the shared banking tables. Compare the application DISPLAY records and the program outcome separately.
3. Review the execution diagnostics and compare the expected application records or build evidence.

[Build, bind and run guide](../../modules/module-08-compile-bind-run.html)

### Module preparation

- Load the shared banking fixture in an authorized training schema and confirm the original counts of 3 accounts and 12 transactions.
- Upload the three fixed-format sources as DB07L01, DB07L02 and DB07L03. Preserve columns through 72. Follow the supplied Module 08 build guidance and use a site-approved Db2 compiler/precompiler or coprocessor configuration with STDSQL(NO).
- Ensure the runtime plan resolves the package for the installed program and that the package qualifier points to the training fixture.

### Module run steps

- Run DB07L01 first and retain its two application records, code paths and application return code.
- Run DB07L02 against the same fixture. Verify null and zero from physical source positions 12 and 7.
- Run DB07L03 and compare the four coverage numbers, HOLD, and application return code 4 alongside the independent SQL evidence.

## Read one account and handle the missing key

Read the original opening balance for account 10001 through COBOL host variables, then demonstrate the +100 branch with 99999.

[Lab source](../../labs/module07/DB07L01.cbl) · [Expected evidence](expected-account.txt)

Two application records appear. The account row shows Grace Hopper and 0001000.00. The missing key produces NO ACCOUNT|99999. The program returns 0 because both outcomes are expected.

### Before you run

- Verify that BANK_ACCOUNT has the three original rows and that 99999 is absent.
- Build and bind the fixed-format member DB07L01 with the approved Module 08 procedure. Bind the package with the training schema as its QUALIFIER and use the approved Db2 runtime plan.
- Predict both SQLCODE outcomes before comparing the final application records.

### Inspect

- The character key 10001 is copied to the input host variable first. SQLCODE 0 permits use of the returned name and balance.
- The second call gets +100 and displays only the requested key. Old output host bytes might still contain Grace Hopper’s values, so those bytes are not used.
- Compare both application records and the program return code separately from TSO, DSN, JES and LE messages.

## Distinguish a parsed zero from a missing amount

Use one physical transaction key and an output indicator to distinguish numeric zero from SQL NULL while keeping the original raw evidence.

[Lab source](../../labs/module07/DB07L02.cbl) · [Expected evidence](expected-amount.txt)

Two application records appear in invocation order. AMOUNT|07|0000000.00 represents a parsed numeric zero and AMOUNT|12|NULL represents the unparsed amount. The program returns 0.

### Before you run

- Confirm source line 7 has a valid zero amount and source line 12 has a malformed amount. Both rows must remain staged.
- Build and bind the program against the same approved training schema as DB07L01.
- Keep the raw fields and the SQL indicator visible as separate pieces of evidence when reviewing the run.

### Inspect

- On source line 7 SQLCODE is 0 and the indicator becomes 0. The actual assigned value is numeric zero.
- On source line 12 SQLCODE is 0 and the indicator becomes -1. The amount host field must not be used even if it still holds the deliberately preloaded sentinel.
- No returned row differs from a returned row with a null column. This program treats missing fixture rows as failure.

## Read the held banking batch controls into COBOL

Bring back four aggregate counts in one static SELECT INTO, verify coverage in COBOL, and produce the original held-run disposition.

[Lab source](../../labs/module07/DB07L03.cbl) · [Expected evidence](expected-control.txt)

CONTROL|12|12|4|8 followed by HOLD. The program returns 4 for the recorded mixed batch. This is the expected application result and the SQL SELECT itself succeeds with SQLCODE 0.

### Before you run

- Confirm BANK_TXN and BANK_OUTCOME are the staged held run from the shared twelve-input fixture.
- Use a plan and package with SELECT access to both tables. Record the actual application result separately from bind and runner status.
- Predict the matched-outcome count as well as the accepted and rejected counts.

### Inspect

- Each original source line is retained by the left join. The non-null joined key identifies lines with a matching outcome, including both duplicate-ID rows.
- The application checks empty input and incomplete coverage separately before making a disposition decision.
- The original held fixture satisfies all coverage rules and records eight rejects, so application return code 4 means HOLD. There is no balance or ledger update.

## Notes and boundaries

- Successful row assignment, intentional no row, null indicator and application outcome are four separate observations.
- The labs use read-only embedded SQL against the shared held run. Use independent private copies when exercising changed population hypotheses.
- The samples use the STDSQL(NO) SQLCA form. The site controls the actual precompiler, compiler, bind and attachment setup.
- The application output contract uses simple fixed-format numeric display for nonnegative fixture amounts. Capture the original records and full SQL diagnostics for an actual host run.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

COBOL Module 15 supplies the fixed input and held proposal. JCL Module 17 retains the corresponding mixed and clean runs. Here the COBOL application reads the shared SQL tables, reports both zero and null explicitly and reaches the same HOLD decision for the four accepted and eight rejected physical rows.

[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Technical references

- COBOL-compatible character, exact decimal and native binary host definitions. [IBM Db2 for z/OS · Host variables in COBOL](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=cobol-host-variables-in)
- Input, output and indicator roles across the embedded SQL interface. [IBM Db2 for z/OS · Host variables](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=variables-host)
- Singleton result cardinality, assignment targets and null handling. [IBM Db2 for z/OS · SELECT INTO](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-select-into)
- COBOL communication and the STDSQL option. [IBM Db2 for z/OS · Defining SQLCA, SQLSTATE and SQLCODE in COBOL](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=catiss-defining-sql-communications-area-sqlstate-sqlcode-in-cobol)
- The fields Db2 makes available through INCLUDE SQLCA. [IBM Db2 for z/OS · Included SQLCA](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=sqlca-included)
- Static package qualification compared with interactive dynamic names. [IBM Db2 for z/OS · Unqualified object name resolution](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=elements-unqualified-object-name-resolution)
- Generate a table declaration and matching COBOL host structure from the catalog. [IBM Db2 for z/OS · Generating DCLGEN declarations](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=definitions-generating-table-view-declarations-by-using-dclgen)
- How a current generated member enters the embedded SQL source. [IBM Db2 for z/OS · Including DCLGEN declarations](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=definitions-including-declarations-from-dclgen-in-your-program)
- Differences between counting rows and non-null values. [IBM Db2 for z/OS · COUNT aggregate](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=functions-count)
- Output data areas and the next-row lifecycle taught in Module 09. [IBM Db2 for z/OS · FETCH](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-fetch)
