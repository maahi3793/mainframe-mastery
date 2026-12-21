# JCL Module 03: exercises and self-checks

Try each learning task before reading the self-check. These are lesson exercises; interview preparation is reserved for Module 18.

## 1. Trace identity and selection

In J03P01_JOB identify the job name, accounting placeholder, programmer-name field, step names and executable names. Explain which values would locate an executable and which are metadata.

**Self-check**

J03JOB identifies the job. ACCT and 'JOB CONTROLS' occupy JOB positional fields. IDENTITY and BRIEF identify steps. PGM=IEFBR14 and PGM=IEBGENER select executable programs. A programmer-name value is descriptive metadata, not a program selector or security credential.

## 2. Separate the two class controls

An operator says the training execution class is T and the retained message class is H. On paper, adapt one supplied JOB card and state what must be confirmed before those letters are used on another installation.

**Self-check**

The illustrative changes are CLASS=T and MSGCLASS=H. CLASS concerns job execution grouping; MSGCLASS concerns the job-log output class. Their meanings come from local JES definitions and policy. A, X, T and H are examples, not portable guarantees of speed, priority, retention or held output.

## 3. Predict a MSGLEVEL edit

In an approved copy of J03P01_JOB compare MSGLEVEL=(1,1) with (2,0). Predict the type of listing change and whether expected-job-text.txt must change. Do not treat the prediction as a captured run.

**Self-check**

The first value 1 includes procedure statements as well as submitted controls; 2 requests submitted controls without the cataloged-procedure expansion. The second value 0 suppresses routine allocation/termination messages, with error-related exceptions. The supplied job has no PROC, so that first difference may not be visible. The four copied payload records remain unchanged.

## 4. Interpret a completion notification

Explain what NOTIFY=&SYSUID requests and list two pieces of evidence still needed after receiving a completion notice for J03P01_JOB.

**Self-check**

It requests a completion message for the submitting identity in this ordinary batch context. The notice is not independent proof that the intended payload is correct. Check actual step completion and utility diagnostics, then compare SYSUT2's records with the expected fixture. Follow local rules if the submission identity or notification destination differs.

## 5. Distinguish SCAN from execution

Create an editor-only SCAN variant of J03P01_JOB by adding TYPRUN=SCAN at a valid comma boundary. Predict whether BRIEF creates its copied-text result and what a clean scan cannot establish.

**Self-check**

SCAN requests converter-level syntax checks without executing the job or allocating devices. BRIEF does not run, so a scan cannot produce its copied payload. A clean scan does not prove all JCL semantics, program availability, authorization, successful utility execution or correct output. Remove SCAN in the separately prepared execution copy.

## 6. Keep HOLD operationally distinct

Explain the difference between a practice job submitted with TYPRUN=HOLD and a job submitted with TYPRUN=SCAN. Describe the local action needed before an intended held run can execute.

**Self-check**

HOLD retains a job for later release according to JES processing and local procedures. SCAN performs a limited syntax check and does not execute the job. A held execution job needs an authorized release through the installation's normal process; the existence of held output alone is not evidence that the steps ran. Do not assume H is universally a held message class.

## 7. Calculate the remaining CPU allowance

Use an illustrative JOB TIME=2 and two EXEC TIME=1 steps. If the first step uses 40 CPU seconds, calculate the second step's numeric allowance. Repeat with JOB TIME=(1,30) and the first step using 50 CPU seconds. Assume no tighter default or site intervention.

**Self-check**

With a 120-second job budget, 80 seconds remain; the second step's own 60-second limit is smaller, so it receives at most 60 CPU seconds. With a 90-second job budget, 40 seconds remain; that is smaller than 60, so the remaining job budget constrains the step to 40 CPU seconds. Queue and elapsed wait time are not these arithmetic CPU totals.

## 8. Explain the supplied TIME values

Read J03P02_EXEC and give the JOB, EMPTY and COPYNOTE CPU requests. Explain why changing COPYNOTE to TIME=3 would not guarantee three CPU minutes for that step.

