# JCL Module 02: practice exercises and self-checks

These are lesson tasks. Interview questions are reserved for JCL Module 18. Record your prediction before reading each self-check.

## 1. Mark the statement fields

In J02P01_FIELDS, mark the identifier, name, operation and parameter fields. Give the JOB name and selected program separate labels, then identify the records that are continuations, comments, input data and delimiters.

**Self-check**

The initial // identifies an ordinary JCL record. A name, when present, starts in column 3; spaces separate it from the operation and parameters. PGM selects IEBGENER, while the name on the JOB statement identifies the submitted job. A continuation supplies more of an existing statement. Plain text following DD * is input rather than another parameter list.

## 2. Repair the names

On paper, classify these proposed step names: READFEED, 1READ, READ-FD, @READ and READFEEDS. Replace every invalid name with a valid, unique alternative. Keep the utility DD names unchanged in the actual jobs.

**Self-check**

READFEED is eight characters and @READ starts with an allowed national character. 1READ starts with a digit; READ-FD contains a hyphen; READFEEDS is nine characters. Those three do not satisfy the ordinary job/step/DD naming form used here. A syntactically valid label must also fit its scope and any site naming policy.

## 3. Keep positional meaning

Use an editor-only JOB pattern to omit accounting information while retaining the programmer-name value TRAINING and MSGLEVEL=(1,1). Mark which comma preserves the omitted position. Then explain why this is not a replacement for your site's approved job card.

**Self-check**

The parameter field can be illustrated as ,'TRAINING',MSGLEVEL=(1,1): the leading comma preserves the omitted accounting position before the programmer name. Positional values precede keyword parameters. A site's submission rules may require accounting information, so this syntax illustration is not authorization to submit a job without it.

## 4. Distinguish quoted parameters from copied text

Find the programmer-name value containing LEARNER'S LAB. Explain why its JCL spelling uses two adjacent apostrophes inside the enclosing apostrophes. In a separate input-data copy, write OWNER=LEARNER'S LAB and predict whether a plain IEBGENER copy needs the apostrophe doubled.

**Self-check**

Inside the quoted JCL value, two adjacent apostrophes represent one apostrophe in the value: 'LEARNER''S LAB'. Ordinary input records in this exercise are not parsed as JCL parameter fields. IEBGENER copies their text, so doubling that data apostrophe would copy two characters rather than improve its JCL syntax.

## 5. Continue at a parameter boundary

In a practice copy, move a complete keyword parameter from a continued JOB statement back onto the preceding record, keeping the combined record within the statement area. Preserve commas and quoted values. Explain how you would split it again at a complete parameter boundary.

**Self-check**

An ordinary comma-boundary continuation retains the separator comma at or before column 71. The continuation record starts //, leaves column 3 blank and resumes the parameter field in columns 4–16. The examples use column 16 consistently; it is not the only permitted starting column for this ordinary form. Do not apply this rule blindly inside an unfinished quoted value.

## 6. Count statements and records separately

Count physical records and logical JOB, EXEC and DD statements in each supplied job. Reconstruct every continued statement on paper. Exclude data records, delimiters, comments and the final null statement from the JOB/EXEC/DD counts.

**Self-check**

The physical-record counts are 14, 13 and 19. The logical JOB/EXEC/DD counts are respectively 1/1/4, 1/1/4 and 1/2/4. A continuation record does not introduce another JOB or DD. Each IEBGENER step has four utility DDs, even when a DD occupies multiple records; comments, payload records, delimiters and the final null statement are separate categories.

## 7. Keep assignment syntax together

Compare the valid PGM=IEBGENER parameter with the editor-only variants PGM =IEBGENER and PGM= IEBGENER. Identify where a blank changes the intended field. Restore the original spelling rather than submitting the damaged examples.

**Self-check**

A blank outside a quoted value is a field boundary in this coding context, not decoration inside an assignment. Keep the positional program selector PGM=IEBGENER together. Its equals sign does not make PGM a keyword parameter in IBM's EXEC classification. Use spaces between the name, operation and parameter fields, and preserve spaces intentionally included in quoted values or program input data.

