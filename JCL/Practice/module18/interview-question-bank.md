# JCL Module 18 · Interview Workshop

36 scenarios and 72 answered follow-ups across three roles and 2–12 years.

The workshop draws on public accounts of mainframe interviews in India. Reported topic means a candidate account mentions the underlying question or topic. The scenario wording, detailed answers and follow-ups are written for this workshop. The suggested experience bands are practice levels. Public candidate accounts are self-reported, and many omit the exact wording, job level or follow-up questions.

Answer before opening the solution. State the prerequisite, name the JCL or system evidence you would check, then explain how you would verify the outcome. For senior scenarios, identify who owns the decision and what would make you stop a change or restart.

[Open the interactive workshop](../../modules/module-18-interviews.html).

## Developer

### 2–4 years

#### DEV-01 · Bind the input and pass a business date

Reported topic

A COBOL step needs a business date, a small set of option records and an 80-byte fixed sales extract. The developer changes an EXEC parameter, but the program still reads the old sales data. Explain how you would bind each kind of input and what you would inspect first.

**Detailed answer**

Start with the COBOL entry and file declarations. A simple date can be an EXEC PARM value if the program has the matching parameter interface. In the standard z/OS linkage example, the incoming string starts after a two-byte length, and the program checks that length before interpreting the date. A parser designed for SYSIN or a control DD must read that stream separately. Put the sales rows on an ordinary input DD.

Find the external assignment used by the COBOL sales FD, for example ASSIGN TO SALESIN. Put the intended data set on SALESIN DD and use input disposition consistent with site access. Check its FB80 attributes against the FD. Inspect submitted and expanded JCL, especially PROC overrides, the resolved DSN and the actual OPEN and READ statuses. A new PARM value leaves the DD allocation unchanged. In a training run, log the date and mode and verify a known source-record count or key from the new input.

Illustrative entry bindings

```text
//POST     EXEC PGM=SALEPOST,PARM='20260331'
//SALESIN  DD DSN=LAB.SALES.MAR31,DISP=SHR
//SYSIN    DD *
MODE=VALIDATE
/*
```

**Follow-up questions**

- **What piece of evidence proves the options were actually applied?** Look for an application message or output change produced by the option parser. Expanded JCL shows what text was supplied, while the program result shows whether that input was consumed.
- **Can an empty control stream use DD DUMMY?** Yes when the program contract allows immediate end of file and defines usable defaults. An empty mandatory control stream should be reported as an input error.

Related candidate accounts. [Capgemini developer interview in Surat, candidate account](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-surat-city-september-1-2024-no-offer-positive-8a12f7d0/)

Technical references. [IBM Enterprise COBOL guide to accessing JCL parameters](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=appendixes-accessing-jcl-parameters) · [IBM Enterprise COBOL FILE-CONTROL examples](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=environment-example-file-control-entries)

#### DEV-02 · Hand a sequential copy to the next step

Reported topic

A conversion must consume an unchanged copy of an FB80 input in the same job. The job creates a temporary file, but sometimes the producer is bypassed and the consumer fails to open it. Design the handoff and show how you would verify it.

**Detailed answer**

Use IEBGENER for the plain copy. Bind SYSUT1 to the original with appropriate read access, SYSUT2 to a distinct temporary sequential data set with DISP=(NEW,PASS), SYSPRINT to diagnostic output and SYSIN DD DUMMY for the no-edit copy. Allocate the output with the matching fixed record contract. In the consumer use its own input DD name, point it at the same temporary DSN and use DISP=(OLD,DELETE) if this is its final use.

Wrap the consumer in a positive, producer-qualified condition. For a contract requiring COPY.RC EQ 0, a branch where COPY never started fails that test. Check conversion messages and the allocation listing first, then the IEBGENER messages, copied count and content. Add tests for a known three-record source, an intentionally empty source and a bypassed producer. An empty copied file and a producer that never executed require different application decisions. Design an explicit empty-input check if the conversion requires records.

Qualified consumer guard

```text
//READY    IF (COPY.RC EQ 0) THEN
//CONVERT  EXEC PGM=CVT80
//WORKIN   DD DSN=&&STAGE,DISP=(OLD,DELETE)
//         ENDIF
```

**Follow-up questions**

- **Could another job read &&STAGE tomorrow?** A temporary DSN has job scope. If the next submission needs the data, publish an approved versioned intermediate and record its identity, or recreate it from the original snapshot.
- **For a permanent output, would a normal RC 4 select an abnormal disposition?** The default is the normal disposition. A matching EXEC ABDISPCC condition can request abnormal disposition processing for a normal return, so inspect the step definition as well as its result.

Related candidate accounts. [Capgemini developer interview in India, candidate account](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/)