**Self-check**

JOB requests two CPU minutes, EMPTY five CPU seconds and COPYNOTE twenty CPU seconds. An EXEC numeric TIME request does not erase the remaining numeric JOB budget; with JOB TIME=2, the step cannot acquire three CPU minutes by that edit. Installation timing controls also matter. Do not use TIME=1440 or NOLIMIT as a routine workaround.

## 9. Compare REGION scope

Compare REGION in J03P02_EXEC and J03C01_BANKRUN. Then predict the scope effect of removing only the JOB REGION=8M from a separate BANKRUN practice copy.

**Self-check**

J03P02 has no JOB REGION, so its EXEC requests are 4M and 8M for their own steps. BANKRUN's JOB REGION=8M takes precedence over EXEC 4M and 16M. Removing JOB REGION allows the two EXEC requests to apply individually, subject to site limits. These are coded requests; actual usable storage is not proven by the printed brief.

## 10. Classify EXEC selectors

On paper classify EXEC PGM=IEBGENER, EXEC PROC=SITEPROC and EXEC SITEPROC. Explain why the last two are not complete runnable examples in this module and why a name's spelling alone cannot determine its kind.

**Self-check**

The first selects an executable program. The second explicitly selects a procedure; the third uses the procedure-name positional form. SITEPROC is illustrative and no such procedure is supplied here. IBM classifies the initial PGM/PROC selector as positional despite its equals-sign spelling. Full procedure definitions and overrides belong to Module 11.

## 11. Keep PARM and input contracts separate

Explain why adding PARM='POST,SAFE' to RUNBRIEF cannot turn the supplied copy utility into a banking application. Identify the DD that carries copied text and the role of SYSIN DUMMY.

**Self-check**

PARM conveys information to the selected program, whose implementation defines whether and how it is accepted. Neither supplied utility implements this invented banking contract. IEBGENER copies SYSUT1 to SYSUT2; SYSIN DUMMY supplies no transformation controls. A future target banking program needs its own documented parameter and DD contracts rather than borrowed utility options.

## 12. Choose a private library scope

For a paper design, one approved private executable is used in only one step of a multi-step job. Compare a STEPLIB in that step with a JOBLIB before the first EXEC. Explain the consequence when both are present and why JCLLIB is a different facility.

**Self-check**

STEPLIB narrows the private executable-library choice to one step. JOBLIB supplies a job-level private executable search path. When the step has STEPLIB, JOBLIB is ignored for that step; do not describe it as a second private fallback there. System search includes LPA/ELPA and link-list libraries. JCLLIB locates JCL procedures and INCLUDE groups, not executable load modules.

## 13. Preserve an honest banking boundary

Review J03C01_BANKRUN and write a short evidence note separating what the job can demonstrate from what the future Module 17 banking run must demonstrate. Include the existing sample's intended code-4 outcome.

**Self-check**

An actual successful BANKRUN execution can demonstrate its two utility steps and the seven copied brief records. It cannot establish fixture counts, proposed balances, reconciliation or the banking return code because it does not run the application. Module 17 must adapt and identify the target build, preserve the input snapshot and capture outputs and diagnostics. The existing three-account, twelve-transaction sample intentionally has business rejects and code 4; its proposal is held rather than automatically released.

## 14. Count and explain all records

Count physical records, logical JOB/EXEC/DD statements and copied payload records in each supplied job. Reconcile the count with jobs.json, including comments, continuations, delimiters and null statements.

**Self-check**

J03P01 has 16 physical records, 1 JOB, 2 EXEC, 4 DD and 4 copied records. J03P02 has 17 physical records, 1 JOB, 2 EXEC, 4 DD and 5 copied records. J03C01 has 20 physical records, 1 JOB, 2 EXEC, 4 DD and 7 copied records. Continued JOB records belong to one statement; comments, data, delimiters and null statements are distinct physical records. Every one of the 53 physical records has an explanation.