## 8. Explain a comment that becomes data

Locate a //* record outside in-stream input and compare it with any // or //* record inside the DD DATA stream. Predict whether inserting //* MY NOTE immediately before the selected custom delimiter would add a copied record.

**Self-check**

Outside an in-stream data set, //* introduces a JCL comment. Inside these DD DATA streams, // and //* remain supplied input records until the assigned delimiter is reached. Inserting that note before the delimiter therefore adds copied text; it does not add an outer JCL comment. First determine whether the reader is in control-statement mode or data mode.

## 9. Choose the correct in-stream form

The input must preserve literal records beginning // and /*. Explain why replacing DD DATA with DD * is not an equivalent change for these JES2 examples, even if DLM='@@' is retained. Make the comparison on paper.

**Self-check**

With DD DATA and a custom delimiter, the assigned delimiter ends the data set and the sample // and /* records can be copied as data. Under JES2, DD * still treats // as a terminating control boundary even when DLM is present. The custom delimiter alone does not make the two DD forms interchangeable.

## 10. Change a delimiter consistently

In a separate J02P02_DATA copy, change the selected delimiter from @@ to ##. Update the controlling DD parameter and the closing delimiter record, and ensure that no intended payload record begins with the newly selected delimiter. Predict the copied text.

**Self-check**

The DD's DLM value and the terminating record must agree. Put the two delimiter characters in columns 1–2 and use a delimiter-only closing record in this lab. With no collision in the payload, changing only the data boundary leaves the three copied input records unchanged. Changing one side alone does not preserve the intended stream.

## 11. Separate three endings

Annotate the roles of the final // null statement, the /* delimiter used by the DD * example, and the @@ delimiter selected by DD DATA. For each, record whether it is copied into SYSUT2 in its actual location.

**Self-check**

The final // is a null JCL statement. The /* after the DD * payload is its explicit input delimiter. The @@ record terminates a stream whose DD selected that delimiter. These boundary records are not part of the copied payload in their actual locations. A literal /* within a custom-delimited DD DATA stream is different: it is deliberately supplied data.

## 12. Preserve physical columns

Turn on a column ruler in your editor. Verify the leading identifiers and ordinary continuation starting columns in every job. On paper, explain why editor wrapping, tabs, smart quotes, line-number prefixes and sequence text copied into the statement area can change the job.

**Self-check**

JCL uses physical record positions. The supplied files contain short ASCII-compatible records with no tabs or byte-order mark. Visual wrapping does not create a valid continuation record. Keep the statement area distinct from column 72 and the traditional 73–80 sequence area; an unfinished quoted parameter has special continuation rules that need a deliberate, column-aware example.

## 13. Rename a label without breaking an interface

Rename an EXEC step in a practice copy using a valid unique name. Keep PGM and all utility DD names intact. Explain why changing SYSUT1 to a nicer-looking input label is a different kind of change.

**Self-check**

The step label identifies the execution step; PGM selects its program. IEBGENER expects the SYSUT1, SYSUT2, SYSPRINT and SYSIN DD conventions used in these examples. Renaming its expected DD to a new arbitrary label does not redefine the utility's interface. After a real run, compare the current processed JCL and step-specific output using the actual job ID.

## 14. Verify the cumulative job's actual work

Draw both EXEC boundaries in J02C01_BANKDOC. Trace which step owns every DD and explain the six copied bank-documentation records. Complete a run worksheet only if you make a real target submission; keep expected text separate from observed evidence.

**Self-check**

The IEFBR14 step returns zero when executed and performs no business validation. The IEBGENER step owns the four DD connections and copies the supplied six-record packet to SYSUT2. The packet demonstrates JCL syntax and describes future banking work; it does not open the COBOL fixtures, post transactions or serve as input to M15C01_BANK. A zero code or a printed label cannot prove those unperformed operations.