Technical references. [IBM IEBGENER sequential copy](https://www.ibm.com/docs/en/zos-basic-skills?topic=utilities-iebgener-utility-generate-copy-sequential-data-set) · [IBM JCL examples for temporary data sets](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=206) · [IBM JCL relational-expression field](https://www.ibm.com/docs/en/zos/3.1.0?topic=description-relational-expression-field) · [IBM JCL ABDISPCC parameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=statement-abdispcc-parameter)

#### DEV-03 · Read a COND test in the right direction

Reported topic

A step named CHECK returns normal RC 0 for clean input, 4 when reviewable rows exist and 8 for unusable input. NEXT has COND=(4,LT,CHECK). Trace NEXT for all three codes and then redesign it so that only clean input can reach publication.

**Detailed answer**

Evaluate the literal on the left. The test is 4 < CHECK.RC, and a true comparison bypasses NEXT. At code 0 the comparison is false, at code 4 it is also false, and at code 8 it is true, so NEXT is bypassed. Those results describe the EXEC comparison by itself when CHECK ran normally. Other job controls can affect eligibility. A missing producer result calls for a distinction from a successful result.

Express the publication prerequisite positively. Gate on CHECK.RC EQ 0 and on the return code of any separate reconciliation step if that evidence is also essential. Send a normal 4 to review using its own branch. Code 8 goes to technical investigation with no release path. Confirm that the clean and review branches execute their intended steps and test a bypassed CHECK. A qualified test of a step that never started evaluates false. Inspect executed steps and the produced records to identify the branch that ran.

Positive two-step publication gate

```text
//RELEASE  IF (CHECK.RC EQ 0 & VERIFY.RC EQ 0) THEN
//PUBLISH  EXEC PGM=PUBREADY
//         ENDIF
```

**Follow-up questions**

- **What can go wrong with IF (RC EQ 0) in a longer chain?** An unqualified RC is based on prior applicable step outcomes. Qualify the step that owns the decision so that an unrelated warning does not change the meaning of a publication gate.
- **May we handle an abend by reusing the RC 8 branch?** Define an explicit abend path using completion evidence and applicable JCL rules. An abend does not yield application RC 8 and can prevent subsequent processing.

Related candidate accounts. [LTM developer interview in Bengaluru, candidate account](https://www.glassdoor.com/Interview/LTM-Interview-Questions-E29954.htm)

Technical references. [IBM JCL summary of COND parameters](https://www.ibm.com/docs/en/zos/2.5.0?topic=parameter-summary-cond-parameters) · [IBM JCL relational-expression field](https://www.ibm.com/docs/en/zos/3.1.0?topic=description-relational-expression-field)

#### DEV-04 · Deliver records without right padding

Reported topic

A sequential FB80 text export contains right-padding blanks. A downstream reader wants each logical record trimmed and can read VB. Show one DFSORT approach and explain what must change if the receiving application still requires FB80.

**Detailed answer**

Clarify the requirement at the record boundary. An FB80 data set gives every logical record 80 bytes. If the consumer literally needs fewer stored bytes on blank-padded lines, agree a variable-length output contract. For IBM DFSORT, use COPY with OUTFIL FTOV,VLTRIM=C' ' and put the intended output data set on the OUTFIL DD. Use compatible attributes for the new VB output. An input payload as long as 80 bytes can yield a maximum record length of 84 bytes because the VB LRECL includes the four-byte record descriptor word.

Check counts and inspect records including an 80-byte record, leading blanks, internal blanks and an all-blank line. For this trim method an all-blank output retains one blank payload byte. Decide with the consumer whether to preserve or filter those rows and test the agreed behavior. If the consumer requires FB80, fixed physical padding remains part of the format. In that contract the reader may trim after reading or the interface owner may approve a format change.

DFSORT SYSIN fragment, TRIMMED is the VB output DD

```text
  OPTION COPY
  OUTFIL FNAMES=TRIMMED,FTOV,VLTRIM=C' '
```

**Follow-up questions**

- **Does a trim remove the space in NEW DELHI?** VLTRIM removes the selected byte value at the end. Internal and leading spaces are still data.
- **Which input position holds the first text byte if another DFSORT step reads the VB file?** Position 5 in the DFSORT buffer. Positions 1 through 4 form the RDW, which identifies record length and control information.

Related candidate accounts. [Capgemini developer interview in India, candidate account](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/)

Technical references. [IBM DFSORT OUTFIL reference](https://www.ibm.com/docs/en/zos/3.2.0?topic=statements-outfil-control) · [IBM DFSORT considerations for variable and fixed records](https://www.ibm.com/docs/en/zos/3.2.0?topic=limitations-general-considerations)

### 5–8 years

#### DEV-05 · Design symbols for a new reusable procedure

Reported topic

You are writing a new PROC for two callers in the same job. Both validate a fixed feed, but each must read its own data set prefix and write a different report. One prototype substitutes DSN=&PREFIX.FEED and produces QAFINFEED. Define the call interface and prove each invocation stays isolated.

**Detailed answer**

Decide which values are stable across the procedure and which are supplied by each invocation. Expose the input prefix and complete output DSN as named symbols. Use DSN=&PREFIX..FEED for the input. The first period ends the symbol name and the second becomes the real separator. If PREFIX is QAFIN, that produces QAFIN.FEED. Use separate named output values and isolated test destinations so either input can be traced to its own report.

Document the intended input record contract, permitted prefixes and distinct invocation names. If a symbol needs a default, use a safe training value or require the site wrapper to supply an approved value before a write. Feed each caller a different known key and confirm the expanded DDs and each result stream. Use the procedure step qualification when examining the two executions. Also test a missing business value at the intended validation boundary and verify that neither caller can write the other report.

Two call sites use the same internal input DD definition

```text
//ACALL    EXEC PROC=VALFEED,PREFIX=QAFIN,OUTDS=LAB.QA.AREP
//BCALL    EXEC PROC=VALFEED,PREFIX=QAOPS,OUTDS=LAB.QA.BREP
//* INPUT DD inside VALFEED
//FEED     DD DSN=&PREFIX..FEED,DISP=SHR
```

**Follow-up questions**

- **How do you make only one invocation use a special input?** Use the call's documented symbol values or a qualified DD override in that invocation. Check the expanded input for both calls before treating the change as isolated.
- **Is a JOB-step name also a data set namespace?** It identifies the invocation in JCL and logs. Choose explicit disjoint output data set names since the step name alone does not prevent a collision.

Related candidate accounts. [LTM developer interview in Bengaluru, candidate account](https://www.glassdoor.com/Interview/LTM-Interview-Questions-E29954.htm)

Technical references. [IBM JCL reference for symbolic delimiters](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=90)

#### DEV-06 · Compare two unsorted account files by key

Reported topic

Two FB20 account extracts have five-character IDs in bytes 1–5 and a nine-byte balance in bytes 6–14. Neither extract is sorted. Identify records present only on one side and keys present on both sides with changed balances. A same-key duplicate might appear.

**Detailed answer**

Agree whether comparison is by record position or by business key. Here I would validate that each source key is unique, send violations to a separate exception report and use DFSORT JOINKEYS on bytes 1 through 5 of both source files. Let DFSORT order both inputs unless they are already sorted as required. Use a full outer pairing and put the membership indicator and both relevant payloads in the joined layout.

Route indicator 1 and 2 as one-sided rows. For indicator B, compare the two nine-byte balances under the agreed normalization, which can be an exact character compare for fixed-width unsigned display cents. With the shown layout the old balance begins at joined position 7 and the new balance begins at 21. Test old-only, new-only, changed, unchanged and duplicate-key rows. If a key occurs twice in each source, the join can produce four combinations. Pairing counts only reconcile to the input counts when the join is one-to-one for represented keys.

DFSORT matching and joined record layout

```text
  JOINKEYS FILE=F1,FIELDS=(1,5,A)
  JOINKEYS FILE=F2,FIELDS=(1,5,A)
  JOIN UNPAIRED,F1,F2
  REFORMAT FIELDS=(?,F1:1,14,F2:1,14)
  OPTION COPY
```

**Follow-up questions**

- **Can a positional compare utility solve the same problem?** It can be suitable for files whose order and alignment are contractual. An extra row in a positional compare can shift following records, so that approach answers a different question here.
- **Why retain both payloads in the changed output?** Old and new values allow reviewers to reproduce the change decision and verify that the expected layout was compared.

Related candidate accounts. [Capgemini engineer interview in Bengaluru, candidate account](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-engineer-bengaluru-karnataka-february-1-2026-declined-offer-negative-24e888ef/)

Technical references. [IBM DFSORT REFORMAT statement](https://www.ibm.com/docs/en/zos/3.1.0?topic=files-reformat-statement)

#### DEV-07 · Write two generations and identify the right input

Reported topic

STEP1 reads the current daily extract and catalogs a replacement. STEP2 reads the STEP1 version and catalogs the next version in the same base. How do the relative references differ under JOB and STEP bias? What evidence would you keep for a replay tomorrow?

**Detailed answer**

Ask for the job's effective GDGBIAS and any matching allocation policy. Assume the new first generation is successfully available as required at the boundary and that no other writer changes the sequence. Under JOB bias, STEP1 reads (0) and creates (+1). STEP2 refers to that same first new generation as (+1) and creates (+2). This is one job-relative reference context for that base.

Under STEP bias, STEP2 resolves the base anew. If STEP1 cataloged its new generation and it is the current generation when STEP2 begins, STEP2 reads (0) and creates its own (+1). State the catalog precondition before referring to a new (0). For replay, retain the business date, input and output absolute names resolved at allocation, the job ID, and expected record counts. Check retention and competing writes before resubmitting. A later job's (0) or (+1) can refer to a different generation, and reusing an existing output can affect consumers that already read it.

**Follow-up questions**

- **Can you always depend on a later step reading the earlier new generation as (0)?** The answer depends on GDGBIAS and the effective catalog state. Describe the timing and ownership assumptions before choosing the notation.
- **What would you record if only the first write succeeded?** Preserve the first writer's actual absolute generation, catalog state and content validation. Keep the failed second stage and any outputs separate for review.

Related candidate accounts. [Tech Mahindra developer interviews, Bengaluru candidate account](https://www.glassdoor.co.in/Interview/Tech-Mahindra-Mainframe-Developer-Interview-Questions-EI_IE135932.0%2C13_KO14%2C33.htm)

Technical references. [IBM JCL creating generation data sets and resolving relative references](https://www.ibm.com/docs/en/zos/2.5.0?topic=sets-creating-non-sms-managed-generation-data-set) · [IBM JCL examples for restarting with generation data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-restarting-job-generation-data)

#### DEV-08 · Design a test that runs only the third stage

Reported topic

You changed rounding in CALC, the third step of a scheduled reporting job. A frozen, cataloged FB80 file from FORMAT is already available in a test library. The analyst wants to run only the rounding regression without running the fourth step that archives the report. Design a test job and explain how this differs from a deferred restart.

**Detailed answer**

A JOB RESTART identifies the starting point for a resubmission. Later steps remain eligible under their own controls. Rounding regression testing instead needs a single scoped execution with known inputs and a comparison. Invoke the intended CALC artifact with its own DD assignments, bind the identified FB80 file and allocate a new private output. Record the exact tested load member and record format. Leave the scheduling and archive steps outside this test job.

Give CALC normal cent values and the approved cutover cases on each side of a rounding boundary, including a negative test if the application contract permits negative values. Compare row-level expected outputs and totals. Test the same pinned input with the previous release to distinguish the intended result changes from regressions elsewhere in the record. Retain the evidence in a dedicated comparison output. A real production restart would also need its retained inputs, the correct stage status and evidence about earlier and later side effects before it was safe.

**Follow-up questions**

- **Would you remove a guard that is false on restart?** First learn what evidence it represents. Replace missing prerequisites with fresh equivalent validation when the recovery design permits, or restart from an earlier verified stage.
- **How do you tell a valid zero-record CALC output from a skipped CALC step?** Verify the executed step record and program return code, then inspect the defined output and application counts. Allocation messages alone cannot answer both questions.

Related candidate accounts. [Capgemini developer interview in India, candidate account](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/)

Technical references. [IBM prerequisites for deferred step restart](https://www.ibm.com/docs/en/zos/2.5.0?topic=restart-jcl-requirements-restrictions-deferred-step) · [IBM JCL relational-expression field](https://www.ibm.com/docs/en/zos/3.1.0?topic=description-relational-expression-field)

### 9–12 years

#### DEV-09 · Treat the Db2 package and executable as one release

Reported topic

A promoted JCL member invokes a COBOL program with embedded static SQL. Test ran clean, while the production step reaches Db2 and receives SQLCODE -818. One engineer proposes a rebind. Describe how you would prove the root cause and make deployment and backout repeatable.

**Detailed answer**

Trace the actual execution path before rebuilding. For an installation using TSO batch and DSN, collect the DSN subsystem and RUN program, plan and library selection. Verify the executable actually loaded. If the site uses STEPLIB and JOBLIB, a step STEPLIB takes precedence for that step and JOBLIB is ignored. DSN RUN library selection or another attachment method can add its own lookup rules. Distinguish a fetch error from SQLCODE -818, which is evidence that the SQL call reached Db2 and the load and bound timestamp evidence differs.

Record the load artifact, matching DBRM, collection/package, plan or package list and full SQL diagnostics. Recover an approved pair from one build, then validate that the intended execution route selects it. Promote the member, bind artifacts and deployment metadata as one release. Test a documented backout to the preceding known-good pair and retain the decision about database compatibility. A rebind works only if it uses the DBRM intended for the loaded artifact. Review package ownership and authorized deployment before making a production change.

**Follow-up questions**

- **The binder completed with RC 0. What does that prove here?** It shows the binder completed the link stage. The correct matching static SQL package still needs to be reachable in the target Db2 environment.
- **What would you monitor immediately after the release?** Capture the first job ID, target subsystem, resolved artifact and package identity, SQL status and one known good end-to-end output with its control totals.

Related candidate accounts. [Capgemini engineer interview in Bengaluru, candidate account](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-engineer-bengaluru-karnataka-february-1-2026-declined-offer-negative-24e888ef/)

Technical references. [IBM Db2 for z/OS batch application program execution](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=db2-running-batch-application-programs) · [IBM Db2 for z/OS SQLCODE -818](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-818) · [IBM program library search order](https://www.ibm.com/docs/en/zos/3.2.0?topic=batch-program-library-definition-search-order)

#### DEV-10 · Gate publication across partial outputs and repeat runs

Workshop scenario

Use the Module 17 banking proposal. The held run returns 4 with 12 source transactions, four accepts and eight rejects. A later run returns 0, but its audit export is absent. Design a publication boundary that handles both runs and a scheduler retry without losing evidence.

**Detailed answer**

Start from the application contract. The original proposal goes to a held review path with the unchanged input identity and four evidence streams. The new RC 0 only allows verification. Require a check that proposal, audit, reject evidence and report belong to the same run, that input records reconcile to accepted plus rejected records, and that the proposed account balances and totals match the accepted postings. A missing audit in a case with accepted transactions prevents verification. For a genuinely zero-record reject output, document the reason that an empty result is valid and verify it through the report and output status.

Separate staged outputs from the consumer-visible publish decision. Assign a durable run ID and business input identity, record a validated manifest, and use an approved commit mechanism whose state can be queried on retry. It should identify the output set, capture publication exactly once for the agreed business identity, and distinguish a completed publication from an interrupted staging attempt. The training jobs prepare review evidence. Any real ledger update needs its own transactional behavior, authority and failure recovery design.

**Follow-up questions**

- **What if a new proposal has the right total but uses a different master generation?** Hold it even when arithmetic reconciles. The publish manifest must also tie its exact opening master, transaction set, build and outputs to the intended run.
- **Give one equation and one identity check.** Check read = accepted + rejected and match every audit or reject occurrence back to the exact raw input identity and source ordinal, including duplicate IDs.

Technical references. [IBM JCL relational-expression field](https://www.ibm.com/docs/en/zos/3.1.0?topic=description-relational-expression-field) · [IBM prerequisites for deferred step restart](https://www.ibm.com/docs/en/zos/2.5.0?topic=restart-jcl-requirements-restrictions-deferred-step)

#### DEV-11 · Change record layouts without breaking downstream sorts

Reported topic

A new producer sends VB files with additional optional fields. Several downstream jobs were written for FB, with an account key beginning at the first data byte and a fixed-length consumer. Plan a migration and prove that no short record or field shift silently changes the results.

**Detailed answer**

Document source and output contracts side by side. In an FB source the first business byte is DFSORT position 1. In VB, positions 1 through 4 hold the RDW and the payload begins at 5. Recalculate every INCLUDE, SORT, JOINKEYS, INREC and OUTREC field from the record shape present at that stage. For example, a five-byte account key takes positions 5 through 9 before any VB normalization. Check that all rows reach that minimum length before comparing the key and apply an agreed rule to exceptions.

Version the layout and provide a tested adapter to feed old consumers their explicit FB contract. Treat any right-padding or truncation as a contract decision, including what happens when the new fields do not fit. Dual-run both paths against pinned input snapshots, compare row identities and totals, and reconcile rejects with reason codes. Test shortest valid, too-short and maximum-size records and check both source metadata and produced LRECL and RECFM. Cut over after each dependent consumer has accepted the new contract and retain the ability to replay from the unchanged snapshot.

**Follow-up questions**

- **Could a new position-5 SORT alone make the new pipeline correct?** The key must exist on every input record and the other control statements, underlying operations and output interfaces also need the right layouts. Verify the coordinate at each stage.
- **What would you show in a code review?** A byte map at input, after INREC and at each output, plus cases for invalid length and old consumer parity.

Related candidate accounts. [IBM senior developer interview in Bengaluru, candidate account](https://www.jointaro.com/interviews/companies/ibm/experiences/senior-mainframe-developer-bengaluru-september-1-2022-accepted-offer-positive-9d99a6b1/)

Technical references. [IBM DFSORT considerations for variable and fixed records](https://www.ibm.com/docs/en/zos/3.2.0?topic=limitations-general-considerations) · [IBM DFSORT record processing order](https://www.ibm.com/docs/en/zos/3.2.0?topic=works-dfsort-processing)

#### DEV-12 · Design Db2 recovery across a file side effect

Reported topic

A design review proposes moving acknowledgement generation into the same COBOL/Db2 batch that posts each chunk. The requirement is to replay a chunk after SQLCODE -911 without leaking acknowledgements for uncommitted work. Specify the design changes and a failure-injection test plan before the first release.

**Detailed answer**

Define the transaction boundary around a deterministic chunk of an identified input. In an attachment where -911 reports rollback of the current unit of work, earlier committed chunks stay committed and the current chunk must be treated separately. An acknowledgement written by ordinary QSAM has its own I/O boundary. Instead, record progress, unique source/event identity and publication intent in the same Db2 unit as the business changes. A separate step builds acknowledgement output from committed intents, using an independently deduplicated or regenerable destination.

Prove the design in a controlled test. Inject a rollback before the commit and expect no committed intent. Stop immediately after the commit and before acknowledgement generation, then show that resuming produces one acknowledgement. Stop after writing the output but before recording its completion and verify that an idempotent delivery or regeneration does not acknowledge the same event twice. Compare the Db2 checkpoint, input identity and delivered acknowledgements after every run. If a retry encounters a locked resource again, honor a bounded site retry policy with explicit escalation.

**Follow-up questions**

- **What if the system stops after COMMIT was issued but before application logging?** Query committed progress and durable delivery intents for the run. Treat the lack of a log line as ambiguous until the data proves commit outcome.
- **Would running again with DISP=MOD be enough?** Append controls the file position. Establish a separate application checkpoint and deduplication policy for acknowledgements and committed updates.

Related candidate accounts. [Capgemini developer interview in India, candidate account](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/)

Technical references. [IBM Db2 for z/OS lock contention and rollback](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=locks-lock-contention-suspension-deadlock-timeout) · [IBM Db2 for z/OS batch application program execution](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=db2-running-batch-application-programs)

## Maintenance

### 2–4 years

#### MNT-01 · Trace a DD override in an inherited procedure

Reported topic

A job calls BILLPROC. You override `READIN.FEED DD DSN=LAB.FEED.FB`. The new cataloged input is on disk, but the step still requests a tape mount. What do you inspect, what is the smallest safe change, and how do you prove the right file was used?

**Detailed answer**

Start with the failed job ID and the converted JCL in JESJCL. Find the job step invoking BILLPROC, its inner READIN step and the effective FEED DD. Confirm the procedure member and library that actually resolved. A qualified DD override merges parameters with the procedure's DD. The new DSN can coexist with inherited values such as UNIT, VOL, LABEL or DCB.

Compare the effective allocation with the target catalog entry and the consumer's file definition. If the only unwanted attributes are UNIT and VOL, explicitly remove both with the qualified override shown here. Change other inherited operands only if the new allocation calls for it. If several statements must be overridden in one procedure step, follow their order in the procedure. Review the entire effective concatenation if the DD has multiple input components.

Test in a private copy of this one caller with outputs routed to scratch. Compare the expanded FEED statement, the allocated data set and volume in system messages, and a content or control-total check from the application. Record the caller version and effective PROC source so a future rerun resolves the same configuration.

Caller override fragment for the cataloged disk input

```text
//BILL     EXEC PROC=BILLPROC
//READIN.FEED DD DSN=LAB.FEED.FB,DISP=SHR,
//            UNIT=,VOL=
```

**Follow-up questions**

- **Why can editing STEPLIB fail to solve this?** STEPLIB supplies a program search library for an executing step. The converter resolves the procedure before execution using the applicable JCL procedure search rules. Inspect the procedure member and the effective DD.
- **Which copy would you review if the scheduler injects symbols?** Compare the controlled source with the actual submitted stream and the converted JESJCL. Capture the scheduler occurrence and the substituted value so the fix is reproducible.

Related candidate accounts. [Capgemini candidate report · Surat · September 2024](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-surat-city-september-1-2024-no-offer-positive-8a12f7d0/)

Technical references. [IBM z/OS · Rules for modifying DD parameters](https://www.ibm.com/docs/en/zos/3.1.0?topic=statements-rules-modifying-output-jcl-dd-parameters) · [IBM z/OS · DD location and override order](https://www.ibm.com/docs/en/zos/3.2.0?topic=d-location-in-jcl-3) · [IBM z/OS · How JCL locates a procedure or program](https://www.ibm.com/docs/en/zos-basic-skills?topic=jswdesd-jcl-exec-statements-how-zos-finds-program-procedure)

#### MNT-02 · Restore an FB reader after an archive format change

Reported topic

A change trimmed a shared FB80 report for a new archive reader and replaced the original destination with VB output. The accounting COBOL program now gets file status 39 on OPEN. You own the maintenance fix. How do you restore accounting and keep the new archive format?

**Detailed answer**

Use the executed job listing to identify the accounting input DD and its resolved data set. Compare that data set’s RECFM and LRECL with the SELECT and FD in the running COBOL build. A QSAM file-attribute conflict can return status 39 at OPEN. A successful DFSORT step confirms that its own operation completed. It does not establish a compatible interface for the next application.

Recover the verified FB80 output for the intended business date, or regenerate it from the retained report source into a fresh data set. Restore the accounting DD binding through the approved change path. Give the archive its own output DD and separately versioned data set. The archive can use DFSORT COPY with OUTFIL FTOV and VLTRIM after the reader accepts VB. For an 80-byte source, specify an archive maximum LRECL of 84 including the RDW. Keep the FB80 contract for existing callers.

Verify the corrected accounting DD and its OPEN result in a controlled run. Compare input and output counts, key samples, date and totals independently for each consumer. Use short text, internal blanks, an all-blank row and a full-width record to test the archive. Record the two output identities and the old accounting route for rollback.

One copy step with separate accounting and archive outputs

```text
  OPTION COPY
  OUTFIL FNAMES=ACCTOUT
  OUTFIL FNAMES=ARCHOUT,FTOV,VLTRIM=C' '
```

**Follow-up questions**

- **Would setting RECFM=FB on the accounting DD repair the cataloged VB file?** The DD describes allocation and attributes. It does not convert existing variable records or remove RDWs. Use the verified FB80 copy or an approved conversion with the 80-byte record contract.
- **How do you prove the trim changed only the intended archive content?** Compare key and record counts in both outputs. Test leading and internal blanks, full-width payloads and whether an all-blank row stays eligible. Test the accounting reader against its separate FB80 output.

Related candidate accounts. [Capgemini candidate report · India · January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/)

Technical references. [IBM DFSORT · Converting FB to VB](https://www.ibm.com/docs/en/zos/3.2.0?topic=reports-converting-fb-vb) · [IBM Enterprise COBOL · Opening QSAM files](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=files-opening-qsam)

#### MNT-03 · Run a middle report step safely

Reported topic

A sequence LOAD → REPORT → SEND finished yesterday. Today a user wants just REPORT repeated. LOAD passed `&&REPORTIN`, and SEND calls the distribution program. A colleague proposes `RESTART=REPORT`. How do you respond?

**Detailed answer**

`RESTART=REPORT` on a new submission starts processing at REPORT. Later eligible steps can also run, so this syntax by itself does not isolate the report. The passed `&&REPORTIN` was job-scoped and the old job has already ended. If REPORT uses a previous step's return code or backward references, review and replace those dependencies in the rerun path. For a step inside a cataloged procedure, the restart operand would need the qualified caller and inner step name.

Ask for the exact requested reporting snapshot and find its retained, verified source. For a one-off report, the smallest safe path is usually a separately reviewed job containing just REPORT, using the identified retained data in read mode and writing a new run-specific output or spool. Verify that REPORT itself is read-only against business data and has no hidden publishing action.

If the verified report input no longer exists, derive it again from the original retained sources under the approved recovery procedure or report that the exact replay cannot be established. Compare report rows and totals against control evidence before handing the output over. Record the old and new job IDs and leave automatic distribution outside the replay.

**Follow-up questions**

- **Is it safe to substitute today's base(0) for yesterday's input?** Only if the exact absolute generation and business cycle match the requested snapshot. The relative reference can point to a different version when a fresh job is submitted.
- **Would TYPRUN=SCAN execute just REPORT?** SCAN checks conversion of the job without running application steps. Verify the selected data set during an isolated REPORT test and check the actual report payload.

Related candidate accounts. [Capgemini candidate report · India · January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/)

Technical references. [IBM z/OS · RESTART parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=parameters-restart-parameter) · [IBM z/OS · Deferred step restart requirements](https://www.ibm.com/docs/en/zos/2.5.0?topic=restart-jcl-requirements-restrictions-deferred-step)

#### MNT-04 · Find an S0C7 after a record-layout change

Reported topic

A file still allocates as FB 120 after a supplier change, but numeric processing now fails with S0C7. The run uses a new input version and the prior load module. What evidence distinguishes a data defect from an incompatible layout?

**Detailed answer**

Confirm the actual executing step, load member and source listing for the failed job. Use the LE traceback or approved dump tool to find the failing offset and field. S0C7 is a data exception, so the last named input DD or the entire record is only a starting point. Use expanded JCL and allocation messages to identify the exact data set, then inspect the failing record in hex while retaining its business key and source ordinal.

Compare the bytes covered by the failing COBOL field with the incoming layout and the last known good sample. For packed decimal, verify where the signed packed field starts, its byte length, digit nibbles and sign representation. A same-length feed change can shift a field while leaving RECFM and LRECL equal, so a successful OPEN establishes only compatible allocation attributes.

Reproduce in a controlled run with a minimal good and bad fixture. Use NUMCHECK in a diagnostic build where appropriate, and trace whether a producer or consumer should change. Keep the original bytes for investigation. Correct the contract or quarantine the invalid record via the application policy, then verify totals and already-written outputs before any rerun decision.

**Follow-up questions**

- **What if the failing field comes from working storage rather than the input?** Trace its assignments and initialization in the matching program listing. Use that trace to determine whether the bad value originated in working storage or in an input record.
- **Why not change the DD LRECL first?** The actual file and its expected fixed length already agree. A revised LRECL does not reposition fields within the payload and can introduce a separate OPEN failure.

Related candidate accounts. [Capgemini candidate report · India · January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/)

Technical references. [IBM z/OS · System completion codes 0C1 through 0CF](https://www.ibm.com/docs/en/zos/3.2.0?topic=codes-0cx) · [IBM Enterprise COBOL · NUMCHECK option](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=ecco-numcheck)

### 5–8 years

#### MNT-05 · Preserve a GDG version through an inherited schedule change

Reported topic

A two-step job writes `DAY.GDG(+1)` using normal CATLG, then reads that same positive reference. It used GDGBIAS=JOB. A new JES job class resolves GDGs per step. Which input should the second step read, and how would you make a restart use the original file after the next cycle arrives?

**Detailed answer**

Trace the original job by absolute generation. If the base starts at `DAY.GDG.G0130V00` and the first step catalogs `G0131V00`, a JOB-biased run can refer to the newly created file with the same `(+1)` for that job. STEP bias resolves again for the next step. With the creation cataloged and no competing generation added between those steps, `(0)` now means `G0131V00`. A later step with `(+1)` means a new relative position and is the wrong reader reference in this case.

Make the interpretation explicit in the JOB statement when the installation supports it, and review every same-base read, new generation, concatenation, and conditional route together. A change that fixes one reader can break another producer. Record the resolved absolute name, business cycle and validation totals when producing the file.

For a next-day recovery, first prove the intended generation still exists and belongs to the earlier business cycle. Read the recorded `G0131V00` with an appropriate existing-input disposition. If it rolled off, identify a controlled retained copy and verify its lineage before replay. Use the scheduler's approved restart options without replacing a known input with the newest catalog member.

Same intended read under two GDG scopes

```text
JOB scope:  producer writes DAY.GDG(+1), next step reads (+1)
STEP scope: producer writes DAY.GDG(+1), next step reads (0)
Replay:     read the saved absolute DAY.GDG.G0131V00
```

**Follow-up questions**

- **Another job has now cataloged G0132V00. What does base(0) mean to this new submission?** Assuming G0132V00 remains the current active entry at resolution, `(0)` now means G0132V00. The recorded absolute name pins the prior input if the generation is still accessible.
- **What would you document in the change record?** The old and new GDGBIAS, every relative reference that changes meaning, absolute-name evidence, competing writers, retention and both a normal and next-day restart test.

Related candidate accounts. [Tech Mahindra senior mainframe engineer candidate report · Bengaluru Rural · April 2024](https://www.jointaro.com/interviews/companies/tech-mahindra/experiences/senior-mainframe-engineer-bangalore-rural-karnataka-april-1-2024-no-offer-positive-4478bf39/)

Technical references. [IBM z/OS · Restarting a job with generation data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-restarting-job-generation-data) · [IBM z/OS · Deferred step restart requirements](https://www.ibm.com/docs/en/zos/2.5.0?topic=restart-jcl-requirements-restrictions-deferred-step)

#### MNT-06 · Review DFSORT offsets after a layout is extended

Reported topic

An inherited sort takes FB 80. The original detail flag is at byte 25 and a five-byte packed amount starts at byte 31. The change adds a four-character prefix in INREC. An OUTREC then builds a 14-byte record from key, flag and amount. Which stage-specific offsets must change and how will you catch a silent regression?

**Detailed answer**

Draw three record maps before editing. The top-level OMIT evaluates the input layout and still reads flag byte 25. In the INREC record, the original key at bytes 1–8 moves to 5–12, the flag moves to 29 and the amount moves to 35–39. If SORT and SUM use the original key and amount, translate those fields to the new positions and keep the numeric format `PD` on the amount. OUTREC also reads the post-INREC layout, so its projection is `(5,8,29,1,35,5)`.

On the 14-byte OUTREC stream, the key begins at 1, the flag is 9, and the amount occupies 10–14. A branch in OUTFIL now reads its flag at byte 9. Review any independent OUTFIL BUILD, trailer total field, or downstream copybook against the final record map.

Test a control fixture with known packed bytes, at least one detail that must be filtered out, one equal key with different amounts, one survivor in each branch and records around the changed field boundary. Compare output counts, rows, ordering, accumulated amounts and rejected records against the documented contract using the actual DFSORT messages and output payloads.

Example position map for the new layout

```text
  OMIT COND=(25,1,CH,EQ,C'X')
  INREC BUILD=(C'BR01',1,80)
  SORT FIELDS=(5,8,CH,A)
  SUM FIELDS=(35,5,PD)
  OUTREC BUILD=(5,8,29,1,35,5)
  OUTFIL FNAMES=DETAIL,INCLUDE=(9,1,CH,EQ,C'D')
  OUTFIL FNAMES=OTHER,SAVE
```

**Follow-up questions**

- **If two records share a key, who keeps the non-SUM flag after consolidation?** The contract needs to define a deterministic survivor. If flags can differ for the same key, include the flag in the key or define a separate rule before consolidation so routing has an explicit business meaning.
- **What does a successful sort return code prove here?** It establishes the recorded utility outcome. The expected row counts, grouping, field values and branch totals establish whether the revised offsets still implement the business rules.

Related candidate accounts. [IBM senior mainframe developer candidate report · Bengaluru · September 2022](https://www.jointaro.com/interviews/companies/ibm/experiences/senior-mainframe-developer-bengaluru-september-1-2022-accepted-offer-positive-9d99a6b1/)

Technical references. [IBM DFSORT · Using other statements with INREC](https://www.ibm.com/docs/en/zos/3.2.0?topic=fields-using-other-statements-inrec)

#### MNT-07 · Introduce an empty-input path without masking a failure

Workshop scenario

A maintenance change adds an ICETOOL check before a daily LOAD. A genuine empty feed should create an EMPTY notice and skip LOAD. Missing, malformed or unreadable input must fail the cycle. The scheduler currently treats job RC 0 as the only success. How do you implement and test the change?

**Detailed answer**

Agree on an explicit contract with the scheduler and application owners. Use a single-purpose ICETOOL step such as `COUNT FROM(FEED) EMPTY RC4`. On successful evaluation an empty file matches the criterion and returns 4, while a readable nonempty file returns 0. Inspect TOOLMSG for the operator result and DFSMSG for processing diagnostics. Handle a missing or unreadable DD and an unexpected utility result as failures, with LOAD skipped.

Use two qualified tests. `CHKEMPTY.RC EQ 0` allows a nonempty file into a separate schema and content validation path, and `CHKEMPTY.RC EQ 4` allows the documented empty route only under this specific operator contract. Require the successful validation step before LOAD. If data contains headers or trailers, count only business-detail records using an agreed filter, and check metadata independently.

Align the job-level status the scheduler consumes with that decision. Either teach it the precise completed-empty outcome and its successor policy, or emit an explicit terminal decision that cannot mask earlier failure. Do not reset all return codes. Test empty, nonempty, missing, bad content, and failure after the check. Verify which step ran, which notice was emitted, and which successors were eligible in each test.

ICETOOL statement for the approved empty route

```text
  COUNT FROM(FEED) EMPTY RC4
```

**Follow-up questions**

- **A prior job left a valid-looking empty data set for yesterday. Will the check catch it?** The operator counts the bound records. A cycle-date and input-identity check must establish that the bound data set belongs to the current run before treating zero details as a valid outcome.
- **Why check scheduler policy instead of using JOBRC=LASTRC as the fix?** A successful final notice or cleanup could hide a serious earlier failure when the scheduler relies on a last-step result. Design the terminal outcome and inspect the scheduler's actual event policy.

Technical references. [IBM ICETOOL · COUNT operator](https://www.ibm.com/docs/en/zos/3.2.0?topic=icetool-count-operator) · [IBM Workload Scheduler for z/OS · Condition dependencies](https://www.ibm.com/docs/en/workload-automation/10.2.6?topic=dependencies-condition-zos) · [IBM Workload Scheduler · Event writer completion codes](https://www.ibm.com/docs/en/workload-automation/10.2.7?topic=tj-controlling-how-event-writer-records-job-completion-codes-specific-jobs)

#### MNT-08 · Separate successful completion from a usable feed

Workshop scenario

A scheduler calendar update causes reconciliation to start before a vendor's statements finish arriving. The import job ended with RC 0 for a partial delivery and yesterday's complete generation is still available as the current version on a different feed. How do you change the dependency without stretching the whole batch window?

**Detailed answer**

From the failing occurrence, list the producer and consumer job IDs, the input DSNs, the business cycle, and the scheduler conditions that actually released reconciliation. Compare the expected pieces with the received ones and identify which event the scheduler treated as readiness. Completion of the first import stage proves that stage ran. The complete feed needs its own verified event.

Have the producer record the exact input generations and cycle in a retained manifest after all expected parts arrive and pass the agreed trailer, count and identity checks. Configure an explicit scheduler successor condition on that validation step or a dedicated job publishing the manifest. Inside the reconciliation JCL, verify the manifest and resolve the exact immutable feed paths before allowing a write. Keep independent work parallel and delay only the dependent branch.

Test on-time completion, a late file, wrong business date, duplicated part, and a replay occurring alongside a new cycle. Hold the dependent release when the trusted readiness evidence is absent. During a late run, preserve the occurrence and expected-arrival context so an operator can explain the hold, then release the approved cycle after verifying its input versions.

**Follow-up questions**

- **Would `IF (IMPORT.RC EQ 0)` in the next job work?** JCL sees step results from its own job. The workload scheduler can evaluate a predecessor job or step when configured. A retained manifest lets a later job verify which output belongs to its inputs.
- **How do you avoid marking a late predecessor complete just to clear the SLA?** Use the approved late-feed or exception route and record the blocked downstream work with its business owner and next check. Release only against the validated cycle identity.

Technical references. [IBM Workload Scheduler for z/OS · Condition dependencies](https://www.ibm.com/docs/en/workload-automation/10.2.6?topic=dependencies-condition-zos) · [IBM z/OS · Restarting a job with generation data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-restarting-job-generation-data)

### 9–12 years

#### MNT-09 · Prove parity before migrating a finance batch

Reported topic

A migration team is replacing a legacy statement generator and proposes cutting over after three jobs return RC 0 with equal total record counts. You own maintenance acceptance. What would you compare before approving a shadow run and a production cutover?

**Detailed answer**

First record the observable contract across the entire batch chain. Pin the same raw input versions, business date, comparator locale or collating order, schemas, duplicate policy, numeric machine representations and destinations. Build inventories of scheduler dependencies, expected return-code outcomes, GDG retention, downstream readers, transfer acknowledgments and external writes. Set up the shadow path so it reads a matched snapshot and writes isolated outputs without invoking live delivery or updating the production ledger.

Compare the ordered logical records for deterministic reports and the multiset including duplicate multiplicity where order is immaterial. For genuine environment-dependent values such as run timestamps, normalize only agreed fields on the comparison copies and retain originals. Reconcile both aggregate and per-account amounts and compare rejects by source record and reason. Check format, end-of-file behavior, encoding of boundary characters and all emitted completion states.

Choose representative regular and month-end cycles plus empty, duplicate, bad numeric, late-input and mid-run failure cases. Test replay with both generations pinned and measure the critical path against the window. Define ownership and go/no-go criteria. Keep the old verified runtime and a clean handback path before the switch. Any work already distributed or committed requires a separate business reconciliation and corrective action plan.

**Follow-up questions**

- **The reports contain the same rows but EBCDIC sorting and the new engine's Unicode ordering disagree. What next?** Inspect which comparison order the business contract requires and whether downstream readers depend on it. Match the old order or explicitly migrate the contract and retest downstream expectations. Preserve duplicate multiplicity in either comparison.
- **Both runs give the same total but per-account balances differ. Can that be accepted as rounding?** Find and explain each discrepancy using the row and account evidence, including decimal scale, arithmetic and transfer pairing. Treat any unapproved difference as a failed parity check.

Related candidate accounts. [TJX senior mainframe engineer candidate report · Hyderabad · May 2026](https://www.jointaro.com/interviews/companies/the-tjx-companies/experiences/senior-mainframe-engineer-hyderabad-telangana-may-1-2026-accepted-offer-positive-5d28f904/)

Technical references. [IBM z/OS · Comparing data sets at the record level](https://www.ibm.com/docs/en/zos/3.2.0?topic=utilities-iebcompr-compare-data-sets-program) · [IBM Redbooks · Batch workload dependencies and windows](https://www.redbooks.ibm.com/redbooks/pdfs/sg247779.pdf#page=31)

#### MNT-10 · Roll out a shared PROC without breaking its callers

Reported topic

Eighteen jobs call a shared archive PROC. You need to add an optional validation step and introduce a wider work record for just two callers. Some override qualified DDs and some refer to an inner step in restart rules. What is your release and rollback plan?

**Detailed answer**

Inventory the controlled callers and the actual scheduled variants. Record the resolved procedure library order, INCLUDE members and symbols, each qualified override, step references in COND, IF and RESTART, and the scheduler's own step conditions. Record the old resolved executable and data format as well. `JCLLIB` selects procedure source at conversion. `STEPLIB` controls executable fetching at execution, so the two version choices can drift independently.

Keep the existing public step names, DD names and defaults intact for callers that retain the old contract. Put the changed procedure behind an explicit versioned member or library and switch just the two selected callers with an aligned load member and schema. Preserve override order and check merged attributes after expansion. Build a caller regression matrix for existing defaults, specific DD changes, both validation modes, step skips and an approved restart case. Compare converted JCL as well as executed step outcomes in the test environment.

Keep the old definition and load member deployable until the last affected exit gate. Before release, identify whether a submitted job already converted and whether new-width data exists. For rollback, revert the caller routing and use compatible retained data or a separately approved conversion. If downstream processing already consumed new output, reconcile or compensate it before replay.

**Follow-up questions**

- **An older job still finds a same-named load member after the STEPLIB change. What should the evidence show?** Record the actual member loaded and the step's resolved search order. A STEPLIB can override JOBLIB for that step, and a member can still be located elsewhere in the system path if it is missing from the intended library.
- **Would you rename the existing inner step in the first release?** Keep its name while callers depend on it. A rename moves a public interface and calls for an explicit coordinated change to overrides, condition tests, stored restart rules and scheduler selectors.

Related candidate accounts. [Capgemini candidate report · Surat · September 2024](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-surat-city-september-1-2024-no-offer-positive-8a12f7d0/)

Technical references. [IBM z/OS · DD location and override order](https://www.ibm.com/docs/en/zos/3.2.0?topic=d-location-in-jcl-3) · [IBM z/OS · How JCL locates a procedure or program](https://www.ibm.com/docs/en/zos-basic-skills?topic=jswdesd-jcl-exec-statements-how-zos-finds-program-procedure) · [IBM z/OS · Program library search order](https://www.ibm.com/docs/en/zos/3.2.0?topic=batch-program-library-definition-search-order) · [IBM z/OS · RESTART parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=parameters-restart-parameter)

#### MNT-11 · Back out the matching Db2 build and JCL route

Reported topic

A COBOL–Db2 batch release introduced a new private load member, package collection and amended JCL launcher. A later scheduled run reports SQLCODE -805 after the JCL rollback. What would you trace, and when can you safely rerun or restore the old release?

**Detailed answer**

Capture the failed job's expanded JCL, original submission and scheduler version. Identify the load member actually fetched, its build and DBRM identity, the chosen Db2 subsystem, the DSN RUN program, plan and any explicit library, then capture the complete -805 diagnostic. Read the location, collection, DBRM name, consistency token, plan and reason code together. Different causes include a missing package list, an unexpected collection or a token/build mismatch.

Compare that evidence with the release inventory and the bound package versions. Deploy or restore the matching executable, launcher, permitted package collection and plan routing as one controlled set. Keep the sending and receiving data layout version compatible. Verify the actual resolved library and run an isolated test through the same launcher against a controlled subsystem and fixture, including capture of SQL diagnostics and the job status exposed to scheduling.

Assess prior work at the application transaction boundary before resubmission. Determine from commit evidence, the checkpoint or processed-key state, and downstream files whether the failed cycle committed work before it hit the missing package. A code rollback restores routing for later execution. Deal separately with committed data and external effects, then use the approved restart point and exact input version.

**Follow-up questions**

- **Should you rebind in place as the first response?** Read the reason code and confirm routing first. A wrong load member or package list can persist after an unrelated rebind, and replacing a shared package in place can affect other callers.
- **If the scheduler flags RC 0 despite -805 in program output, what next?** Inspect which command return code the selected launcher propagates and what the application exits with. Define a scheduler-visible failure signal and require the diagnostic step evidence before treating a rerun as successful.

Related candidate accounts. [Capgemini candidate report · India · March 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-march-1-2025-no-offer-negative-34485e13/)

Technical references. [IBM Db2 for z/OS · SQLCODE -805](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-805) · [IBM z/OS · Batch TSO command execution](https://www.ibm.com/docs/en/zos/2.5.0?topic=program-writing-jcl-command-execution) · [IBM Redbooks · Db2 batch restart with sequential I/O](https://www.redbooks.ibm.com/redbooks/pdfs/sg247111.pdf#page=223)

#### MNT-12 · Prevent a repeat of an incorrect proposal release

Workshop scenario

An inherited BANK17 wrapper checks the job's final return code and sends proposals whenever it sees 0. The held fixture returned 4 in BANK17, but an independent report ended at 0 and the scheduler marked the occurrence complete. You own the permanent maintenance fix, impact analysis and rollout evidence. What changes?

**Detailed answer**

Trace the original scheduler occurrence and correlate the execution listing, BANK17's own step code, downstream adapter steps and any delivery acknowledgments. Establish which proposals reached a consumer and pin all input generations, build versions and job IDs before correction. Confirm how the scheduler derived the displayed code, because a successful last step can represent report production rather than proposal acceptance.

Define one release decision attached to the same run and proposal. An exact successful BANK17 step may enter independent validation. Require a verified producer run and layout, accepted plus rejected equal to read, balance totals and per-account checks, and an approved delivery state. The business warning path retains the report, rejects, audit and proposal under that run ID with the release dependency closed. Unexpected return, mismatch, missing evidence, skip or abend all hold the release.

Change the controlled wrapper and scheduler gate together. Rehearse the original held fixture with both duplicate-ID rows and the clean fixture, then force a copy failure after a good producer result and a restart after the source generation advanced. Verify both the messages and whether the release job became eligible. File an incident record with the control gap, blast radius, owners, regression evidence and cutover steps. Resolve any previous delivery by its acknowledged run ID before a replay.

**Follow-up questions**

- **Give the expected outcomes for the two Module 17 fixtures.** The original run reads 12, accepts 4 and rejects 8, yielding BANK17 RC 4 and a hold. The clean run reads and accepts 4, yields RC 0 and can proceed to independent review. Both proposal totals are 1,673.45 for these fixtures.
- **How do you test the scheduler and JCL together?** Capture both named-step completion and the actual predecessor/successor transition for each test route. Confirm that an independent report can finish successfully while the held or failed proposal stays outside the release branch.

Technical references. [IBM Workload Scheduler for z/OS · Condition dependencies](https://www.ibm.com/docs/en/workload-automation/10.2.6?topic=dependencies-condition-zos) · [IBM Workload Scheduler · Event writer completion codes](https://www.ibm.com/docs/en/workload-automation/10.2.7?topic=tj-controlling-how-event-writer-records-job-completion-codes-specific-jobs) · [IBM z/OS · Deferred step restart requirements](https://www.ibm.com/docs/en/zos/2.5.0?topic=restart-jcl-requirements-restrictions-deferred-step)

## Production Support

### 2–4 years

#### SUP-01 · Trace the first failure when the final file never appears

Workshop scenario

At the 02:10 call, operations says PAYNIGHT completed, but SEND never produced the payment file. Yesterday’s job has the same name. Today’s EDIT step shows 0004 and no SEND transfer report is present. Describe what you check before asking anyone to restart.

**Detailed answer**

Match the scheduler occurrence and business date to the JES job ID, execution system and submission time. A job name can identify several attempts. Record the last step confirmed to have run and the first expected action that did not. Where available, `JESJCL` shows the expanded PROC, resolved DD names and JCL diagnostics. `JESYSMSG` shows allocation, termination and data set disposition evidence. Use `JESMSGLG` and the program or utility's own DD output for the timeline and detailed messages.

`IEF142I` shows that EDIT completed normally with RC 4. Read EDIT's report to identify which contract produced that code. For a missing SEND step, trace the actual `IF` or `COND` and verify its step status. A `COND` test that evaluates true bypasses its step. If SEND is a separate job, examine the scheduler predecessor condition and any held occurrence instead.

Record the exact input and output data set identities, preserve EDIT's report and establish whether SEND was bypassed or ran without confirmation. Resume only after confirming the permitted data and whether a transfer might already exist. Confirm the new SEND result by delivery evidence and record counts.

Illustrative normal step completion

```text
IEF142I PAYNIGHT EDIT - STEP WAS EXECUTED - COND CODE 0004
```

**Follow-up questions**

- **What if the scheduler says the job has no JES ID?** Start from the scheduler occurrence, timing, predecessor and submission evidence. If the job was never submitted, there is no step or spool to restart. Prevent an accidental duplicate manual submission while confirming what held it.
- **What if you find a JCL conversion error instead of IEF142I?** Look for the converter diagnostic and submitted source, including the PROC invocation and expanded statements where available. Verify that the affected step never started and use the controlled JCL correction route. A conversion problem offers no application checkpoint.

Technical references. [IBM z/OS, System Display and Search Facility](https://www.ibm.com/docs/en/zos-basic-skills?topic=sdsf-what-is-system-display-search-facility) · [IBM z/OS, JES2 system data sets](https://www.ibm.com/docs/en/zos/3.1.0?topic=punches-jes2-system-data-sets) · [IBM z/OS, IEF142I](https://www.ibm.com/docs/en/zos/3.2.0?topic=messages-ief142i) · [IBM Workload Scheduler for z/OS, condition dependencies](https://www.ibm.com/docs/en/workload-automation/10.2.6?topic=dependencies-condition-zos)

#### SUP-02 · Investigate an S0C7 after a changed input feed

Reported topic

A COBOL premium calculator encounters S0C7 on the first run after a vendor changed a fixed-width feed. The job wrote part of a report. Your supervisor suggests removing the record mentioned in the log and rerunning. Explain your response.

**Detailed answer**

Preserve the original input and stop release of the partial report. Identify the failing job, step, program and build. Collect the LE traceback or available dump, the failing program offset, the matching listing and the DD-to-DSN mapping from the actual run. Use the exact load's listing to locate the decimal instruction or COBOL statement and identify its operands. S0C7 identifies a data exception. Common hypotheses include invalid packed digits or sign, an uninitialized field, incorrect offsets or an incompatible record layout.

Inspect the suspected record and nearby records with a read-only hex view under the actual copybook, `RECFM`, `LRECL` and encoding. For VB, use the access method's presentation to distinguish the record descriptor from the COBOL payload. Check whether the failure reflects a single bad record or a feed-wide layout change. A last logged key is a lead because reporting can lag processing.

Coordinate with the feed and application owners. Ask for a corrected original or invoke the documented reject path with business approval and a traceable record identity. Confirm any prior writes or commits before choosing a restart boundary. Produce separate output and reconcile accepted and rejected rows to the original.

**Follow-up questions**

- **How would you establish whether the displayed decimal text is valid packed data?** Inspect the actual bytes and the field encoding in the exact layout. COMP-3 is packed decimal with digit nibbles and a sign nibble, while DISPLAY fields carry a different byte format. A rendering of the bytes as text cannot establish valid packed content.
- **Can a NUMCHECK build replace dump analysis?** It can help identify invalid numeric data when reproducing the case with a compatible build and approved copy of the feed. Preserve the original dump and build identifier, because recompiling may change offsets and diagnostic behavior.

Related candidate accounts. [Tech Mahindra mainframe interview account, Chennai, June 2021](https://www.jointaro.com/interviews/companies/tech-mahindra/experiences/mainframe-engineer-chennai-tamil-nadu-june-1-2021-accepted-offer-positive-d1b7ea21/) · [Capgemini mainframe interview account, India, January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/)

Technical references. [IBM z/OS, 0Cx completion codes](https://www.ibm.com/docs/en/zos/2.5.0?topic=codes-0cx) · [IBM Enterprise COBOL, checking data and ranges](https://www.ibm.com/docs/en/SS6SG3_6.5/pdf/pgmvs.pdf#page=503)

#### SUP-03 · Tell a missing feed from a legitimately empty feed

Reported topic

A claims partner expects either a daily detail file or a verified zero-activity notice. Today's producer ended RC 0, but the downstream scheduler waits. The file can include header and trailer records. Show how to distinguish no feed, valid zero activity and broken input.

**Detailed answer**

Check the correct business date and producer job ID, then prove the intended data set was delivered and can be opened. Capture its resolved catalog or GDG identity and attributes. Missing allocation, late arrival or an input open failure is an incident state. A correct data set with zero eligible rows is a possible business outcome. A producer's RC 0 is only part of the evidence.

In a separate check step on a suitable input DD, `COUNT FROM(IN) EMPTY RC4` asks ICETOOL for RC 4 if the opened input contains zero records and RC 0 otherwise, assuming the operation succeeds. Where the file carries header and trailer, validate their layout, date and stated detail count, then count detail records with `USING` and a suitable DFSORT filter. Preserve `TOOLMSG` and `DFSMSG`, and separate intentional condition codes from errors.

Tie delivery and control-record validation to the scheduling path. A zero notice requires a valid delivered file and an explicit no-activity branch. A missing or malformed input leaves the consumer held while the owner resolves the discrepancy.

ICETOOL control for a physical zero-record data set

```text
COUNT FROM(IN) EMPTY RC4
```

**Follow-up questions**

- **Could `DD DUMMY` let the check run while you wait for the partner?** A dummy DD supplies an empty stream, which would turn missing delivery into intentional zero activity. Use a separate test fixture for the zero branch, and escalate the missing real input instead.
- **The file has a header and a trailer declaring zero, but also contains one malformed detail row. Which result wins?** The format or control total check fails. A filter that selects only valid detail types could miss the malformed row, so reconcile total physical records to the recognized header, trailer and classified detail or rejects.

Related candidate accounts. [Cognizant production support topic on Glassdoor, May 2016](https://www.glassdoor.co.in/Interview/mainframe-production-support-interview-questions-SRCH_KO0%2C28.htm)

Technical references. [IBM DFSORT, ICETOOL COUNT operator](https://www.ibm.com/docs/en/zos/3.2.0?topic=icetool-count-operator) · [IBM Workload Scheduler for z/OS, condition dependencies](https://www.ibm.com/docs/en/workload-automation/10.2.6?topic=dependencies-condition-zos) · [IBM z/OS, JES2 system data sets](https://www.ibm.com/docs/en/zos/3.1.0?topic=punches-jes2-system-data-sets)

#### SUP-04 · Use the failing DD to diagnose a space abend

Reported topic

A billing DFSORT step failed near month end. Operations remembers SB37, but today's spool includes IEC032I E37-04 and names SORTOUT. The chain has three SORTWK DDs and creates a publication candidate. Walk through sizing, recovery and verification.

**Detailed answer**

Use the current spool and record the full system completion code, reason, failing DD, DSN, volume and any DADSM or DFSORT diagnostics. Here `IEC032I E37-04` identifies extension failure on `SORTOUT`. `IEC030I` belongs to B37 and `IEC031I` to D37. Those families point toward space or extension constraints, and the precise condition depends on reason, DD and data set type. A successful run last month does not establish that this month's record mix or volume is unchanged.

Compare input count, projected output size and record format with the effective allocation, extents and eligible SMS volumes or classes. Check whether a filter disappeared, a join multiplied rows or the layout grew. Ask storage to assess the real constraint before choosing revised sizing or placement. Changing `SORTWK` does not address a confirmed `SORTOUT` extension failure.

Hold consumers and verify whether a partial candidate exists under the original disposition. Recover using the same authorized input with a fresh isolated output or the approved replacement procedure. Confirm normal processing, exact output count, expected control totals and the intended catalog identity before releasing any dependent job.

**Follow-up questions**

- **How does your first step change if the error names SORTWK02?** Check sort work allocation and the actual sort's input volume and configuration. An increased business output SPACE does not enlarge the work DD. Capture the DFSORT messages so storage and the application owner see the specific failing allocation.
- **Would you automatically increase the secondary quantity?** Use the reason code and allocation constraints. A larger request can be ineffective when the selected volumes or extent limits block extension, and it can obscure unexpected data growth. Size with measured records and confirm the approved SMS policy.

Related candidate accounts. [IBM mainframe interview account, Bengaluru, November 2016](https://www.jointaro.com/interviews/companies/ibm/experiences/applications-developer-mainframes-bengaluru-november-1-2016-accepted-offer-positive-2434e1a9/)

Technical references. [IBM z/OS, IEC032I E37](https://www.ibm.com/docs/en/zos/3.2.0?topic=messages-iec032i) · [IBM z/OS, IEC030I B37](https://www.ibm.com/docs/en/zos/3.2.0?topic=messages-iec030i) · [IBM DFSORT, common system abends related to storage](https://www.ibm.com/docs/en/zos/3.2.0?topic=errors-common-system-abends-related-storage)

### 5–8 years

#### SUP-05 · Recover a failed step that consumed a temporary data set

Reported topic

READ captured a vendor file. SORT passed its result as `&&WORK`. PAY, reached only after a successful SORT, failed midway. Operations asks for a new submission with `RESTART=PAY` because the SORT step is expensive. What evidence makes this feasible, and what would you do here?

**Detailed answer**

A JOB-level `RESTART=PAY` requests a deferred start at the beginning of PAY in a new submission. It requires the input identities, DD bindings and side-effect state the step would have had. The original `&&WORK` is a job-scoped disk data set. `PASS` made it available to later steps in that run, and it was deleted when that job ended. Earlier return codes, generated control statements and referbacks also need to be considered. A replay cannot assume that the SORT gate will work as it did in the original run.

Check the failed PAY step's committed work, retained outputs, exact input snapshot, and whether a separately retained and verified SORT result exists. A permanent restart input needs the original run identity, attributes and control totals. If that evidence exists and the procedure explicitly supports it, use the documented recovery path with validated DD overrides and isolation.

Here the only SORT result was temporary. Start at an approved earlier boundary that recreates it, from the same source snapshot, after resolving any PAY effects already committed. Coordinate the scheduler hold, capture both job IDs, and reconcile outputs before releasing dependents.

Illustrative producer DD and consumer DD in separate original steps

```text
//WORKOUT  DD DSN=&&WORK,DISP=(NEW,PASS)
//* Consumer PAY originally ran in the same job.
//WORKIN   DD DSN=&&WORK,DISP=(OLD,DELETE)
```

**Follow-up questions**

- **Would changing the creating DD from PASS to CATLG rescue `&&WORK` for the next incident?** A true disk temporary data set still has only the original job's lifetime. Design and authorize a separate run-specific, retained data set and catalog it after successful creation if step-level recovery requires a durable artifact.
- **What is the difference between a step restart and a checkpoint restart?** A step restart starts the named step again. A checkpoint restart depends on a checkpoint that was actually recorded, its restart data and the applicable restart rules. A job-step name supplies no record-level progress on its own.

Related candidate accounts. [Capgemini mainframe interview account, India, January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/)

Technical references. [IBM z/OS, Temporary data sets](https://www.ibm.com/docs/en/zos/3.1.0?topic=set-temporary-data-sets) · [IBM z/OS, deferred step restart requirements](https://www.ibm.com/docs/en/zos/2.5.0?topic=restart-jcl-requirements-restrictions-deferred-step) · [IBM z/OS, RESTART parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=parameters-restart-parameter)

#### SUP-06 · Select the original GDG generation after a newer cycle arrives

Reported topic

In an original `GDGBIAS=JOB` run, STAGE created `BILL.NIGHT(+1)`, which resolved to `BILL.NIGHT.G0120V00`. CALC consumed `(+1)` and failed before publication. A subsequent test or cycle has cataloged `G0121V00` on that base. How do you recover CALC against precisely the intended records?

**Detailed answer**

First suspend successor release and reconstruct generation identity from the failed run's resolved allocation messages, catalog history and archived manifest. Verify `G0120V00` is the staged artifact for the intended business date, remains available and matches the expected attributes, count and control totals. A generation's suffix identifies an allocation; it does not independently establish the feed's processing date.

With `GDGBIAS=JOB`, a reference to the positive number that created a generation can identify it later in that original job. For a new deferred restart the original mapping is gone. A later writer can change what `(0)` means, and `(+1)` cannot be assumed to select the previous output. `GDGBIAS=STEP` resolves on each step and concurrent catalog changes can also affect relative references. Use the recorded absolute generation for the approved recovery input if it remains available and authorized.

Verify any checkpoints or outputs from the failed calculation independently. Use a fresh recovery output or version, retain the old evidence, and release the correct scheduler occurrence after reconciling record identity and totals.

**Follow-up questions**

- **What if `G0120V00` rolled off the active group?** Establish whether the exact bytes remain recoverable under the installation's retention and catalog rules. Use only a verified archive or restore, or rebuild from the original snapshot. Today's newest generation is not a substitute.
- **How would you improve the runbook?** Record absolute input and output DSNs next to the scheduler occurrence, code build and counts at the successful stage boundary. Include GDG retention, writers authorized for the base and how to validate a recovered snapshot.

Related candidate accounts. [Capgemini mainframe interview account, Surat, September 2024](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-surat-city-september-1-2024-no-offer-positive-8a12f7d0/)

Technical references. [IBM z/OS, GDGBIAS in the MVS JCL Reference](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=450) · [IBM z/OS, deferred step restart requirements](https://www.ibm.com/docs/en/zos/2.5.0?topic=restart-jcl-requirements-restrictions-deferred-step) · [IBM z/OS, DISP parameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=statement-disp-parameter)

#### SUP-07 · Investigate an S0C4 immediately after a partial rollout

Workshop scenario

After a weekend change, a batch caller starts normally but its posting subprogram abends S0C4. The source team changed the caller and a copybook. One system has a different STEPLIB concatenation. Explain how you distinguish a mismatched executable pair from a caller data defect.

**Detailed answer**

Contain publication and capture the exact system completion and reason code, LE traceback or dump, failing instruction address and program offset, job ID and expanded JCL. S0C4 has several reasons. A storage protection or translation error can arise from addressing or linkage problems, but a recent deployment is a clue rather than proof of the cause. Identify the actual loaded caller and subprogram from the build inventory, runtime evidence and matching listings.

Compare the resolved `STEPLIB` and the applicable search order on the failing and working systems. Verify whether the call is statically bound or dynamically resolved for this build. For a static call, inspect the binder map of the actual program object. For a dynamic call, check which library supplied the named member. Compare the actual parameter definitions, lengths, argument order, passing mode and addressing assumptions on both sides.

Reproduce with the failing pair and a sanitized input in a test environment, then compare with a matching known build. If the evidence points to a table or reference bound, consider a controlled `SSRANGE` build. Roll back or promote a matched build set and its JCL together, then choose the recovery boundary from committed effects.

**Follow-up questions**

- **Why is RC 0 from the compiler insufficient here?** It confirms a compile succeeded for one source and option set. It cannot establish which member the job loaded, the binder composition or the compatibility of runtime arguments between two versions.
- **Would increasing REGION confirm a storage problem?** A larger region can change placement or timing without correcting invalid addressing. Use the system reason, instruction, storage address and matching module evidence to isolate the actual defect first.

Technical references. [IBM z/OS, 0Cx completion codes](https://www.ibm.com/docs/en/zos/2.5.0?topic=codes-0cx) · [IBM Enterprise COBOL, Checking for valid ranges](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=options-checking-valid-ranges) · [IBM z/OS, Program library definition and search order](https://www.ibm.com/docs/en/zos/3.2.0?topic=batch-program-library-definition-search-order) · [IBM z/OS, JES2 system data sets](https://www.ibm.com/docs/en/zos/3.1.0?topic=punches-jes2-system-data-sets)

#### SUP-08 · Prevent publication after an output catalog conflict

Workshop scenario

A statement producer reports RC 0. The spool also shows IEF287I for `ACCT.STMT.OUT` with `NOT CATLGD 2`. A catalog query points the DSN to volume A, while today's output evidence names volume B. A successor opens the data set by name. What should happen next?

**Detailed answer**

Hold the successor and capture both volumes, the job IDs and the catalog and disposition messages. The program's RC 0 indicates normal program completion. Disposition processing is separate. A duplicate catalog entry can leave the old name mapped to volume A while the newly written copy exists elsewhere. A consumer opening the data set by name can then process the wrong cycle. First verify the exact error, volume and installation behavior, including whether allocation management already failed or halted the job.

With the application owner and storage team, establish which copy belongs to today's occurrence with the producing job ID, business-date header, control totals, record count, catalog evidence and ownership. Record whether a consumer opened either copy. Preserve both until the intended artifact and recovery actions are agreed. Avoid treating an old valid output as expendable just because its name collided.

Recover by the authorized catalog repair or by producing a new uniquely named and verified candidate. Change the release gate to require a verified current data set identity and catalog result in addition to the program RC. Release only after matching the resulting DSN and control totals to the intended run.

**Follow-up questions**

- **Does a normally returned RC 8 activate the third DISP value?** The default uses the normal disposition for normal termination despite a nonzero RC. Where an EXEC has `ABDISPCC` and the threshold is met, the disposition policy can differ. Inspect the resolved EXEC and actual disposition messages.
- **What if both copies show the correct business date?** Compare the producing occurrence and manifest, expected version, input identities and checksums or application control totals. The date alone does not determine whether a corrected rerun or a superseded attempt produced the copy.

Technical references. [IBM z/OS storage management, NOT CATLGD 2](https://www.ibm.com/docs/en/tivoli-aam/3.3.0?topic=keywords-process-not-catlgd-2-errors-notcat2) · [IBM z/OS, IEF142I](https://www.ibm.com/docs/en/zos/3.2.0?topic=messages-ief142i) · [IBM z/OS, DISP parameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=statement-disp-parameter) · [IBM z/OS, ABDISPCC parameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=statement-abdispcc-parameter)

### 9–12 years

#### SUP-09 · Lead recovery when a critical job waits on a data set

Workshop scenario

Settlement has 35 minutes before cutoff. It appears submitted but has not started. The JES allocation evidence shows a shared master is unavailable. An unrelated maintenance job holds it. Estimated times are 8 minutes for that holder to finish, 22 for settlement and 10 for verification. Operations wants to force the successor now. Make and justify a decision.

**Detailed answer**

Identify the exact scheduler occurrence and JES job ID, then distinguish a predecessor or scheduling hold, initiator delay and a data set allocation wait. Use the wait evidence, including the named unavailable DSN, and ask the authorized systems operator to verify the blocker, holder state and sharing or ENQ requirements. Confirm what the maintenance job is doing. Changing `OLD` to `SHR` or canceling a writer can undermine serialization and leave an unusable master.

The optimistic critical path is `8 + 22 + 10 = 40 minutes`, already beyond the 35-minute cutoff. Escalate the likely breach now, with an owner for each estimate and a next update time. Keep successors held. Consider whether an approved independent upstream check can run concurrently, whether the holder has a proven safe stop point, and whether the business owner can extend the cutoff. Reject a change that depends on an unverified snapshot or consumer release before validation.

After the constraint clears, confirm the correct master identity and reconcile resulting totals before release. Record the hold, decision, new ETA, and handover evidence for later analysis of conflicting schedule windows.

**Follow-up questions**

- **What evidence justifies stopping the holder?** Its owner identifies a safe stop or rollback boundary, confirms what was already committed or written, and obtains the appropriate change and operations approval. The recovery estimate must include restoring serialization and verifying the master.
- **If settlement finishes before cutoff but verification does not, what status do you report?** Report completion of processing with release still gated on verification, give the verification ETA and keep the successor held. Processing completed and business release completed are separate milestones.

Technical references. [IBM z/OS MVS System Messages, data set wait messages](https://publibz.boulder.ibm.com/epubs/pdf/iea2m800.pdf#page=179) · [IBM z/OS, DISP parameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=statement-disp-parameter) · [IBM Workload Scheduler for z/OS, condition dependencies](https://www.ibm.com/docs/en/workload-automation/10.2.6?topic=dependencies-condition-zos) · [IBM z/OS, JES2 system data sets](https://www.ibm.com/docs/en/zos/3.1.0?topic=punches-jes2-system-data-sets)

#### SUP-10 · Recover a Db2 batch after a partial commit and SQLCODE -911

Reported topic

A posting program commits every 1,000 rows. It reports SQLCODE -911 while handling row 2,501. The operator proposes a full JCL resubmission and the downstream audit file already includes entries beyond row 2,000. Define the evidence and safe recovery options.

**Detailed answer**

Capture the job and Db2 thread identifiers, SQLCODE and reason code, package or statement context, and transaction and checkpoint identifiers. For the relevant batch attachment, successful rollback can produce SQLCODE -911 for the current unit of recovery. Earlier commits remain durable. The displayed row number and 1,000-row interval suggest a candidate boundary around 2,000, but actual commit and checkpoint evidence must establish it. A flat-file audit can be ahead of the database because its writes do not automatically participate in the Db2 rollback.

Hold downstream jobs and ask the DBA and application owner to confirm the lock or deadlock evidence and the last committed transaction IDs. Reconcile the original file, durable posted state, restart checkpoint and emitted audit entries. Decide whether the application supports a restart keyed to a checkpoint that agrees with committed state, or a replay guarded by persistent idempotency keys. If neither is proven, use a controlled repair or compensation procedure with business approval.

Recover only once the contention is cleared or understood, refresh the audit from committed evidence where the design permits it, and reconcile both committed and rejected records before release.

**Follow-up questions**

- **Why can you not simply discard audit rows after line 2,000?** Line order may differ from commit or key order, and buffering can make it an unreliable boundary. Rebuild or reconcile by verified committed business event IDs and preserve the original partial artifact.
- **What changes for SQLCODE -913?** It is not evidence that the current unit was rolled back. Check the attachment, reason code, application error path and actual unit-of-recovery outcome before retrying or acting on the checkpoint.

Related candidate accounts. [Capgemini mainframe interview account, India, January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/)

Technical references. [IBM Db2 for z/OS, lock contention, deadlock and timeout](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=locks-lock-contention-suspension-deadlock-timeout) · [IBM Db2 for z/OS, units of recovery and points of consistency](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=made-units-recovery-points-consistency) · [IBM z/OS, deferred step restart requirements](https://www.ibm.com/docs/en/zos/2.5.0?topic=restart-jcl-requirements-restrictions-deferred-step)

#### SUP-11 · Protect financial delivery when the acknowledgment is missing

Workshop scenario

In a mock extension to the course banking capstone, Module 17's clean proposal reconciles, and a separate production-style SEND job transfers a file. The transfer tool loses contact before it can record the receiver's acknowledgment. A time-based scheduler retry is queued. Explain how you prevent duplicate receipt and prove the final outcome.

**Detailed answer**

Separate the verified proposal, the transfer attempt and the receiver's business acceptance. Module 17 produces a proposal with evidence for review. This exercise adds a distinct downstream interface, whose effects must be checked independently. Keep the retry and dependent release held. Preserve the approved proposal, immutable outbound content, batch identifier, sender transfer ID, attempt timestamps, and the receiving protocol's acknowledgment definition. A lost acknowledgment can mean the file arrived and the response was lost.

Ask the authorized receiver to check the exact batch identifier and expected file identity, distinguish received, validated and posted states, and provide its processing evidence. If receipt or posting is confirmed, reconcile counts and totals and close the pending attempt without another transfer. If the receiver can prove nonreceipt, use the approved retry with the same delivery key and identical payload. If state is uncertain, preserve the hold and bring the business owner into the cutoff decision.

Audit the final disposition by batch and occurrence. For future runs, design a persistent publication journal and a receiver-side deduplication or confirmation contract. A Db2 commit or successful SEND process cannot by itself certify the other side's outcome.

**Follow-up questions**

- **What if the receiver finds the same batch ID with different bytes?** Treat it as an identity conflict. Retain both digests, trace the approval and version at each end, and choose correction or compensation with the receiver and business owner. Reusing the same key for a different payload breaks the deduplication contract.
- **What if the original Module 17 case returned RC 4 instead?** The held fixture accepted four of twelve records and retained eight rejects. Keep proposal, report, rejects and audit for review under the approved rule. A reconciled subset of accepted rows does not make the held proposal a clean candidate.

Technical references. [IBM Db2 for z/OS, units of recovery and points of consistency](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=made-units-recovery-points-consistency) · [IBM Workload Scheduler for z/OS, condition dependencies](https://www.ibm.com/docs/en/workload-automation/10.2.6?topic=dependencies-condition-zos) · [IBM z/OS, IEF142I](https://www.ibm.com/docs/en/zos/3.2.0?topic=messages-ief142i)

#### SUP-12 · Coordinate recovery across Db2, cataloged files and the scheduler

Workshop scenario

After a site incident, Db2 support can recover to 02:40. Storage has a verified GDG snapshot for 02:35. The scheduler journal says two dependent payment reports finished at 02:42, but external confirmations are incomplete. Put the service back into operation without inventing a consistent checkpoint.

**Detailed answer**

Keep publication and automatic retries isolated while the recovery team determines a consistent business boundary. Gather exact Db2 recovery position and committed event IDs, restored absolute GDG identities with their producing run manifests, scheduler occurrence history, and each receiver's newest confirmed processing. Normalize overlap to the business date, batch ID and event keys. An identical timestamp is not proof of consistency across systems, and the newest available copy in each store may form a mixed state.

Choose a common validated cutoff or explicitly bridge the gap with an authorized replay or compensation plan. For the interval with no matching file snapshot, prove which records can be reconstructed from the retained original and whether the database already contains their effects. Use consumer confirmations to determine which external reports need no action, validation, controlled resend or escalation. Rebuild in isolated outputs with the pinned source generations and load versions, and validate reconstruction before changing scheduler state.

Obtain sign-off from database, storage, application, scheduler and business owners for one ordered release plan. Reconcile counts and balances and record the actual recovery point, remaining exceptions, approved tolerances and ownership before bringing scheduled processing back.

**Follow-up questions**

- **Who decides whether the service can proceed with a missing downstream confirmation?** The incident and business owners decide on the documented exposure and permitted operating state, informed by the receiver and technical owners. Continued internal processing and publication can remain independently gated.
- **What would make the next exercise or live recovery easier?** A coordinated run manifest that records business date, file versions, database checkpoint or commit positions, outbound IDs and consumer acknowledgment status. Test restoring and replaying those artifacts together, including a repeat run and missing acknowledgment.

Technical references. [IBM Db2 for z/OS, Point-in-time recovery](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recover-point-in-time-recovery) · [IBM Db2 for z/OS, units of recovery and points of consistency](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=made-units-recovery-points-consistency) · [IBM Workload Scheduler for z/OS, condition dependencies](https://www.ibm.com/docs/en/workload-automation/10.2.6?topic=dependencies-condition-zos) · [IBM z/OS, deferred step restart requirements](https://www.ibm.com/docs/en/zos/2.5.0?topic=restart-jcl-requirements-restrictions-deferred-step) · [IBM z/OS, GDGBIAS in the MVS JCL Reference](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=450)

## Source register

### Public candidate accounts

- The September 2024 account lists passing information from JCL to COBOL and asks about parameter forms and GDGs. [Capgemini developer interview in Surat, candidate account](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-surat-city-september-1-2024-no-offer-positive-8a12f7d0/)
- The January 2025 account describes a sequential-file copy with trailing blanks removed, IEBGENER, isolating a particular job step, and SQLCODE -911. [Capgemini developer interview in India, candidate account](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/)
- See the Mainframe Developer entry published November 2, 2026. The candidate reports JCL conditions, procedures and generation data groups in the October Bengaluru interview. The account gives topic names. [LTM developer interview in Bengaluru, candidate account](https://www.glassdoor.com/Interview/LTM-Interview-Questions-E29954.htm)
- The February 2026 account describes situational file-compare JCL and COBOL/Db2 execution. The candidate describes the interview questions as aimed at 5–8 years of experience and provides no file layout or compare rule. [Capgemini engineer interview in Bengaluru, candidate account](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-engineer-bengaluru-karnataka-february-1-2026-declined-offer-negative-24e888ef/)
- See the January 23, 2025 Bengaluru Mainframe Developer entry, which reports the RESTART parameter and GDGs among the topics. [Tech Mahindra developer interviews, Bengaluru candidate account](https://www.glassdoor.co.in/Interview/Tech-Mahindra-Mainframe-Developer-Interview-Questions-EI_IE135932.0%2C13_KO14%2C33.htm)
- The September 2022 report mentions JCL SORT control statements and COBOL file handling. It gives topic names. [IBM senior developer interview in Bengaluru, candidate account](https://www.jointaro.com/interviews/companies/ibm/experiences/senior-mainframe-developer-bengaluru-september-1-2022-accepted-offer-positive-9d99a6b1/)
- Candidate describes a scenario-based interview and names GDG among its JCL topics. The specific generation rollover case is from the workshop. [Tech Mahindra senior mainframe engineer candidate report · Bengaluru Rural · April 2024](https://www.jointaro.com/interviews/companies/tech-mahindra/experiences/senior-mainframe-engineer-bangalore-rural-karnataka-april-1-2024-no-offer-positive-4478bf39/)
- First-person account describes scenario-based questioning about JCL and COBOL–Db2 interactions. The report does not specify a package cutover question. [Capgemini candidate report · India · March 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-march-1-2025-no-offer-negative-34485e13/)
- Candidate names JCL in the technical round and modernization and system design in the interview. The parallel batch test case is workshop-authored. [TJX senior mainframe engineer candidate report · Hyderabad · May 2026](https://www.jointaro.com/interviews/companies/the-tjx-companies/experiences/senior-mainframe-engineer-hyderabad-telangana-may-1-2026-accepted-offer-positive-5d28f904/)
- The candidate recalls an S0C7 question about describing an encounter from their own work. The workshop uses a new incident. [Tech Mahindra mainframe interview account, Chennai, June 2021](https://www.jointaro.com/interviews/companies/tech-mahindra/experiences/mainframe-engineer-chennai-tamil-nadu-june-1-2021-accepted-offer-positive-d1b7ea21/)
- A candidate entry for Mainframe Production Support recalls checking an empty data set with JCL. Its interview location and experience range are unlisted. [Cognizant production support topic on Glassdoor, May 2016](https://www.glassdoor.co.in/Interview/mainframe-production-support-interview-questions-SRCH_KO0%2C28.htm)
- A candidate recalls an E37 recovery question and discusses scenario-based abend questions in a mainframe application developer interview. [IBM mainframe interview account, Bengaluru, November 2016](https://www.jointaro.com/interviews/companies/ibm/experiences/applications-developer-mainframes-bengaluru-november-1-2016-accepted-offer-positive-2434e1a9/)

### Technical references

- External assignments and QSAM file definitions. [IBM Enterprise COBOL FILE-CONTROL examples](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=environment-example-file-control-entries)
- EXEC PARM and the halfword length preceding the parameter string. [IBM Enterprise COBOL guide to accessing JCL parameters](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=appendixes-accessing-jcl-parameters)
- IEBGENER input, output and control DDs for copying sequential records. [IBM IEBGENER sequential copy](https://www.ibm.com/docs/en/zos-basic-skills?topic=utilities-iebgener-utility-generate-copy-sequential-data-set)
- The status and disposition positions and temporary data set handling. [IBM JCL examples for temporary data sets](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=206)
- COND operand order and when a step executes or is bypassed. [IBM JCL summary of COND parameters](https://www.ibm.com/docs/en/zos/2.5.0?topic=parameter-summary-cond-parameters)
- When a matching normal completion code selects abnormal disposition processing. [IBM JCL ABDISPCC parameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=statement-abdispcc-parameter)
- Evaluating step-qualified expressions when a prior step did not execute. [IBM JCL relational-expression field](https://www.ibm.com/docs/en/zos/3.1.0?topic=description-relational-expression-field)
- FTOV, VLTRIM, the record descriptor word and the first data byte that remains on all-trim records. [IBM DFSORT OUTFIL reference](https://www.ibm.com/docs/en/zos/3.2.0?topic=statements-outfil-control)
- JCL symbol termination and preservation of literal periods in substituted expressions. [IBM JCL reference for symbolic delimiters](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=90)
- JOINKEYS paired and unpaired membership indicators and field arrangement. [IBM DFSORT REFORMAT statement](https://www.ibm.com/docs/en/zos/3.1.0?topic=files-reformat-statement)
- Job and step bias for creating and reading successive generations. [IBM JCL creating generation data sets and resolving relative references](https://www.ibm.com/docs/en/zos/2.5.0?topic=sets-creating-non-sms-managed-generation-data-set)
- Same-run generation references and restart examples under job and step bias. [IBM JCL examples for restarting with generation data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-restarting-job-generation-data)
- Recovering input identity, replacing unavailable passed data and checking step references. [IBM prerequisites for deferred step restart](https://www.ibm.com/docs/en/zos/2.5.0?topic=restart-jcl-requirements-restrictions-deferred-step)
- The effect of STEPLIB and JOBLIB on program fetch. [IBM program library search order](https://www.ibm.com/docs/en/zos/3.2.0?topic=batch-program-library-definition-search-order)
- The load module and bound DBRM timestamp mismatch and its remedies. [IBM Db2 for z/OS SQLCODE -818](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-818)
- TSO background connection and DSN RUN under the approved execution environment. [IBM Db2 for z/OS batch application program execution](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=db2-running-batch-application-programs)
- DFSORT positions 1 through 4 for the RDW and position 5 for the first VB payload byte. [IBM DFSORT considerations for variable and fixed records](https://www.ibm.com/docs/en/zos/3.2.0?topic=limitations-general-considerations)
- The processing order of selection, reformatting, sorting and OUTFIL. [IBM DFSORT record processing order](https://www.ibm.com/docs/en/zos/3.2.0?topic=works-dfsort-processing)
- Deadlock, timeout and current unit-of-work outcomes, which depend on attachment and SQLCODE. [IBM Db2 for z/OS lock contention and rollback](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=locks-lock-contention-suspension-deadlock-timeout)
- Explains DD keyword merging and explicit nullification. [IBM z/OS · Rules for modifying DD parameters](https://www.ibm.com/docs/en/zos/3.1.0?topic=statements-rules-modifying-output-jcl-dd-parameters)
- Documents where qualified DD overrides go and their ordering within a procedure call. [IBM z/OS · DD location and override order](https://www.ibm.com/docs/en/zos/3.2.0?topic=d-location-in-jcl-3)
- Distinguishes JCLLIB ordering from JOBLIB and STEPLIB program search. [IBM z/OS · How JCL locates a procedure or program](https://www.ibm.com/docs/en/zos-basic-skills?topic=jswdesd-jcl-exec-statements-how-zos-finds-program-procedure)
- Shows FTOV, VLTRIM, and how the four-byte RDW affects the maximum length. [IBM DFSORT · Converting FB to VB](https://www.ibm.com/docs/en/zos/3.2.0?topic=reports-converting-fb-vb)
- Defines deferred step and checkpoint restart and procedure-step qualification. [IBM z/OS · RESTART parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=parameters-restart-parameter)
- Describes checks for invalid zoned, packed and binary senders. [IBM Enterprise COBOL · NUMCHECK option](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=ecco-numcheck)
- Documents 0C7 as a data exception. [IBM z/OS · System completion codes 0C1 through 0CF](https://www.ibm.com/docs/en/zos/3.2.0?topic=codes-0cx)
- Documents which record layout each control statement sees before and after INREC and OUTREC. [IBM DFSORT · Using other statements with INREC](https://www.ibm.com/docs/en/zos/3.2.0?topic=fields-using-other-statements-inrec)
- Documents criteria, explicit RC4 handling, diagnostic messages and record count outputs. [IBM ICETOOL · COUNT operator](https://www.ibm.com/docs/en/zos/3.2.0?topic=icetool-count-operator)
- Documents job- and step-level predecessor conditions in one scheduler implementation. [IBM Workload Scheduler for z/OS · Condition dependencies](https://www.ibm.com/docs/en/workload-automation/10.2.6?topic=dependencies-condition-zos)
- Explains comparisons of logical sequential records and directs readers to ISPF SuperC for useful comparisons. [IBM z/OS · Comparing data sets at the record level](https://www.ibm.com/docs/en/zos/3.2.0?topic=utilities-iebcompr-compare-data-sets-program)
- Explains missing packages in a plan and includes collection, DBRM, consistency token and reason code in diagnosis. [IBM Db2 for z/OS · SQLCODE -805](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-805)
- Shows why the scheduler-visible return code can depend on how completion codes are selected. [IBM Workload Scheduler · Event writer completion codes](https://www.ibm.com/docs/en/workload-automation/10.2.7?topic=tj-controlling-how-event-writer-records-job-completion-codes-specific-jobs)
- Describes cross-job dependencies, monitoring, workload windows and SLA considerations. [IBM Redbooks · Batch workload dependencies and windows](https://www.redbooks.ibm.com/redbooks/pdfs/sg247779.pdf#page=31)
- Explains how TMP entry points differ in handling command return codes. [IBM z/OS · Batch TSO command execution](https://www.ibm.com/docs/en/zos/2.5.0?topic=program-writing-jcl-command-execution)
- Explains how application checkpoints, commit decisions and sequential-file repositioning interact in recovery. [IBM Redbooks · Db2 batch restart with sequential I/O](https://www.redbooks.ibm.com/redbooks/pdfs/sg247111.pdf#page=223)
- Explains the QSAM file attribute conflict reported by file status 39 at OPEN. [IBM Enterprise COBOL · Opening QSAM files](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=files-opening-qsam)
- Uses job identifiers and spool data to diagnose execution and step status. [IBM z/OS, System Display and Search Facility](https://www.ibm.com/docs/en/zos-basic-skills?topic=sdsf-what-is-system-display-search-facility)
- Explains where submitted and expanded JCL, system messages, allocation, disposition and execution evidence appear when available. [IBM z/OS, JES2 system data sets](https://www.ibm.com/docs/en/zos/3.1.0?topic=punches-jes2-system-data-sets)
- Defines the step completion message and the condition code it records. [IBM z/OS, IEF142I](https://www.ibm.com/docs/en/zos/3.2.0?topic=messages-ief142i)
- Defines the data exception and distinguishes multiple reasons under S0C4. [IBM z/OS, 0Cx completion codes](https://www.ibm.com/docs/en/zos/2.5.0?topic=codes-0cx)
- Describes diagnostic compiler checks for numeric data and addressing ranges. [IBM Enterprise COBOL, checking data and ranges](https://www.ibm.com/docs/en/SS6SG3_6.5/pdf/pgmvs.pdf#page=503)
- Describes subscript, index and reference-modification checks with SSRANGE. [IBM Enterprise COBOL, Checking for valid ranges](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=options-checking-valid-ranges)
- Defines E37 fields and the output extension and volume conditions. [IBM z/OS, IEC032I E37](https://www.ibm.com/docs/en/zos/3.2.0?topic=messages-iec032i)
- Provides B37 reason codes for output extension failures and identifies the failing DD. [IBM z/OS, IEC030I B37](https://www.ibm.com/docs/en/zos/3.2.0?topic=messages-iec030i)
- Distinguishes sort work and output data set failures, including B37, D37 and E37. [IBM DFSORT, common system abends related to storage](https://www.ibm.com/docs/en/zos/3.2.0?topic=errors-common-system-abends-related-storage)
- Documents the job lifetime of a true temporary data set and conversion of CATLG or KEEP to PASS for disk examples. [IBM z/OS, Temporary data sets](https://www.ibm.com/docs/en/zos/3.1.0?topic=set-temporary-data-sets)
- Explains job-based versus step-based resolution and the job-class default. [IBM z/OS, GDGBIAS in the MVS JCL Reference](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=450)
- Describes IEF287I reporting a duplicate catalog entry and the risk of a consumer selecting the previously cataloged copy. [IBM z/OS storage management, NOT CATLGD 2](https://www.ibm.com/docs/en/tivoli-aam/3.3.0?topic=keywords-process-not-catlgd-2-errors-notcat2)
- Documents data set status, sharing and normal versus abnormal disposition. [IBM z/OS, DISP parameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=statement-disp-parameter)
- Describes IEF861I and the IEF863I message identifying an unavailable data set during initiation. [IBM z/OS MVS System Messages, data set wait messages](https://publibz.boulder.ibm.com/epubs/pdf/iea2m800.pdf#page=179)
- Explains the commit boundaries of a unit of recovery and the consistency invariant for a bank transfer. [IBM Db2 for z/OS, units of recovery and points of consistency](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=made-units-recovery-points-consistency)
- Documents database point-in-time recovery. Restoring related files and scheduler state requires separately coordinated evidence. [IBM Db2 for z/OS, Point-in-time recovery](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recover-point-in-time-recovery)
