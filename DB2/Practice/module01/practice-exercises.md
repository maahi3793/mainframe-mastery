# Db2 Module 01 · Introduction to Db2 for z/OS

Attempt each exercise before reading its self-check.

## 1. Separate the connection and table name

Your approved training session shows subsystem TDB1 and your statement reads ZTRAIN.BANK_ACCOUNT. Another session shows TDB2 and reads the same two-part name. Name the connection evidence and naming evidence in each result and decide whether comparison is meaningful yet.

**Self-check**

Record TDB1 or TDB2 as the target and ZTRAIN.BANK_ACCOUNT as the SQL object in each run. Ask whether both targets hold the same fixture and whether both environments are authorized for this exercise. Matching names and row counts alone leave those questions open.

## 2. Classify four names in an incident note

An operations note says TDB1, ZTRAIN.BANK_TXN, TRNDB and TRNTS. It identifies TRNDB and TRNTS as database and table space. Write which name you would put in FROM and which names you would trace with an administrator.

**Self-check**

FROM ZTRAIN.BANK_TXN names the SQL source. TDB1 belongs to the connection. The database TRNDB and table space TRNTS describe storage and utility context and can be checked against approved catalog information.

## 3. Choose data or metadata for each question

Decide how you would answer three requests. Identify the table-space name, show every submitted transaction ID, and verify the third account's opening balance.

**Self-check**

Use authorized catalog metadata such as SYSIBM.SYSTABLES for the storage name. Read ZTRAIN.BANK_TXN for the submitted IDs and ZTRAIN.BANK_ACCOUNT for the balance. The expected result for account 30003 is 0.00.

## 4. Trace a SPUFI run from input to evidence

Describe what you would verify before running the account roster through SPUFI, what you would save, and how you would avoid a partial comparison when the report spans screens.

**Self-check**

Confirm the DB2I target, input member and statement delimiter, then direct the report to an approved scratch output data set. Save the member and output references and read the entire output, including statement diagnostics and all rows.

## 5. Locate the batch reports

The site's TSO batch wrapper is approved for DSNTEP2. Identify which DD carries the supplied SQL, which DD holds the formatted result, and where you would check an attachment failure that occurred before SQL execution.

**Self-check**

SYSIN carries each lab statement and DSNTEP2 writes results to SYSPRINT. Check the job and step logs and the TSO message DD used by the site, commonly SYSTSPRT, for an earlier attachment failure. Record the job ID and step.

## 6. Read the roster without losing cents

Run the first lab, or predict from its expected output. Record the names and balances, then write a two-column SELECT that would show just the ordered account identifier and opening balance.

**Self-check**

Rows are 10001 Grace Hopper 1000.00, 20002 Alan Turing 500.00 and 30003 Ada Lovelace 0.00. Select ACCOUNT_ID and OPENING_BALANCE from the qualified account table and ORDER BY ACCOUNT_ID. Retain 0.00 in the third row.

## 7. Compare input sequence with transaction ID

Identify SOURCE_LINE and TXN_ID for the first two detail rows, then predict which row is first if ORDER BY SOURCE_LINE is changed to ORDER BY TXN_ID, SOURCE_LINE.

**Self-check**

Source line 1 has TXN_ID 00000003 and source line 2 has TXN_ID 00000001. With ascending ID order, source line 2 appears first. The SOURCE_LINE tie-breaker makes the order of duplicate IDs reproducible.

## 8. Find the duplicate in the evidence

Locate both occurrences of TXN_ID 00000008. Compare their operations and destination values, then identify the field that preserves their separate raw occurrences.

**Self-check**

Line 8 is a deposit (D) and line 9 is a withdrawal (W). Both have NULL destinations. SOURCE_LINE distinguishes the records and ties each occurrence to the exact original file position.

## 9. Keep character amounts intact

Find the raw amount for source line 12 and compare its format with that of source line 1. Explain what those two result cells prove about the raw seed.

**Self-check**

Line 12 displays 00000010X and line 1 displays 000020000. Their nine-character representation shows that both the zero padding and the invalid X were retained. These are input character values, with amount parsing left to later checks.

## 10. Recover the meaning of two destinations

Compare TO_ACCOUNT on lines 2 and 5 of the detail result and verify both values against the fixed-width input. Describe how you would render the cells in a plain-text comparison.

**Self-check**

Line 2 has source sentinel 00000 and SQL NULL. Write NULL for that result cell. Line 5 has source 99999 and the query shows 99999. Keep the unknown account reference visible as the sender supplied it.

## 11. Compare a result row with its count value

Run the count lab and reconcile it to the detail output. Predict the count result and detail result if an approved test schema had an empty raw table.

**Self-check**

The seeded query returns one row whose count value is 12. An empty raw table still produces one COUNT(*) row whose value is 0. The detail query on the empty copy produces zero rows.

## 12. Triage three statement outcomes

Describe what you check first for a table lookup with SQLSTATE 42704, a SELECT with SQLSTATE 42501 and a restricted detail filter with SQLSTATE 02000.

**Self-check**

For 42704, capture the target and check the qualified object name. For 42501, capture the operation, qualified object and effective authorization identity. For 02000, compare the filter with fixture data and verify the actual number of returned rows.

## 13. Test the sufficiency of a count

Suppose a copied dataset replaces the source line 12 transaction with another submission, leaving a total of twelve. Say which supplied lab can still show the changed content and give the exact row key you would use to lead a comparison.

**Self-check**

The transaction count remains 12. The ordered detail lab can show changed values if the replacement affects any displayed field. Check SOURCE_LINE 12 for the original TXN_ID 00000011 and RAW_AMOUNT 00000010X. If only an undisplayed field could differ, compare that field or RAW_RECORD directly.

## 14. Write a baseline handoff

Write a short handoff for a reviewer who sees three accounts, twelve raw transactions and four accepted items in the earlier mixed run. Include enough execution evidence for the reviewer to reproduce the SQL checks and explain the status of the mixed-run proposal.

**Self-check**

Record target, qualified schema, seed identity, SQL file or member, execution route, statement outcome and output reference. Label 3 as account count, 12 as raw input, and 4 accepted plus 8 rejected as COBOL classification. JCL held the mixed-run proposal at application RC 4.
