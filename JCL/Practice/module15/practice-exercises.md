# JCL Module 15: exercises and self-checks

Try each learning task before reading the self-check. These are lesson exercises; interview preparation is reserved for Module 18.

## 1. Draw the three-phase dependency

For J15C01 draw the path from the COBOL character rows in COMP SYSIN to the two display rows. Put the name of each producing and consuming DD and step on the edges. Identify where the first executable stored member appears.

**Self-check**

COMP reads source in SYSIN and writes object records to SYSLIN as &&J15OBJ. LINK reads that object through its SYSLIN and writes J15LAY to &&J15PGM through SYSLMOD. RECEIPT fetches that earlier member and writes the two rows through SYSOUT. The first executable is the member produced by LINK.

## 2. Preserve fixed source columns

An editor strips all leading blanks from the lines IDENTIFICATION DIVISION. and DISPLAY 'JCL15 COMPILE BIND RUN'. Explain the failure layer, which area each line needs, and which listing would contain the first useful clue.

**Self-check**

The source may now be interpreted as fixed format with code in its sequence or indicator columns. Restore the division heading at column 8 and ordinary executable statements at column 12 or later. Check the compiler SYSPRINT and the actual source member, independently of indentation in the JCL surrounding the in-stream data.

## 3. Pick a build procedure for the outcome

Choose IGYWC, IGYWCL or IGYWCLG for three tasks. You want only compiler diagnostics, a bound member with no immediate run, and a one-job hello-world test. Identify the call-site source DD and what you would confirm locally.

**Self-check**

Use IGYWC, IGYWCL and IGYWCLG respectively. The compatible procedures accept compiler input through COBOL.SYSIN. Verify the selected site's procedure version and step names, compiler and LE libraries, defaults and required output behavior before relying on the names.

## 4. Separate source selection from copybook selection

Change J15P01 on paper to compile a source member APP1 from LAB.SOURCE and resolve its COPY statements from LAB.COPYLIB. Identify the two qualified DDs and decide whether either library belongs in GO.STEPLIB.

**Self-check**

Supply COBOL.SYSIN DD DSN=LAB.SOURCE(APP1),DISP=SHR and COBOL.SYSLIB DD DSN=LAB.COPYLIB,DISP=SHR in the order required by the expanded procedure. Both are compiler inputs. GO.STEPLIB uses load libraries needed at execution. Check the COPY member version separately from the source member.

## 5. Read the IBM procedure thresholds

For paper traces, use the documented IGYWCLG conditions COND=(8,LT,COBOL) on LKED and COND=((8,LT,COBOL),(4,LT,LKED)) on GO. Predict normal-code routing with compiler RC 8 and binder RC 4, then compare it with J15P02's conservative rule. Explain what the answer proves.

**Self-check**

Both literal less-than tests are false at their exact numeric boundaries, so the supplied threshold alone would allow the binder and then GO if both steps completed normally as assumed. J15P02 requires both results to be 0 and bypasses RUNRC. This is a routing result only. A compiler error must be diagnosed even if a procedure's conditional settings would continue.

## 6. Check the location of an application review code

J15P02 reports normal 0 for BLD/COBOL and BLD/LKED and normal 4 for RUNRC. Classify each result and give two independent observations that prove why the overall execution needs review.

**Self-check**

The first two codes say that the build steps met their zero-code gate. RUNRC alone returns application code 4 because that program explicitly sets RETURN-CODE. Its own SYSOUT shows the review line and the system step result confirms code 4. The job-level summary alone does not identify which stage produced it.

## 7. Choose the right evidence for a bad object handoff

In a paper variant, every source statement appears in COMP SYSPRINT but the binder's SYSLIN points at a different temporary DSN. What would you compare before changing program source or binder options?

**Self-check**

