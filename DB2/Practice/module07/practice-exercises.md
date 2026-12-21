# Db2 Module 07 · Embedded SQL in COBOL

Attempt each exercise before reading its self-check.

## 1. Trace the account interface

List the input host variable and the two output host variables in DB07L01. Match each one to its Db2 column and explain where the colon is required.

**Self-check**

HV-ACCOUNT-ID supplies ACCOUNT_ID. ACCOUNT_NAME and OPENING_BALANCE are assigned to HV-ACCOUNT-NAME and HV-OPENING-BAL in that order. Use the colon in the SQL block. Ordinary COBOL MOVE or DISPLAY uses the field name without it.

## 2. Predict the retained bytes

Run or trace DB07L01 with its supplied two keys. On the second request, assume that the previous name and balance bytes are still present. Which record may the program print and why?

**Self-check**

The first request reports ACCOUNT|10001|Grace Hopper|0001000.00. The second gets +100 with no assignments to the output targets, so it reports NO ACCOUNT|99999 while skipping both old output fields.

## 3. Keep narrower targets out of the contract

A copy of DB07L01 changes HV-ACCOUNT-NAME to PIC X(5) while BANK_ACCOUNT stays unchanged. Explain which assumption breaks and what to inspect before accepting a shortened display.

**Self-check**

The five-character slot cannot safely hold the original full name or all legal VARCHAR(20) values. Inspect SQLCODE and SQLWARN1 in the SQLCA for the character assignment and use a supported host field wide enough for the full contract.

## 4. Preserve cents

Map OPENING_BALANCE DECIMAL(9,2) to a compatible COBOL host field. Explain the role of V and why OUT-BALANCE is separate.

**Self-check**

Use PIC S9(7)V99 COMP-3 as the receiver. V places an implied decimal point between seven integer digits and two fractional digits. The numeric-edited PIC 9(7).99 produces an actual decimal point for the known nonnegative fixture balances.

## 5. Retain the physical record identity

Choose the input host key for a singleton check of the first occurrence of transaction ID 00000008. What would be wrong with using that ID alone as the predicate?

**Self-check**

Use source line 8 as the integer host predicate and verify the saved evidence for that record. The business ID occurs on source lines 8 and 9, so ID alone can produce multiple rows and SQLCODE -811 in singleton SELECT INTO.

## 6. Explain two independent meanings

For DB07L02, predict SQLCODE, the indicator and the application output for each programmed source line.

**Self-check**

Line 7 succeeds with SQLCODE 0, indicator 0 and AMOUNT|07|0000000.00. Line 12 succeeds with SQLCODE 0, indicator -1 and AMOUNT|12|NULL. The indicator separates present zero from SQL NULL.

## 7. Design the missing-indicator probe

In a separate training source copy, remove only the AMOUNT output indicator from DB07L02. Predict which selected row exposes the altered interface and identify the related Db2 condition.

**Self-check**

Line 7 returns a present numeric zero. Line 12 has a null value and no indicator in the modified fetch target. Expect Db2 SQLCODE -305 and use the failed SQL diagnostic, rather than printing the amount storage.

## 8. Distinguish no row from NULL

Change the second lookup to source line 99 on paper. Compare the decision path with the original source line 12.

**Self-check**

With the staged 12-row fixture, 99 produces no row and Db2 returns +100 without assigning the targets. DB07L02 treats any nonzero code as failure, yields application return code 8 and bypasses the indicator branch. Line 12 returns a row whose amount is NULL.

## 9. Keep SQLCODE and program status separate

For the generated record HOLD, identify the expected DB07L03 SELECT SQLCODE and application return code. Which one belongs in the generated report and which one helps explain the Db2 execution?

**Self-check**

The counts SELECT succeeds with SQLCODE 0. The COBOL control decision emits HOLD and returns 4. Save the statement diagnostic and application return code as separate pieces of execution evidence.

## 10. Predict independent counts

Use the 12 source positions and original outcomes to predict the four fields of the CONTROL row. Explain how the aggregate name COUNT(O.SOURCE_LINE) contributes a test.

**Self-check**

The row is CONTROL|12|12|4|8. Counting the left rows gives 12 inputs. O.SOURCE_LINE is present only on a matched outcome row, which yields the separate 12. The CASE expressions count four A rows and eight R rows.

## 11. Diagnose an incomplete outcome copy

Without altering the shared fixture, reason from a private snapshot where the outcome for source line 9 was omitted. What mixed-batch disposition does DB07L03 report?

**Self-check**

The left join retains 12 inputs. With rejection evidence for line 9 omitted, matched falls to 11, accepted stays 4 and rejected falls to 7. The application emits CONTROL|12|11|4|7 and CHECK OUTCOMES with return code 8.

## 12. Reason through an empty population

If the input table had zero rows in a separate training snapshot, would DB07L03 branch on +100. What output and return code should you expect?

**Self-check**

An ungrouped COUNT aggregate still returns one row with zeros. The program emits CONTROL|0|0|0|0 and NO INPUT and returns 4. The SQLCODE is 0 because that aggregate row exists.

## 13. Diagnose the wrong qualifier

A terminal query against the held fixture returns 12 inputs. DB07L03 starts successfully but reaches NO INPUT under a different training package. List the evidence needed before changing SQL.

**Self-check**

Compare the connection and subsystem used for the terminal and job, the runtime plan and collection, the actual package and its QUALIFIER, and the table contents in that schema. Setting a dynamic current schema in the terminal does not change static package qualification.

## 14. Select the next read pattern

A request asks for both records with TXN_ID 00000008 and their saved outcomes in input order. Explain which fields to project, how to order them and why to move beyond the singleton pattern in this module.

**Self-check**

Project SOURCE_LINE, TXN_ID and the outcome joined on SOURCE_LINE. Add ORDER BY SOURCE_LINE to return lines 8 and 9 consistently. An ordered cursor is the Module 09 pattern for processing the two matching rows while retaining their distinct physical identities.
