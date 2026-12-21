# Db2 Module 08 · Compile, Bind & Run

Attempt each exercise before reading its self-check.

## 1. Trace both outputs of the compile

Sketch the path from DB07L01.cbl to the first program invocation. Label where object code and static SQL preparation diverge and join again at runtime.

**Self-check**

CBL sends object code through temporary SYSLIN to LKED, which writes LOAD(DB07L01). CBL also writes DBRM(DB07L01) for BIND PACKAGE. BIND PLAN names the package in PKLIST. RUN selects LOAD(DB07L01) with that plan on the target subsystem. The runtime SQL call must find the package corresponding to the executable.

## 2. Separate names before changing the deck

The instructor provides an approved training HLQ, schema and Db2 subsystem name. Point to where each is substituted across the three jobs. Name two other private names that must be consistent across bind and run.

**Self-check**

Change the appropriate data set prefixes in the build DDs, BIND LIBRARY, and RUN LIB. Use the actual schema in QUALIFIER. Change DSN SYSTEM in all three DSN sessions to the same target. Keep the selected package collection and plan consistent in PKLIST and RUN. The package member remains DB07L01.

## 3. Recognize a source transfer problem

The compiler listing shows characters shifted left and comments interpreted as code immediately after upload. How would you test the input and correct it before investigating SQL syntax?

**Self-check**

Browse the host member against the local source and compare fixed-format indicators, record widths, text encoding and SQL delimiters. Correct the source transfer into the private FB 80 source library and rerun the checked build with fresh outputs.

## 4. Find an ineffective SQL option

A processed PARM lost its nested quoting. The listing rejects the intended coprocessor option. Show what the compiler needs to receive and how to confirm it.

**Self-check**

The effective compiler option is SQL('STDSQL(NO)') enclosed according to JCL PARM rules, with each embedded apostrophe doubled inside an apostrophe-delimited string. Review processed JCL and the CBL option/listing diagnostics, then verify the DBRM belongs to the corrected compile.

## 5. Treat a partial build as incomplete

CBL returned 4 and a new DBRM member was observed. An existing LOAD(DB07L01) has the expected name. Trace LKED eligibility and decide what evidence the learner needs next.

**Self-check**

This deck executes LKED only after normal RC 0. The existing same-named object cannot be attributed to the new DBRM. Inspect CBL diagnostics. Retain a verified matched pair from a clean build before using this new DBRM or claiming Lab 1 success.

## 6. Separate binder messages from Db2 messages

The compile completed under SQL, but LKED shows an unresolved Db2 language interface external. Which listing, library and attachment choice should be checked before touching Db2 bind commands?

**Self-check**

Inspect LKED SYSPRINT, the expanded SYSLIN control records, DB2LIB and the included DSNELI entry for the TSO attachment. Verify the installation's supported link setup and issue a clean build. BIND PACKAGE cannot resolve external modules in the program object.

## 7. Predict a wrong validation result

The package bind reports a missing local table with the expected unqualified table name. Explain how to distinguish a missing fixture, a wrong static qualifier and a privilege problem.

**Self-check**

Record the actual subsystem, package OWNER, QUALIFIER, referenced object and full BIND diagnostic. Check the planned schema and existence of BANK_ACCOUNT with authorized catalog evidence, and ask the authorized owner or DBA to confirm required SELECT authority. With VALIDATE(BIND) and SQLERROR(NOPACKAGE), do not expect a successful package for the failed static statement.

## 8. Compare dynamic and static schema selection

Changing CURRENT SCHEMA made your hand-written SELECT show the right opening row, but the bound program still returns an unexpected amount. Which value should you inspect next and why?

**Self-check**

Inspect the package's actual QUALIFIER and its static table dependency, tied to the intended subsystem and exact program/package pair. The separate dynamic session does not change an existing static package's qualifier. Check the three master rows in the qualified object before editing the program.

## 9. Recover from an incomplete second job

PKG completed at RC 0, but PLAN reported an existing plan. The learner intends to rerun both BINDs unchanged. Predict what to check before another submission.

**Self-check**

Check the persisted new package and the existing plan on the actual subsystem. ACTION(ADD) does not replace the existing plan, and rerunning unchanged can fail earlier because the package already exists. Use approved fresh names or follow the instructor's scoped recovery for the verified package and a new authorized plan.

## 10. Read the package-list gate

B08P001 exists, but its list references a previous collection. The current package and load object are matched. What is still incomplete and what evidence supports that conclusion?

**Self-check**

The plan's PKLIST needs the intended collection and package on the run subsystem. Compare authorized plan/package-list evidence with the BIND commands and the checked package identity. A plan of the same name is incomplete for this release until the intended path has been established and verified.

## 11. Explain an application +100 with job RC 0

Lab 3 emitted both expected lines and finished normally. Where does the no-data condition occur, and which line demonstrates the program's handling?

**Self-check**

The singleton lookup for account 99999 receives SQLCODE +100 because the master has no matching row. NO ACCOUNT|99999 on APPLOG confirms the designed branch. SQLCODE describes the statement. The program returns zero on its handled success path and DSN/TMP process that completion separately.

## 12. Trace a stale executable diagnosis

The run reports -805 after a new compile and bind, although both member names are correct. List evidence that can distinguish an old program library from a wrong PKLIST entry.

**Self-check**

Capture the subsystem, exact RUN LIB/PROGRAM/PLAN, complete -805 package identity, reason and token, current plan package-list entries and the authorized package token. Compare each with the retained build pair and actual executable member selected. Use the specific mismatch to direct an approved correction.

## 13. Verify the application output precisely

A reviewer checks only that a line includes 1000.00 and a later line includes 99999. Give the exact checks that distinguish a successful lab from incidental spool text.

**Self-check**

Use APPLOG from the actual RUNDB step. Check ordered exact logical records ACCOUNT|10001|Grace Hopper|0001000.00 and NO ACCOUNT|99999, including delimiters and the amount's leading zeros. Confirm RC and diagnostics separately on JES, SYSTSPRT and SYSOUT. Retain the exact subsystem, plan and load library.

## 14. Prepare evidence for another learner's rerun

Create an evidence checklist for an instructor who needs to repeat this test in a new private training area. State what to record when a gate never ran.

**Self-check**

Retain source revision, fixture identity, processed JCL and substitutions, all actual job IDs and results, compiler and binder listings, matching DBRM and program members, package and plan identities, qualifier and PKLIST, and run diagnostics plus APPLOG. Mark a bypassed or unsubmitted step explicitly and link the reason to the previous gate.
