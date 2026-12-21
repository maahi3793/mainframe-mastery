# JCL Module 01: practice exercises and self-checks

These are learning tasks. Interview questions are reserved for JCL Module 18. Try each task before reading its self-check.

## 1. Annotate the first job.

Mark the job name, operation, accounting placeholder, programmer description, step name and selected program. Explain the separate job and step identities in your own notes.

**Self-check**

The JOB name is J01FIRST; JOB is the operation. ACCT is an installation-specific accounting placeholder, and the quoted programmer-name field is descriptive metadata. FIRST is the step name and IEFBR14 is the selected program. There is one step and no DD statement in that job.

## 2. Trace responsibility.

Draw `J01COPY -> COPYTXT -> IEBGENER` and place SYSUT1, SYSUT2, SYSPRINT and SYSIN around the program. Check that you labelled SYSPRINT as messages, not copied text.

**Self-check**

J01COPY contains COPYTXT, which executes IEBGENER. SYSUT1 supplies the three input records; SYSUT2 receives the copied text; SYSPRINT receives utility diagnostics; SYSIN is DUMMY for this unedited copy. Match each output to its DD and step rather than looking for every result in one spool entry.

## 3. Change the data.

Replace the three in-stream text records in J01COPY with three short records of your own. Predict the visible output before submitting, then compare it to SYSUT2.

**Self-check**

The three replacement data records should appear in the same order in COPYTXT/SYSUT2 if the copy succeeds. The DD statement and delimiter are not part of that payload. Keep the original expected file unchanged and record your deliberately changed expectation separately.

## 4. Rename only the step.

Change COPYTXT to another valid step name. Confirm that the selected program and copied data are unchanged, while the step identity in the actual spool reflects your edit.

**Self-check**

Only the step identity changes. PGM still selects IEBGENER, and the four utility DD names retain their roles. Keep the new step name valid and unique within the job. Compare the actual processed JCL and step-specific output, not just an old output entry with the same job name.

## 5. Compare the two asterisks.

Annotate the different roles of the asterisk in `DD *` and `SYSOUT=*`. Locate where each input data set ends.

**Self-check**

The asterisk after DD introduces in-stream input here. The asterisk in SYSOUT=* selects the job message output class. The explicit slash-asterisk record in columns 1–2 ends each supplied data stream. These uses have different contexts and cannot be substituted for one another.

## 6. Inspect an empty input.

In a separate J01COPY copy, place `/*` directly after `//SYSUT1 DD *`. Predict an empty copied stream; use the actual diagnostics to verify whether the utility completed successfully in your environment.

**Self-check**

There are zero data records between DD * and the delimiter, so there is no lesson text to copy. Inspect both the actual step result and SYSUT2. System and utility messages can still exist when the copied data stream is empty.

## 7. Diagnose before submission.

On paper, remove one leading slash from an EXEC, or move a `/*` delimiter to the wrong position. Explain why it no longer has the intended role, then restore the valid source. Intentionally invalid examples need not be submitted.

**Self-check**

An ordinary EXEC statement needs the // identifier in columns 1–2. The input delimiter also has a column-sensitive role. Moving it changes how the stream is read; the next control boundary can affect the result. Restore the exact source and do not assume every malformed variant produces the same error.

## 8. Inspect DD ownership.

In J01BANK, draw a boundary at each EXEC and assign every DD to its step. Confirm that FIRST has no DDs and BRIEF has four.

**Self-check**

FIRST selects IEFBR14 and has no DDs. BRIEF selects IEBGENER and owns SYSPRINT, SYSUT1, SYSUT2 and SYSIN. The next EXEC changes the current step. The five plain-text records and /* delimiter belong to the in-stream SYSUT1 definition, not to additional steps.

## 9. Prove the banking boundary.

Find the three-account and twelve-transaction fixtures in COBOL Module 15. Explain why BRIEF's matching text does not prove those files were present, valid or processed by this job.

**Self-check**

The source fixture contains three master rows and twelve transaction rows, but this JCL never opens either file. Its brief consists of five supplied text records. Matching words in SYSUT2 establish only that those records were copied, not that banking input was checked or money posted.

## 10. Keep a run record.

For each real submission, retain the actual job identity, accepted job card, each step's result, relevant diagnostics and your comparison notes. Leave the evidence marked “not run” until you have an actual mainframe run.

**Self-check**

Retain the actual submitted source, job name plus JES job ID, each step result, relevant diagnostic messages and the appropriate output comparison. If no target run occurred, leave the run worksheet marked Not run; a prediction or supplied expected file is not observed evidence.
