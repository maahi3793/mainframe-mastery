# VSAM Module 01 · Create & Load a KSDS

Attempt each exercise before reading its self-check.

## 1. Decode a source record by position

Take the first record from expected-load.txt. Mark byte ranges 1-5, 6-25 and 26-34, then decode the three fields. Check the count of name padding spaces before the balance.

**Self-check**

The key is 10001. The name is Grace Hopper followed by eight spaces. The nine balance digits are 000100000 and the amount is 1000.00. The sum of the field widths is 34.

## 2. Map a COBOL position to an IDCAMS key offset

A proposed definition uses KEYS(5 1). Show which columns this reads and demonstrate the effect using account 10001. Supply the corrected definition.

**Self-check**

Offset 1 starts at the second byte. Columns 2-6 would make the key 0001G. KEYS(5 0) selects columns 1-5 and stores key 10001.

## 3. Trace catalog identities to DDs

From the define deck, list the cluster and its two components. Choose the DSN to put on ACCTOUT in Lab 2 and describe where to review all three names.

**Self-check**

The cluster is ZUSER.VS01.V001.ACCTS. Its names end in .ACCTS.DATA and .ACCTS.INDEX. ACCTOUT addresses .ACCTS and the CATALOG LISTCAT output confirms the named associations.

## 4. Predict what happens on an accidental define resubmit

Suppose DEFBASE reports an existing-entry failure for a cluster known to belong to a completed run. Trace the branch in Lab 1. Identify an action that protects the first run and gives you clean evidence for another run.

**Self-check**

A failing DEFBASE return code bypasses CATALOG. Preserve the first version and review the catalog diagnostics. Select a new private version and replace the version qualifier everywhere in the three decks before submitting them in order.

## 5. Explain the two DFSORT controls

Begin with source cards arranged as 30003, 10001 and 20002 and with their host card padding intact. Write the output key order and the width under the supplied sort and output controls.

**Self-check**

SORT FIELDS=(1,5,CH,A) produces 10001, 20002 and 30003 in that order. OUTREC BUILD=(1,34) preserves the complete business payload and omits the card positions after 34. The output DCB records each logical row at width 34.

## 6. Diagnose a repeated prime key

In a private scratch version, or on paper, append account 20002 again with a changed balance. Predict the staging count and the allowed load behavior under the supplied control statements.

**Self-check**

The sort preserves four rows, including the repeated 20002. The KSDS requires unique prime keys and the NOREPLACE REPRO request cannot use this extra row to overwrite the first stored 20002. Inspect REPRO diagnostics and target state before any further action. A failed load can leave some rows written.

## 7. Audit expected bank totals by hand

Use only the first 34 characters of each of the three source lines. Add the cents fields and convert the total to currency units. Identify the highest-balance key and the zero-balance key.

**Self-check**

The initial sum is 150000 cents or 1500.00. Account 10001 has the highest balance at 1000.00. The zero balance belongs to 30003. This manual total supplements the byte-for-byte comparison.

## 8. Separate utility messages from account records

List the DDs for the stage diagnostic, the load diagnostic, the comparison diagnostic and the final spool record copy. Say which permanent DSN is authoritative for the read-back bytes.

**Self-check**

They are STAGE SYSOUT, LOAD SYSPRINT, MATCH SYSPRINT and SHOW SYSUT2. The sequential read-back image is .CHECK. The diagnostics and output may be in different spool views or classes.

## 9. Test a short read-back without editing the baseline

Reason through a private test containing only 10001 and 20002. Predict the outcome of COUNT FROM(CHKIN) NOTEQUAL(3) and which following steps can run.

**Self-check**

The count is two and NOTEQUAL(3) is true. A successful ICETOOL operation with this satisfied failure criterion defaults to RC 12. MATCH and SHOW are bypassed by the enclosing count gate.

## 10. Trace a content mismatch through the gates

Suppose the read-back has three correctly keyed rows, but Ada's balance is 000000001. Trace the independent count and comparison. Give the strongest evidence for the discrepancy.

**Self-check**

The count criterion stays false, so the successful COUNT step permits MATCH. The mismatch at the last byte of the 30003 record gives an unequal comparison, RC 8, and prevents SHOW. Inspect the IEBCOMPR diagnostics and the fixed 34-byte records in the two inputs.

## 11. Distinguish normal job termination from acceptable evidence

A scratch run ends with STAGE RC 8, no LOAD output, and a cataloged .SEED. Explain how that state can occur and whether you can use the .SEED for the next lab.

**Self-check**

A program can terminate normally with a nonzero return code, allowing the normal CATLG disposition even if its output is unusable. The STAGE gate bypasses LOAD. The new .SEED is evidence of allocation and has no accepted data status from this run.

## 12. Build a minimal evidence record for a handoff

List the identifiers and checks another learner needs to use your successful Module 01 cluster for Module 02 reads.

**Self-check**

Provide the versioned cluster DSN and verified snapshot path, the KSDS key and record layout expressed as KEYS(5 0) and 34 bytes, the job IDs and passing definition, load, count and comparison results. Share the verified key set 10001, 20002 and 30003. Use the original cluster as an input and provision a separate copy for mutating exercises.

## 13. Check cross-job dependencies during a mixed submission

An operator submits Lab 2 while Lab 1 is still running because the load deck has an IF. Explain what that IF observes and what sequence the owner must enforce.

**Self-check**

The IF in Lab 2 tests STAGE in the same load job. It cannot observe the earlier catalog inspection. Wait for Lab 1 and check its successful definition and correct LISTCAT before Lab 2. Wait for the accepted load before Lab 3.

## 14. Protect the baseline when comparing capstone states

A classmate asks for a disposable account store for WRITE and REWRITE after completing the module. Select the source evidence and explain how to get an isolated target with the same contract.

**Self-check**

Keep .ACCTS, .SEED and .CHECK for the successful run. Define a new private KSDS with the same five-byte key and 34-byte record, use the verified .CHECK as ordered input, and verify all three keys and exact field content in the new target before coding against it.
