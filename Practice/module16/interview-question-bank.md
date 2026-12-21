# Module 16: COBOL Interview Workshop

Developer · Maintenance · Production support | 2–12 years

108 main questions, 216 follow-ups. Questions and answers are original workshop writing. A reported-topic label means a public report mentions the topic; it does not certify that the detailed scenario or wording was asked. Anonymous reports are unverified, and the experience bands are this workshop’s suggested practice levels.

## How to practise

Answer aloud before reading. State assumptions, explain the mechanism, then investigation or design steps, correctness checks and the business outcome. Use your own real examples; identify lab work honestly. For 9–12 years, add interface impact, recovery, ownership and trade-offs.

## Shared foundation

### C01: Explain your actual contribution

2–4 years | Project explanation | scenario | reported-topic

Walk me through one COBOL application you worked on. What did you personally build, change or support?

**Answer approach**

Start with the business purpose, the input and output contracts, and where the program runs. Describe one flow from the incoming record through validation and processing to the database, file or report. Identify the COBOL, JCL and data resources you actually used.

Separate your own work from the team's work. Give one concrete decision, the evidence used to validate it and the result. If you have only course experience, describe the banking capstone as a training project and explain its limits. Do not invent production incidents or claim tools you cannot explain.

**Follow-ups**

- Which paragraph or interface did you change, and why?
- What would you inspect if tomorrow's output differed?

**Common mistake:** Listing technologies without explaining a business flow or personal contribution.