Match COMP's actual SYSLIN DSN and PASS disposition to LINK's receiving SYSLIN and review allocation messages. A source listing establishes only what the compiler printed. The binder must receive the actual binary object produced by COMP. Fix the binding and retain the correct compiler and binder listings before reviewing any subsequent errors.

## 8. Map four library roles

Label the compiler's SIGYCOMP, a compiler SYSLIB with copybooks, the binder SYSLIB and the run step's STEPLIB. Predict where a missing copy member, unresolved static reference and missing executable member first surface.

**Self-check**

SIGYCOMP holds the compiler program. Compiler SYSLIB resolves COPY source. Binder SYSLIB supplies members used for external resolution. The run STEPLIB contributes to program fetch and runtime dependency search. Find a missing COPY in compiler diagnostics, a static external issue in binder diagnostics, and an executable fetch issue in runtime/system messages.

## 9. Verify the exact program identity

Replace the J15C01 member J15LAY with J15TWO on LINK.SYSLMOD as a paper experiment. Consider the differences between leaving RECEIPT's backward reference unchanged and coding PGM=J15LAY with a named STEPLIB.

**Self-check**

The backward reference reads the member-bearing LINK.SYSLMOD, which now selects J15TWO when LINK completes and stores that member. It does not need a second hard-coded name. PGM=J15LAY instead requests a different member, which can fail to fetch or pick up an older matching program in the search path. Confirm the entry point and member in binder evidence.

## 10. Predict an output-routing change

In a supervised paper variation compile the first program with OUTDD(APPLOG) and supply GO.APPLOG DD SYSOUT=* in place of GO.SYSOUT. Where should the one expected application line appear? What could still use SYSOUT?

**Self-check**

The line belongs to BUILD/GO APPLOG, even though its allocation is a SYSOUT spool data set. SYSOUT as an actual DD may still hold Language Environment diagnostics depending on MSGFILE and the local runtime options. Changing the DD name does not change the text or the application's code.

## 11. Decide whether a deferred restart has its prerequisites

A submitted J15C01 ended after COMP and before LINK. Someone asks to restart at LINK in a new job. Identify two things missing from that executable path and a recovery action consistent with the supplied deck.

**Self-check**

The passed &&J15OBJ object deck was local to the prior job. The new submission also cannot treat an earlier job's compiler return as a current COMP step result. Recreate the build from the known source or use a separate, deliberately retained and validated object workflow with its own gate. The temporary lab has no such retained object.

## 12. Add Db2 artifacts to a plain COBOL build

Sketch a prepared batch COBOL program that contains EXEC SQL. Trace how the object output and DBRM take separate paths and list two identities to capture before requesting a test run.

**Self-check**

Precompile SQL or use the compatible compiler SQL coprocessor. The object is bound as an executable by the z/OS binder. Db2 binds the DBRM into a package for the intended collection and runtime plan or attachment. Record the executable build version, package identity/version and the approved test subsystem or environment.

## 13. Distinguish a UNIX launch from a load-member launch

Compare the J15P02 RUNRC PGM invocation with a proposed BPXBATCH shell command. State the primary artifact for each, which outputs you need to inspect, and why one status value must be interpreted in context.

**Self-check**

RUNRC fetches a program library member and the lab compares RUNRC SYSOUT and its normal code. BPXBATCH SH runs an approved shell command or script in USS. Preserve standard output, error and the actual configured return-code behavior, since the shell, program and BPXBATCH option can influence the batch status.

## 14. Review the bank capstone build evidence

A bank run reports 4 accepted and 8 rejected after a zero-code compile and bind. Explain what the J15C01 receipt can prove, then list the evidence you would still need for a verified proposal and release decision.

**Self-check**

The receipt proves that its small built program executed and printed the two documented widths in a training run. For the actual bank, record the bank executable and compiler/copybook build, the exact account and transaction inputs and DD attributes, proposal/audit/reject outputs, counts, money reconciliation and approved decision. A legitimate return code 4 proposal may be held after a successful build.
