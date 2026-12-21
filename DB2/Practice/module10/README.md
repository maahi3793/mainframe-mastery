# Db2 Module 10 · SQLCODE Diagnostics

[Open the lesson](../../modules/module-10-sqlcode.html) for the full source and physical-line explanations.

## Prepare and run

1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.
2. Use the Db2 SQL coprocessor or approved precompiler, bind the resulting DBRM, and run on the training subsystem. The package needs the qualifier for the shared banking tables. Compare the application DISPLAY records and the program outcome separately.
3. Review the execution diagnostics and compare the expected application records or build evidence.

[Build, bind and run guide](../../modules/module-08-compile-bind-run.html)

### Module preparation

- Confirm that the approved training schema contains BANK_ACCOUNT, BANK_TXN and BANK_OUTCOME from the shared setup.
- Build the three members privately using the native static SQL route in Module 08 and retain the DBRM, package, plan and load identities.
- Keep application output separate from job and subsystem messages. Use the exact banking fixture for comparisons.

### Module run steps

- Use the Module 08 build and bind route with distinct member identities and the approved static SQL training qualifier.
- Run the three read-only examples in order. Confirm the runtime plan and load member used by each step.
- Compare the lab application records exactly. Keep fresh diagnostics, expected versus observed return codes, and native messages with their statement labels.

## Classify a zero balance and an absent account

Read account 30003 and missing key 99999 through the same singleton statement. Tie the code and state to the requested key before using any returned balance.

[Lab source](../../labs/module10/DB10L01.cbl) · [Expected evidence](expected-no-data.txt)

The first record shows the actual zero balance for account 30003. The second shows +100 and SQLSTATE 02000 with NO-ROW. Both are expected, so the application returns 0.

### Before you run

- Verify the seed contains account 30003 with opening balance 0.00 and has no account 99999.
- Build the fixed-format member with SQLCA support and bind it with the shared training schema as its qualifier.
- Predict which key permits the program to use the amount after SELECT INTO.

### Inspect

- The saved SQLCODE, SQLSTATE and SQLWARN0 describe READ-BALANCE only. Another SQL statement would populate the communication area again.
- The no-row output includes the requested key and excludes the balance buffer, which can still contain a prior value.
- Compare the application return code and the two business output records independently of JES and Db2 messages.

## Recover a nullable result with an indicator

Deliberately read line 12 without an indicator, save its diagnostic, then repeat with an indicator. Show that a delivered row with a NULL amount differs from a missing row.

[Lab source](../../labs/module10/DB10L02.cbl) · [Expected evidence](expected-null-diagnostic.txt)

The two records show -305 with SQLSTATE 22002 and a successful corrected read with indicator -1. The corrected NULL is reported without reading stale amount bytes. The deliberate diagnostic is handled and the application returns 0.

### Before you run

- Use the unchanged fixture. Source line 12 must exist and AMOUNT must be SQL NULL.
- Build and bind this source according to Module 08. The SELECT without an indicator is deliberately left in the lab.
- Predict whether a numeric zero, a NULL, or no row should be recorded by the corrected statement.

### Inspect

- The first SELECT is valid to prepare, but its nullable result cannot be moved into the sole numeric output host variable.
- The second SELECT replaces SQLCA, so the application uses the previously copied code and state for its first output line.
- An indicator of -1 makes the amount unavailable for numeric use. The program prints NULL while retaining a clean SQL statement result.

## Diagnose singleton cardinality and retain both records

Probe transaction ID 00000008 as a singleton to expose the cardinality diagnostic, then read both physical records using source ordinals and attach their held-run outcomes.

[Lab source](../../labs/module10/DB10L03.cbl) · [Expected evidence](expected-duplicate-diagnostic.txt)

Three records show source lines 08 and 09 with operations D and W and the duplicate rejection reason, then the original -811 and 21000 diagnostic. The handled demonstration returns 0.

### Before you run

- Keep both original BANK_TXN rows for transaction ID 00000008. Preserve their separate BANK_OUTCOME rows as supplied.
- Build a fresh private member, DBRM, package and run plan using the process in Module 08.
- Write down the singleton key, physical key and expected COBOL output separately before running.

### Inspect

- The first SELECT requests a singleton but qualifies both positions. Treat its output host data as unusable even if a value was physically copied out.
- Checking the two source lines reconciles the duplicate without arbitrarily selecting one row or altering the held input.
- After the diagnostic lookups finish, compare the original saved SQLCODE and state with the separately produced business rejection records.

## Notes and boundaries

- The intentional -305 and -811 statements belong in the training labs. They serve as controlled input and host contract cases.
- All programs use the shared fixture without modifications, including the two original occurrences of transaction ID 00000008.
- The replay verifies query results and COBOL branches for the supplied fixture. Native diagnostics, attachment behavior and bind evidence require Db2 for z/OS.
- The sample RC mapping applies to the lab programs. An application can assign different business severities in its own run contract.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The three programs use the exact curated rows from the COBOL Module 15 held-bank proposal and JCL Module 17 replay. They retrieve original identity, amount and rejection evidence and distinguish each business record from the SQL condition that retrieved it.

[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)

## Technical references

- Defines SQLCODE categories and how SQLWARN0 qualifies successful execution. [IBM Db2 for z/OS · SQL codes](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-sql-error)
- Documents SQLSTATE classes and condition examples. [IBM Db2 for z/OS · SQLSTATE values](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-sqlstate-values-common-error)
- Describes the SQL communication area and the COBOL preparation options. [IBM Db2 for z/OS · SQLCA, SQLSTATE and SQLCODE in COBOL](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=catiss-defining-sql-communications-area-sqlstate-sqlcode-in-cobol)
- Describes how condition and row details are represented in SQLCA. [IBM Db2 for z/OS · SQL communication area fields](https://www.ibm.com/docs/en/SSEPEK_13.0.0/pdf/db2z_13_sqlrefbook.pdf#page=2389)
- Describes statement, row count and condition information available to an application. [IBM Db2 for z/OS · GET DIAGNOSTICS](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-get-diagnostics)
- Provides a sample of formatting SQLCA information for an embedded application. [IBM Db2 for z/OS · DSNTIAR worked scenario](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=dsntiar-scenario-using)
- Distinguishes documented no-data situations and SQLSTATE 02000. [IBM Db2 for z/OS · SQLCODE +100](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-100)
- Explains a NULL retrieval into an output host variable that has no indicator. [IBM Db2 for z/OS · SQLCODE -305](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-305)
- Explains data representations and native host declarations. [IBM Db2 for z/OS · COBOL host and indicator declarations](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-declaring-host-variables-indicator-variables-in-cobol)
- Defines excessive result cardinality for embedded singleton or scalar queries. [IBM Db2 for z/OS · SQLCODE -811](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-811)
- Explains why a write can violate a uniqueness condition. [IBM Db2 for z/OS · SQLCODE -803](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-803)
- Documents reason codes and identities in a package lookup failure. [IBM Db2 for z/OS · SQLCODE -805](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-805)
- Explains a consistency mismatch between application and bound DBRM artifacts. [IBM Db2 for z/OS · SQLCODE -818](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-818)
- Illustrates how -911 and -913 affect units of work under documented attachment scenarios. [IBM Db2 12 for z/OS · Managing Performance](https://www.ibm.com/docs/en/SSEPEK_12.0.0/pdf/db2z_12_perfbook.pdf#page=211)
- Documents contention reason codes and relevant transaction and cursor behavior. [IBM Db2 for z/OS · SQLCODE -913](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-913)