Topic evidence: [Tech Mahindra mainframe developer candidate reports · India](https://www.glassdoor.co.in/Interview/Tech-Mahindra-Mainframe-Developer-Interview-Questions-EI_IE135932.0%2C13_KO14%2C33.htm).

### C02: Calculate storage, then explain the bytes

2–4 years | Numeric storage | concept | practice

On IBM Enterprise COBOL, how much storage do PIC S9(7)V99 COMP-3 and PIC S9(7)V99 COMP require? What does V store?

**Answer approach**

There are nine decimal digits. Packed decimal needs five bytes: nine digit nibbles and a sign nibble. V identifies an implied decimal position; it does not occupy a stored byte. A COMP/BINARY item with nine digits uses four bytes on IBM Enterprise COBOL.

The same mathematical value has different physical encodings in DISPLAY, binary and packed decimal. State the compiler and target before answering a byte-size question. Also distinguish physical binary capacity from the picture and the effect of TRUNC; changing USAGE in an external record changes its byte contract.

**Follow-ups**

- What happens to a file layout if COMP-3 is replaced with DISPLAY?
- Why is a hex dump more useful than DISPLAY for a damaged packed field?

**Common mistake:** Counting V or S as an extra COMP-3 byte, or treating binary storage sizes as universal across compilers.

Technical reading: [IBM Enterprise COBOL 6.4 · numeric storage formats](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=arithmetic-formats-numeric-data).

### C03: An overlay is not a conversion

2–4 years | REDEFINES | scenario | practice

A text field is redefined as packed decimal. A teammate says REDEFINES converts its contents. How do you respond?

**Answer approach**

REDEFINES supplies another description of shared storage. It does not convert ASCII or EBCDIC text digits into packed decimal and does not allocate an independent copy. The current bytes must already satisfy the selected interpretation before arithmetic is safe.

Use the record discriminator and documented layout to select a valid view. If the requirement is conversion, validate the original text, then use a suitable numeric conversion into separate storage. Keep the raw record for diagnostics. Test wrong record types and invalid bytes rather than relying on a successful run with one well-formed record.

**Follow-ups**

- Can changing the redefining field change the original view?
- How would you validate a file with several record types?

**Common mistake:** Assuming an overlay both validates and converts external data.

Technical reading: [IBM Enterprise COBOL · REDEFINES clause](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=entry-redefines-clause).

### C04: Two 88-level names share one flag

2–4 years | Condition names | code | practice

After SET ACCOUNT-ACTIVE TO TRUE, which value changes? Can you always write SET ACCOUNT-ACTIVE TO FALSE?

```cobol
01 ACCOUNT-STATE PIC X VALUE 'N'.
   88 ACCOUNT-ACTIVE VALUE 'Y'.
   88 ACCOUNT-INACTIVE VALUE 'N'.
```

**Answer approach**

The underlying ACCOUNT-STATE receives Y. The 88-level names describe conditions on that storage; they do not each allocate a Boolean field. ACCOUNT-ACTIVE is true and ACCOUNT-INACTIVE is false for that value.

With this declaration, set ACCOUNT-INACTIVE to true or move the agreed inactive value to ACCOUNT-STATE. SET ... TO FALSE needs a corresponding false-value declaration supported by the target syntax; no such declaration appears here. Also consider invalid values such as X: both named conditions can be false, which should not silently mean a valid inactive account.

**Follow-ups**

- What if two 88-level ranges overlap?
- How do you reject an unknown status value?

**Common mistake:** Treating separate condition names as separate stored flags or assuming every false condition has the same underlying value.

Technical reading: [IBM Enterprise COBOL 6.4 · condition-name VALUE format](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=vc-format-2).

### C05: Default values versus initial values

2–4 years | INITIALIZE | code | practice

A developer expects plain INITIALIZE WS-REC to restore the VALUE clauses below. Is that expectation correct?

```cobol
01 WS-REC.
   05 WS-TYPE PIC X VALUE 'D'.
   05 WS-COUNT PIC 9(3) VALUE 123.
   05 FILLER PIC X VALUE '|'.
...
INITIALIZE WS-REC
```

**Answer approach**

Plain INITIALIZE uses category defaults for eligible receiving elementary items. In this example WS-TYPE becomes a space and WS-COUNT becomes numeric zero; it does not restore D and 123 merely because VALUE clauses exist. The unnamed FILLER is excluded by the plain form.

Use explicit assignments or the applicable INITIALIZE VALUE and FILLER phrases when those semantics are intended, checking the compiler version and syntax. Resetting a structure should follow its record contract. Add a test that starts from dirty storage so an already-correct initial record cannot hide a missing reset.

**Follow-ups**

- Why can a reused output record retain yesterday's flag?
- How would you preserve a required record-type literal while clearing amounts?

**Common mistake:** Saying INITIALIZE always restores every VALUE clause and every byte.

Technical reading: [IBM Enterprise COBOL · INITIALIZE statement](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=statements-initialize-statement).

### C06: An empty input still reaches the loop body

2–4 years | PERFORM | code | practice

EOF is already true. Compare PERFORM WITH TEST BEFORE UNTIL EOF with the TEST AFTER form. Which is suitable for a loop that must not process an absent record?

**Answer approach**

TEST BEFORE checks the condition before entering and executes zero times when EOF is already true. TEST AFTER executes the body once before testing. The default UNTIL behavior is TEST BEFORE when neither phrase is specified.

For file processing, connect that fact to the read contract: process a record only after a successful read and distinguish EOF from another read failure. A priming read plus a TEST BEFORE loop is one valid structure; an inline READ with explicit success handling is another. Test empty, one-record and error cases, not only a large input.

**Follow-ups**

- Where is the next READ in your loop?
- What prevents an infinite loop when a read fails without EOF?

**Common mistake:** Explaining loop syntax without showing how a valid record becomes available.

Technical reading: [IBM Enterprise COBOL 6.4 · coding a loop](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=actions-coding-loop).

### C07: Numeric picture, invalid contents

5–8 years | Data validation | scenario | practice

A file field is declared PIC 9(6), yet arithmetic abends. Why did its declaration not prevent bad data?

**Answer approach**

The declaration describes the expected representation; it does not certify every byte arriving from a file, a caller or an overlay. Inspect the failing operation, field boundaries, raw bytes and the producer's layout. A successful READ proves retrieval, not numeric validity.

Validate against the actual transport contract before conversion or arithmetic. A six-character unsigned digit field can be checked in raw character storage; signed and packed fields need appropriate representation-aware checks. Preserve rejection evidence, distinguish invalid input from an overwrite, and reproduce the bad record. Do not cure an unexplained amount by moving zero to it.

**Follow-ups**

- Which diagnostic build options could help reproduce the fault?
- Could an earlier table overwrite be the real cause?

**Common mistake:** Believing PIC 9 guarantees valid runtime contents or converting data before preserving the offending bytes.

Technical reading: [IBM Enterprise COBOL · checking incompatible numeric data](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=arithmetic-checking-incompatible-data-numeric-class-test).

### C08: Group compatibility hides elementary incompatibility

5–8 years | Group MOVE | code | practice

Two groups are both twenty bytes long, but one has DISPLAY amounts and the other COMP-3 amounts. Is a group MOVE a safe data conversion?

**Answer approach**

An ordinary alphanumeric group MOVE treats the group as character data and does not perform elementary numeric representation conversions. Equal total length says nothing about compatible field boundaries or numeric encodings. The receiving packed field can therefore contain invalid bytes even though the statement completes.

Map and convert corresponding business fields deliberately, or use an agreed identical byte layout when a byte copy is intended. Check signs, scale and truncation in the converted values. Test with distinct sentinel values in neighboring fields so a shifted offset cannot accidentally look like a plausible number.

**Follow-ups**

- How does MOVE CORRESPONDING differ?
- What test would expose a one-byte shift?

**Common mistake:** Using equal record length as proof that two schemas are compatible.

Technical reading: [IBM Enterprise COBOL 6.4 · classes and categories of group items](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=relationships-classes-categories-group-items).

### C09: A period changes the execution path

5–8 years | Control flow | scenario | practice

A small edit adds a period inside nested IF statements. Code outside the intended branch starts running. How do you analyse the change?

**Answer approach**

A separator period ends the sentence and closes the scopes of previously unclosed statements. Indentation does not define COBOL scope. Compare the actual compiler-parsed statements with the old version and identify which conditions stopped protecting the affected operations.

Use explicit END-IF and other scope terminators to make the intended boundary visible, then run cases for every relevant combination of conditions. If NEXT SENTENCE is involved, trace the next separator period; it is not interchangeable with a no-op CONTINUE. A cosmetic-looking punctuation change deserves behavioral regression evidence.

**Follow-ups**

- Which paths must your regression cases cover?
- Would replacing NEXT SENTENCE with CONTINUE preserve behavior here?

**Common mistake:** Reading indentation as syntax or making a global replacement without tracing the control flow.

Technical reading: [IBM Enterprise COBOL · scope terminators](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=division-scope-terminators); [IBM Enterprise COBOL 6.4 · transferring control](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=statement-transferring-control).

### C10: SEARCH ALL misses an existing customer

5–8 years | Table search | scenario | practice

The table declares ASCENDING KEY, but it was loaded in arrival order. SEARCH ALL sometimes returns AT END for a customer you can see. Explain the defect.

**Answer approach**

Declaring the key documents the required ordering; it does not sort incoming rows. Binary search requires the populated table to be ordered according to the declared keys. Validate or create that order before SEARCH ALL, and ensure the active occurrence count and comparison key are correct.

Decide how duplicate keys should behave and test first, last, absent and repeated keys. If the business needs an entire equal-key group, finding an arbitrary matching occurrence is insufficient. Use a suitable bounded group scan or another design. Do not diagnose this solely as a compiler or index initialization problem.

**Follow-ups**

- How would you prove the table is ordered at load time?
- Would serial SEARCH require sorted input?

**Common mistake:** Claiming ASCENDING KEY sorts the table automatically.

Technical reading: [IBM Enterprise COBOL 6.4 · binary search prerequisites](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=table-doing-binary-search-search-all).

### C11: Three different things called status

5–8 years | Status contracts | scenario | practice

A program sees FILE STATUS 23, a lookup outcome of NOT-FOUND and a process return code 4. Are these interchangeable?

**Answer approach**

They belong to different interfaces. Interpret FILE STATUS in the context of the exact file operation and organization; interpret NOT-FOUND according to the service contract; interpret return code 4 according to the application's batch policy. Preserve the underlying technical evidence while mapping it to an explicit application outcome.

A missing optional account may be a business exception while a missing required master is fatal. Define precedence if several conditions occur, and ensure cleanup does not replace the most serious result. In an interview, ask what the program's documented code policy is rather than assuming every shop uses identical values.

**Follow-ups**

- Who decides whether a downstream job may continue?
- How do you retain a severe error if CLOSE also fails?

**Common mistake:** Treating every nonzero status as the same error or assuming code 4 universally permits continuation.

### C12: Explain a difficult defect without guessing

5–8 years | Defect explanation | scenario | reported-topic

Tell me about a difficult COBOL problem and how you established its cause. What did you rule out?

**Answer approach**

Choose an example you actually understand. Explain the symptom, business impact, expected behavior and the first evidence that narrowed the search. Walk through a hypothesis and the specific dump, listing, record, query result or comparison that supported or disproved it.

Separate recovery from the permanent fix. Describe the regression case, the change review and how you verified the outcome. If you have no production example, a reproduced training defect is acceptable when labelled honestly. The interviewer should be able to distinguish what you observed from what you initially suspected.

**Follow-ups**

- What evidence would have disproved your conclusion?
- Which preventive change stopped recurrence?

**Common mistake:** Telling a confident incident story without a causal chain or evidence.

Topic evidence: [IBM India interview question report · former project lead, Kolkata](https://www.indeed.com/cmp/IBM-India%28p%29ltd/faq/what-questions-did-they-ask-during-your-interview-at-ibm-india-p-ltd?quid=1gieuv6sohbiv800).

### C13: The new compiler exposes an old defect

9–12 years | Compiler migration | scenario | practice

The old build appears correct, but a compiler migration changes results on a small set of records. How do you lead the investigation?

**Answer approach**

Freeze comparable source, expanded copybooks, options, dependencies and input bytes. Establish whether the difference comes from undefined or invalid data, a parameter mismatch, bounds misuse, documented option semantics, or a reproducible compiler issue. A historical output is a baseline, not automatic proof of correct business behavior.

Use a controlled diagnostic build with relevant NUMCHECK, SSRANGE, PARMCHECK and initialization diagnostics supported by that release. Keep business reconciliation, edge cases and performance comparisons separate. Agree any intentional corrections with the business, then verify the final production-option build and retain a reproducible rollback and deployment record.

**Follow-ups**

- How would you handle a baseline that contains a known wrong calculation?
- What evidence belongs in a compiler defect report?

**Common mistake:** Changing compiler options until a symptom disappears without establishing why.

Technical reading: [IBM Enterprise COBOL 6.4 · migration regression and invalid-data diagnostics](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=tasks-cobol-application-developer).

### C14: What SSRANGE does and does not prove

9–12 years | Bounds diagnostics | scenario | practice

A diagnostic run has no SSRANGE failures. Does that establish that every table lookup uses the correct business occurrence?

**Answer approach**

No. SSRANGE detects specified out-of-range storage references; it cannot prove that an in-range occurrence is the intended customer. IBM's checks use the effective address against the associated storage region rather than independently certifying every index or subscript as a business-valid value.

Validate loaded counts, search order, key agreement and every relevant dimension. An in-bounds access can still retrieve an unpopulated row or another customer's row. Add semantic assertions and targeted boundary tests alongside runtime diagnostics, and avoid presenting a clean diagnostic run as proof of complete correctness.

**Follow-ups**

- What if the occurrence is within maximum capacity but beyond the loaded count?
- Which test could expose two dimensions being swapped?

**Common mistake:** Claiming a runtime bounds option validates all table semantics.

Technical reading: [IBM Enterprise COBOL 6.4 · SSRANGE](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=options-ssrange).

### C15: Own the system boundary

9–12 years | Ownership and interfaces | scenario | practice

You inherit a settlement application with COBOL, JCL, Db2 and flat-file exports. What must you understand before approving its first change?

**Answer approach**

Map the business transaction, producing and consuming systems, deployed program/package versions, record and schema contracts, scheduler dependencies and the durable commit boundaries. Identify who owns rejected data, restarts and downstream release. Use current execution evidence and stakeholder confirmation to check documentation against reality.

Then make the proposed change concrete: affected interfaces, compatibility requirements, regression data, reconciliation, rollout sequence and a recovery plan that accounts for already-written data. Delegate domain review where needed and record unresolved assumptions. Seniority means making uncertainty visible and controlled, not claiming to know every subsystem immediately.

**Follow-ups**

- Which dependency would you investigate first if the documentation is stale?
- Who signs off a changed reconciliation rule?

**Common mistake:** Approving a source-only change without considering data and downstream contracts.

### C16: A green return code, a wrong ledger

9–12 years | Evidence and testing | scenario | practice

All steps return zero, but the closing balance is wrong. What evidence would convince you the corrected batch is safe?

**Answer approach**

A completion code reports the program's declared outcome, not an independent audit of the business result. Trace the control totals and transaction population: records read, accepted, rejected, duplicated and omitted, plus opening balances, legitimate movements and closing balances. Check cut-off time and the exact input versions before comparing totals.

Reproduce the discrepancy and use an independent expected result rather than reusing the faulty algorithm as the oracle. Reconcile by account and currency where required, including rejected and partial transactions. A valid fix needs an explained difference, tested edge cases and the evidence required by the business owner before downstream release.

**Follow-ups**

- Can the grand total match while two customer balances are wrong?
- How would you test that rejected transfers change neither account?

**Common mistake:** Equating zero return code or a matching grand total with complete correctness.

### C17: RENT is not a fresh-state policy

9–12 years | State and reentrancy | scenario | practice

A shared subprogram is compiled RENT. A reviewer concludes that repeated calls can never leak business state. What else must be examined?

**Answer approach**

RENT generates reentrant program code; it does not define the intended business lifecycle of every data item or make every external resource safe for arbitrary concurrent use. Inspect WORKING-STORAGE state, initialization, caller-owned parameters, shared or EXTERNAL data, files and the actual runtime/task model.

Specify which state persists and which must be reset on each invocation. LOCAL-STORAGE provides invocation-local storage where appropriate, but choosing it is not a substitute for a complete interface contract. Test repeated calls, error-then-success sequences and the supported concurrency model. Do not infer thread safety merely from the compiler option.

**Follow-ups**

- What should remain stable between calls to a pricing service?
- How would you test that a previous failure does not contaminate a new request?

**Common mistake:** Treating reentrant code, state reset and thread safety as interchangeable promises.

Technical reading: [IBM Enterprise COBOL 6.4 · program residence and storage considerations](https://www.ibm.com/docs/en/SS6SG3_6.4.0/pdf/perfguide.pdf#page=41).

### C18: Answer honestly when the environment is unfamiliar

9–12 years | Technical leadership | scenario | practice

The panel asks how you recovered a CICS or IMS failure, but your experience is COBOL batch. How do you answer without bluffing?

**Answer approach**

State the experience boundary plainly, then explain the relevant principles you do understand: identify the failed operation, preserve status and evidence, establish the unit of work and avoid repeating committed work. Ask which transaction manager, data resources and recovery contract apply before proposing specific commands.

Use an actual batch example to demonstrate investigation and decision-making, and distinguish any lab knowledge from production ownership. For a senior role, identify which specialist or runbook you would involve and what information you would bring. A precise bounded answer gives the panel more useful evidence than a fabricated recovery story.

**Follow-ups**

- Which questions would you ask the transaction specialist?
- What would you learn first before taking on-call ownership?

**Common mistake:** Inventing production experience or transferring batch restart commands into another runtime without checking its semantics.

## Developer

### D01: Change numeric storage without breaking the file

2–4 years | Data representation | scenario | reported-topic

A nine-digit DISPLAY amount becomes S9(7)V99 COMP-3. Why do downstream fields shift, and how would you release it?

**Answer approach**

The old unsigned DISPLAY amount occupies nine bytes; S9(7)V99 COMP-3 has nine digits plus a sign nibble and occupies five bytes on Enterprise COBOL for z/OS. V does not add a stored decimal-point byte. Replacing the field changes subsequent offsets unless the external layout deliberately preserves its size.

Identify every producer and consumer and decide whether the external record really needs to change. A safer enhancement may retain the original exchange layout and convert internally. If a new layout is required, version it and coordinate compatible builds and data conversion. Test raw record lengths, field boundaries, positive and negative values, and old consumers rather than relying on readable DISPLAY output.

**Follow-ups**

- Would adding FILLER alone make old readers understand the packed value?
- How would you prove a historical file still matches its original layout?

**Common mistake:** Changing a storage clause in a shared file layout without checking offsets and every consumer.

Topic evidence: [Capgemini candidate report - Surat, 1 September 2024](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-surat-city-september-1-2024-no-offer-positive-8a12f7d0/).

Technical reading: [IBM - numeric storage formats](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=arithmetic-formats-numeric-data).

### D02: Process zero through N table entries

2–4 years | Control flow | code | reported-topic

Write a PERFORM loop for a table with a valid count from zero to its capacity; explain TEST AFTER.

**Answer approach**

Validate the count against the table capacity before referencing any occurrence. An inline PERFORM VARYING index FROM 1 BY 1 UNTIL index > count uses TEST BEFORE by default and therefore processes no elements when count is zero. Keep the operation inside explicit scope terminators.

TEST AFTER executes the body at least once, so it is unsuitable for this zero-entry case without a separate guard. Test counts zero, one, the maximum, and an invalid value above the maximum. Explain what the loop variable contains on exit and avoid relying on an equality-only exit if the increment can skip that value.

**Follow-ups**

- What happens if the table count is uninitialized?
- How would nested VARYING loops change the bounds checks?

**Common mistake:** Using TEST AFTER and accessing occurrence one even when no entries exist.

Topic evidence: [Capgemini candidate report - Surat, 1 September 2024](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-surat-city-september-1-2024-no-offer-positive-8a12f7d0/).

Technical reading: [IBM - PERFORM VARYING](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=statement-perform-varying-phrase).

### D03: Prevent processing the last record twice

2–4 years | File handling | scenario | practice

Your sequential-file program produces the last customer twice. Show how you would inspect the READ loop and file status handling.

**Answer approach**

Trace one successful READ and the following end-of-file READ. The record area must only be processed after an operation that actually delivered a valid record; a failed READ does not create a new business record. A priming-read loop or a read-and-process loop can work if this rule is explicit.

Check OPEN before starting and distinguish normal end-of-file status from other READ failures. Preserve the actual operation and status in diagnostics instead of treating every nonzero value as EOF. Reproduce with empty, one-record, and two-record files, then add a deliberately failing read path to prove that stale data is never posted.

**Follow-ups**

- Would the same loop work with a keyed random READ?
- What would you do if CLOSE reports a failure?

**Common mistake:** Processing unconditionally after READ, or using the previous successful record after EOF.

Technical reading: [IBM - using file status keys](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-using-file-status-keys).

### D04: Diagnose intermittent SEARCH ALL misses

2–4 years | Tables and searching | scenario | reported-topic

SEARCH finds an account that SEARCH ALL misses after loading a table. Which ordering and key contracts would you check?

**Answer approach**

First establish the actual populated count and whether the table is ordered on exactly the declared search keys. SEARCH can inspect entries serially, while SEARCH ALL relies on the required ascending or descending ordering. Defining an ASCENDING KEY does not sort input, and an unsorted tail can make binary-search results unreliable.

Compare argument and key descriptions, the leading keys in a compound search, and the duplicate-key policy. Search only valid occurrences using the supported table definition. If duplicates exist, a single hit does not identify all matches or guarantee the first. Reproduce missing, first and last keys, empty input, duplicate groups, and intentionally disordered input before calling it a compiler problem.

**Follow-ups**

- What would you do if all duplicate-key rows must be returned?
- How does the key comparison change for alphanumeric keys of different lengths?

**Common mistake:** Claiming that declaring ASCENDING KEY automatically sorts the table.

Topic evidence: [Wells Fargo candidate report - Hyderabad, 3 February 2019](https://www.jointaro.com/interviews/companies/wells-fargo/experiences/mainframe-developer-hyderabad-telangana-february-3-2019-no-offer-positive-571d11b8/).

Technical reading: [IBM - binary table search](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=table-doing-binary-search-search-all).

### D05: Reconcile amounts that differ by one paisa

2–4 years | Arithmetic and precision | scenario | practice

Two implementations produce different tax totals although both use COMP-3. How would you establish the correct calculation?

**Answer approach**

Start with the business rule: round each line or the final total, at which decimal place, and with which policy. Packed storage alone cannot answer those questions. Retain enough intermediate scale and sufficient integral capacity, then round at the specified receiver boundary.

Use an independent expected result for positive, negative, half-cent, zero, and maximum inputs. Explain the difference between loss of fractional digits and integral overflow. Use ON SIZE ERROR where the arithmetic contract requires it, with the target runtime configuration verified; it is not a substitute for validating incoming numeric bytes. Never silently replace an overflowed financial result with zero.

**Follow-ups**

- Can a ROUNDED result itself overflow its receiver?
- How would you compare a COBOL calculation with an integer-paise oracle?

**Common mistake:** Assuming COMP-3 automatically gives the required business rounding policy.

Technical reading: [IBM - SIZE ERROR phrases](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=operations-size-error-phrases).

### D06: Mask a variable-length identifier

2–4 years | Strings and validation | code | practice

A report must retain the first four and last four characters of a customer identifier and mask the middle. Handle short and malformed values.

**Answer approach**

Clarify the input contract and how the actual identifier length is supplied; the declared PIC X size includes padding. Validate that the usable length is inside the buffer. For a length above eight, copy to an output buffer and replace the middle slice, beginning at position five, with mask characters for length minus eight.

Define an explicit rule for lengths eight or less, such as full masking or rejecting the record. Do not evaluate a zero or negative substring length. Test lengths zero, one, eight, nine, and the maximum, as well as embedded spaces. Keep unmasked input out of ordinary diagnostic messages.

**Follow-ups**

- Would the same positions mean bytes for UTF-8 data items?
- How would you preserve the input buffer for rejection evidence?

**Common mistake:** Using LENGTH OF a padded field as if it were always the business identifier length.

Technical reading: [IBM - reference modification](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=reference-modification).

### D07: Stop a helper changing its input request

2–4 years | Subprogram interfaces | scenario | reported-topic

Program A calls B with a request and a response. B accidentally changes the request. Explain the interface and a suitable return path.

**Answer approach**

Specify the request and response layouts, order, sizes, usage, and passing modes in a shared contract. BY REFERENCE exposes the caller's storage, so B can change A's argument. BY CONTENT gives B a copy of that argument; use it for an input request when its cost and supported interface are appropriate, while returning the response through a separately documented parameter.

The callee defines the matching items in LINKAGE and names them in PROCEDURE DIVISION USING. Data names need not be identical, but physical descriptions must agree. Return to the caller with GOBACK in the ordinary COBOL subprogram design, rather than terminating the run unit.

**Follow-ups**

- What happens if the callee describes a longer response than A allocated?
- When would BY VALUE be required by an external ABI?

**Common mistake:** Assuming similarly named data items make caller and callee layouts compatible.

Topic evidence: [Wells Fargo candidate report - Hyderabad, 3 February 2019](https://www.jointaro.com/interviews/companies/wells-fargo/experiences/mainframe-developer-hyderabad-telangana-february-3-2019-no-offer-positive-571d11b8/).

Technical reading: [IBM - passing data between programs](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=data-passing); [IBM - describing called-program parameters](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=data-describing-parameters-in-called-program).

### D08: Pass a business date from JCL

2–4 years | JCL and program entry | scenario | reported-topic

Pass an eight-digit business date using JCL PARM and explain how the COBOL entry point validates it.

**Answer approach**

For conventional z/OS PARM entry, account for the binary halfword length prefix before the character data in the LINKAGE description and receive the group through PROCEDURE DIVISION USING. Validate the supplied length before reading the date characters, then validate both their digits and calendar meaning.

Keep this distinct from SYSIN records, environment variables, and parameters to a called subprogram. State the configured maximum accepted length and reject longer data rather than silently truncating it. Test missing, blank, short, long, nonnumeric, and impossible dates. The program should report its effective business date so a rerun cannot accidentally use today's date.

**Follow-ups**

- How would CEE3PR2 change the entry interface?
- Why should a restart normally reuse the original business date?

**Common mistake:** Defining only PIC X(8) and overlooking the conventional length prefix.

Topic evidence: [Capgemini candidate report - Surat, 1 September 2024](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-surat-city-september-1-2024-no-offer-positive-8a12f7d0/).

Technical reading: [IBM - accessing JCL parameters](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=appendixes-accessing-jcl-parameters).

### D09: Handle nullable account data safely

2–4 years | Db2 host variables | scenario | practice

A SELECT into a COBOL field fails only for certain customers with SQLCODE -305. What would you change and test?

**Answer approach**

Identify the selected expression and the output host-variable position from the diagnostic details. A nullable value can be returned from the column or from an expression, including an aggregate over an empty qualifying set. Supply a compatible indicator variable and handle its result before consuming the host field.

Distinguish NULL from spaces, zero, and no matching row. Check the SQL outcome first; a not-found or failed statement does not authorize reuse of the previous customer's host value. Test a non-null value, a null value, no row, and any defined truncation path. Only apply a default when the business contract explicitly specifies one.

**Follow-ups**

- What would COALESCE change in the business meaning?
- Can a LEFT JOIN introduce a null even for a NOT NULL base column?

**Common mistake:** Replacing NULL with zero merely to avoid an SQL error.

Technical reading: [IBM - Db2 for z/OS SQLCODE -305](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=codes-305).

### D10: Explain why a copybook edit did not change production

2–4 years | Copybooks and builds | scenario | reported-topic

A copybook changed, but the deployed program behaves as before. Explain what must be rebuilt and inspected.

**Answer approach**

COPY includes source during compilation; it is not a runtime fetch of the current library member. Locate the actual copybook selected by the build's library concatenation and inspect the expanded compiler listing. A shadowed member or an unchanged executable can explain the result.

Identify all dependent callers, callees, files, and generated artifacts when the layout changes. Rebuild and deploy the compatible set through the project's controlled process, then prove which executable version ran. Test against representative old and new data contracts. A successful compile of one consumer does not establish that every other consumer was rebuilt or that historical records now have the new layout.

**Follow-ups**

- How would you detect two different copybooks with the same member name?
- What does COPY REPLACING change, and when is it applied?

**Common mistake:** Expecting an existing executable to pick up a source copybook edit at execution time.

Topic evidence: [Capgemini candidate report - Surat, 1 September 2024](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-surat-city-september-1-2024-no-offer-positive-8a12f7d0/).

Technical reading: [IBM - COPY source inclusion](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=coding-eliminating-repetitive).

### D11: Find matching business keys in two large files

5–8 years | File matching | code | reported-topic

Two files cannot fit in memory. Produce common customer keys in COBOL, then explain how duplicate keys alter the design.

**Answer approach**

Clarify whether the requirement is distinct intersecting keys, one output per matching input row, or every matching pair. Sort both inputs by the same normalized key contract if their ordering is not guaranteed. Use a two-stream comparison: advance the lower key and handle an equal-key group according to the chosen multiplicity rule.

For a many-to-many join, preserve one matching group while enumerating the other, or choose an external join strategy that supports the required group sizes. Reconcile unmatched and matched counts independently. Test empty inputs, disjoint ranges, duplicate groups, unmatched tails, and a group large enough to invalidate an all-in-memory assumption.

**Follow-ups**

- Why can advancing both files once on equality lose matches?
- How would you prove that keys are ordered consistently across encodings?

**Common mistake:** Implementing a one-to-one match without first defining duplicate multiplicity.

Topic evidence: [Wells Fargo candidate report - Hyderabad, 3 February 2019](https://www.jointaro.com/interviews/companies/wells-fargo/experiences/mainframe-developer-hyderabad-telangana-february-3-2019-no-offer-positive-571d11b8/).

Technical reading: [IBM - SORT statement](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=statements-sort-statement).

### D12: Aggregate unsorted transactions without losing evidence

5–8 years | Control breaks and duplicates | scenario | practice

An input has repeated customer keys and individual transaction IDs. Produce customer totals while detecting repeated transaction IDs anywhere in the file.

**Answer approach**

Separate two identities: customer grouping controls the total, while transaction identity controls whether a row is eligible to contribute. Adjacent duplicate detection on customer-sorted data cannot reliably find a transaction ID repeated under another customer or in a distant group.

Validate raw layouts, detect duplicate transaction groups using a global ID-oriented stage or a bounded persistent index, and apply the documented reject policy. Then sort accepted rows by customer and perform group accumulation with a final-group flush at EOF. Reconcile read, accepted, rejected, and output totals. Include duplicate IDs with conflicting amounts, zero accepted records, and the last group in tests.

**Follow-ups**

- Would you keep the first duplicate or reject the whole duplicate group?
- How would the design change for duplicates across different runs?

**Common mistake:** Calling every repeated customer key a duplicate transaction.

Technical reading: [IBM - SORT statement](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=statements-sort-statement).

### D13: Read several variable record types correctly

5–8 years | Record layouts | scenario | practice

A vendor adds a longer detail record to an existing variable-record feed. What must the COBOL reader validate before using the extra fields?

**Answer approach**

Treat the record type, version, and actual logical length as a joint contract. Match the FD's permitted length range and the data-set attributes, obtain the delivered record length through the supported interface, and check each type-specific minimum before referencing its fields. A larger receiving buffer does not validate the bytes it contains.

Preserve the raw record when a layout or numeric check fails. Define whether unknown versions are rejected or routed elsewhere, and check both old and new records in the same run if that is supported. Test the shortest legal record, the new maximum, truncated records, and an oversized record, including the expected file-status path.

**Follow-ups**

- Which length includes the RDW, and which length belongs in the COBOL layout?
- Can REDEFINES determine which layout the vendor actually sent?

**Common mistake:** Inferring the input version from whatever bytes happen to remain in a reused buffer.

Technical reading: [IBM - variable records and FD entries](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-file-section-entries).

### D14: Explain a call that still uses old code

5–8 years | Call binding and deployment | scenario | reported-topic

A helper was replaced in a load library, but the application still uses old behavior. How do you establish whether the call is static or dynamic?

**Answer approach**

Do not infer binding only from a quoted program name. Examine the CALL form, the Enterprise COBOL compiler options, and the link/binder map. A literal call under the relevant DYNAM configuration can be dynamic; a statically bound implementation can be part of the caller's executable.

Trace the library search path and the exact deployed program object. Also account for a loaded dynamic program that remains in use within a run unit rather than assuming replacement on disk forces an immediate reload. Use a controlled version marker in testing. Choose binding from deployment independence, compatibility, performance evidence, and operational rules; neither form is universally better.

**Follow-ups**

- Why is CALL identifier not the same evidence as CALL literal?
- What must be redeployed when a statically linked helper changes?

**Common mistake:** Claiming every literal CALL is static regardless of compiler and link options.

Topic evidence: [Capgemini candidate report - India, 21 May 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-may-21-2025-no-offer-positive-e3b11bea/).

Technical reading: [IBM - dynamic calls](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=program-making-dynamic-calls).

### D15: A callable service is correct only on the first call

5–8 years | State and repeated calls | scenario | practice

A premium calculator returns the right answer once but carries an old customer discount into the next request. How do you fix the design?

**Answer approach**

Reproduce two calls in the same run unit with contrasting inputs, then reverse their order. Inspect accumulators, switches, table counts, and saved request data that survive between invocations. Dynamic loading does not imply a fresh initial state for every call.

Define which data is per request and explicitly establish its valid starting state on every invocation, or use the appropriate storage/lifecycle design. Keep deliberate caches separate, with a version, a valid flag, and a refresh policy. Test success followed by failure, failure followed by success, repeated identical input, and multiple callers. CANCEL or INITIAL can affect lifecycle but should not hide an undocumented state dependency.

**Follow-ups**

- Would LOCAL-STORAGE solve every form of shared state?
- How would you test a cache without making tests depend on execution order?

**Common mistake:** Testing a helper only in a fresh executable and missing repeated-call behavior.

Technical reading: [IBM - dynamic calls](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=program-making-dynamic-calls).

### D16: Commit a long-running cursor loop deliberately

5–8 years | Db2 cursor lifecycle | scenario | reported-topic

A batch program fetches accounts and commits periodically. The next FETCH sometimes fails. Explain cursor options and what restart still requires.

**Answer approach**

Check whether the cursor is held across commit and inspect the SQL result at OPEN, FETCH, update, and COMMIT. In the ordinary Db2 cursor contract, a non-held cursor closes on commit; WITH HOLD changes that behavior, with cursor-type-specific positioning rules. It does not make the whole extraction an immutable snapshot.

Decide how committed work and a stable restart key are recorded together, and what happens if data changes between units of work. Rollback and attachment/task boundaries need their own lifecycle analysis; do not assume a held cursor survives a new CICS task. Test commits at boundaries, an empty result, and failure immediately before and after commit.

**Follow-ups**

- How would you reopen and reposition a cursor after failure?
- Why can a restart based only on an unstable row number be unsafe?

**Common mistake:** Treating WITH HOLD as a complete checkpoint/restart mechanism.

Topic evidence: [Capgemini candidate report - India, 1 January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/).

Technical reading: [IBM - Db2 held and non-held cursors](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=cursors-held-non-held).

### D17: Retry the correct scope after a deadlock

5–8 years | Db2 transactions | scenario | reported-topic

A COBOL-Db2 batch transfer updates a debit and credit, then encounters a deadlock-related failure. Which work can you retry?

**Answer approach**

Capture the failing operation, SQLCODE, reason details, resource, and transaction environment. Establish whether the unit of work was rolled back and which component owns rollback; the reported behavior can depend on the attachment and transaction manager. Do not apply a universal batch rule blindly to CICS or IMS.

Retry a complete logical transfer from a known durable boundary, with a bounded policy and a reason to expect progress. Reinitialize in-memory totals and reconcile sequential outputs because database rollback does not undo arbitrary COBOL storage or external files. Test the failure between debit and credit and after commit but before the program records its local completion.

**Follow-ups**

- What prevents a retried transfer from being posted twice?
- How would consistent account lock ordering reduce deadlocks?

**Common mistake:** Retrying only the failing SQL statement after other work in the unit has been undone.

Topic evidence: [Capgemini candidate report - India, 1 January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/).

Technical reading: [IBM - Db2 deadlock handling](https://www.ibm.com/docs/en/SSEPEK_12.0.0/pdf/db2z_12_perfbook.pdf#page=211).

### D18: Choose keyed access or a sequential pass

5–8 years | VSAM access design | scenario | practice

A daily file contains millions of requests against a KSDS master. Would you perform a random READ for every request or sort and process sequentially?

**Answer approach**

Measure the request volume, unique-key count, key distribution, update rules, and availability constraints. Random access can fit a small selective request set; a sorted sequential merge can reduce repeated key lookups for a large dense set. Dynamic access supports mixed keyed and sequential processing, but it does not decide the business algorithm.

Define duplicate requests and missing keys before comparing timings. If an alternate access path is proposed, include its definition, supported duplicate keys, allocation, and maintenance cost. Validate status after each operation and prove that the chosen path preserves required ordering, concurrency, and recovery behavior. Benchmark representative data rather than declaring one access mode always fastest.

**Follow-ups**

- What happens when many requests target one hot account?
- Which access mode would you use for START followed by READ NEXT?

**Common mistake:** Choosing an access mode from its name without measuring the workload or considering duplicate keys.

Technical reading: [IBM - VSAM access modes](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=records-specifying-access-modes-vsam-files).

### D19: Select CALL, LINK, or XCTL from control flow

5–8 years | CICS program boundaries | scenario | reported-topic

A CICS controller needs validation, pricing, and a final response step. Explain where LINK, XCTL, or an ordinary COBOL CALL would fit.

**Answer approach**

Draw the required return paths first. LINK invokes another CICS program at a lower logical level and allows return to its linker; XCTL transfers control at the same logical level, so the replaced program is not resumed afterward. Ordinary COBOL CALL follows the language subprogram/run-unit rules rather than creating the same CICS boundary.

State how request data, response status, exceptions, and unit-of-work ownership cross each boundary. Choose the final transfer only when the controller has no remaining work. Test failures and each return path, not just successful pricing. Avoid a helper committing caller-owned work unless that responsibility is explicit in the application contract.

**Follow-ups**

- What would change if the linked program executes remotely?
- How would you validate the length of a received COMMAREA?

**Common mistake:** Choosing XCTL for a helper while still expecting the controller to continue afterward.

Topic evidence: [Capgemini candidate report - India, 21 May 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-may-21-2025-no-offer-positive-e3b11bea/).

Technical reading: [IBM - CICS program control flow](https://www.ibm.com/docs/en/cics-ts/6.x?topic=programs-flow-control-between-subprograms).

### D20: Design tests for a calculation enhancement

5–8 years | Testing and diagnostics | scenario | practice

A rule changes interest calculation for one product. Give a test strategy that proves the enhancement and protects other products.

**Answer approach**

Translate the rule into decision cases and obtain expected results independently of the production implementation. Cover the affected product, unaffected products, effective-date boundaries, zero and negative values where legal, rounding, maximum balances, invalid inputs, and repeated helper calls. Include file/control totals and the returned status as observable outcomes.

Use diagnostic builds where appropriate to expose invalid numeric data and bounds assumptions, then verify the intended release configuration too. Retain representative before-and-after evidence and explain any approved differences. Avoid writing a test that merely copies the same formula and mistake. A passing happy-path sample does not establish that historical products or malformed data remain correct.

**Follow-ups**

- How would you distinguish an approved changed result from a regression?
- Which tests would protect a shared copybook consumer?

**Common mistake:** Using the new program itself to generate every expected answer.

Technical reading: [IBM - NUMCHECK](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=ecco-numcheck).

### D21: Diagnose a batch window regression

9–12 years | Performance engineering | scenario | practice

A job elapsed time doubled after volume grew, but CPU time barely changed. Lead the investigation and propose a measurable improvement.

**Answer approach**

Separate service time from waits before changing code. Compare normalized input volumes, step timings, CPU, I/O activity, SQL activity, contention, and scheduler dependencies under comparable conditions. Little CPU growth with large elapsed growth suggests investigating waits or external work, but it is evidence to test rather than a diagnosis.

Establish the dominant path, then compare options such as reducing repeated I/O, set-oriented SQL, better grouping, or removing an avoidable serialization point. Preserve result reconciliation and recovery semantics while benchmarking representative peaks. State the predicted improvement, the metric that will verify it, and rollback criteria. A faster microbenchmark is insufficient evidence for a shorter business-critical chain.

**Follow-ups**

- How would you prove that SQL rather than file I/O dominates the elapsed time?
- What would you measure before recommending more parallel jobs?

**Common mistake:** Calling a job CPU-bound from elapsed duration alone, or promising a percentage gain without a baseline.

Technical reading: [IBM - COBOL performance measurement](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=answers-performance).

### D22: Design a restartable mixed-output batch

9–12 years | Recovery architecture | scenario | practice

A batch updates Db2 and writes an extract file. It may fail at any instruction. Design a recovery contract without claiming both resources commit together automatically.

**Answer approach**

Start by listing every durable side effect, its owner, and the business unit of work. Define a stable run identity and input version. Prefer a design where database updates and progress metadata share a transactional boundary, while extract content is staged or regenerated from durable committed results.

A checkpoint must describe committed progress, not just the last record read. Show crash cases before commit, after commit, during extract writing, and during publication; define which outputs consumers may see and how partial versions are rejected. Test those boundaries deliberately. If the environment supplies coordinated recoverable resources, document that capability; otherwise make the residual reconciliation and recovery steps explicit.

**Follow-ups**

- What prevents a restart with a different input file under the same run ID?
- How would you recover after the file is published but the success acknowledgement is lost?

**Common mistake:** Equating a saved record counter with coordinated recovery of database and file side effects.

### D23: Handle an unknown transfer outcome

9–12 years | Idempotency and concurrency | scenario | practice

An API times out after requesting a COBOL transfer. The caller retries with the same request ID, while two application instances may handle it. Design the outcome.

**Answer approach**

Define the idempotency scope and a stable business request key. Store that key with the financial outcome and relevant request fingerprint under a database-enforced uniqueness contract in the same transaction as the transfer where the architecture permits. A read-then-insert pre-check alone races with another instance.

An identical retry should obtain the recorded outcome; reuse of the key for a different transfer must be rejected. An in-progress or uncertain outcome needs a documented inquiry/reconciliation path rather than a second debit. Explain retention, authorization, failure after commit before response, and concurrency tests. The protocol must cover external side effects too; a unique key alone does not make every downstream action atomic.

**Follow-ups**

- What response would you give while the original request is still in progress?
- How would you retain idempotency evidence across an operational archive?

**Common mistake:** Claiming exactly-once delivery merely because the caller supplies a request ID.

Technical reading: [IBM - Db2 unique indexes](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=gia-unique-indexes).

### D24: Expose a COBOL function through a versioned API

9–12 years | Service interface design | scenario | practice

You must expose a mature pricing program to a new API while older batch callers continue running. What belongs in the boundary design?

**Answer approach**

Keep business calculation separate from transport mapping. Specify field meaning, lengths, decimal scale, null/optional semantics, code pages, status outcomes, and version compatibility. Validate the external request before populating the internal contract, and reject values that cannot be represented instead of silently truncating them.

If CICS channels and containers are used, their names and payloads still need an application schema; the mechanism does not supply automatic version compatibility. Test old callers, new callers, malformed payloads, timeout/retry outcomes, and known financial examples. Include authorization and diagnostic correlation without exposing raw sensitive requests. Release the adapter and core through a deployment plan with measurable compatibility checks.

**Follow-ups**

- When would you introduce a new contract rather than extend the old one?
- How would you preserve a distinction between omitted, null, blank, and zero?

**Common mistake:** Treating a JSON-to-copybook mapping that compiles as proof of semantic compatibility.

Technical reading: [IBM - CICS channels and containers](https://www.ibm.com/docs/en/cics-ts/6.x?topic=channels-containers).

### D25: Explain why WITH UR is not a blanket fix

9–12 years | Isolation and business integrity | scenario | practice

A developer proposes adding WITH UR to every lookup because locking delays the overnight job. Assess the proposal for account balances and reference data.

**Answer approach**

Identify the business use of each result and the consistency it requires. Uncommitted read can expose values that are later rolled back, so it can be unacceptable for decisions that move money or certify balances. Read-only reference data may have a different contract, but that should be established rather than assumed.

Investigate access paths, transaction size, update ordering, hot rows, and unnecessary work before weakening isolation. Cursor stability also does not automatically make multiple separate reads a single stable snapshot. Present a tested choice for each flow and explain what concurrent changes can be observed. Include correctness-under-concurrency tests alongside response time; a faster inconsistent result is still a defect.

**Follow-ups**

- How would two independent account balance reads produce an inconsistent business view?
- Which evidence would you take to the DBA before changing isolation?

**Common mistake:** Using WITH UR as a universal performance hint without assessing dirty-data consequences.

Technical reading: [IBM - Db2 isolation phenomena](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=option-phenomena-that-might-occur-various-isolation-levels).

### D26: Deploy a wider field without corrupting old callers

9–12 years | Contract evolution | scenario | practice

An account identifier grows from ten to sixteen bytes in a shared request layout. Plan a phased release with old and new callers in service.

**Answer approach**

Map every producer and consumer, including stored records, online programs, batch jobs, SQL hosts, utilities, and external interfaces. Moving a field boundary changes later offsets; widening only the callee can make it read beyond the actual argument supplied by the caller. A shared source member does not update already-built programs.

Use an explicit new contract or a version-and-length protocol that old callers can satisfy safely, with an adapter where required. Prove old-to-old, new-to-new, and every supported mixed-version combination. Plan data conversion, cutover, rollback compatibility, and rejection of unsupported versions. If a field expansion is irreversible for old software, state that rollback needs a compatible data strategy as well as executable backups.

**Follow-ups**

- How would you protect historical files from being interpreted with new offsets?
- Why might appending a field still be unsafe without a length contract?

**Common mistake:** Deploying a longer callee layout and assuming old caller storage is automatically extended.

Technical reading: [IBM - describing called-program parameters](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=data-describing-parameters-in-called-program).

### D27: Move mixed text and packed records safely

9–12 years | Cross-platform data | scenario | practice

A modernization team wants to transfer a mainframe record containing text, COMP, and COMP-3 by applying EBCDIC-to-UTF-8 conversion to the entire file. Review it.

**Answer approach**

Reject a whole-record character conversion for a mixed representation without a field-aware contract. Text fields have an encoding, while packed and binary fields carry numeric representations whose bytes are not ordinary characters. Even a binary transfer preserves bytes rather than translating their business meaning for the new consumer.

Define an exchange layout or field-aware transformation with explicit decimal scale, signs, byte order, lengths, null markers, and record framing. Test representative raw bytes and independently decoded values, including negatives, maximum amounts, non-ASCII names, and malformed input. Reconcile records and amounts before publication. Keep the original data version available so failed conversion can be investigated or rerun.

**Follow-ups**

- Would a successful ASCII text preview prove the packed fields survived?
- What would make a portable decimal text exchange easier to validate?

**Common mistake:** Calling a mixed binary record a text file because some of its fields are readable.

Technical reading: [IBM - numeric storage formats](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=arithmetic-formats-numeric-data).

### D28: Parallelize an account posting job safely

9–12 years | Batch decomposition | scenario | practice

A serial posting job misses its window. You are asked to split it into ten workers. Which correctness questions come before implementation?

**Answer approach**

Identify dependencies, ordering, shared totals, and the resources updated by each transaction. Account-based partitions may suit independent account updates, but transfers touch two accounts and can cross partitions. Define ownership or coordination, deterministic lock ordering, and a supported strategy for cross-partition work before estimating speedup.

Specify restart identity per partition, duplicate handling across workers, aggregation of results, and a completion barrier that prevents partial publication. Test skewed keys, one hot account, worker failure, retry, and transfer conflicts. Measure the real bottleneck first: more workers can amplify contention or I/O waits. Present correctness and recovery evidence together with the achievable window improvement.

**Follow-ups**

- How would you prevent one input row being assigned to two workers?
- What happens if nine partitions finish and the tenth fails after committing?

**Common mistake:** Partitioning by input row count while ignoring shared accounts, ordering, and restart semantics.

Technical reading: [IBM - tuning program algorithms](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=productivity-tuning-your-program).

### D29: Lead a compiler upgrade that changes results

9–12 years | Compiler migration | scenario | practice

After a compiler upgrade, only a few policies calculate differently. How do you separate invalid legacy assumptions from a compiler defect?

**Answer approach**

Freeze a reproducible case with input bytes, expected business result, source/copybook versions, old and new executable details, and compiler/runtime options. Compare expanded layouts and intermediate values, not just final reports. Look for invalid numeric bytes, out-of-range access, uninitialized data, overpopulated binary values, and parameter mismatches that older builds happened to tolerate.

Use the appropriate diagnostic options for the target compiler and regression procedure, then retest the intended release build. A diagnostic-free run does not alone prove all cases valid, and a difference is not automatically a compiler bug. Escalate a minimal valid reproducer when needed, while securing a compatible rollback and documenting any approved business-result change.

**Follow-ups**

- Why can optimization make an existing invalid-data defect look new?
- What evidence would you include in a compiler support case?

**Common mistake:** Changing arithmetic or compatibility options until a sample matches without understanding the data defect.

Technical reading: [IBM - COBOL developer migration tasks](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=tasks-cobol-application-developer).

### D30: Defend a design using project evidence

9–12 years | Technical leadership | scenario | practice

An interviewer asks you to describe the most difficult COBOL design decision you owned. How do you answer at a 9-12 year level without overstating your role?

**Answer approach**

Choose a real decision and state the business invariant, scale, operational constraint, and your precise responsibility. Present alternatives, the evidence that ruled each in or out, and why the chosen design was acceptable. Include a concrete failure mode, test or measurement, rollout plan, and recovery path.

Distinguish what you implemented from what a DBA, architect, operations team, or colleague owned. Quantify a result only when you can explain its baseline and measurement. Close with a limitation or later improvement you learned from. If you have only studied a scenario, say so and discuss the proposed approach; invented production experience collapses under follow-up questions.

**Follow-ups**

- What evidence would persuade you to reverse your original choice?
- Which part of the result can you personally demonstrate or explain in detail?

**Common mistake:** Reciting an architecture diagram without explaining the decision, evidence, failure boundaries, or your own contribution.

## Maintenance

### M01: A shared copybook changes

2–4 years | Copybooks and impact analysis | scenario | reported-topic

Explain a copybook's purpose. In this practice extension, a customer-name field grows by ten bytes; what must you inspect before changing its shared layout?

**Answer approach**

A COPY member contributes source text during program preparation; editing it does not change an already built executable. I would find its consumers, then distinguish internal working data from persisted records and CALL interfaces. I would inspect offsets, total length, REDEFINES, hard-coded reference modifications, sort control positions, reports and external producers or consumers.

I would confirm the business length and encoding contract, identify which artifacts need rebuilding, and test old and new records deliberately. A coordinated release or a versioned layout may be needed. My evidence would include expanded compiler listings, representative records, length checks and reconciled results, rather than only a successful compilation.

**Follow-ups**

- Which consumers can a source-text search miss?
- Would consuming existing FILLER always preserve compatibility?

**Common mistake:** Assuming a copybook edit automatically changes every deployed program or downstream record layout.

Topic evidence: [Anonymous Capgemini mainframe interview report — Surat, India](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-surat-city-september-1-2024-no-offer-positive-8a12f7d0/).

Technical reading: [IBM Enterprise COBOL — COPY comparison and replacement examples](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=statement-comparison-replacement-examples).

### M02: Increasing a binary field's picture

2–4 years | Numeric representation | scenario | practice

A developer changes an Enterprise COBOL field from PIC S9(4) COMP to PIC S9(5) COMP to support larger branch numbers. What could break even if every value looks numeric?

**Answer approach**

Under Enterprise COBOL's binary storage rules, that change crosses from two-byte to four-byte storage. I would check the containing group's length and subsequent offsets, then look for persisted binary records, REDEFINES, CALL parameters and non-COBOL consumers. A PICTURE change can therefore be an interface change, rather than only a larger permitted value.

I would also record relevant compiler options and distinguish PICTURE capacity from physical binary capacity. Tests would include the former limit, the new limit, invalid values and mixed old/new callers. If the field is external, I would prefer an explicit migration or compatible versioned contract over silently replacing the existing layout.

**Follow-ups**

- Would changing S9(5) COMP to S9(7) COMP increase its storage?
- Why can COMP-5 and TRUNC settings affect your analysis?

**Common mistake:** Treating all numeric PICTURE expansions as the same number of extra bytes.

Technical reading: [IBM Enterprise COBOL — computational items](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=clause-computational-items).

### M03: The abend line is not the corrupting line

2–4 years | Numeric data defects | scenario | practice

A changed program gets a data exception while adding an amount. The input was read successfully. How would you find the defect and correct it without hiding bad data?

**Answer approach**

I would preserve the failing record and exact build, locate the failing statement using the dump and matching listing, and inspect the relevant bytes against their declared representation. READ success establishes retrieval, not numeric validity. The first invalid value might have come from the input, an incorrect offset, a group move, uninitialized data or an earlier storage overwrite.

In a reproducible test build, NUMCHECK can help locate invalid numeric sending data. I would fix the actual producer or boundary validation, then test valid signed values, zero and malformed inputs. Replacing unexpected bytes with zero is a business decision requiring an explicit reject or correction policy, not a general debugging fix.

**Follow-ups**

- What if the amount was valid immediately after READ?
- Which evidence would distinguish a bad sign nibble from a shifted record layout?

**Common mistake:** Changing the arithmetic statement or forcing zero without tracing where the invalid bytes originated.

Technical reading: [IBM Enterprise COBOL — NUMCHECK](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=options-numcheck).

### M04: A small rounding fix changes reconciliation

2–4 years | Rounding and arithmetic | scenario | practice

A maintenance ticket says a fee should round to two decimals. Adding ROUNDED removes one discrepancy but changes the daily total. What do you establish before accepting the fix?

**Answer approach**

I would establish whether the contract rounds each transaction, each customer subtotal or only the final total, and which rounding rule applies to positive and negative values. Those choices are observably different. I would inspect intermediate precision, receiver PICTURE clauses, arithmetic expressions and edited output separately, using an independently calculated expected result.

Then I would test values below, at and above a half-cent, negative adjustments, maximum amounts and accumulation over many records. In Enterprise COBOL, rounding precedes size-error checking, so an apparently small rounding step can overflow a full receiver. I would handle ON SIZE ERROR and reconcile the approved rule across detail and summary outputs.

**Follow-ups**

- Why can sum-of-rounded-details differ from rounding the sum?
- What should happen when 999.995 rounds beyond a receiver's capacity?

**Common mistake:** Assuming that adding ROUNDED everywhere implements the business rounding policy.

Technical reading: [IBM Enterprise COBOL — SIZE ERROR phrases](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=operations-size-error-phrases).

### M05: Numeric dates still fail month-end

2–4 years | Date validation | scenario | practice

A program accepts eight numeric date characters, but month-end processing accepts 20260230. How would you repair the validation and avoid another date defect?

**Answer approach**

I would separate representation validation from calendar validation. Eight digits are necessary for a YYYYMMDD text contract but do not prove a real date. After validating the raw format, I would use the supported date-validation facility, such as TEST-DATE-YYYYMMDD for an Enterprise COBOL integer date, and handle its nonzero result before date arithmetic.

Tests would cover leap and non-leap February, month boundaries, zero and out-of-range components, malformed raw data and any business date restrictions. A valid calendar date may still be unacceptable for the application. I would keep the processing date explicit so replay tests do not depend on the date when the test happens to run.

**Follow-ups**

- Is 20000229 valid, and is 19000229 valid?
- How would you preserve repeatable results for a historical rerun?

**Common mistake:** Equating IS NUMERIC with a valid calendar date or an allowed business date.

Technical reading: [IBM Enterprise COBOL — TEST-DATE-YYYYMMDD](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=functions-test-date-yyyymmdd).

### M06: A new paragraph changes an old PERFORM

2–4 years | Control flow | code | practice

A legacy caller uses PERFORM 1000-START THRU 1999-EXIT. A new paragraph is inserted inside that range and runs unexpectedly. How do you diagnose and change this safely?

**Answer approach**

I would trace the performed range, entry points, exit paths and ordinary fall-through before moving code. A performed range includes the procedures between its endpoints, so inserting a paragraph can change existing behavior even when the caller is untouched. I would also check whether other callers enter individual paragraphs or overlapping ranges.

For a limited fix, I would make the intended path explicit and place new work where existing paths cannot accidentally execute it. A larger conversion to scoped inline PERFORM or smaller procedures needs separate regression evidence. I would test both taken and untaken branches, repeated calls and end-of-file paths, rather than relying on naming conventions to indicate execution.

**Follow-ups**

- Would moving the paragraph after 1999-EXIT always solve the problem?
- How would you prove that a refactor preserves every existing caller's behavior?

**Common mistake:** Assuming an EXIT paragraph prevents ordinary fall-through or that paragraph names define execution boundaries.

### M07: A helper works once and fails twice

2–4 years | Subprogram state | scenario | reported-topic

Discuss static and dynamic CALL. In this practice extension, a helper returns yesterday's status on its second invocation. What would you inspect?

**Answer approach**

I would inspect every output and control field for assignment on every path, then distinguish persistent WORKING-STORAGE from per-call LOCAL-STORAGE. Ordinary WORKING-STORAGE can retain its last-used contents across calls in the run unit. VALUE clauses do not mean that ordinary working data is reset for every call.

I would define the helper's state contract, initialize each response, and make any intentional cache or accumulated state explicit. INITIAL or CANCEL may affect initialization, but applying either blindly can change performance and intended behavior; calling and build rules matter. Tests would call success, failure and success again in one run unit with different inputs and poisoned output fields.

**Follow-ups**

- When is LOCAL-STORAGE initialized to a defined value?
- Why is repeated-call testing different from running the executable twice?

**Common mistake:** Assuming that returning from a subprogram resets its working data.

Topic evidence: [Anonymous Capgemini mainframe interview report — Surat, India](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-surat-city-september-1-2024-no-offer-positive-8a12f7d0/).

Technical reading: [IBM Enterprise COBOL — WORKING-STORAGE and LOCAL-STORAGE](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=data-comparison-working-storage-local-storage).

### M08: MOVE SPACES corrupts a numeric group

2–4 years | Group moves and initialization | code | practice

A reset routine does MOVE SPACES TO WS-RECORD, whose subordinate fields include COMP-3 amounts. The program later fails. Explain why and propose a tested correction.

**Answer approach**

An alphanumeric group move treats the group as an area of characters; it does not convert or initialize each subordinate item according to that item's numeric representation. Spaces written over packed-decimal bytes do not form a valid numeric zero. I would inspect all uses of that reset routine and confirm the exact fields requiring reset.

INITIALIZE can provide category-based elementary initialization, but I would inspect its exclusions, including FILLER and redefined items, and any fields that need business defaults rather than zero or spaces. I would verify the resulting bytes and run the next arithmetic operation in a diagnostic build. A reset must also preserve deliberate headers, keys or cached values where the contract requires them.

**Follow-ups**

- Does ordinary INITIALIZE necessarily process every FILLER field?
- Would moving LOW-VALUES to the whole group be an equivalent repair?

**Common mistake:** Treating group movement as a collection of type-aware elementary moves.

Technical reading: [IBM Enterprise COBOL — group moves](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=statement-group-moves); [IBM Enterprise COBOL — INITIALIZE rules](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=statement-initialize-rules).

### M09: A REWRITE returns status 43

2–4 years | File updates | scenario | practice

An Enterprise COBOL file update in sequential access mode returns FILE STATUS 43 after a maintenance change. What sequence of operations would you inspect?

**Answer approach**

I would inspect the file organization and access mode, the successful OPEN mode, and the last I/O operation for that same file. For sequential access, REWRITE requires the relevant preceding successful READ; an intervening operation or failed READ can invalidate that precondition. I would retain status values at the point they occur rather than inspect a status field overwritten by cleanup.

I would also check replacement length and any indexed key restrictions, because fixing one precondition may reveal another defect. The repair would preserve the intended record and update semantics. Tests would include a found record, missing record, EOF, a failed READ and multiple consecutive updates. I would not generalize this sequential-access rule to every random-access rewrite.

**Follow-ups**

- Why does the file access mode change the diagnosis?
- What additional checks apply when rewriting a sequentially accessed indexed record?

**Common mistake:** Memorizing status 43 without tracing the last successful operation and access mode.

Technical reading: [IBM Enterprise COBOL 6.4 Language Reference — REWRITE](https://publibfp.dhe.ibm.com/epubs/pdf/igy6lr40.pdf#page=461).

### M10: A one-line fix changes unrelated customers

2–4 years | Regression and debugging | scenario | practice

Your one-line validation fix passes the reported example, but several unrelated customers now have different output. How would you decide whether to release?

**Answer approach**

I would stop treating the original example as sufficient evidence and classify every output difference. I would reproduce both builds with the same inputs, business date, configuration and dependencies, then isolate the first divergent record or decision. Possible causes include an unintended branch, stale fields, a table-bound error or a shared dependency that changed with the build.

I would use appropriate diagnostics, such as SSRANGE for suspected table access, and add tests for the failure mechanism rather than merely assert the new output. The release needs documented expected differences and explained unchanged cases. Unexplained differences remain an open defect even if the business ticket's sample now looks correct.

**Follow-ups**

- How do you avoid copying an existing defect into expected results?
- What would you include in the reviewer evidence for this small fix?

**Common mistake:** Approving a fix because it changes the reported record while ignoring other output differences.

Technical reading: [IBM Enterprise COBOL — debugging with compiler options](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=debugging-using-compiler-options).

### M11: Twenty callers cannot release together

5–8 years | Interface compatibility | scenario | practice

A service request copybook needs two fields, but twenty callers release on different dates. Design a compatible enhancement and its migration evidence.

**Answer approach**

I would inventory actual callers and layouts, including external callers and dynamically selected programs, then define supported old/new combinations. Appending bytes is not automatically safe: an old caller may pass a shorter area, and a callee must not read beyond it. I would introduce a validated length/version contract or a separate entry point or adapter where appropriate.

The migration would specify defaults for absent fields, rejection of unsupported versions and clear ownership of response storage. I would test each supported compatibility direction and malformed lengths, then deploy consumers and providers in the documented order. Usage evidence would establish when the old contract can be retired. Compilation alone cannot certify mixed-version runtime safety.

**Follow-ups**

- How would you handle a caller that cannot supply a version or length?
- What observation would let you retire the old interface?

**Common mistake:** Calling an appended request layout backward compatible without checking the actual passed length.

### M12: The same record works locally and fails on z/OS

5–8 years | External records and encoding | scenario | practice

A maintenance test passes with a text fixture on a laptop, but the mainframe input contains packed fields and an EBCDIC name. What must the test and transfer contract cover?

**Answer approach**

I would document the record's byte layout, code page for text portions, signed and packed representations, logical record length and record-format metadata. A line-delimited local text fixture does not reproduce a fixed or variable mainframe data set automatically. A whole-record text conversion can damage fields whose bytes are not character data.

I would use explicit field-aware serialization or a controlled binary-preserving transfer with the appropriate target record handling. Tests would include raw hex evidence, names outside a basic ASCII subset, signed amounts, maximum lengths and representative record formats. I would compare decoded business values and preserved binary sections separately rather than assume visible text similarity proves byte compatibility.

**Follow-ups**

- Why can adding a newline be a record-format defect?
- How would you validate a transfer containing both text and COMP-3 data?

**Common mistake:** Using a successful ASCII text test to certify a mixed-format mainframe interface.

### M13: SEARCH ALL misses only newly added rates

5–8 years | Tables and search | scenario | practice

A rates table uses SEARCH ALL. An enhancement appends new rates, and a few valid keys are now missed. How would you diagnose and repair the issue?

**Answer approach**

I would validate the actual populated table's ordering against its declared search keys, including composite key precedence, ascending or descending direction, representation and duplicates. Declaring ASCENDING KEY does not sort incoming rows. Appending records can invalidate the binary search's precondition even though each record and index is individually valid.

I would establish the valid search extent and distinguish loaded entries from unused capacity. The repair might sort and validate the loaded data, enforce ordered input, or use another lookup method appropriate to the contract. Tests would include beginning, middle and end keys, absent keys, newly appended values, duplicates and an empty table. Timing improvements must preserve lookup correctness.

**Follow-ups**

- What happens when the search table has unused capacity?
- How would you define behavior for duplicate rate keys?

**Common mistake:** Assuming SEARCH ALL sorts the table or that checking only individual key validity proves its preconditions.

Technical reading: [IBM Enterprise COBOL — binary search with SEARCH ALL](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=table-doing-binary-search-search-all).

### M14: Adding commits breaks a cursor loop

5–8 years | Db2 cursor maintenance | scenario | reported-topic

Explain cursor behavior around COMMIT. Practice extension: a batch enhancement adds periodic commits, then FETCH fails or rows repeat. What would you review?

**Answer approach**

I would inspect cursor declaration, SQL status handling and the attachment environment, rather than add WITH HOLD automatically. A non-held cursor closes at commit. An eligible held cursor can remain open, but that is not a durable restart position and it does not remove the need to understand current-row positioning and the next FETCH.

I would define transaction boundaries, an ordered restart key and how updates relate to that key. Tests would commit after a batch, continue fetching, fail after a commit and reopen from the recorded boundary. I would also test duplicate ordering keys and concurrent changes. The enhancement must demonstrate exactly which rows are processed once within its stated recovery contract.

**Follow-ups**

- Does WITH HOLD preserve position after a process abend?
- What changes when this logic runs across CICS end-of-task boundaries?

**Common mistake:** Treating a held cursor as a persistent checkpoint or a universal fix for commit changes.

Topic evidence: [Anonymous Capgemini mainframe interview report — India, January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/).

Technical reading: [IBM Db2 for z/OS — held and non-held cursors](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=cursors-held-non-held).

### M15: A query change alters program behavior

5–8 years | COBOL and Db2 contracts | scenario | reported-topic

Walk through COBOL–Db2 interaction during a maintenance change. Practice extension: a formerly unique account query returns several rows after a join is added. How do you correct the contract?

**Answer approach**

I would establish whether the business contract expects one account row, a selected preferred row or a result set. A join can change cardinality; hiding additional rows with an arbitrary first-row restriction may conceal a real ambiguity. I would inspect keys, join predicates, sample data and the actual SQL outcome before allowing host-variable values to drive processing.

If uniqueness is required, I would correct the query or data rule and test duplicate matches explicitly. If multiple rows are legitimate, the caller needs deliberate iteration and aggregation semantics. I would compare business totals, not only SQL success, and verify that zero-row and error paths cannot accidentally reuse host values left from the preceding account.

**Follow-ups**

- When would a cursor be the right response?
- How would you distinguish a duplicate data defect from an intentionally one-to-many relationship?

**Common mistake:** Using an arbitrary row limit to make a single-row operation appear successful.

Topic evidence: [Anonymous Capgemini mainframe interview report — India, March 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-march-1-2025-no-offer-negative-34485e13/).

### M16: A nullable column changes downstream meaning

5–8 years | Db2 nullable interfaces | scenario | practice

A column becomes nullable, and a maintainer proposes mapping NULL to zero in every COBOL caller. What would your impact analysis and tests include?

**Answer approach**

I would distinguish missing or unknown data from an actual zero, then identify each query, host-variable binding, indicator and downstream calculation affected. Nullability is a semantic change as well as an interface change. The business owner must define when substitution is valid, when a record is rejected and whether the absence must be preserved in an output contract.

I would inspect the SQL interface and SQL status before consuming returned values, and explicitly test null, zero, nonzero and repeated-fetch sequences. A preceding nonnull value must not leak into a later null row. Regression evidence would include counts of nulls, rejection or substitution reasons, aggregate effects and behavior of callers that still use the former assumption.

**Follow-ups**

- When would COALESCE be appropriate rather than an indicator-based application decision?
- How would you represent an unknown amount in a legacy fixed-length output?

**Common mistake:** Assuming that NULL, an empty text value and numeric zero have interchangeable meanings.

### M17: The program links but gets SQLCODE -818

5–8 years | Db2 build and deployment | scenario | practice

After a maintenance release, a COBOL–Db2 program links successfully but fails with -818. What evidence and artifacts would you compare before taking corrective action?

**Answer approach**

I would capture the complete SQL diagnostics and identify the executed load module, selected plan or package path and release manifest. For -818, the precompiler-generated timestamp in the executable does not match the corresponding bind artifact. A successful compile and link cannot establish that the correct database artifact was prepared and selected.

I would compare the build's matching source, DBRM, object or load output and bind evidence, including which library and environment actually supplied them. The correction is to restore a matching prepared and deployed set through the release process, not blindly bind whichever DBRM is easiest to find. I would then test the relevant SQL path and verify the runtime artifact selection.

**Follow-ups**

- Why might the correct artifact exist but the wrong one execute?
- How does your investigation change for -805?

**Common mistake:** Treating link-edit success as proof of a coherent COBOL–Db2 deployment.

Technical reading: [IBM Db2 for z/OS — SQLCODE -818](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-818).

### M18: An override changes more than expected

5–8 years | JCL procedure changes | scenario | practice

An enhancement overrides a cataloged PROC's input DD to use a new test data set. The job still allocates an unexpected volume or fails. What would you inspect?

**Answer approach**

I would inspect the expanded submitted JCL and confirm the intended procedure step and DD were overridden. An override of one parameter does not replace every other parameter on the original statement; inherited allocation attributes can remain. I would compare data-set names, disposition, UNIT, volume and relevant symbolic substitutions rather than inspect only the override line.

I would make the smallest explicit, reviewable change that produces the intended allocation, using the site's supported procedure and override conventions. The test evidence needs the resolved JCL and actual allocation messages. I would also verify that the new data set has the expected attributes and content, and that shared production callers of the PROC retain their established behavior.

**Follow-ups**

- Why is editing a shared PROC riskier than a local override?
- Can an override repair invalid syntax already present in the original procedure?

**Common mistake:** Reading an override as a complete replacement of the original DD statement.

Technical reading: [IBM z/OS — modifying procedures](https://www.ibm.com/docs/en/zos/3.1.0?topic=symbols-modifying-procedures).

### M19: New generations complicate a restart

5–8 years | GDG and restart impact | scenario | reported-topic

A job creates generations in several steps before consuming them. A middle step fails. What must a maintenance change's restart design establish before the job resumes?

**Answer approach**

I would map each created and consumed generation to its absolute data-set name for the failed execution, inspect disposition outcomes and catalog state, and establish which completed outputs are reusable. Relative references can resolve on a job or step basis depending on GDGBIAS and the environment. A new submission may therefore interpret a familiar relative reference differently.

I would provide a tested restart procedure that names the intended inputs and accounts for existing outputs, missing passed data and any already-applied updates. Tests would fail at each creation and consumption boundary. The evidence should demonstrate both correct generation selection and business reconciliation; changing RESTART alone does not recreate transient resources or undo completed work.

**Follow-ups**

- When would absolute generation names make a recovery review clearer?
- How could GDGBIAS=STEP change a relative-reference assumption?

**Common mistake:** Assuming that relative generation numbers and temporary resources retain the same meaning in every resubmission.

Topic evidence: [Mainframe Guru — reported Capgemini interview compilation](https://www.youtube.com/watch?v=l1Q_P4Kn5YU).

Technical reading: [IBM z/OS JCL Reference — GDGBIAS parameter](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=450).

### M20: A hotfix repairs the symptom only

5–8 years | Defect ownership and regression | scenario | practice

A customer defect can be suppressed by skipping one record type, but that also drops valid records. How would you deliver a focused fix under a short deadline?

**Answer approach**

I would state the business impact, reproduce the minimal failing path and separate the failure trigger from the underlying rule. Skipping a record type changes the processing contract and requires explicit business acceptance; it is not equivalent to repairing validation or selection logic. I would identify the smallest defensible correction and document any temporary containment separately.

The test set would include the failing record, nearby valid cases, boundary values and downstream totals. I would arrange peer review of the root-cause explanation, code and release plan, with a clear rollback or corrective path. If a complete repair cannot be verified in time, I would present the remaining risk and an explicit decision, not disguise lost valid data as a clean fix.

**Follow-ups**

- What would you hand over to production support?
- How do you prevent a temporary workaround from becoming an undocumented business rule?

**Common mistake:** Equating the absence of the original error message with a correct business outcome.

### M21: Expand account numbers across an estate

9–12 years | Large change impact analysis | scenario | practice

The business expands an account identifier from ten to fourteen digits across batch, online programs and external interfaces. How would you lead discovery and choose a rollout strategy?

**Answer approach**

I would first clarify whether the value is an identifier or a number used in arithmetic, and whether leading zeros, character sets and uniqueness rules change. Discovery would cover source references, copybooks, database keys, file layouts, sort cards, reports, screens, API mappings, reconciliation jobs and operational procedures. I would validate the inventory with runtime dependencies and accountable application owners.

Then I would define compatible migration states, data conversion rules and measurable acceptance criteria. A versioned interface or expansion before contraction may allow phased rollout, but only after mixed-version behavior is proven. The release plan needs rehearsal, conversion reconciliation, rollback feasibility after new identifiers exist, and named owners for downstream readiness.

**Follow-ups**

- What if an external consumer cannot accept fourteen digits this quarter?
- Why can converting the identifier to numeric storage destroy information?

**Common mistake:** Estimating the change by the number of source replacements instead of the number of contracts and migration states.

### M22: Change a database contract without a big bang

9–12 years | Schema evolution | scenario | practice

Several releases share a Db2 table. You must replace one overloaded status column with two explicit attributes while old programs continue to run. Design the transition.

**Answer approach**

I would define the old and new meanings, valid mappings and cases that cannot be mapped without losing information. The transition needs an authoritative representation and explicit rules for writes during overlap; simply maintaining two columns can create contradictory states. I would inventory queries, packages, utilities, reports and external consumers with the database team.

A staged approach can introduce compatible structures, backfill and reconcile, move writers and readers in a controlled order, then retire the former contract after usage evidence supports it. I would test concurrent old/new activity and rollback at each stage. If new states cannot be represented by old code, that limits rollback and must be addressed before enabling those states.

**Follow-ups**

- How would you detect disagreement between the old and new representations?
- At which stage could rollback cease to be a simple program restore?

**Common mistake:** Calling a dual-column deployment reversible when new data cannot be interpreted by the old application.

### M23: An optimized rebuild changes long-standing results

9–12 years | Compiler migration | scenario | practice

A compiler upgrade changes results in a program that has run for years. The team wants to retain the old executable indefinitely. How would you investigate and plan remediation?

**Answer approach**

I would preserve the old build, exact inputs and options, then reproduce the difference before attributing it to the compiler. Legacy code may depend on invalid numeric data, out-of-range accesses, uninitialized items or mismatched parameters. A new compiler can expose such defects rather than create a new valid-language behavior.

I would use appropriate diagnostic builds with NUMCHECK, SSRANGE, PARMCHECK and initialization analysis, fix confirmed contract violations, and compare results against an independently justified business expectation. The plan would include representative workload regression, performance evidence and a controlled final build. Compatibility options may support a bounded transition, but their scope, remaining defects and retirement decision must be explicit.

**Follow-ups**

- How do you distinguish an old accepted defect from the intended business rule?
- Why must the final optimized build also be tested?

**Common mistake:** Assuming that a program's age or old observed output proves its data and storage usage are valid.

Technical reading: [IBM Enterprise COBOL — application developer migration tasks](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=tasks-cobol-application-developer).

### M24: A faster rewrite changes duplicate handling

9–12 years | Performance change validation | scenario | practice

A proposed optimization replaces nested record matching with a sorted merge. It runs much faster, but input keys may repeat. What must the design review and regression prove?

**Answer approach**

I would establish the intended relationship: one-to-one, first-match, aggregate-by-key or every matching pair. A simple merge can silently change the result when equal-key groups contain multiple records. I would require an explicit duplicate and unmatched-record policy, stable tie handling where relevant, and capacity or spill behavior for large groups.

Correctness evidence would include repeated keys on either and both sides, skewed groups, no matches, empty inputs and out-of-order input rejection or sorting. I would compare identities and control totals as well as counts and timing. Performance claims need representative volume and resource measurements; an improvement that changes the matching contract is a different feature requiring approval.

**Follow-ups**

- What is the expected output size for two rows matching three rows?
- How would you avoid keeping an unbounded duplicate group in working storage?

**Common mistake:** Approving performance based only on elapsed time and a unique-key test set.

### M25: A new commit interval invalidates restart assumptions

9–12 years | Changing recovery contracts | scenario | practice

You reduce a batch commit interval to limit lock duration. Existing recovery documentation says to restart from the last input count. What must change with the enhancement?

**Answer approach**

I would map input position, business operation identity, committed database effects and output publication to the same recovery boundary. An input count alone may be ambiguous after filtering, sorting, duplicate rejection or changing inputs. A commit-interval change also changes how much work is durable when the process stops.

I would define an immutable run input, ordered restart key and checkpoint protocol, plus duplicate or replay handling for effects outside the database transaction. Tests would interrupt before and after each relevant commit and checkpoint boundary, then reconcile the resumed result against one clean execution. The code change, recovery guide, monitoring and support rehearsal belong in the same release acceptance criteria.

**Follow-ups**

- What if the database commit succeeds but writing the checkpoint fails?
- How would a file output remain consistent with database updates?

**Common mistake:** Changing transaction boundaries while retaining a restart procedure based on obsolete durability assumptions.

### M26: Reproduce a disputed month-end result

9–12 years | Historical reproduction | scenario | practice

An auditor disputes a result from six months ago. Rates, reference tables and programs have changed. How would you establish what happened and test a corrective maintenance change?

**Answer approach**

I would gather the executed build identity, input snapshots, business date, effective-dated rules, parameters, environment bindings and output or audit evidence. Running today's code against today's reference data is not reproduction. I would identify unavailable evidence and distinguish demonstrated facts from assumptions before claiming a historical result is explained.

For the correction, I would define the approved historical rule and calculate an independent expected result for the disputed cases. Controlled replay should isolate outputs and prevent live side effects. I would reconcile affected and unaffected populations, document any compensating business action separately, and improve retention of the minimum artifacts needed for future reproducibility.

**Follow-ups**

- What if the historical reference data no longer exists?
- How would you prevent a diagnostic replay from sending duplicate downstream transactions?

**Common mistake:** Calling a run with current dependencies a faithful reproduction of a historical execution.

### M27: An online request outgrows its COMMAREA

9–12 years | CICS interface evolution | scenario | practice

A CICS enhancement expands a COMMAREA used by several client programs. Some transactions now fail or show corrupted fields. How would you design and validate compatibility?

**Answer approach**

I would compare each caller's actual passed length and layout with what the receiving program reads and writes. The receiver must validate EIBCALEN before accessing the expected area; a longer local definition does not enlarge the caller's allocated storage. I would also verify any remote-link assumptions and the exact program versions selected at runtime.

I would define supported version and length combinations, preserve a compatible prefix only where that is truly safe, and use a separate contract or migration to channels and containers when justified. Tests would include absent, short, old, new and invalid requests, repeated transactions and deployment overlap. Recovery and transaction ownership remain explicit across the interface change.

**Follow-ups**

- Why is testing only a new client with a new server insufficient?
- What does EIBCALEN prove, and what does it not prove about the request's semantic validity?

**Common mistake:** Reading the new COMMAREA layout without validating how many bytes were actually passed.

Technical reading: [IBM CICS — distributed program link examples](https://www.ibm.com/docs/en/cics-ts/6.x?topic=dpl-examples-distributed-program-link).

### M28: A replacement service disagrees with COBOL

9–12 years | Modernization equivalence | scenario | practice

A replacement API produces different amounts for a small fraction of customers. The new code looks cleaner. How would you lead the decision on whether those differences are defects or intended changes?

**Answer approach**

I would classify differences by rule and input pattern, including decimal precision, rounding stage, signed values, date rules, blank versus null handling, key normalization and transaction ordering. The old output is useful evidence but not automatically the correct specification. The new implementation is likewise not correct merely because its code is more readable.

I would have business owners approve explicit expected behavior, then create traceable examples and independent reconciliations for each class. Shadow comparison should avoid duplicate side effects and use equivalent effective-dated inputs. Cutover criteria would include explained differences, failure and replay behavior, workload capacity and an achievable rollback or compensation plan after new transactions have been processed.

**Follow-ups**

- How would you compare two systems whose outputs use different orderings?
- When should a discovered legacy defect become a separate business change?

**Common mistake:** Confusing semantic equivalence with matching source structure, successful compilation or cleaner implementation style.

### M29: A multi-artifact release only partly completes

9–12 years | Release orchestration | scenario | practice

A release includes copybooks, several load modules, SQL packages, JCL and a file conversion. Halfway through deployment, a validation fails. How would you design the release to handle this situation?

**Answer approach**

I would define a versioned release manifest and dependency order before deployment, with explicit compatibility states and validation gates. The plan must identify the executed artifacts and selected libraries, not only confirm that files were copied. I would avoid enabling data or interface states that unconverted programs cannot safely process.

For each gate, I would establish whether rollback means restoring artifacts, reversing data, applying compensation or stopping for controlled recovery. A file conversion can make a simple executable restore unsafe. Rehearsal would simulate partial deployment, failed conversion and interrupted rollback, with reconciled inventories and outputs. The decision to continue or reverse needs named ownership and concrete evidence from the failed gate.

**Follow-ups**

- Which release step could create an irreversible compatibility boundary?
- What evidence would demonstrate that rollback restored service correctly?

**Common mistake:** Promising rollback based only on retaining the previous load modules while ignoring converted data and external effects.

### M30: Two teams disagree about a legacy rule

9–12 years | Technical leadership and business rules | scenario | practice

A business analyst calls a legacy condition a defect; another application relies on its current result. You own maintenance delivery. How would you reach a defensible decision and guide the team?

**Answer approach**

I would make the disagreement concrete with representative inputs, current outputs, documented rules and downstream uses. I would identify who owns the business decision and quantify affected populations and financial or operational consequences. Technical analysis can show what the code does and what depends on it; it cannot alone choose which conflicting business interpretation should govern.

Once the intended rule is agreed, I would separate the behavior change from opportunistic refactoring, write acceptance examples and define migration or compensation needs. I would assign focused review and regression work, record the decision and support handover, and track any deferred compatibility work. My interview answer would distinguish my analysis and decisions from work performed by other team members.

**Follow-ups**

- What would you do if the rule owner cannot decide before the release deadline?
- How would you demonstrate leadership without claiming sole ownership of the team's work?

**Common mistake:** Resolving a business-rule conflict by whichever code path is easiest to modify or by overstating personal authority.

## Production support

### P01: Investigate an S0C7 abend

2–4 years | S0C7 and dump analysis | scenario | reported-topic

What does S0C7 indicate, how would you investigate a batch failure, and what evidence would you require before rerunning?

**Answer approach**

S0C7 identifies a data exception; it does not identify the defective record or prove that the incoming feed is wrong. Preserve the job ID, failing step, messages, dump, exact input generation and executable identity. Map the failing instruction to the matching compile listing and inspect the operands in hexadecimal using the applicable record layout.

Investigate invalid numeric bytes, incompatible layouts, uninitialized storage and overlays. Establish which records and outputs were already processed before choosing recovery. Reproduce with controlled data, correct the verified cause through the incident/change procedure, and reconcile the restarted output before releasing downstream jobs.

**Follow-ups**

- How would you prove that the compile listing matches the running module?
- Why could a valid packed-decimal input still lead to S0C7 later?

**Common mistake:** Saying 'replace spaces with zero and rerun' before identifying the failing operands and business meaning.

Topic evidence: [Glassdoor India — Tech Mahindra Mainframe Developer candidate reports](https://www.glassdoor.co.in/Interview/Tech-Mahindra-Mainframe-Developer-Interview-Questions-EI_IE135932.0%2C13_KO14%2C33.htm).

Technical reading: [IBM z/OS — 0Cx system completion codes](https://www.ibm.com/docs/en/zos/2.5.0?topic=codes-0cx).

### P02: S0C4 appears after a new subprogram release

2–4 years | S0C4 and storage | scenario | practice

A batch job starts failing with S0C4 after a called program changes. How do you narrow down the fault without assuming that adding REGION will fix it?

**Answer approach**

Read the reason code and failing instruction, then identify the storage address and the caller/callee versions actually loaded. Compare the number, order, representation and lengths of USING parameters. Check LINKAGE descriptions, passed addresses, table limits, reference modification and whether the callee writes beyond the supplied area.

Use the matching listing and dump to distinguish the failing access from an earlier storage overlay. Reproduce with suitable compiler diagnostics such as SSRANGE in a controlled environment; its checks have defined scope and do not prove every pointer is valid. Recover with compatible artifacts only after establishing output state and restart safety.

**Follow-ups**

- How can a callee overwrite a field successfully and cause an abend much later?
- What does SSRANGE check, and what does it not establish about a CALL interface?

**Common mistake:** Treating every storage exception as insufficient allocation instead of an invalid address or overwritten data.

Technical reading: [IBM z/OS — 0Cx system completion codes](https://www.ibm.com/docs/en/zos/2.5.0?topic=codes-0cx); [IBM Enterprise COBOL 6.4 — SSRANGE](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=options-ssrange).

### P03: Diagnose a decimal-divide exception

2–4 years | S0CB and arithmetic | scenario | practice

A calculation step ends with S0CB. The team wants to default the divisor to one. What would you investigate and how would you explain the recovery?

**Answer approach**

S0CB denotes a decimal-divide exception. Inspect the actual instruction, dividend, divisor, signs and field definitions; do not infer the full cause from the abend name. Confirm whether the divisor is zero or the division operands/result violate the instruction's constraints, and trace how those values were produced.

Defaulting a divisor changes business results and needs an agreed rule. Reproduce the failing case, add explicit validation and appropriate ON SIZE ERROR handling, and test both zero and capacity boundaries with the target compiler/runtime options. Determine whether any earlier results were published, then perform an approved restart and total-level reconciliation.

**Follow-ups**

- How does a handled arithmetic size error differ from silently accepting a wrong result?
- What runtime-option dependency would you check for Enterprise COBOL arithmetic error handling?

**Common mistake:** Changing an input to avoid the abend while leaving the financial meaning undefined.

Technical reading: [IBM z/OS — 0Cx system completion codes](https://www.ibm.com/docs/en/zos/2.5.0?topic=codes-0cx); [IBM Enterprise COBOL 6.4 — Handling errors in arithmetic operations](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=errors-handling-in-arithmetic-operations).

### P04: A deployed program cannot be loaded

2–4 years | S806 and load libraries | scenario | practice

The release team says a module was deployed, but the job receives S806. What evidence do you collect before requesting another deployment?

**Answer approach**

Capture the requested module or entry point, S806 reason code and loader messages. A common reason is that the requested module was not found, but other reasons exist. Check the executed JCL, actual STEPLIB/JOBLIB search configuration, member or alias spelling, library accessibility and the library into which the artifact was promoted.

For a dynamic call, inspect the run-time target value rather than only the source literal. Compare release evidence with the runtime environment and verify the expected executable attributes. Correct the demonstrated mismatch through the deployment procedure, then establish that the failed step made no partial business changes before rerunning.

**Follow-ups**

- Why is a successful compile insufficient proof that the correct module can run?
- How would you distinguish a missing main program from a failed dynamic subprogram load?

**Common mistake:** Copying a similarly named module into the first accessible library without proving version and search-path compatibility.

Technical reading: [IBM z/OS — System completion code 806](https://www.ibm.com/docs/en/zos/2.5.0?topic=codes-806).

### P05: Explain and investigate space abends

2–4 years | Space abends | scenario | reported-topic

How would you investigate SB37, SD37 or SE37, and what must be checked before increasing space and restarting a job?

**Answer approach**

Use the accompanying IEC message and return code to identify the DD, data set, volume and precise allocation or extension failure. These codes have different reason-specific explanations; 'disk full' is only a starting hypothesis. Check allocation quantities, secondary allocation, extent/volume limits, organization and actual growth against the normal run.

Also investigate a loop, duplicated input or unexpected output explosion. Coordinate the allocation remedy with storage support and preserve incomplete output. Before restart, establish whether the program appends, replaces or resumes and whether earlier updates committed. Validate counts and totals after recovery instead of assuming that a larger allocation proves correct processing.

**Follow-ups**

- Which message identifies the failing DD and data set?
- Why can more SPACE make a coding defect harder to notice?

**Common mistake:** Deleting partial output or allocating much more space before understanding whether the output is evidence or a restart dependency.

Topic evidence: [Glassdoor India — Mainframe Tester candidate question aggregate](https://www.glassdoor.co.in/Interview/mainframe-tester-interview-questions-SRCH_KO0%2C16.htm).

Technical reading: [IBM z/OS — IEC032I E37 diagnostics](https://www.ibm.com/docs/en/zos/3.2.0?topic=messages-iec032i); [IBM z/OS — ISPT071 space-abend investigation](https://www.ibm.com/docs/en/zos/3.2.0?topic=isp-ispt071).

### P06: Time limit exceeded versus a slow job

2–4 years | S322 and time limits | scenario | practice

A normally short job ends with S322. Would you increase TIME immediately? Explain your first checks and a controlled recovery.

**Answer approach**

S322 indicates that an applicable execution time limit was exceeded; it is not proof that the job was in an infinite loop. Compare CPU consumption, elapsed time, input volume, record progress and recent changes with a good run. Inspect the effective JOB/EXEC time limit and installation constraints.

A hot loop, legitimate growth, expensive SQL or a changed execution path need different remedies. Collect evidence while it is available and involve the relevant application or performance owner. Increase the limit only when justified and approved for the workload. Confirm partial-update and output state before resubmission, and monitor processing progress during recovery.

**Follow-ups**

- Why does a long elapsed time alone not prove excessive CPU consumption?
- What evidence separates a loop from twice the normal input volume?

**Common mistake:** Claiming that every infinite loop must produce S322 or that changing job class is the universal fix.

Technical reading: [IBM z/OS 3.1 — System completion code 322](https://www.ibm.com/docs/en/zos/3.1.0?topic=codes-322).

### P07: Did the COBOL program actually execute?

2–4 years | JCL and spool triage | scenario | practice

A ticket says 'COBOL job failed'. The spool shows a JCL error and later steps were flushed. How do you distinguish conversion, allocation and program execution failures?

**Answer approach**

Start with the job ID, expanded JCL and the first relevant diagnostic message. Establish whether conversion failed, the step failed during allocation, or the program began and later returned a code or abended. Read step initiation/termination messages and program output together; a flushed step did not perform its normal work.

Identify the actual PROC, symbolic values, overrides and data sets used. Route the verified defect to the appropriate owner, correct it through the operating procedure, and assess any earlier executed steps before resubmission. A job-level label does not justify debugging COBOL source when its executable was never given control.

**Follow-ups**

- Which artifacts would you attach to a handover so another shift can reproduce your conclusion?
- Can earlier steps have completed before a later allocation failure?

**Common mistake:** Treating every nonzero job outcome as a COBOL logic defect or assuming flushed steps updated data.

Technical reading: [IBM z/OS 3.1 — Job control statements on the output listing](https://www.ibm.com/docs/en/zos/3.1.0?topic=reference-job-control-statements-output-listing).

### P08: Distinguish an unavailable file from a layout mismatch

2–4 years | File status 35 and 39 | scenario | practice

OPEN fails after a feed change. One run reports file status 35 and another 39. What would you compare, and why would creating an empty file be a poor default recovery?

**Answer approach**

Capture the exact OPEN mode, file organization, DD binding, compiler/runtime level and associated messages. Status 35 commonly identifies an unavailable nonoptional file; status 39 indicates incompatible fixed attributes. Compare the actual cataloged data set and record/key attributes with the executing program's SELECT, FD and copybook, rather than only today's source.

Check upstream completion, catalog/generation identity, allocation and deployment versions. Some historical runtime behaviors differ, so use the target product documentation. An empty file can conceal an incomplete feed and create a false successful run. Restore the intended contract or obtain an explicit business decision about an absent feed before proceeding.

**Follow-ups**

- How does an OPTIONAL file change the interpretation of OPEN outcomes?
- Why might a source copybook comparison miss the actual deployed mismatch?

**Common mistake:** Treating 35, 39, and a missing DD as interchangeable errors with one workaround.

Technical reading: [IBM Enterprise COBOL 6.4 — Changed file-status language elements](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=programs-language-elements-that-changed-from-osvs-cobol); [IBM Enterprise COBOL — Runtime changes with Enterprise COBOL 6](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=6-changes-run-time-enterprise-cobol).

### P09: File status 23 is not end of file

2–4 years | VSAM key lookup | scenario | practice

A keyed account lookup returns file status 23. The caller continues using the previous account's buffer. How would you investigate and explain the correction?

**Answer approach**

For the relevant indexed/relative operation, status 23 identifies a missing requested record or key condition, not normal sequential end of file. Capture the operation, complete key bytes, key length, cluster and any alternate-index path. Verify whether the requested account should exist in that exact data set and processing date.

The application must branch on the result and avoid consuming an unsuccessful read's buffer as fresh data. Separate a valid business miss from a bad key or wrong-master defect. Correct the caller's outcome handling and test consecutive found/missing/found requests. Reconcile any accounts already processed with stale values before allowing further downstream use.

**Follow-ups**

- How would a trailing-space or binary/display key mismatch affect this investigation?
- What test specifically exposes reuse of the previous successful record?

**Common mistake:** Turning every missing key into a zero balance or continuing with whatever bytes remain in the FD area.

Technical reading: [IBM Enterprise COBOL 6.4 — Changed file-status language elements](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=programs-language-elements-that-changed-from-osvs-cobol).

### P10: RC zero but the business total is wrong

2–4 years | Reconciliation and incident updates | scenario | practice

The job returned zero, yet the daily report is short by 200 records. What do you do and what do you tell the business in your first update?

**Answer approach**

Treat the reported mismatch as an unresolved correctness issue and hold publication or dependent processing where the operating procedure permits. Establish expected input, accepted, rejected, filtered and output counts for the same business date and file identity. Compare control totals and the last good run; a normal step termination does not establish business completeness.

The first update should name the affected service, observed discrepancy, confirmed impact, containment and next update time. Keep hypotheses separate from facts and avoid an unsupported recovery ETA. Preserve the input/output and logs, assign investigation owners, and validate both record-level reasons and aggregate reconciliation before declaring recovery.

**Follow-ups**

- How would you distinguish legitimately filtered records from silent data loss?
- What information would you leave for the next shift if the investigation continues?

**Common mistake:** Closing the incident because the scheduler is green or promising a fix time before the cause is understood.

### P11: Explain restart logic for Db2 batch updates

5–8 years | Db2 restart and checkpoints | scenario | reported-topic

How do you establish a safe restart point for a COBOL batch process that updates Db2 tables? Explain the evidence you would seek in an existing application.

**Answer approach**

Identify the documented unit of work, commit boundary and restart metadata. A useful checkpoint records the input identity, processing key or position and relevant totals in a way consistent with the committed business updates. Verify that the saved point denotes committed work, rather than merely the last record read or a DISPLAY message.

Inspect what happened after the last confirmed checkpoint, including any external file or message effects outside that transaction. Recovery may require replay from the committed boundary with duplicate protection, restoration, or an application-specific resume. Test the chosen procedure against failure windows and reconcile the final state. A JCL step restart alone does not undo committed SQL.

**Follow-ups**

- What happens if the checkpoint is saved before the associated updates commit?
- How would you recover when an output file is not in the Db2 transaction?

**Common mistake:** Using the last printed record number as proof of a durable commit boundary.

Topic evidence: [Glassdoor India — Mainframe Technical Support question aggregate](https://www.glassdoor.co.in/Interview/mainframe-technical-support-interview-questions-SRCH_KO0%2C27_SDRD.htm).

### P12: Handle -911 and -913 without losing work

5–8 years | Db2 deadlock and timeout | scenario | practice

A posting job logs -911, while an online transaction logs -913. Can you apply the same automatic retry rule to both?

**Answer approach**

Capture SQLSTATE, reason code, resource identifiers, attachment environment and related Db2 messages. -911 reports rollback of the current unit of work; -913 reports an unsuccessful statement due to deadlock/timeout and must not be interpreted as proof that the entire unit rolled back. CICS behavior also depends on attachment rollback settings and the transaction's syncpoint handling.

Establish the actual recovery state before retrying. For a permitted retry, replay the correct complete unit with bounded attempts, duplicate protection and escalation. Use holder/waiter evidence to investigate lock ordering, long transactions, SQL access paths and workload overlap with the DBA. Retrying only the failed statement can leave an inconsistent business operation.

**Follow-ups**

- Which reason codes distinguish a common deadlock from a timeout?
- Why is killing the blocking thread not an application-level recovery strategy?

**Common mistake:** Claiming -913 always rolled back the whole transaction or issuing unbounded retries against the same contention.

Technical reading: [IBM Db2 13 for z/OS — SQLCODE -911](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-911); [IBM Db2 13 for z/OS — SQLCODE -913](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-913); [IBM Db2 13 — Lock contention, suspension, deadlock and timeout](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=locks-lock-contention-suspension-deadlock-timeout).

### P13: A release causes -805 or -818

5–8 years | Db2 package deployment | scenario | practice

After a release, the first SQL call fails with -805 or -818. How do you distinguish the failures and choose a controlled fix?

**Answer approach**

For -805, retain the full package/DBRM identity, collection/location, consistency token, plan and reason code; investigate the package search path and whether a matching prepared artifact exists. -818 identifies a mismatch between the precompile-related timestamp in the executable and the bound artifact. Both require deployment evidence, not a speculative recompile.

Compare the actual load library, DBRM, package/version and plan/collection selected in the failing environment against the release manifest. Restore a compatible approved set or complete the missing preparation step. Confirm bind output and test the intended runtime path. An arbitrary bind can replace the wrong version or introduce an access-path change.

**Follow-ups**

- Why does a successful BIND in test not prove production can find the package?
- What artifacts should be retained to support a compatible rollback?

**Common mistake:** Treating every -805 as a missing source member or recompiling without tracking the matching DBRM and executable.

Technical reading: [IBM Support — Example of Db2 for z/OS -805 package lookup failure](https://www.ibm.com/support/pages/node/434753); [IBM Db2 13 for z/OS — SQLCODE -818](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-818); [IBM Db2 Bind Manager — Interpreting BNDA006 output](https://www.ibm.com/docs/en/dbmfz?topic=bnda006-interpreting-output).

### P14: A -904 is not a universal restart request

5–8 years | Db2 unavailable resources | scenario | practice

A production batch receives SQLCODE -904. A colleague suggests restarting Db2. How would you narrow the resource problem and protect the workload?

**Answer approach**

Read the complete reason code, resource type/name and related subsystem messages. -904 identifies an unavailable resource; the cause may involve a particular object, utility state, work-file capacity, connectivity or another documented condition. Establish which applications and objects are affected and whether earlier units of work committed.

Engage the DBA or relevant infrastructure owner with those exact diagnostics and release/utility timeline. Hold affected work and select the cause-specific recovery. Do not clear restrictive states or restart a subsystem merely to remove the symptom. After the resource owner confirms readiness, use the application's recovery contract and reconcile resumed processing and downstream dependencies.

**Follow-ups**

- How could work-file space exhaustion appear as an unavailable-resource failure?
- Why is clearing an object state without resolving its cause dangerous?

**Common mistake:** Saying -904 always means a stopped tablespace or resolving it by a broad subsystem restart.

Technical reading: [IBM Db2 13 — Troubleshooting unavailable resources](https://www.ibm.com/docs/en/SSEPEK_13.0.0/pdf/db2z_13_trbshootbook.pdf#page=308); [IBM Db2 13 — Reason code 00C90084](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-00c90084).

### P15: -803 appears only during recovery

5–8 years | Duplicate SQL updates and reruns | scenario | practice

A rerun starts receiving -803 on transaction inserts. The first run had abended after several commits. Can you ignore these rows and continue?

**Answer approach**

Identify the unique index/constraint and compare the conflicting business key and payload with the earlier run. -803 indicates a uniqueness violation; it does not prove a harmless replay. The conflict might be an identical committed transaction, a different transaction sharing a generated key, or incorrect restart logic.

Use durable run/checkpoint evidence to determine the already committed range. Follow an explicit idempotency policy that validates identity and payload before recognizing prior work. Reject or escalate inconsistent duplicates, and ensure associated balances, history and downstream messages agree. Do not remove the constraint or delete existing rows simply to make the rerun green.

**Follow-ups**

- What fields distinguish an identical replay from a key collision with different business content?
- Why can an INSERT failure coexist with previously updated account balances?

**Common mistake:** Treating every duplicate-key failure as success without verifying the complete business operation.

Technical reading: [IBM Db2 13 for z/OS — SQLCODE -803](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-803).

### P16: A report exists after the posting step fails

5–8 years | Partial output and batch controls | scenario | practice

The posting step fails, but its report and payment file exist. A downstream team wants to use them to meet a cutoff. How do you decide whether either file is complete?

**Answer approach**

File existence and cataloging do not prove complete or approved contents. Preserve both files and identify their run ID, business date, source generation, record counts, control totals, reject population and completion/publication markers. Determine whether buffers were flushed, trailers were written and whether business updates correspond to the file's records.

Hold consumption until the documented completeness and reconciliation contract is satisfied. If a supported partial-release option exists, quantify its scope, excluded records and recovery implications and obtain the designated business/operational decision. Otherwise regenerate from a controlled consistent state. Record who authorized release and how later replay will prevent duplicate downstream processing.

**Follow-ups**

- How would a manifest or completion marker help, and what consistency problem remains?
- What if the downstream team already consumed half the file?

**Common mistake:** Using DISP=CATLG or a nonempty file as proof that the application's multi-output result committed atomically.

### P17: Explain RESTART and GDG identity

5–8 years | JCL restart and GDGs | scenario | reported-topic

Explain a JCL step restart and the GDG considerations you must check so that recovery uses the intended generation.

**Answer approach**

A step restart controls where execution resumes; it does not reconstruct every prerequisite or undo completed business work. Inspect completed/skipped steps, temporary or passed data sets, output dispositions and the application's restart contract. Resolve the exact input/output generations used by the failed run and their present catalog state.

Relative GDG references can denote different generations after catalog changes. Use the documented z/OS and scheduler restart rules, and preserve absolute generation identity in the recovery evidence where appropriate. Check whether the scheduler already performs GDG resolution before changing JCL. Validate that the restart neither creates an unintended new generation nor reads a later feed.

**Follow-ups**

- Why can today's (0) differ from the generation read by last night's failed job?
- Which skipped-step data sets might need explicit allocation for a restart?

**Common mistake:** Reusing the same relative GDG text and assuming it identifies the same bytes across separately submitted runs.

Topic evidence: [Glassdoor India — Tech Mahindra Mainframe Developer candidate reports](https://www.glassdoor.co.in/Interview/Tech-Mahindra-Mainframe-Developer-Interview-Questions-EI_IE135932.0%2C13_KO14%2C33.htm).

Technical reading: [IBM z/OS — Restarting a job with generation data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-restarting-job-generation-data); [IBM Z Workload Scheduler — GDG resolution](https://www.ibm.com/docs/en/workload-automation/10.2.5?topic=restart-gdg-resolution).

### P18: The recovery DD override did not take effect

5–8 years | PROC overrides | scenario | practice

A recovery job calls a PROC with an internal GO step. You changed DD INPUT but the job still read the original file. How would you verify and correct the override?

**Answer approach**

Inspect the actual expanded JCL and allocation messages rather than only the submitted member. A DD override for a procedure step uses the procedure-step-qualified DD name, such as GO.INPUT. Confirm that the qualifier names the internal step, the override follows the invoking EXEC, and ordering/concatenation rules are satisfied.

Check symbol substitution and parameters retained from the original DD: overriding DSN alone may leave incompatible UNIT or volume information. Use the smallest approved correction and validate the effective DD binding before the business step runs. Preserve original and recovery JCL in the incident record, including the absolute generation selected and the reason for the change.

**Follow-ups**

- How are overrides different when the DD is part of a concatenation?
- Why might changing DSN while retaining VOL=SER still point to the wrong allocation?

**Common mistake:** Assuming submitted source text proves which PROC parameters and DD statements actually took effect.

Technical reading: [IBM z/OS 3.1 — Overriding and adding DD statements](https://www.ibm.com/docs/en/zos/3.1.0?topic=procedures-overriding-adding-dd-statements); [IBM z/OS 3.1 — Job control statements on the output listing](https://www.ibm.com/docs/en/zos/3.1.0?topic=reference-job-control-statements-output-listing).

### P19: A late feed threatens the overnight batch

5–8 years | Scheduler dependencies and late feeds | scenario | practice

An upstream feed is late and operations asks you to force-complete its dependency so downstream jobs can run. How do you respond?

**Answer approach**

Establish the feed's expected date, completeness controls, upstream status and latest safe arrival time. Map which dependent jobs require that exact feed and which can legitimately proceed independently. A scheduler dependency is a control on readiness; changing it does not create valid data.

Use the application's documented late-feed or no-feed procedure and the designated business decision owner. Quantify forecast completion, downstream cutoffs and the cost of waiting versus an approved fallback. Record any dependency override, scope and recovery plan, then monitor the actual feed arrival to prevent accidental duplicate execution. Validate business totals before releasing the recovered chain.

**Follow-ups**

- What would you do if a stale file with yesterday's name is present?
- Which evidence would justify safely releasing an independent branch of the chain?

**Common mistake:** Force-completing a predecessor to clear an alert while its data contract remains unsatisfied.

### P20: CPU is normal but elapsed time has tripled

5–8 years | Batch performance triage | scenario | practice

The critical batch is three hours late, but CPU per record is close to baseline. How do you investigate without tuning COBOL prematurely?

**Answer approach**

Separate queue time, active processing and waits. Compare record volume and progress with a good run, then inspect I/O, locks, resource contention, external services, scheduling and workload-manager observations with the relevant teams. Similar CPU per record suggests that elapsed growth may come from waiting or volume, but it does not exclude a changed access path.

Identify the longest critical-path delay and forecast remaining work from measured progress. Preserve evidence before changing concurrency or canceling a thread. Choose an intervention that addresses the demonstrated bottleneck and has a recovery plan. Validate end-to-end completion, since optimizing one step can transfer contention or duplicate work downstream.

**Follow-ups**

- Which measurements distinguish waiting for Db2 locks from slow sequential I/O?
- How do you communicate a revised completion estimate with uncertainty?

**Common mistake:** Increasing TIME, REGION or parallelism as interchangeable fixes for every slow job.

### P21: Debit succeeded but downstream acknowledgement is missing

9–12 years | Cross-system recovery | scenario | practice

A payment batch committed a debit, sent a request to another system, and failed before recording acknowledgement. You lead support. How do you decide what to replay?

**Answer approach**

Treat the external outcome as uncertain until correlated evidence proves otherwise. Freeze uncontrolled retries and establish the transaction ID, committed local state, outbound request identity and receiver-side outcome. Identify whether the interface supplies an idempotency key, status enquiry or reconciliation mechanism and which system owns the authoritative business result.

A local rollback cannot be assumed to undo an already committed or externally applied action. Coordinate a documented replay, completion or compensating action with the service and business owners. Preserve an audit of each decision and reconcile debit, settlement, acknowledgement and duplicate protection before release. The correct answer depends on the actual transaction boundary.

**Follow-ups**

- What would you do if the receiving system is unavailable for status enquiry?
- Which application change would reduce this ambiguous recovery window?

**Common mistake:** Equating a missing acknowledgement with a failed business operation and sending an unguarded duplicate payment.

### P22: Choose among resume, restore and miss the cutoff

9–12 years | Recovery ownership and cutoffs | scenario | practice

A partially committed settlement batch will miss its external cutoff unless recovered in 30 minutes. The tested full restore takes two hours; an untested manual resume might be faster. How do you lead the decision?

**Answer approach**

Present confirmed business state, last consistent point, impacted downstream services and the evidence behind each recovery estimate. Distinguish a tested recovery path from an uncertain shortcut, including duplicate, missing-payment and reconciliation risks. Bring the accountable business and incident decision owners into the decision early; meeting a clock is not proof of correct settlement.

Contain further consumption and agree a controlled option: supported resume, consistent restore, delayed processing or an established contingency. Record the decision, owners, assumptions, stop conditions and communication cadence. Monitor recovery against checkpoints and independently validate balances and external acceptance before closure. Do not silently convert uncertainty into a confident ETA.

**Follow-ups**

- What minimum evidence would make an application resume supportable?
- How do you report a missed cutoff while recovery is still progressing?

**Common mistake:** Authorizing an untested data manipulation simply because its optimistic estimate fits the deadline.

### P23: One bad layout causes failures across applications

9–12 years | Upstream data containment | scenario | practice

Five applications fail differently after the same upstream feed arrives: one S0C7, one file-status error, and three wrong totals. How do you organize recovery and root-cause analysis?

**Answer approach**

Recognize a possible shared cause without declaring it proven. Preserve the exact feed and contract versions, correlate arrival/release times and identify every consumer, including those that completed normally. Compare raw record lengths, field positions, encoding and controls against the agreed interface. Separate malformed source data from consumers interpreting a changed layout incorrectly.

Contain the distribution boundary and hold affected publications. Build a per-consumer state inventory: unstarted, failed without effects, partially updated or already published. Coordinate regeneration, replay or compensating recovery appropriate to each state and validate cross-application totals. Track the interface/versioning defect and why controls failed to detect it before consumption.

**Follow-ups**

- Why are the three 'successful' applications part of the incident?
- How would you prove which consumers received the defective generation?

**Common mistake:** Fixing each abend separately while leaving silent incorrect results and untracked downstream copies in circulation.

### P24: Repeated space increases no longer solve the batch problem

9–12 years | Capacity and recurring growth | scenario | practice

The team has increased space and time limits every month. Volume is growing, but output has grown much faster. What evidence and longer-term actions do you require?

**Answer approach**

Create a trend of input volume, accepted/rejected records, output cardinality, CPU per record, I/O, elapsed time and allocation failures. Compare code, SQL plans, join cardinality, duplicate handling and business rules across the first abnormal run. Capacity growth and a logic defect can coexist; repeated allocation increases do not distinguish them.

Address the immediate risk through a measured and reversible operating change, then assign owners to the demonstrated structural cause. Set capacity forecasts, leading alerts and business-volume thresholds with platform teams. Validate the remedy at representative peak volume and failure conditions, including restart cost and downstream capacity. Define measurable success and a review date instead of another indefinite workaround.

**Follow-ups**

- How could a many-to-many join or repeated WRITE explain superlinear output growth?
- Which alert would detect the defect earlier than the eventual space abend?

**Common mistake:** Calling every growth-related incident a storage shortage while output amplification and control failures remain unexplained.

### P25: A business owner requests an urgent balance correction

9–12 years | Controlled production data fixes | scenario | practice

A business owner asks you to update 500 account balances directly to remove an incident. What makes a production data fix reviewable, executable and reversible?

**Answer approach**

First prove the affected population, intended business rule and relationship to balances, history, totals and external outputs. Build a deterministic selection and preview the exact row count, keys, before/after values and aggregate changes. Test on a representative protected copy and document constraints, lock/concurrency implications and the required outage or isolation conditions.

Use the designated approval and access process, a reviewed executable script, captured evidence, stop conditions and a recovery plan that accounts for intervening business activity. Validate both changed and unaffected records and reconcile dependent systems. A request from one stakeholder is not proof that an isolated balance overwrite repairs the complete business state.

**Follow-ups**

- Why is reversing by subtracting the same amount unsafe if new transactions have arrived?
- What controls protect against a predicate that selects 50,000 rows instead of 500?

**Common mistake:** Running ad hoc updates from a chat request without a verified population, independent review and reconciled recovery plan.

### P26: The recovery site is up but the application may be inconsistent

9–12 years | Disaster recovery and consistency | scenario | practice

Following a site failover, Db2 is available and the scheduler is running. File copies lag behind the database. What must you establish before releasing the banking chain?

**Answer approach**

Availability of components does not establish a consistent application recovery point. Identify the agreed RPO/RTO, restored database/log position, file and generation versions, checkpoint state, message/interface outcomes and scheduler history. Determine which transactions could be lost, replayed or present in only one resource.

Coordinate the documented consistency and reconciliation procedure with database, storage, middleware, scheduler and business owners. Freeze conflicting submissions while assigning a single recovery identity and boundary. Validate balances, control totals, input completeness and external settlement state before controlled release. Record any accepted data loss or deferred repair as an explicit business decision; a green infrastructure dashboard cannot make that decision.

**Follow-ups**

- How would you distinguish meeting RTO from meeting RPO?
- What evidence would reveal that a recovered scheduler is about to replay already completed work?

**Common mistake:** Declaring application recovery solely because the operating system and database started successfully.

### P27: Design guardrails for automatic reruns

9–12 years | Automation and idempotent recovery | scenario | practice

Management asks you to auto-rerun every failed batch twice. How would you design a safer support automation policy?

**Answer approach**

Classify failures by operation, recovery contract and demonstrated transient cause. Eligible automation needs immutable input/run identity, a known consistent restart boundary, duplicate protection, bounded attempts, concurrency exclusion and evidence that retry is safe. Data exceptions, unknown external outcomes and partial publication should route to investigation unless an explicit tested recovery handles them.

Make the automation record its decision, attempted action, selected checkpoint and validation outcome. Include backoff, stop conditions, downstream holds and an escalation owner. Test failures before and after commits and acknowledgements, not just a clean second run. Measure reduced recovery time together with false recoveries, duplicate effects and reconciliation exceptions.

**Follow-ups**

- Which failure signals can be transient while replay is still unsafe?
- How would you prevent both an operator and the automation from restarting the same run?

**Common mistake:** Using an abend-code allowlist as the sole proof that a job is safe to replay.

### P28: The workaround succeeds but the incident keeps recurring

9–12 years | RCA and problem management | scenario | practice

A monthly production failure is always recovered by a manual data fix. How do you turn the incident history into a useful root-cause and prevention plan?

**Answer approach**

Separate service restoration from eliminating the cause. Build a fact-based timeline across occurrences, preserve representative failed data and compare changes in code, contracts and business conditions. Explain the causal chain from defect to incorrect state, detection gap, impact and recovery, rather than labeling the cause 'human error' or repeating the abend description.

Assign a permanent correction, upstream validation, monitoring and runbook improvements to named owners with dates and measurable outcomes. Validate the fix against all known failure cases and the recovery boundary. Record residual risk and review whether subsequent business cycles actually remained correct. Keep the workaround controlled until the permanent solution has evidence.

**Follow-ups**

- What is the difference between root cause, contributing factor and detection failure?
- How would you demonstrate that the prevention action worked three months later?

**Common mistake:** Closing a problem record with 'reran successfully' while the same defect and manual dependency remain.

### P29: Lead a bridge with conflicting recovery actions

9–12 years | Major-incident leadership | scenario | practice

During a major incident, one team restores a file while another prepares a rerun against it. You are the senior support lead. What do you do immediately and how do you keep the bridge effective?

**Answer approach**

Pause conflicting mutations through the incident command process and establish a single recorded recovery plan and current-state inventory. Identify which actions already completed, who owns each resource and whether any job is still active. Preserve the timeline and evidence; a well-intentioned restore can invalidate another team's restart assumptions.

Assign clear technical workstreams, one coordinator for execution decisions and a communication owner. Maintain confirmed facts, hypotheses, action owners, dependencies, checkpoints and next update time in a shared log. Use explicit start/stop decisions and independent validation before release. Escalate unresolved business-risk choices to the accountable owner instead of allowing the loudest team to choose.

**Follow-ups**

- How do you delegate investigation while preserving one authoritative execution plan?
- What is the minimum shift-handover information during an active major incident?

**Common mistake:** Equating incident leadership with personally issuing every command while teams perform incompatible actions in parallel.

### P30: Rolling back the load module does not restore service

9–12 years | Release rollback and mixed versions | scenario | practice

A release changes a copybook, Db2 package and output layout. Replacing the old load module still leaves failures. How do you coordinate a complete rollback or forward recovery?

**Answer approach**

Inventory the actual executable, DBRM/package/version, plan selection, copybook contracts, schema, control parameters, output generations and consumer versions. Determine whether new-format data or committed updates already exist. An old executable may be incompatible with a new schema or file, so artifact rollback and business-data recovery are separate decisions.

Choose the tested compatible set or forward-fix path using the release manifest and recovery procedure. Coordinate consumers and resource owners, freeze conflicting deployments, and preserve audit and pre-change evidence. Validate both SQL execution and record-level/end-to-end reconciliation. A successful first SQL statement alone does not prove that the full interface and business state are compatible.

**Follow-ups**

- Which pre-release evidence makes a data-format rollback possible?
- How would you handle consumers that already processed new-format outputs?

**Common mistake:** Calling an executable copy-back a complete rollback while packages, schemas and published data remain at another level.

Technical reading: [IBM Db2 13 for z/OS — SQLCODE -818](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-818); [IBM Db2 Bind Manager — Interpreting BNDA006 output](https://www.ibm.com/docs/en/dbmfz?topic=bnda006-interpreting-output).

## Source notes

Research checked 12 December 2026. Dates below belong to source reports, not a claim of current hiring policy. A compilation is weaker evidence than a candidate account. No employer endorses this bank.

- [Tech Mahindra mainframe developer candidate reports · India](https://www.glassdoor.co.in/Interview/Tech-Mahindra-Mainframe-Developer-Interview-Questions-EI_IE135932.0%2C13_KO14%2C33.htm) — Anonymous candidate report. Search-indexed anonymous Chennai and Bengaluru accounts describe project responsibilities and technical questioning. Full-page retrieval was unavailable; dates vary by individual report.

- [IBM India interview question report · former project lead, Kolkata](https://www.indeed.com/cmp/IBM-India%28p%29ltd/faq/what-questions-did-they-ask-during-your-interview-at-ibm-india-p-ltd?quid=1gieuv6sohbiv800) — Anonymous candidate report. Search-indexed contributor answer mentions mainframe development difficulties and how they were overcome. It provides a broad theme rather than an exact question transcript.

- [IBM Enterprise COBOL 6.4 · numeric storage formats](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=arithmetic-formats-numeric-data) — Technical reference. Binary and packed-decimal storage, implied scale and native binary distinctions.

- [IBM Enterprise COBOL · REDEFINES clause](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=entry-redefines-clause) — Technical reference. Alternate descriptions of the same storage area.

- [IBM Enterprise COBOL 6.4 · condition-name VALUE format](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=vc-format-2) — Technical reference. Condition-name storage association and false-value declarations.

- [IBM Enterprise COBOL · INITIALIZE statement](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=statements-initialize-statement) — Technical reference. Eligible receiving items, FILLER, VALUE and replacement phrases.

- [IBM Enterprise COBOL 6.4 · coding a loop](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=actions-coding-loop) — Technical reference. TEST BEFORE and TEST AFTER behavior.

- [IBM Enterprise COBOL · checking incompatible numeric data](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=arithmetic-checking-incompatible-data-numeric-class-test) — Technical reference. Expected representation, invalid bytes and numeric class tests.

- [IBM Enterprise COBOL 6.4 · classes and categories of group items](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=relationships-classes-categories-group-items) — Technical reference. Group operations and the absence of elementary conversion.

- [IBM Enterprise COBOL · scope terminators](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=division-scope-terminators) — Technical reference. Explicit terminators and separator-period scope.

- [IBM Enterprise COBOL 6.4 · transferring control](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=statement-transferring-control) — Technical reference. NEXT SENTENCE and IF control transfer.

- [IBM Enterprise COBOL 6.4 · binary search prerequisites](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=table-doing-binary-search-search-all) — Technical reference. Declared keys and actual table ordering.

- [IBM Enterprise COBOL 6.4 · migration regression and invalid-data diagnostics](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=tasks-cobol-application-developer) — Technical reference. Diagnostic builds and comparison with final compiler settings.

- [IBM Enterprise COBOL 6.4 · SSRANGE](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=options-ssrange) — Technical reference. Effective-address checks and limits of range diagnosis.

- [IBM Enterprise COBOL 6.4 · program residence and storage considerations](https://www.ibm.com/docs/en/SS6SG3_6.4.0/pdf/perfguide.pdf#page=41) — Technical reference. RENT and storage considerations; business state and concurrency still need explicit contracts.

- [Capgemini candidate report - Surat, 1 September 2024](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-surat-city-september-1-2024-no-offer-positive-8a12f7d0/) — Anonymous candidate report. Anonymous India report; topics paraphrased, situations and answers added for practice.

- [Wells Fargo candidate report - Hyderabad, 3 February 2019](https://www.jointaro.com/interviews/companies/wells-fargo/experiences/mainframe-developer-hyderabad-telangana-february-3-2019-no-offer-positive-571d11b8/) — Anonymous candidate report. Anonymous Hyderabad report covering file matching, table searching, and linkage. An older anecdote, not current employer policy.

- [Capgemini candidate report - India, 21 May 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-may-21-2025-no-offer-positive-e3b11bea/) — Anonymous candidate report. Anonymous India report mentioning call binding and CICS program control; extended scenarios are original.

- [Capgemini candidate report - India, 1 January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/) — Anonymous candidate report. Anonymous India report mentioning cursor scenarios and a deadlock SQL code; situations and answer reasoning are original.

- [IBM - numeric storage formats](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=arithmetic-formats-numeric-data) — Technical reference. Enterprise COBOL for z/OS representation rules.

- [IBM - PERFORM VARYING](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=statement-perform-varying-phrase) — Technical reference. Loop initialization, increment and TEST BEFORE/AFTER.

- [IBM - using file status keys](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-using-file-status-keys) — Technical reference. Check each file operation before consuming its result.

- [IBM - binary table search](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=table-doing-binary-search-search-all) — Technical reference. SEARCH ALL requires correct declared key ordering.

- [IBM - SIZE ERROR phrases](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=operations-size-error-phrases) — Technical reference. Rounding and receiver overflow behavior.

- [IBM - reference modification](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=reference-modification) — Technical reference. Substring positions and lengths must remain inside the item.

- [IBM - passing data between programs](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=data-passing) — Technical reference. BY REFERENCE, BY CONTENT and BY VALUE have different effects.

- [IBM - accessing JCL parameters](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=appendixes-accessing-jcl-parameters) — Technical reference. Conventional z/OS PARM length prefix and CEE3PR2.

- [IBM - Db2 for z/OS SQLCODE -305](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=codes-305) — Technical reference. Nullable output requires an indicator when null can be returned.

- [IBM - COPY source inclusion](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=coding-eliminating-repetitive) — Technical reference. Source is included at compilation using configured copy libraries.

- [IBM - SORT statement](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=statements-sort-statement) — Technical reference. File and table sorting and duplicate order contracts.

- [IBM - variable records and FD entries](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-file-section-entries) — Technical reference. Logical lengths and FD/data-set attribute consistency.

- [IBM - dynamic calls](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=program-making-dynamic-calls) — Technical reference. Resolution depends on call form and options; calls may retain state.

- [IBM - Db2 held and non-held cursors](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=cursors-held-non-held) — Technical reference. Commit behavior, positioning and task boundaries.

- [IBM - Db2 deadlock handling](https://www.ibm.com/docs/en/SSEPEK_12.0.0/pdf/db2z_12_perfbook.pdf#page=211) — Technical reference. Attachment and environment affect rollback and reported outcomes.

- [IBM - VSAM access modes](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=records-specifying-access-modes-vsam-files) — Technical reference. Sequential, random and dynamic access contracts.

- [IBM - CICS program control flow](https://www.ibm.com/docs/en/cics-ts/6.x?topic=programs-flow-control-between-subprograms) — Technical reference. COBOL CALL and CICS LINK/XCTL have different boundaries.

- [IBM - NUMCHECK](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=ecco-numcheck) — Technical reference. Diagnostic checks expose invalid numeric sending data.

- [IBM - COBOL performance measurement](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=answers-performance) — Technical reference. Measure comparable workloads; distinguish CPU and elapsed time.

- [IBM - Db2 unique indexes](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=gia-unique-indexes) — Technical reference. Database-enforced uniqueness avoids an unsafe application pre-check.

- [IBM - CICS channels and containers](https://www.ibm.com/docs/en/cics-ts/6.x?topic=channels-containers) — Technical reference. Named payload mechanisms still require application schemas.

- [IBM - Db2 isolation phenomena](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=option-phenomena-that-might-occur-various-isolation-levels) — Technical reference. Dirty and non-repeatable reads differ by isolation.

- [IBM - describing called-program parameters](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=data-describing-parameters-in-called-program) — Technical reference. The callee cannot access beyond the supplied argument.

- [IBM - COBOL developer migration tasks](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=tasks-cobol-application-developer) — Technical reference. Regression and diagnostic builds expose invalid assumptions.

- [IBM - tuning program algorithms](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=productivity-tuning-your-program) — Technical reference. Understand algorithms and data access before statement tuning.

- [Anonymous Capgemini mainframe interview report — Surat, India](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-surat-city-september-1-2024-no-offer-positive-8a12f7d0/) — Anonymous candidate report. Republished anonymous account naming copybooks and CALL questions; not employer-verified. Expanded maintenance situations are original practice.

- [Anonymous Capgemini mainframe interview report — India, January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/) — Anonymous candidate report. Republished anonymous account reports a cursor situation without its details. Commit/restart scenario is an original practice extension.

- [Anonymous Capgemini mainframe interview report — India, March 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-march-1-2025-no-offer-negative-34485e13/) — Anonymous candidate report. Anonymous report describes COBOL–Db2/JCL scenarios without exact questions. The query-maintenance example is original practice, not a recalled company question.

- [Mainframe Guru — reported Capgemini interview compilation](https://www.youtube.com/watch?v=l1Q_P4Kn5YU) — Reported interview compilation. Creator compilation attributes multi-step GDG recovery questions to Capgemini. Not a verified candidate transcript or company policy.

- [IBM Enterprise COBOL — COPY comparison and replacement examples](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=statement-comparison-replacement-examples) — Technical reference. COPY contributes library source during preparation.

- [IBM Enterprise COBOL — computational items](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=clause-computational-items) — Technical reference. Target-specific binary and packed representations, storage and numeric limits.

- [IBM Enterprise COBOL — NUMCHECK](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=options-numcheck) — Technical reference. Diagnostic checks for invalid numeric sending data.

- [IBM Enterprise COBOL — SIZE ERROR phrases](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=operations-size-error-phrases) — Technical reference. Rounding precedes size-error checking.

- [IBM Enterprise COBOL — TEST-DATE-YYYYMMDD](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=functions-test-date-yyyymmdd) — Technical reference. Gregorian calendar validation and returned status meanings.

- [IBM Enterprise COBOL — WORKING-STORAGE and LOCAL-STORAGE](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=data-comparison-working-storage-local-storage) — Technical reference. Lifetime and initialization rules for per-program and per-call data.

- [IBM Enterprise COBOL — group moves](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=statement-group-moves) — Technical reference. Alphanumeric group moves do not convert subordinate representations.

- [IBM Enterprise COBOL — INITIALIZE rules](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=statement-initialize-rules) — Technical reference. Elementary initialization behavior and exclusions.

- [IBM Enterprise COBOL 6.4 Language Reference — REWRITE](https://publibfp.dhe.ibm.com/epubs/pdf/igy6lr40.pdf#page=461) — Technical reference. Access-mode-specific rewrite preconditions, length and key constraints.

- [IBM Enterprise COBOL — debugging with compiler options](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=debugging-using-compiler-options) — Technical reference. Compiler diagnostics, listings and table-range checking.

- [IBM Enterprise COBOL — binary search with SEARCH ALL](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=table-doing-binary-search-search-all) — Technical reference. Ordering and key requirements for binary search.

- [IBM Db2 for z/OS — held and non-held cursors](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=cursors-held-non-held) — Technical reference. Commit, termination and environment-specific cursor lifetime.

- [IBM Db2 for z/OS — SQLCODE -818](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-818) — Technical reference. Mismatch between executable and corresponding precompile/bind timestamps.

- [IBM z/OS — modifying procedures](https://www.ibm.com/docs/en/zos/3.1.0?topic=symbols-modifying-procedures) — Technical reference. Parameter inheritance and supported procedure overrides.

- [IBM z/OS JCL Reference — GDGBIAS parameter](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=450) — Technical reference. Relative generation resolution at job or step scope.

- [IBM Enterprise COBOL — application developer migration tasks](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=tasks-cobol-application-developer) — Technical reference. Invalid-data and storage diagnostics during compiler migration.

- [IBM CICS — distributed program link examples](https://www.ibm.com/docs/en/cics-ts/6.x?topic=dpl-examples-distributed-program-link) — Technical reference. COMMAREA lengths and receiver EIBCALEN validation.

- [Glassdoor India — Tech Mahindra Mainframe Developer candidate reports](https://www.glassdoor.co.in/Interview/Tech-Mahindra-Mainframe-Developer-Interview-Questions-EI_IE135932.0%2C13_KO14%2C33.htm) — Anonymous candidate report. Anonymous reports: Chennai interview in June 2021, posted 17 July 2025, mentions S0C7; Bengaluru January 2025 report mentions restart and GDGs. Self-reported, not independently authenticated. Only matching topics are attributed; answers and recovery examples are original.

- [Glassdoor India — Mainframe Technical Support question aggregate](https://www.glassdoor.co.in/Interview/mainframe-technical-support-interview-questions-SRCH_KO0%2C27_SDRD.htm) — Anonymous candidate report. The aggregate includes a Zensar Technologies Senior Mainframe Developer report dated 28 August 2025 about restart logic with Db2 tables. The listed role is developer, showing topic overlap; it is not proof of a support-only interview or an authenticated company question set.

- [Glassdoor India — Mainframe Tester candidate question aggregate](https://www.glassdoor.co.in/Interview/mainframe-tester-interview-questions-SRCH_KO0%2C16.htm) — Anonymous candidate report. A Mphasis Senior Mainframe Tester report dated 3 February 2023 lists JCL restart and space abends. This is anonymous candidate evidence of overlapping operational topics, not proof of exact support scenarios or universal company practice.

- [IBM z/OS — 0Cx system completion codes](https://www.ibm.com/docs/en/zos/2.5.0?topic=codes-0cx) — Technical reference. Primary reference for the diagnostic categories S0C4, S0C7 and S0CB. The category alone does not establish an application root cause.

- [IBM Enterprise COBOL 6.4 — SSRANGE](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=options-ssrange) — Technical reference. Primary reference for generated effective-address/range checks and their scope; not a blanket guarantee of CALL-interface safety.

- [IBM Enterprise COBOL 6.4 — Handling errors in arithmetic operations](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=errors-handling-in-arithmetic-operations) — Technical reference. Primary reference for arithmetic size-error handling and relevant TRAP runtime requirements.

- [IBM z/OS — System completion code 806](https://www.ibm.com/docs/en/zos/2.5.0?topic=codes-806) — Technical reference. Primary reference for loader reason codes; reason 04 is a common module-not-found case, not the only reason.

- [IBM z/OS — IEC032I E37 diagnostics](https://www.ibm.com/docs/en/zos/3.2.0?topic=messages-iec032i) — Technical reference. Primary reference illustrating reason-specific space/extension diagnostics and the identifying job, step, DD and data set fields.

- [IBM z/OS — ISPT071 space-abend investigation](https://www.ibm.com/docs/en/zos/3.2.0?topic=isp-ispt071) — Technical reference. Product-specific primary example distinguishing allocation/volume issues from application loops that generate excessive output; actual recovery uses the failing IEC message.

- [IBM z/OS 3.1 — System completion code 322](https://www.ibm.com/docs/en/zos/3.1.0?topic=codes-322) — Technical reference. Primary reference for execution time-limit failure and checking a program error before adjusting a limit.

- [IBM Enterprise COBOL 6.4 — Changed file-status language elements](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=programs-language-elements-that-changed-from-osvs-cobol) — Technical reference. Primary status tables distinguish unavailable nonoptional files, fixed-attribute conflicts, missing keys and missing DD identification. Consult current target-runtime details for the operation and organization.

- [IBM Enterprise COBOL — Runtime changes with Enterprise COBOL 6](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=6-changes-run-time-enterprise-cobol) — Technical reference. Primary reference for corrected 35/39 behavior on certain VSAM OPEN attribute mismatches, illustrating why the compiler/runtime version matters.

- [IBM z/OS 3.1 — Job control statements on the output listing](https://www.ibm.com/docs/en/zos/3.1.0?topic=reference-job-control-statements-output-listing) — Technical reference. Primary reference for interpreting procedure/override statements and symbolic substitution messages in job output.

- [IBM Db2 13 for z/OS — SQLCODE -911](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-911) — Technical reference. Primary reference for rollback of the current unit of work, reason-code diagnostics and the need to recover the appropriate unit.

- [IBM Db2 13 for z/OS — SQLCODE -913](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-913) — Technical reference. Primary reference for deadlock/timeout statement failure and application transaction-resolution obligations.

- [IBM Db2 13 — Lock contention, suspension, deadlock and timeout](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=locks-lock-contention-suspension-deadlock-timeout) — Technical reference. Primary reference for environment-dependent TSO/batch/CAF, IMS and CICS rollback handling, including attachment rollback settings.

- [IBM Support — Example of Db2 for z/OS -805 package lookup failure](https://www.ibm.com/support/pages/node/434753) — Technical reference. Primary support example exposes qualified package identity, consistency token, plan and reason code. It is a Data Studio example; the module uses the diagnostic pattern without prescribing its product-specific repair.

- [IBM Db2 13 for z/OS — SQLCODE -818](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-818) — Technical reference. Primary reference for mismatched precompile timestamps between executable and bound DBRM-derived artifact.

- [IBM Db2 Bind Manager — Interpreting BNDA006 output](https://www.ibm.com/docs/en/dbmfz?topic=bnda006-interpreting-output) — Technical reference. Primary reference showing DBRM, load module, consistency token, subsystem and collection/version compatibility evidence.

- [IBM Db2 13 — Troubleshooting unavailable resources](https://www.ibm.com/docs/en/SSEPEK_13.0.0/pdf/db2z_13_trbshootbook.pdf#page=308) — Technical reference. Primary troubleshooting example explains why -904 requires reason, resource type and resource name rather than a universal restart action.

- [IBM Db2 13 — Reason code 00C90084](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-00c90084) — Technical reference. Primary example of work-file space unavailability that can result in -904; it is one reason among many.

- [IBM Db2 13 for z/OS — SQLCODE -803](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-803) — Technical reference. Primary reference for uniqueness violations; a duplicate-key SQL error alone does not establish harmless idempotent replay.

- [IBM z/OS — Restarting a job with generation data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-restarting-job-generation-data) — Technical reference. Primary reference for generation-reference rules on step/checkpoint restart. Rules depend on the actual restart form and catalog state.

- [IBM Z Workload Scheduler — GDG resolution](https://www.ibm.com/docs/en/workload-automation/10.2.5?topic=restart-gdg-resolution) — Technical reference. Primary reference for scheduler resolution of prior-run GDG identities. This is product-specific behavior, not a promise for every scheduler.

- [IBM z/OS 3.1 — Overriding and adding DD statements](https://www.ibm.com/docs/en/zos/3.1.0?topic=procedures-overriding-adding-dd-statements) — Technical reference. Primary reference for procstep.ddname overrides, ordering and concatenation considerations.
