# JCL Module 11: exercises and self-checks

Try each learning task before reading the self-check. These are lesson exercises; interview preparation is reserved for Module 18.

## 1. Map both procedure invocations

For J11P01, list the caller, procedure, program step and executable for both runs. Write the two output identities you would use to retrieve the data without combining the streams.

**Self-check**

FIRST and SECOND each invoke PRINTIT. Both expand to internal COPY with PGM=IEBGENER. Compare FIRST/COPY SYSUT2 to oracle lines 1–2 and SECOND/COPY SYSUT2 to lines 3–4. Use each caller and internal step name in the evidence.

## 2. Add a third call on paper

Extend J11P01 with a third caller after SECOND. Omit OUTCLS, add a one-record input, and predict the template's effective SYSOUT operand for that caller.

**Self-check**

Use a new named EXEC PROC=PRINTIT, supply COPY.ROWS DD * with one record and close it with /*. The third call returns to OUTCLS=* and effective SYSOUT=*. SECOND's assignment is limited to SECOND.

## 3. Resolve three DSN spellings

Assume SET ZONE=QA02 and SET BASE=QA02.BANK.OUT. Resolve &ZONE..BANK.OUT, &ZONE.BANK.OUT and &BASE.(0). Identify the risk in the middle spelling.

**Self-check**

The first produces QA02.BANK.OUT. The second produces QA02BANK.OUT because one dot terminates the symbol and disappears. The third produces QA02.BANK.OUT(0), referring to a GDG relative generation under the resolved base. QA02BANK is a different qualifier, even where it fits the length rule.

## 4. Make dependent substitution explicit

Given SET AREA=LAB and a desired SOURCE value LAB.BANK.INPUT, propose two SET statements that avoid depending on assignment order within a single statement.

**Self-check**

Use // SET AREA=LAB followed by a separate // SET SOURCE=&AREA..BANK.INPUT. The earlier assignment is in effect when the second statement is encountered, and the second period becomes part of the qualified DSN.

## 5. Distinguish a symbol from an EXEC override

An independent cataloged procedure RPT declares OUTCLS and contains internal step RUN. Draft a caller setting class H and changing only RUN's program parameter to DETAIL. Identify the purpose of each operand.

**Self-check**

Use //NIGHTLY EXEC PROC=RPT,OUTCLS=H,PARM.RUN='DETAIL' where H is the approved class and DETAIL is supported by the executable. OUTCLS supplies a symbol used by RPT. PARM.RUN targets the actual EXEC in the inner RUN step.

## 6. Predict an inherited DD parameter

In J11P02, write the combined COPY.SYSUT1 after READIT overrides DISP. Explain what would happen to its disposition if the caller only changed DSN.

**Self-check**

The result retains DSN=&&M11ROWS and uses DISP=(OLD,DELETE). A DSN-only change would retain the template DISP=(OLD,PASS). Review both fields together and do not substitute an unrelated permanent input for this scratch exercise.

## 7. Clear obsolete physical placement on paper

A procedure input uses DSN=LAB.OLD,DISP=SHR,UNIT=TAPE,VOL=SER=111111. Draft a qualified override for COPY.INFILE to read a cataloged DASD data set named LAB.NEW. Use the catalog for placement.

**Self-check**

Use //COPY.INFILE DD DSN=LAB.NEW,UNIT=,VOL= with continuation if needed. DISP=SHR is still inherited. Removing UNIT and VOL lets the system use the catalog for the new data set rather than carrying old tape positioning parameters.

## 8. Repair override order

A caller lists VERIFY.SYSUT1 before PREVIEW.SYSUT2 in J11C01. Reorder the two cards and explain what source establishes their position. Then give the corresponding rule for the two overrides inside COPY in J11P02.

**Self-check**

Write PREVIEW.SYSUT2 before VERIFY.SYSUT1 because RVIEW declares PREVIEW first. Within COPY, write COPY.SYSUT1 before COPY.SYSUT2 because the inner COPY DD statements follow that order.

## 9. Repair a missing forward binding

Change SECOND's DD name from COPY.ROWS to COPY.OTHER on paper and predict what the effective SYSUT1 resolution could show. State what would establish the correction.

**Self-check**

SYSUT1 still expects a forward DD named ROWS. With no matching target, z/OS can warn and treat it as DUMMY. Restore COPY.ROWS and check the expanded binding, the conversion messages and the two SECOND/COPY output records.

## 10. Explain a changed library result

LAB.VER1.PROCLIB and LAB.COMMON.PROCLIB both contain RVIEW. Predict lookup with each library first and name two facts to record in a repeatable test.

**Self-check**

With VER1 first its member wins. Reversing the order selects COMMON if the job has no applicable in-stream RVIEW and the listed libraries are available. Record the actual ORDER and the member version used, then verify the expanded DD names and parameters.

## 11. Choose an INCLUDE location

A member contains only a SYSPRINT DD using &LOGCLS. Place it in an IEBGENER caller and explain which other DDs are still required. Decide whether adding JCLLIB to the member is valid.

**Self-check**

Place JCLLIB before EXEC and INCLUDE, SET LOGCLS before use, and insert INCLUDE within the IEBGENER step. Supply SYSUT1, SYSUT2 and SYSIN separately. JCLLIB belongs outside an INCLUDE group.

## 12. Trace two searches after a load failure

A job expanded RPT from JCLLIB. The internal step EXEC PGM=BANKRUN has STEPLIB and the outer job has JOBLIB. Explain which executable library to check first for BANKRUN and what proof you would capture.

**Self-check**

Inspect the internal step's STEPLIB first. That step ignores JOBLIB when STEPLIB is present. Record the library and member/build expected, the actual step diagnostics and the expanded DD. JCLLIB establishes the source of procedure text.

## 13. Validate a cumulative run

Assume DEPOSIT returns zero. PREVIEW produces five matching rows, while VERIFY's sysout contains only four. Write a validation result and one qualified return-code expression for VERIFY.

**Self-check**

The evidence comparison fails because VERIFY must match lines 6–10 of expected-bank-proc-text.txt as a separate complete stream. REVIEW.VERIFY.RC = 0 is a qualified outcome check for a later IF. Verify its spool routing and input record count even if that test succeeds.

## 14. Define a bank procedure contract

Sketch a cataloged Module 17 procedure interface. Include the bindings, deployment evidence, application code-4 handling and a decision for publication of a proposal.

**Self-check**

Identify authorized account and transaction inputs by exact version, a distinct proposed-output data set and independent audit and rejection bindings. Capture the procedure member version, executable build, job ID and qualified outcomes. Code 4 from the banking fixture holds the proposal. A later publication step needs reconciliation and explicit approval.
