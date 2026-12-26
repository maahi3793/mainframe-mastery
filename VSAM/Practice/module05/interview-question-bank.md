# VSAM Module 05 · Interview Workshop

36 scenarios and 72 answered follow-ups across three roles and 2–12 years.

Reported topic cards link to public candidate accounts and describe the question or subject the candidate listed. These are self-reports. Where a report names VSAM and another topic separately, the card says so. The banking cases, answers and follow-ups are workshop adaptations, and the experience bands set the practice difficulty.

Answer aloud before opening the worked solution. Identify the exact file operation, the cluster or PATH, the evidence you need and the next action. For a senior scenario, name who owns the decision and what would make you stop a release, rerun or cutover.

[Open the interactive workshop](../../modules/module-05-interviews.html).

## Developer

### 2–4 years

#### DEV-01 · Choose the organization and key for the account master

Reported topic

A batch program receives a five-digit account ID and needs the current account in one lookup. A nightly report must read the same file in account-ID order. Which organization and key would you choose, and how do you align the catalog and COBOL declarations?

The Chennai candidate listed questions on VSAM and its organizations. The 34-byte banking record and layout decision are a workshop adaptation.

**Detailed answer**

Choose a KSDS because the business lookup is by an existing unique account identifier and the same index gives a defined primary-key order for the report. Put the five character bytes of the ID first, followed by a twenty-character, right-padded name and nine unsigned display digits for cents. Define IDCAMS `INDEXED KEYS(5 0) RECORDSIZE(34 34)`. Offset zero is the first byte in the catalog definition. The copybook places the key in positions 1–5.

In COBOL, declare an indexed file and make the five-byte item the `RECORD KEY`. Use random access for a lookup-only reader, sequential access for a scan-only reader, or dynamic access if the same file instance needs both types of I/O. Map its assignment `BANKKSDS` to the approved cluster through the run step's DD and inspect the OPEN status.

Assert three successful reads for 10001, 20002 and 30003, their exact 34-byte images and their 150000-cent opening total. Check 99999 as a separate missing key. Keep the leading zeroes and spaces in the layout contract. A physical record number or a name field would support a different access rule.

**Follow-up questions**

- **What evidence proves KEYS(5 0) agrees with the program?** Compare LISTCAT properties with the resolved FD and SELECT in the compiler listing, then trace a key lookup. A spaced name boundary and full 34-byte record distinguish the layout from a merely correct job return code.
- **How would a zero-padded identifier change the declaration?** Preserve all five character bytes across file creation and lookup. For example, a hypothetical 00007 must use those characters, including leading zeroes. One consistent display encoding and fixed width make sorting and lookup agree.

Related candidate accounts. [IBM Senior Mainframe Developer · candidate report, Chennai, December 2023](https://www.jointaro.com/interviews/companies/ibm/experiences/senior-mainframe-developer-chennai-december-20-2023-accepted-offer-positive-2156cc3a/)

Technical references. [IBM z/OS DFSMS · VSAM data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=organizations-vsam-data-sets) · [IBM z/OS DFSMS · DEFINE CLUSTER optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dcp-optional-parameters) · [IBM Enterprise COBOL · Coding I/O statements for VSAM](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-coding-input-output-statements-vsam)

#### DEV-02 · Branch correctly after a duplicate primary WRITE

Reported topic

An enrolment program issues WRITE for account 30003 twice. The first attempt creates Ada's account and the second has a different amount. Explain how you detect the duplicate and preserve both the existing balance and useful audit evidence.

The Pune candidate listed duplicate-record handling in VSAM and the COBOL working-storage FILE STATUS data type as test topics. The customer outcome and rerun rules are workshop additions.

**Detailed answer**

With an existing correctly opened KSDS and a WRITE that collides with the primary key, handle COBOL file status `22`. Declare the status as a two-character item such as `PIC XX` and capture it with the operation name, account key and source transaction identity immediately after WRITE. The resource is the indexed file. The final application step return code, VSAM feedback fields and IDCAMS completion codes are distinct evidence and should be recorded separately.

Route the duplicate into the documented result or rejected-input stream. A duplicate might be a validated replay of an already accepted event, or it might be a conflicting enrolment. Confirm an existing applied event through its own durable identity and compare the full expected payload before acknowledging a replay. The presence of account 30003 alone is insufficient. A conflicting replay preserves the already-stored record and gets reviewed.

Prove a new key writes once, the duplicate write leaves Ada's previous record intact, a conflicting amount stays in the audit, and an unexpected status follows the I/O failure path. Treat an allowed duplicate alternate key as a separate condition under its applicable operation.

**Follow-up questions**

- **What makes 02 a different outcome?** It can indicate successful retrieval with another record sharing the current allowed alternate key. Evaluate it in the context of the I/O statement. Primary-key WRITE status 22 is a failed insert.
- **Why capture status before trying a confirming READ?** A following file operation sets the same file-status item again. Save the rejected WRITE status and key before reading the existing record so the audit can distinguish both operations.

Related candidate accounts. [Capgemini Mainframe Developer · candidate report, Pune, September 2012](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-pune-september-1-2012-no-offer-neutral-95c657d4/)

Technical references. [IBM Enterprise COBOL · File status and I/O conditions](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-common-processing-facilities) · [IBM Enterprise COBOL · Using VSAM status codes](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-using-vsam-status-codes-vsam-files-only)

#### DEV-03 · Distinguish an empty scan, an absent file and a missing account

Reported topic

One branch of the banking extract reports no rows. Its summary has the same text when the required DD points to an unavailable source. Define which OPEN and READ outcomes must remain separate and how you test them.

The Chennai candidate listed checking for an empty file separately from the VSAM topics. The KSDS OPEN/READ conditions below adapt that reported check.

**Detailed answer**

Check OPEN before attempting any read, including on the emptiness probe. A required, unavailable file can produce status `35` in the applicable nonoptional case. Report the DD and resolved data set where available, verb and status, and inspect the allocation messages. A deliberate optional missing file can return `05`. Accept that outcome only for an interface that explicitly allows an omitted source. A catalog entry by itself is insufficient evidence that a fresh, never-loaded cluster will support the intended input path.

For a successful OPEN and sequential scan, a first READ NEXT returning `10` yields no rows through that scan. The same status after successful reads ends a populated scan. A direct search returning `23` instead establishes that this request could not find its key. Check the job's account fixture or contractual expected count before approving an extract that happens to contain zero records.

Test four separate cases with a trustworthy host fixture: populated, readable but empty, required unavailable, and present master with an absent key. Name input availability and row outcome independently in the program's evidence.

**Follow-up questions**

- **Which output tells you a required file was never read?** An OPEN failure record with its DD, condition and step allocation evidence. Any displayed row count belongs to a separate business check and zero alone gives no cause.
- **Can a successfully opened master return 23 and still contain other accounts?** Yes. The 23 from a keyed READ concerns the requested record. Confirm known keys or scan the file when the requirement is a file-wide count.

Related candidate accounts. [IBM Senior Mainframe Developer · candidate report, Chennai, December 2023](https://www.jointaro.com/interviews/companies/ibm/experiences/senior-mainframe-developer-chennai-december-20-2023-accepted-offer-positive-2156cc3a/)

Technical references. [IBM Enterprise COBOL · File status and I/O conditions](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-common-processing-facilities) · [IBM Enterprise COBOL · Opening an empty VSAM file](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=rrds-opening-empty-file) · [IBM Enterprise COBOL · Reading records from a VSAM file](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-reading-records-from-vsam-file)

#### DEV-04 · Code a point lookup and a lower-bound browse

Reported topic

One COBOL program must find account 10001 exactly, then list all accounts starting at the first account at or above 20000. Show the access mode and I/O sequence, including what the same program does if the lower bound is 99999.

The Bengaluru candidate listed a question about explaining a simple COBOL program that uses a KSDS. The mixed access and banking keys are workshop details.

**Detailed answer**

Use `ORGANIZATION IS INDEXED`, `ACCESS MODE IS DYNAMIC`, an explicit `RECORD KEY` and `FILE STATUS`. Open INPUT for this read-only program. Move 10001 to the key and issue a keyed READ. A successful result is Grace Hopper with 100000 cents. Capture the key request and status before changing the input fields for the browse.

Set the primary key to 20000 and issue START with the greater-than-or-equal condition. Check START immediately. A successful START positions the indexed file for the following READ NEXT, which produces 20002 then 30003 on this fixture. READ NEXT status `10` ends the browse. For a START bound of 99999, expect `23` and skip the READ NEXT loop because the request failed to establish a usable position.

Log the original bound independently of the file record area. READ NEXT fills that area with the returned record. Verify both ordered results, the end condition and successful CLOSE. Return a distinct application outcome for unexpected I/O errors so an incomplete browse cannot pass as a shorter valid list.

COBOL positioning fragment

```text
MOVE '20000' TO ACCT-KEY
START ACCT-KSDS KEY IS NOT LESS THAN ACCT-KEY
IF ACCT-STATUS = '00'
    PERFORM READ-BROWSE-ROWS
END-IF
```

**Follow-up questions**

- **What changes if business asks for a closed interval ending at 20002?** Use the same lower-bound START, then compare each successfully read key with a separately retained upper bound before emitting its row. Stop before writing the first key above 20002.
- **Would the nonexistent lower-bound key 20000 itself require 23?** That exact key would be absent on a keyed READ or equality START. A greater-than-or-equal START succeeds when it finds an eligible later key such as 20002.

Related candidate accounts. [IBM Applications Developer, Mainframes · candidate report, Bengaluru, November 2016](https://www.jointaro.com/interviews/companies/ibm/experiences/applications-developer-mainframes-bengaluru-november-1-2016-accepted-offer-positive-2434e1a9/)

Technical references. [IBM Enterprise COBOL · Coding I/O statements for VSAM](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-coding-input-output-statements-vsam) · [IBM Enterprise COBOL · Reading records from a VSAM file](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-reading-records-from-vsam-file) · [IBM Enterprise COBOL · File status and I/O conditions](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-common-processing-facilities)

### 5–8 years

#### DEV-05 · Return every account that shares an alternate key

Reported topic

Customer search must return every account called Ada Lovelace. The original fixture has 30003 only. In a private test copy add 40004 with the same twenty-byte padded name. Explain the VSAM definitions, COBOL/JCL binding and expected output.

The Pune candidate listed an alternate-index question. The padded name, duplicate names and browse boundaries are the workshop implementation.

**Detailed answer**

Keep the base key at `KEYS(5 0)` and add a nonunique AIX with `KEYS(20 5)` on the name. Define a PATH to the AIX and use BLDINDEX after the nonempty base is loaded. Establish the upgrade requirement before letting writers run. In the COBOL SELECT declare the alternate record key `WITH DUPLICATES`. For the first alternate key, map `BANKKSDS` to the base and its derived DD `BANKKSD1` to the PATH under IBM's eight-character DD naming rule.

Build the twenty-byte search name using the same padding as the file. Use START equality with the alternate key, then browse READ NEXT. Direct READ by the alternate key retrieves one matching record. During the browse, status `02` may signal that a further record shares the key, so handle it as a successful retrieval in this context. Accept matching records and stop when the name changes or the scan reaches end of file.

Expect both 30003 and 40004 exactly once with unchanged balances. Compare the returned IDs as a set unless the interface defines a separate presentation order. Verify the original three-record fixture independently when the extra account is removed.

**Follow-up questions**

- **What sequence does Module 04 show before the extra duplicate is introduced?** The full name path prints Ada 30003, Alan 20002 and Grace 10001. Those records are still read from the base. The path changes the ordering key.
- **What happens if the code routes every status other than 00 to failure?** It can discard a successfully retrieved row carrying status 02. Handle the allowable statuses for the exact I/O operation and record the duplicate-name case in the regression tests.

Related candidate accounts. [Capgemini Mainframe Developer · candidate report, Pune, September 2012](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-pune-september-1-2012-no-offer-neutral-95c657d4/)

Technical references. [IBM Enterprise COBOL · Using alternate keys](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=files-using-alternate-keys) · [IBM Enterprise COBOL · Allocating VSAM files](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=unix-allocating-vsam-files) · [IBM Enterprise COBOL · Reading records from a VSAM file](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-reading-records-from-vsam-file) · [IBM z/OS DFSMS · Building an alternate index](https://www.ibm.com/docs/en/zos/3.2.0?topic=dai-building-alternate-index)

#### DEV-06 · Update a balance while preserving the primary key

Workshop scenario

A requester describes closing an old account number and issuing a replacement as a simple REWRITE. The same program already changes a balance in place. Explain what the two actions do and how you prevent the proposed key change from modifying the wrong account.

**Detailed answer**

For a balance-only correction use `OPEN I-O`, look up the original account and validate the request against the fetched record. Preserve the five-byte prime key and change only the approved cents field before REWRITE. The file status determines whether the operation succeeded. In the Module 02 private fixture, a change of Ada's 0 cents to 12345 changes positions 26–34 only. Confirm the retained row and take the original snapshot again after any restorative test.

Treat a different account ID as a business migration. Sequential indexed update rules constrain the key of the previously read record. Random or dynamic keyed REWRITE locates a target using the supplied key, so changing the field can direct the operation at an existing different account or fail when the new key is absent.

Require an explicit migration request, check both IDs and their downstream references, and choose a controlled write-new and retire-old sequence or a validated candidate rebuild. Document what happens if the new key is already used or if only one operation completes. Preserve the old-to-new mapping for reconciliation.

**Follow-up questions**

- **Would testing the old ID only catch every failure?** Also assert that the intended new key, unrelated keys and downstream references are correct. A misplaced successful update can leave the old record unchanged while damaging another one.
- **What supports a safe before-and-after review?** Capture key, verb and status with the approved change identity and compare the full fixed record. Compare the account set and totals as separate checks when the request includes migration.

Technical references. [IBM Enterprise COBOL · Updating records in a VSAM file](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-updating-records-in-vsam-file) · [IBM Enterprise COBOL Language Reference · REWRITE and the prime key](https://publibfp.dhe.ibm.com/epubs/pdf/igy6lr40.pdf#page=462) · [IBM Enterprise COBOL · File status and I/O conditions](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-common-processing-facilities)

#### DEV-07 · Design a clean load for unordered or duplicate source records

Workshop scenario

A partner sends the correct 34-byte account layout in order 30003, 10001, 20002, plus a second 10001 with another balance. The load creates a new KSDS. Explain the program and utility checks that decide whether to load it, and how you prove the outcome.

**Detailed answer**

Stage the source with original row identity. Validate 34-byte width, the five display digits of the key and nine display digits of cents before the utility stage. Sort whole records on the first five bytes into an FB 34 file. Detect and retain both records in any duplicate key group. A repeated identical record can use an approved duplicate policy. Here the two balances conflict, so hold the run unless an explicit business rule resolves it and records the chosen source.

Give IDCAMS REPRO an empty private KSDS defined with `KEYS(5 0)` and `RECORDSIZE(34 34)`. Supply the accepted, strictly ascending key stream and use NOREPLACE. Inspect the utility messages and record count. A successful partial write followed by a failure still leaves an incomplete candidate, so route the name to review through the explicit step gate.

Unload and compare the actual records with the approved sorted fixture. Verify key uniqueness, count, individual balances and aggregate cents before the next step can consume it. Retain the rejection evidence alongside the run identifier.

**Follow-up questions**

- **Could SORT SUM FIELDS=NONE settle the conflicting balances?** It can collapse records with equal sort keys. It supplies no entitlement to choose between two business amounts and can conceal the rejected image. Keep explicit comparison and disposition evidence.
- **How does a sorted initial-load contract relate to random COBOL WRITE?** The contract here is the IDCAMS initial-load path. An already open indexed file using appropriate random or dynamic access supports individual inserts by key under different rules.

Technical references. [IBM z/OS DFSMS · DEFINE CLUSTER optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dcp-optional-parameters) · [IBM z/OS DFSMS · Using REPRO to copy a VSAM data set](https://www.ibm.com/docs/en/zos/3.2.0?topic=set-using-repro-copy-vsam-data) · [IBM Enterprise COBOL · Coding I/O statements for VSAM](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-coding-input-output-statements-vsam)

#### DEV-08 · Make a banking batch candidate safe to replay

Workshop scenario

A programmer makes the KSDS publication step apply deltas directly to the live account balances. A run stops after updating 10001. Use the Module 03 recovery pattern to design a safer replay contract for the candidate-building step.

**Detailed answer**

Separate the step that computes deltas from the step that builds the indexed candidate. Validate the source run as clean by linking the input version, PAY return code, counters, audit details, rejects and CANDIDAT decision. The clean and held fixtures can yield the same three account images. The byte comparison and upstream decision answer different questions, so retain both.

Freeze the clean 34-byte account images as absolute values with a run identity and validate them against an independent reference. Load them into a fresh private KSDS. Preserve the one-row partial cluster from the failed attempt as evidence. A second build uses the same frozen source and an empty distinct target. It produces 90000, 65000 and 12345 cents for the three account IDs without applying the original deltas again.

Require successful unload comparison and the 167345-cent total before handing the candidate to the authorized reviewer. Retain the selected candidate identity and the decision so a rerun cannot silently publish a second successor. Treat step restart and business publication as separate controls.

**Follow-up questions**

- **What happens if RESTART points to the partial load target?** It directs JES to a step. The deck still needs the page's fresh target condition and approved immutable input. A retained partial target may contain some keys already, so confirm the actual DSN before running.
- **What proof distinguishes a matching held proposal from the clean run?** The held evidence has PAY RC 4, read/accepted/rejected counts of 12/4/8 and HOLD routing. The clean evidence has RC 0, 4/4/0 and CANDIDAT routing with the corresponding source and output lineage.

Technical references. [IBM z/OS DFSMS · Using REPRO to copy a VSAM data set](https://www.ibm.com/docs/en/zos/3.2.0?topic=set-using-repro-copy-vsam-data) · [IBM z/OS · JCL RESTART parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=parameters-restart-parameter) · [IBM z/OS DFSMS · DEFINE CLUSTER optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dcp-optional-parameters)

### 9–12 years

#### DEV-09 · Design for both point lookups and nightly scans

Workshop scenario

The same dynamic-access reader serves support lookups and a nightly report. The report repeatedly reads and writes temporary data for millions of point lookups into the same master. How would you change the design and demonstrate that it improves the right workload?

**Detailed answer**

Measure first using comparable data, access patterns and run windows. Separate the count and distribution of keyed requests from full-range reads. Collect elapsed time, CPU, EXCP or actual I/O indicators where available, and logical result counts. Identify whether input order yields locality, whether the report reads essentially the full file, and how often its own intermediate work is repeated.

For sparse lookups keep the keyed index route and treat a known absent key explicitly. For a near-full report, test one READ NEXT pass or a join against a sorted feed in primary-key order while preserving the expected duplicate and missing-key behavior. Evaluate separate OPEN paths or programs if the workloads call for different buffering and run-time options. Interpret catalog split counts and fresh allocation in the context of the same workload.

Use the same input keys for regression, compare all returned values and report totals, then measure both the nightly deadline and lookup latency and I/O. Avoid turning one workload's improvement into another workload's regression. Make the approved thresholds and rollback route part of the release evidence.

**Follow-up questions**

- **What would make a sorted merge return a different answer?** The old path might retain multiple requests for the same account or emit one absent-key result for each request. Model request multiplicity, original order if contracted, and missing-key disposition explicitly.
- **What if the scan improves but production keyed lookups become slower?** Compare the matching access modes and workload measurements. A separately configured point-read path may preserve the existing latency profile while the report uses its own sequential path.

Technical references. [IBM Enterprise COBOL · Reading records from a VSAM file](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-reading-records-from-vsam-file) · [IBM Enterprise COBOL · Coding I/O statements for VSAM](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-coding-input-output-statements-vsam) · [IBM Enterprise COBOL · Improving VSAM performance](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-improving-vsam-performance) · [IBM z/OS DFSMS · DEFINE CLUSTER optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dcp-optional-parameters)

#### DEV-10 · Roll out a longer account layout while older readers run

Workshop scenario

A new branch extracts a six-byte region from the account master. The existing fixed file has records of 34 bytes with account key at 0 and name at 5. Old COBOL and utility jobs must continue through a phased deployment. Design the change and prove a backout works.

**Detailed answer**

Inventory the catalog layouts, copybooks, compiler listings and all producer and consumer JCL. Include the key offsets, alternate paths, DFSORT positions, and sequential unload DCBs. Treat the old 34-byte record as an active contract. A file-status attribute conflict during OPEN, such as `39` when the program's fixed attributes disagree, can be an early indicator. Data validation still runs after a successful OPEN.

Create a versioned private target for the new layout. An appended region preserves existing field offsets in the new image, while the total record length becomes 40. Generate version-specific layouts and DD or file-resource routing. Produce new images from a controlled source version, test both old and new contracts side by side, and build every required alternate index or PATH on the intended base.

Prove the three original key and balance images survive conversion, validate missing and invalid region handling, and verify every consumer route end to end. Rehearse returning each consumer to its previous executable and matching DSN. Reconcile writes after cutover before switching a writer back because the earlier file may represent a different business state.

**Follow-up questions**

- **Which existing fixed-field offsets would an append preserve?** It keeps account ID at positions 1–5, name at 6–25 and cents at 26–34. The appended region is at 35–40. A consumer's FD and record-size contract still need the version appropriate to its DD.
- **What blocks substituting the 40-byte data set under an old DD overnight?** The old program and sequential outputs can still require width 34. Route consumers by version and prove actual allocation, OPEN status and row output before publication.

Technical references. [IBM z/OS DFSMS · DEFINE CLUSTER optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dcp-optional-parameters) · [IBM Enterprise COBOL · File status and I/O conditions](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-common-processing-facilities) · [IBM z/OS DFSMS · Using REPRO to copy a VSAM data set](https://www.ibm.com/docs/en/zos/3.2.0?topic=set-using-repro-copy-vsam-data) · [IBM z/OS DFSMS · Building an alternate index](https://www.ibm.com/docs/en/zos/3.2.0?topic=dai-building-alternate-index)

#### DEV-11 · Release alternate-key lookup under ongoing base updates

Workshop scenario

A service previously read only by account ID. It now needs searches by customer name while overnight applications continue to change names, open accounts and close them. Describe how you build and release an AIX and make duplicate-heavy values safe for the interface.

**Detailed answer**

Document the lookup contract before defining the index. Customer names can repeat. Choose nonunique semantics and size the AIX key record using the twenty-byte alternate field, five-byte primary-key pointers and the maximum approved fan-out. The small training index illustrates a layout. Measure realistic duplicates and display normalization, and define how clients page and order multiple hits.

Build the AIX and PATH against a verified nonempty base with a controlled writer window or a separately prepared version. Use supported BLDINDEX prerequisites and record the source and target identities. For a maintained index ensure the required upgrade configuration and the correct write paths. Validate transitions on a representative private file, including a name change that removes the old alternate match and adds the new one, and a close that removes its reference.

Compare the path result set to an independent base scan for each probe. Watch duplicate-heavy access and writer cost during the trial window. Keep the original route by account ID available and document AIX dependency restoration under the approved backout or rebuild plan.

**Follow-up questions**

- **How would you detect a stale AIX reference when both OPENs work?** Compare direct base images with the record set reached through the PATH, especially for renamed and deleted accounts. Source classification by name and path lookup should agree on primary keys at the same controlled point in time.
- **Should a UI expose the storage tie order as a guarantee?** Define a visible stable order such as name followed by account ID and implement it explicitly in the application output when needed. Test page boundaries with several equal names.

Technical references. [IBM z/OS DFSMS · DEFINE ALTERNATEINDEX optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dap-optional-parameters-1) · [IBM z/OS DFSMS · Building an alternate index](https://www.ibm.com/docs/en/zos/3.2.0?topic=dai-building-alternate-index) · [IBM Enterprise COBOL · Reading records from a VSAM file](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-reading-records-from-vsam-file) · [IBM Enterprise COBOL · Using alternate keys](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=files-using-alternate-keys)

#### DEV-12 · Prevent a lost update between online and batch writers

Workshop scenario

An online debit of 30.00 and a batch debit of 70.00 both read Grace's opening 1000.00 and successfully write 970.00 and 930.00 respectively. Final balance is 930.00, while the two accepted debits require 900.00. How would you change the writer contract?

**Detailed answer**

Recreate the stale-read schedule using account 10001 and retain both request identities, the read and write images and their sequence. A successful individual rewrite says the requested file operation completed. It provides no serialization guarantee across another writer's separate read and rewrite. Define one authoritative update route or a coordinated exclusive window for full-state batch publication.

If approved online logic owns the update, obtain the current record using the supported CICS READ UPDATE and paired REWRITE sequence, normally protected by the configured resource and its unit of work. Keep this critical section short and establish a consistent account order for multiparty updates as the design permits. Handle busy or failure outcomes explicitly. A standalone batch reader must follow the same ownership or a proven cross-client sharing protocol before it publishes dependent balances.

Test the two requests with interleaving, lock contention, timeout, duplicate event identity, and a failure before finalization. Reconcile two applied event receipts with the 900.00 balance using the selected owner and recovery settings. Include who coordinates release and who can stop a conflicting writer.

**Follow-up questions**

- **How does UPGRADE on the name AIX affect this lost-update example?** The attribute concerns maintenance of alternate entries as base records change. The concurrent debit issue still depends on writer coordination and the base update sequence.
- **What would an uncoordinated absolute replacement snapshot risk?** It could replace an online balance with a value computed from an older baseline. Fence the writer window or reconcile post-snapshot transactions through the chosen publication protocol.

Technical references. [IBM CICS TS · Updating records](https://www.ibm.com/docs/en/cics-ts/6.x?topic=operations-updating-records) · [IBM CICS TS · Locking VSAM records in recoverable files](https://www.ibm.com/docs/en/cics-ts/6.x?topic=rrds-locking-vsam-records-in-recoverable-files) · [IBM Enterprise COBOL · Updating records in a VSAM file](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-updating-records-in-vsam-file)

## Maintenance

### 2–4 years

#### MNT-01 · Diagnose file status 39 after a copybook promotion

Reported topic

After a maintenance release, OPEN INPUT for BANKKSDS returns file status 39. The new copybook adds four bytes and the job still resolves to the verified Module 01 cluster. What evidence confirms the mismatch and what do you restore first?

The September 2012 Pune walk-in account lists a question about the result of a file-attribute mismatch. The 34-byte banking example is a workshop adaptation.

**Detailed answer**

Keep the status next to the failing OPEN and capture the step, actual BANKKSDS DD and DSN, and executable and copybook revision. Read LISTCAT ALL for the actual cluster and compare its INDEXED organization, key length and offset, and average and maximum record sizes against the running program's SELECT and FD. Module 01 expects the five-byte key at offset zero and a fixed 34-byte record. A fixed 38-byte FD against that cluster is an actionable compatibility difference.

Check whether only the new load was promoted or JCL selected the wrong cluster. Restore a matching executable and route according to the release plan before rerunning. If a width change is intended, convert the records into a separately defined cluster and coordinate a versioned cutover instead of changing the old record description by trial and error.

Prove the correction with OPEN and a keyed read of 10001 in the same launch path. Confirm the name and the 000100000 opening cents, then test a missing key and check that the failing FD and DSN combination stops before any writes.

**Follow-up questions**

- **Should you test INVALID KEY on READ to recover from this OPEN?** Handle the failed OPEN first and stop the file-processing path. An INVALID KEY phrase on a later statement addresses that statement's key conditions.
- **What evidence distinguishes the deployed load from the edited source?** Use the resolved load libraries, release identifiers and the listing or build record for the selected member. A copybook changed in source control does not establish which record description the executing load contains.

Related candidate accounts. [Capgemini Mainframe Developer interview account · Pune · September 2012](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-pune-september-1-2012-no-offer-neutral-95c657d4/)

Technical references. [IBM Enterprise COBOL · Common file processing facilities](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-common-processing-facilities) · [IBM z/OS DFSMS · Attributes group in LISTCAT output](https://www.ibm.com/docs/en/zos/3.2.0?topic=fields-att-attributes-group) · [IBM z/OS · Using symbolic names with DD statements](https://www.ibm.com/docs/en/zos-basic-skills?topic=do-jcl-dd-statements-advantages-using-symbolic-names)

#### MNT-02 · Trace a successful lookup to the wrong KSDS version

Workshop scenario

The revised extract reports status 00 for account 20002, with 000050000 cents where a clean-proposal verification run expects 000065000. Both opening and proposal files use a five-byte key and 34-byte records. How do you localize the change?

**Detailed answer**

Recreate the two expected outputs from the course fixtures first. In the opening master 20002 has 500.00 and in the clean proposed snapshot it has 650.00. A successful keyed read proves a record was retrieved from the selected file. Both files satisfy the same layout, so status 00 and matching LISTCAT attributes alone can coexist with this symptom.

Trace SELECT ASSIGN through BANKKSDS in the expanded JCL and compare the actual resolved DSN with the identified clean proposal cluster from Module 03. Trace the PROC parameter, step-level override or scheduler symbol supplying the version. Read back the three exact records from both candidates under authorized read-only access and tie the selected snapshot to the job ID and its upstream evidence.

Correct routing in the deployment unit that owns the symbol, rerun the same verification job, and compare all three keys and cents against the proposal. Include a negative test that intentionally resolves to the opening snapshot and shows why shape checks are insufficient.

**Follow-up questions**

- **Would a matching sum establish the correct version?** A sum can pass when changes offset or when equal-balance rows move between accounts. Compare the per-key values, complete record set and provenance.
- **How do you handle another job which deliberately uses the opening cluster?** Preserve its route. Make the calling job's version choice explicit, and regression-test the two resolved DD data set names through their normal entry points.

Technical references. [IBM Enterprise COBOL · Common file processing facilities](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-common-processing-facilities) · [IBM z/OS · Using symbolic names with DD statements](https://www.ibm.com/docs/en/zos-basic-skills?topic=do-jcl-dd-statements-advantages-using-symbolic-names) · [IBM z/OS JCL · Examples of defining and coding symbols](https://www.ibm.com/docs/en/zos/3.1.0?topic=symbols-examples-defining-coding-in-jcl) · [IBM z/OS DFSMS · REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro)

#### MNT-03 · Repair a REWRITE that overwrites unchanged fields

Workshop scenario

A new batch patch updates Ada Lovelace's balance but reports a blank account name afterward. The REWRITE succeeded. The maintainer added REWRITE FROM using a fresh working-storage group that sets the account ID and amount only. How would you fix and prove it?

**Detailed answer**

Read the selected record first under the program's existing I-O and serialization rules, then inspect what is passed to REWRITE. In Enterprise COBOL the FROM phrase moves a complete record image into the record area before replacing the record. That explains how a successful operation can rewrite bytes 6–25 from an unpopulated work group. Compare the complete before and after logical records to establish exactly which bytes were lost.

Build the replacement from the successfully retrieved row and change only the designated amount field at positions 26–34. Keep the primary key intact and validate the nine display digits before writing. For a missing 30003, stop that update or send it to the business exception route. Creating a new account is an independent operation with separate validation.

Use a private copy to test 000000000 to 000012345, then compare the complete updated row and all untouched records. Add a failing read and a boundary amount test. Preserve the original spelling and right-padding and confirm that the caller counts a successful update only after the operation succeeds.

**Follow-up questions**

- **Would removing the FROM phrase be sufficient?** Only if the FD record then contains the retrieved row with the intended amount changed. Verify the record area, access mode and error handling around each request.
- **How would you test repair code on the live version?** First prove it against a private copy. For any approved correction, tie the original row to authoritative business evidence and reconcile before and after images by account key.

Technical references. [IBM Enterprise COBOL · REWRITE statement](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=statements-rewrite-statement) · [IBM Enterprise COBOL · Common file processing facilities](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-common-processing-facilities) · [IBM z/OS DFSMS · REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro)

#### MNT-04 · Stop an inherited range browse at the first out-of-range key

Workshop scenario

The Module 02-style program changes from a whole-file browse to an inclusive 10001–20002 report. The first test still includes 30003, and a second request starting at 99999 sometimes repeats the prior balance from storage. How do you patch the boundaries?

**Detailed answer**

Use the five-byte account key and set the lower bound before START KEY GREATER THAN OR EQUAL TO that key. START positions the file and the following READ NEXT fetches the account. Check its status, then compare the retrieved key with the inclusive upper bound before emitting the row. Once a successful READ NEXT produces a key greater than the upper bound, end that range immediately.

Distinguish no qualifying starting key from a failure opening the cluster or reading the record. For the lab's 99999 start, the no-match status is 23. Route to an empty result before using the record area. After successful positioning, status 10 on sequential read ends the browse. Treat other file statuses according to the application contract before examining data.

Test the fixed range on the opening fixture and expect exactly 10001 and 20002. Test an exact bound at 20002 on both ends, an empty gap between keys, 99999, and an upper bound that reaches end of file. Run the empty case immediately after a populated one to expose stale storage.

**Follow-up questions**

- **What if no key exactly equals the lower bound?** The greater-than-or-equal relation positions at the next qualifying key if one exists. The upper-bound comparison still determines whether that record belongs in the result.
- **Would clearing the buffer before START substitute for status handling?** It may expose a stale-storage bug. Decisions still depend on the result of START and each READ NEXT.

Technical references. [IBM Enterprise COBOL · START statement](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=statements-start-statement) · [IBM Enterprise COBOL · Common file processing facilities](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-common-processing-facilities)

### 5–8 years

#### MNT-05 · Resize an alternate index when one name has too many accounts

Reported topic

The three-account Lab 2 AIX worked with NONUNIQUEKEY and RECORDSIZE(64 128). In a private migration test, 23 distinct account IDs have the same 20-byte padded name and BLDINDEX now reports an error. Which evidence would confirm a sizing problem, and how would you change and test the definition?

The September 2012 Pune walk-in account lists an alternate-index question. A separate UST account reports an AIX retrieval-performance question and omits the interview location. The sizing failure and banking data are workshop additions.

**Detailed answer**

Capture the BLDINDEX messages and LISTCAT attributes, then count distinct primary keys for each exact alternate-key byte string in a versioned base extract. Check the base relation, NONUNIQUEKEY and both key lengths. The KSDS alternate index must be able to hold each duplicate group in one logical AIX record. A small successful build says little about the largest production group.

For this layout, the IBM record-size calculation is 5 bytes of overhead plus the 20-byte alternate key plus 5 bytes per primary-key pointer. Twenty-three accounts need 140 bytes. A maximum of 128 holds at most 20 pointers under that calculation. Choose an average and maximum from measured group sizes and projected growth, and confirm usable storage attributes. Keep NONUNIQUEKEY while the business permits duplicate names.

Define a fresh candidate AIX and PATH over a stable, populated private base. Check BLDINDEX completion and compare the full set of keys returned for the 23-account name with the independent base extract. Test an ordinary name, a missing name and allowed writes across the intended open path. Measure the larger duplicate group and its update cost before approving a definition for cutover.

**Follow-up questions**

- **What is the first duplicate count that exceeds the original 128-byte maximum?** Twenty-one pointers need 5 + 20 + 21 × 5 = 130 bytes. Verify the actual cataloged definition and effective group size before assigning the build error.
- **How would you verify a group of 23 identical names through the PATH?** Compare the complete set of returned primary keys and full record images with the base extract for those name bytes. A successful first hit or matching count alone can miss a wrong key.

Related candidate accounts. [Capgemini Mainframe Developer interview account · Pune · September 2012](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-pune-september-1-2012-no-offer-neutral-95c657d4/) · [Ankit Raj · UST Mainframe Developer interview account](https://www.linkedin.com/posts/ankit-raj55_interviewexperience-ustglobal-mainframedeveloper-activity-7346746038809960449-pZqi)

Technical references. [IBM z/OS DFSMS · DEFINE ALTERNATEINDEX optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dap-optional-parameters-1) · [IBM z/OS DFSMS · DEFINE PATH optional parameters](https://www.ibm.com/docs/en/zos/3.1.0?topic=dpp-optional-parameters) · [IBM z/OS DFSMS · Building an alternate index](https://www.ibm.com/docs/en/zos/3.2.0?topic=dai-building-alternate-index) · [IBM z/OS DFSMS · Printing the contents of a data set](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-printing-contents-data) · [IBM z/OS DFSMS · Attributes group in LISTCAT output](https://www.ibm.com/docs/en/zos/3.2.0?topic=fields-att-attributes-group)

#### MNT-06 · Investigate split growth after changing insert order

Reported topic

An inherited feed used ascending account IDs. A maintenance release now inserts mixed account ranges. Median time remains steady but the high-percentile batch duration increases and physical split counts climb. What should you measure and how would you test a fix?

The September 2012 Pune walk-in account lists control interval sizing and behavior when a CI fills. A separate Citi account reports KSDS split and update-performance questions and omits the interview location. The workload comparison and proposed maintenance change are workshop additions.

**Detailed answer**

Confirm that the affected step spends time on VSAM I/O or waits before associating the slowdown with the split counts. Compare equivalent runs for record counts, key-range distribution, insert rate, service time and extents. Capture the catalog values and changes in CI and CA splits over the same workload, since lifetime totals do not describe today's batch by themselves. Reproduce with a private copy and representative hot ranges.

When an insert will not fit in its data CI, a split can move records into a free CI in the CA. When the CA lacks a free CI, a CA split can redistribute records across areas. FREESPACE sets aside room during appropriate load and insert processing. Record the effective LISTCAT values, especially when the original definition relied on SMS defaults.

Keep the record format, key and business results fixed while comparing candidate allocations or permissible upstream ordering. Measure the space trade-off and both insert and lookup behavior. Confirm unchanged keyed rows and balances. Choose a controlled rebuild and cutover only if measured improvement supports the space and run-window cost.

**Follow-up questions**

- **Would changing FREESPACE immediately refill the active areas with room?** A metadata change does not physically redistribute all existing data. Observe the new attributes and test them under a fresh load and the representative workload before claiming equivalent reorganization.
- **Which claim can the three-account classroom fixture support?** It can prove key order and outcome equivalence. Performance and allocation choices need a representative volume and insertion pattern.

Related candidate accounts. [Capgemini Mainframe Developer interview account · Pune · September 2012](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-pune-september-1-2012-no-offer-neutral-95c657d4/) · [Ankit Raj · Citi Mainframe Developer interview account](https://www.linkedin.com/posts/ankit-raj55_interviewexperience-citibank-mainframedeveloper-activity-7346021053652979713-dkHi)

Technical references. [IBM z/OS DFSMS · DEFINE CLUSTER optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dcp-optional-parameters) · [IBM z/OS DFSMS · Attributes group in LISTCAT output](https://www.ibm.com/docs/en/zos/3.2.0?topic=fields-att-attributes-group) · [IBM Support · IDCAMS LISTCAT record count discrepancy](https://www.ibm.com/support/pages/idcams-listcat-record-count-discrepancy) · [IBM z/OS DFSMS · REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro)

#### MNT-07 · Introduce a larger record while 34-byte consumers stay live

Workshop scenario

A classification adds four display bytes after the amount. Old readers still use the 34-byte KSDS. The next deployment cannot promote all consumers together. Propose a compatibility plan with a way to exercise the restore path.

**Detailed answer**

Inventory readers, writers, extract jobs and their selected DSNs. Record the existing field positions and keep the old 34-byte contract available until those consumers transition. Define a distinct fixed 38-byte cluster for the new record version. The unchanged account key stays at length five and offset zero. Give the new record version its own copybook and route so that an old compiled FD cannot silently process the new target.

Use a controlled converter to emit 38-byte logical rows and explicitly assign the approved classification or send unknown values to review. Then use REPRO to copy the prepared record images into the new cluster. Use a stable snapshot and specify a single authoritative writer or a tested synchronization mechanism for the coexistence period.

Read back the two representations by key and compare the original 34 bytes and the new classification. Rehearse switching both launch paths and verify the effective DSN and executable. If the new route receives writes, establish how those writes are reconciled before reverting to an older data version.

**Follow-up questions**

- **Why review the output FB length separately?** An extract may remain on its existing 34-byte contract even when its KSDS input becomes 38 bytes. Check both interface definitions and each consumer's assumptions.
- **How would you catch a conversion that accidentally cuts the name short?** Compare the preserved first 34 bytes for every key, including right-padding and position 25. Add test rows with a name occupying all 20 bytes and amounts at usable boundaries.

Technical references. [IBM Enterprise COBOL · Common file processing facilities](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-common-processing-facilities) · [IBM z/OS DFSMS · DEFINE CLUSTER optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dcp-optional-parameters) · [IBM z/OS DFSMS · Attributes group in LISTCAT output](https://www.ibm.com/docs/en/zos/3.2.0?topic=fields-att-attributes-group) · [IBM z/OS DFSMS · REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro) · [IBM z/OS · Using symbolic names with DD statements](https://www.ibm.com/docs/en/zos-basic-skills?topic=do-jcl-dd-statements-advantages-using-symbolic-names)

#### MNT-08 · Validate a maintenance job against CICS sharing rules

Workshop scenario

An inherited nightly updater does OPEN I-O on a bank KSDS. CICS now keeps the file open under RLS. The workaround proposed during testing changes DISP=OLD to DISP=SHR and raises SHAREOPTIONS. How do you review the proposed fix?

**Detailed answer**

Record the actual allocation and OPEN failure, the active CICS FILE definitions, the KSDS catalog LOG and SHAREOPTIONS, and what access modes were requested for both callers. DISP controls JCL allocation. VSAM uses its own access and recovery rules to determine which OPEN requests are compatible. IBM's mixed-mode rules preclude a non-RLS writer while the cluster is open with RLS.

Agree an operating model with the owners. One option is an approved exclusive batch window with the CICS resources coordinated according to site procedure. Another is a supported writer design using the appropriate recoverable services and access modes for that installation. Keep the current serialization until the new design is proven. Test reader and writer behavior across all regions involved and capture actual conflicts and recovery behavior.

Exercise two writers against the same account on a private test fixture, including a failed update and a completed earlier update. Compare the resulting values and records against the agreed serialization and recovery policy. Restore the known operating model if any participant can open or update outside it.

**Follow-up questions**

- **Is permitted mixed-mode input evidence that mixed-mode output also works?** IBM describes limited combinations for non-RLS input with RLS use. Check the requested update combination, the cross-region settings and recoverability separately.
- **What evidence would you hand to a storage or CICS specialist?** Give the exact cluster and FILE resource names, involved regions, access modes, effective DISP and SHAREOPTIONS, log attributes, message details and timestamps.

Technical references. [IBM z/OS DFSMS · RLS access rules](https://www.ibm.com/docs/en/zos/3.2.0?topic=sharing-rls-access-rules) · [IBM z/OS DFSMS · Cross-region share options](https://www.ibm.com/docs/en/zos/3.2.0?topic=sharing-cross-region-share-options) · [IBM CICS TS · FILE resource definitions](https://www.ibm.com/docs/en/cics-ts/6.x?topic=attributes-file-resource-definitions) · [IBM CICS TS · Recovery for VSAM files](https://www.ibm.com/docs/en/cics-ts/6.x?topic=files-recovery-vsam)

### 9–12 years

#### MNT-09 · Cut over a base cluster and its access paths as one release

Workshop scenario

A rebuilt bank master passed byte-for-byte base reconciliation. Batch resolves the new cluster but a CICS inquiry still uses a name path related to the prior base. Plan the promotion gates and a safe fall-back decision.

**Detailed answer**

Treat the executable, primary DD route, CICS FILE resources, base, AIX and PATH relationships as one change. Inventory every reader and writer, including already-open resources and any procedure defaults. Pin the old and candidate versions. Stage the candidate by loading a verified snapshot under a coordinated writer window and building its own AIX and path. Compare catalog associations and base content before considering a switch.

Hold writes while changing the selected version and proving it through each live launch path. Ensure the opened inquiry resources point to the intended new path and its AIX relates to the intended new base. Test primary lookup for 30003 and the name-path lookup from the real application entry points, recording actual identities, retrieved values and completion conditions. The technical owners confirm the route and the data owner accepts business reconciliation before enabling writes.

Define the fall-back boundary before promotion. Before writes resume, a failed path test can restore the known pair of routes. After writes resume, reconcile their effects with the recovery and business owners before making an older cluster writable. Retain both sets of objects and the evidence for that decision.

**Follow-up questions**

- **Can byte comparison of the two bases establish what CICS has open?** Inspect the active CICS FILE resources and run a lookup through the actual application route. Use byte comparison to verify the selected version's data.
- **What would you use as a hold criterion?** An unmatched base-to-path relation, an unconfirmed writer, failed reconciliation or inability to account for post-switch writes all leave the change on hold.

Technical references. [IBM z/OS · Using symbolic names with DD statements](https://www.ibm.com/docs/en/zos-basic-skills?topic=do-jcl-dd-statements-advantages-using-symbolic-names) · [IBM z/OS DFSMS · DEFINE ALTERNATEINDEX optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dap-optional-parameters-1) · [IBM z/OS DFSMS · DEFINE PATH optional parameters](https://www.ibm.com/docs/en/zos/3.1.0?topic=dpp-optional-parameters) · [IBM z/OS DFSMS · Building an alternate index](https://www.ibm.com/docs/en/zos/3.2.0?topic=dai-building-alternate-index) · [IBM z/OS DFSMS · Printing the contents of a data set](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-printing-contents-data) · [IBM CICS TS · FILE resource definitions](https://www.ibm.com/docs/en/cics-ts/6.x?topic=attributes-file-resource-definitions) · [IBM CICS TS · Recovery for VSAM files](https://www.ibm.com/docs/en/cics-ts/6.x?topic=files-recovery-vsam)

#### MNT-10 · Change the account key without silently merging accounts

Workshop scenario

The bank wants to move from a five-byte account ID to a two-character branch plus that ID. Several existing requests omit the branch. How do you migrate the KSDS while protecting identity, access order and downstream compatibility?

**Detailed answer**

Start with an authoritative mapping from old account ID to branch and new key. In the proposed 36-byte layout the new prime key is positions 1–7, so define the separate target using KEYS(7 0) and fixed RECORDSIZE(36 36). If the branch is absent or ambiguous, isolate the old record for business resolution. Review whether legacy requests lacking the branch can still be translated unambiguously across all active accounts.

Extract a stable snapshot, transform the keys and sort by the full new key using the host's agreed collation. Reject missing or duplicate new keys before loading. Validate a one-to-one mapping, the complete transformed record, the per-key cents and the expected sort order. An unchanged total alone cannot catch merged accounts. Redesign any dependent AIX keys using the new byte offsets and rebuild over the new populated base.

Version copybooks, lookup services, batch controls and reports together. Rehearse point lookups, branch range boundaries, name access, both interfaces and an interrupted conversion. Keep the old authoritative route until the owners accept the mapping and verify recovery of post-cutover transactions.

**Follow-up questions**

- **Would REPRO alone convert a five-byte account key into the new business key?** It copies logical records. Populate the branch, check the new key and create correctly ordered input in the transformation step before loading.
- **What name offset would the AIX use with this layout?** The name follows the seven-byte key, so use KEYS(20 7) for name length 20 at zero-based offset seven. Review the new AIX record size independently of the base record size.

Technical references. [IBM z/OS DFSMS · DEFINE CLUSTER optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dcp-optional-parameters) · [IBM z/OS DFSMS · REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro) · [IBM z/OS DFSMS · DEFINE ALTERNATEINDEX optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dap-optional-parameters-1) · [IBM z/OS DFSMS · Building an alternate index](https://www.ibm.com/docs/en/zos/3.2.0?topic=dai-building-alternate-index) · [IBM z/OS DFSMS · Attributes group in LISTCAT output](https://www.ibm.com/docs/en/zos/3.2.0?topic=fields-att-attributes-group)

#### MNT-11 · Approve a rebuild when catalog and logical counts disagree

Workshop scenario

A test rebuild improves the batch window. LISTCAT statistics imply fewer records on the candidate than on the source. Operations wants to release because EXAMINE reports clean and a control total matches. What investigation and evidence should govern your decision?

**Detailed answer**

Tie both reports to the precise cluster and capture time. Check for active writers and whether catalog statistics are marked with the asterisk that IBM documents as potentially inaccurate. Where necessary, take consistent logical exports of the approved snapshot and candidate using the site procedure. An apparently sound structure and a matching sum allow differences in individual rows.

Compare keys and complete logical record images using the same layout, count missing and extra keys, compare per-account amounts and validate the alternate path against the base. Record physical diagnostics and logical evidence independently so a catalog statistics anomaly can be investigated without mistaking it for confirmed lost data. Make ownership of any exception explicit.

Re-run the timed workload under comparable conditions and preserve the pre-change baseline. Promote only after the data owner accepts the exact reconciliations and the release owner accepts both the performance and recovery evidence. If the snapshots differ, preserve both, identify the first divergent key and trace the copy before another rebuild.

**Follow-up questions**

- **Could matching outputs and different catalog estimates both be legitimate?** Yes. Confirm the snapshot timing, catalog qualifier, count caveats and complete logical comparison before assigning cause.
- **Which checks remain relevant for a reused operational AIX after a rebuild?** Confirm that any approved target AIX is associated with the new base, its build and maintenance were successful, and alternate access returns the complete expected primary-key set.

Technical references. [IBM Support · IDCAMS LISTCAT record count discrepancy](https://www.ibm.com/support/pages/idcams-listcat-record-count-discrepancy) · [IBM z/OS DFSMS · Attributes group in LISTCAT output](https://www.ibm.com/docs/en/zos/3.2.0?topic=fields-att-attributes-group) · [IBM Support · Collecting evidence for a broken VSAM data set or index](https://www.ibm.com/support/pages/collecting-documentation-broken-vsam-data-set-andor-index-trap-dump) · [IBM z/OS DFSMS · REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro) · [IBM z/OS DFSMS · Building an alternate index](https://www.ibm.com/docs/en/zos/3.2.0?topic=dai-building-alternate-index) · [IBM z/OS DFSMS · Printing the contents of a data set](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-printing-contents-data)

#### MNT-12 · Prevent a prepared batch balance from overwriting an online credit

Workshop scenario

The clean banking proposal for 20002 changes 500.00 to 650.00. While staging the proposal, CICS posts an authorized 25.00 credit, so the current master shows 525.00. The batch program is about to replace it with the prepared 650.00. What must the maintenance change protect?

**Detailed answer**

Specify the business operation first. The fixture's proposal is an absolute after-image calculated from the 500.00 opening balance. Applying it to a later 525.00 version can lose the online credit. Record the input identity, opening or version expected by the computation and the business transactions that produced the proposal. Treat the mismatch as a conflict even if the subsequent VSAM write could succeed.

Use a coherent update boundary. Options include one authorized writer under a batch window or a supported transactional service that reads the current record for update, validates the expected version and applies a business-approved recalculation. If the original operation is confirmed to be a 150.00 credit that has not already been applied, 675.00 is the reconciled result. A stale proposal alone cannot establish either fact.

Exercise two interleavings and an interrupted run against a private cluster. Ensure conflicts leave committed online changes intact, verify downstream audit evidence, and test the agreed duplicate protection using durable transaction identities. A VSAM close, a batch step RC, and backout of a current CICS unit of work answer different questions about durability.

**Follow-up questions**

- **Will holding a record lock only during REWRITE make a stale proposal current?** A lock serializes access within its scope. Validate the observed state against the expected version or recalculate under the supported read-for-update boundary before replacing the record.
- **How would you prove the same 150.00 credit applied exactly once?** Tie the authorized transaction identity to durable posting and recovery evidence. Read back the balance against known intervening activity and prove retries recognize the already-applied ID.

Technical references. [IBM z/OS DFSMS · RLS access rules](https://www.ibm.com/docs/en/zos/3.2.0?topic=sharing-rls-access-rules) · [IBM CICS TS · Using CICS commands to update records](https://www.ibm.com/docs/en/cics-ts/6.x?topic=operations-updating-records) · [IBM CICS TS · CICS backward recovery](https://www.ibm.com/docs/en/cics-ts/6.x?topic=processing-cics-backward-recovery-backout) · [IBM CICS TS · Recovery for VSAM files](https://www.ibm.com/docs/en/cics-ts/6.x?topic=files-recovery-vsam) · [IBM Enterprise COBOL · REWRITE statement](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=statements-rewrite-statement)

## Production Support

### 2–4 years

#### SUP-01 · Trace a failed OPEN to the resolved KSDS

Workshop scenario

The overnight bank enquiry job ends at RC 8. Its first message is OPEN INPUT BANKKSDS file status 35. The application team can see a data set with the expected name. Where do you look first?

**Detailed answer**

Capture the scheduler run and business date, JES job and step, program and load-library version, the first failing operation and file status, any extended VSAM feedback, and the accompanying allocation messages. Follow the COBOL assignment to BANKKSDS in the expanded PROC and overrides. Identify the resolved cluster, system and catalog context. An entry that exists in another environment or a component with a similar name proves little about this OPEN.

Status 35 means the nonoptional file was unavailable at OPEN. Check for a missing or wrong DD, a wrong version, an incomplete initialization or load, and the exact system diagnosis. An allocation failure can prevent the application step from starting at all. If the actual finding is status 39, compare the load module's file contract against cluster organization, prime key length and offset, and record format and length.

Use retained spool and catalog evidence to route the issue to JCL, storage or application ownership. Once the cause is corrected, validate a controlled read of account 10001 and record the resolved version before clearing the dependent job hold.

**Follow-up questions**

- **Why retain status immediately after the failed OPEN?** Each file operation updates its status. Capture the failure before another operation can replace it. A site-standard second status field can preserve the more specific VSAM feedback.
- **Should you bypass the failure by routing to the previous account master?** Only when the owning runbook approves that version for the current business date and the consumers accept it. Keep the incident hold if version identity or business currency is unresolved.

Technical references. [IBM Enterprise COBOL · Common processing facilities and file status values](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-common-processing-facilities) · [IBM Enterprise COBOL · Using VSAM status codes](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=operations-using-vsam-status-codes-vsam-files-only) · [IBM Enterprise COBOL · Opening an empty file](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=rrds-opening-empty-file)

#### SUP-02 · Distinguish an empty KSDS from a missing account

Reported topic

An operator sees three incidents described as an empty account master. One unload returned zero rows, one OPEN failed, and one keyed READ of 99999 returned 23. Which evidence would establish that a run truly used an empty file?

An IBM senior mainframe candidate in Chennai lists empty-file checking and VSAM as separate interview topics. The status comparisons and banking fixture are workshop additions.

**Detailed answer**

Read the original messages and identify the exact operation and data set for each incident. A successful open of a previously loaded KSDS followed by the first sequential retrieval reaching 10 is evidence of end of file for that pass. An expected-key READ returning 23 says that key was absent. In this fixture, 99999 is deliberately absent while 10001, 20002 and 30003 are valid keys. The lookup result alone cannot establish the population of the file.

A cataloged but never-loaded KSDS has special open rules. A failed OPEN is an availability or initialization problem to trace using its status, allocation and the previous load evidence. Check the unload step and its RC to establish that a zero-count extract truly came from the intended cluster. Cross-check the load receipt and current version.

A planned bank snapshot should contain three records and a known balance total. Hold publication when an otherwise successful zero-row read breaches that contract. Record whether the problem is missing data, unexpected initialization, or misuse of a point lookup as a count.

**Follow-up questions**

- **Is LISTCAT enough to prove zero logical rows?** Use LISTCAT for the object identity and its observed statistics. Check the result of an authorized fresh logical read or unload of the exact version and reconcile with the expected keys. Some catalog statistics can be stale or incomplete.
- **What would you test first for the workshop fixture?** Confirm the DSN and the successful LOAD step. Try 10001 through the intended base lookup and compare a full read of all three opening records. Treat 99999 as the planned negative control.

Related candidate accounts. [IBM senior mainframe candidate account · Chennai, December 2023](https://www.jointaro.com/interviews/companies/ibm/experiences/senior-mainframe-developer-chennai-december-20-2023-accepted-offer-positive-2156cc3a/)

Technical references. [IBM Enterprise COBOL · Common processing facilities and file status values](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-common-processing-facilities) · [IBM Enterprise COBOL · Opening an empty file](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=rrds-opening-empty-file) · [IBM Support · IDCAMS LISTCAT record count discrepancy](https://www.ibm.com/support/pages/idcams-listcat-record-count-discrepancy)

#### SUP-03 · Investigate S0C7 after a successful account READ

Reported topic

A bank reporting step reads account 20002 from BANKKSDS with status 00 and then ends with S0C7 while using its balance. What do you inspect, and what would you protect while investigating?

A Tech Mahindra candidate in Chennai recalls a question about S0C7 and how they had dealt with it. The candidate lists VSAM separately. The KSDS record and overnight failure are workshop adaptations.

**Detailed answer**

Retain the failing record version, application spool, dump, module identity and compiler listing. Match the failing instruction offset to the compiled COBOL operation and identify the actual operand. Status 00 establishes that VSAM delivered a record. It does not validate the numeric bytes in an application field. Inspect the raw record in a restricted copy and compare it with the deployed FD and the sending layout.

For the 34-byte workshop record, positions 26 through 34 hold nine unsigned display digits in cents. The opening balance for 20002 should be 000050000. Determine whether the bytes are invalid on disk, a later MOVE or overlay corrupted storage, or a different compiled layout or transfer conversion caused a valid record to be misread. Source and compiled versions matter more than the current copybook in a library.

Preserve the original and any partial outputs. Reproduce with the same raw record and the approved diagnostic compiler settings in test. A proposed fix must accept real zero, report an invalid amount and respect the application's restart boundary before an owner approves a rerun.

**Follow-up questions**

- **Would you replace unreadable balances with zero to meet the batch window?** Escalate the business exception. Zero is a valid value for 30003 and overwriting malformed values would hide possible financial impact. Require a data correction or explicit rejection disposition with reconciliation.
- **What can NUMCHECK add?** In a controlled build it can locate invalid numeric operands and identify a data item or source line, subject to compiler options. Keep the original dump and validate raw input at the actual program boundary.

Related candidate accounts. [Tech Mahindra mainframe candidate account · Chennai, June 2021](https://www.jointaro.com/interviews/companies/tech-mahindra/experiences/mainframe-engineer-chennai-tamil-nadu-june-1-2021-accepted-offer-positive-d1b7ea21/)

Technical references. [IBM Enterprise COBOL · Common processing facilities and file status values](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-common-processing-facilities) · [IBM Enterprise COBOL · NUMCHECK](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=options-numcheck)

#### SUP-04 · Check what survived before choosing a restart step

Reported topic

The KSDS setup job cataloged the private base in DEFBASE. LOADBASE then failed in allocation before REPRO started. The scheduler suggests restarting at LOADBASE. What makes that a valid decision?

A NatWest Mainframe Support candidate in Gurgaon recalls JCL restart choices and COND parameters. The KSDS job, private names and evidence required for a safe restart are workshop additions.

**Detailed answer**

Find the failed allocation in JES and prove LOADBASE did not execute REPRO. Record the original run identifier and check the actual definitions it used. Verify that the private cluster still exists with KEYS(5 0), a 34-byte layout and a state consistent with an empty initial target. Confirm that the verified FB 34 input was retained under the same immutable version. An unretained temporary DD from the first run would require a different entry point.

Correct the allocation cause and evaluate the revised job or approved recovery procedure as JES will execute it. RESTART selects a starting location. Prior steps will not recreate their outputs. A LOADBASE nested inside a condition over DEFBASE needs careful treatment because the skipped defining step cannot supply this run's result. Check the shop's restart handling and confirm the intended step will really run.

After copying, unload privately and compare keys, count and all bytes with the authorized source. Record both job IDs and release the next step only after verification. If any prior copy might have started, treat the target as suspect and use the approved fresh-target path.

**Follow-up questions**

- **Which three configuration values go on the restart ticket?** Record the exact resolved input name, target cluster name and chosen job/step entry point. Include the business date, run IDs and evidence that the target is empty and the step can run under the restart logic.
- **What if LOADBASE entered IDCAMS and copied one record?** Preserve the target and spool. An in-place rerun can meet a duplicate or produce a mixture. Use the documented recovery choice, usually a fresh private cluster rebuilt from the verified input in this workshop.

Related candidate accounts. [NatWest Mainframe Support candidate account · Gurgaon, June 2017](https://www.jointaro.com/interviews/companies/natwest/experiences/mainframe-support-gurgaon-haryana-june-1-2017-accepted-offer-positive-9b7e834b/)

Technical references. [IBM z/OS JCL · RESTART parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=parameters-restart-parameter) · [IBM z/OS DFSMS · IDCAMS REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro)

### 5–8 years

#### SUP-05 · Hold a byte-identical proposal with the wrong provenance

Workshop scenario

The scheduler shows that BANK17 ran twice for the same business date. Both ACCTOUT files hold the three expected balances. One came from PAY RC 4 and one from PAY RC 0. A teammate wants to load whichever sequential output finishes copying first. What do you do?

**Detailed answer**

Retain both outputs by job ID, input version and exact DD. HOLD came from the run that read 12 inputs, accepted 4 and rejected 8. The clean run has 4 inputs, 4 accepted and zero rejects, with PAY RC 0 and CANDIDAT. Capture each run's REPORT, AUDIT, REJECTS, ACCTOUT and decision notice. The same final account values can arise from those very different input and control results.

Use only the verified eligible run as the candidate for the Module 03 recovery flow. Require an exact physical handoff to CLEANOUT and compare with the independently expected 34-byte rows before freezing. Check cents for the three accounts at 900.00, 650.00 and 123.45, and verify 1,673.45 total with no unexpected keys. Keep the held output as evidence and link its disposition to the rejected transactions.

Report that the clean file is eligible for review. Ledger release still requires the workflow owner to approve publication. Record the handoff location and identity so the next shift can identify the chosen candidate without using timestamps alone.

**Follow-up questions**

- **What does an equal-file comparison prove by itself?** The compared extracts have equal logical records under that comparison. It does not establish which job generated the candidate, whether all source rows were handled, or whether the candidate was approved for release.
- **If the clean AUDIT is unavailable, can the balances substitute?** Keep publication held until the missing run evidence is recovered or the application and business owners approve a documented reprocessing path. The identical balances are precisely why the missing provenance matters.

Technical references. [IBM z/OS DFSMS · IEBCOMPR utility](https://www.ibm.com/docs/en/SSLTBW_3.2.0/pdf/idau100_v3r2.pdf#page=61) · [IBM z/OS DFSMS · IDCAMS REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro)

#### SUP-06 · Resolve a batch wait while CICS holds the master

Workshop scenario

The KSDS posting job waits at allocation for BANKKSDS during a handover. CICS still has the master open and a read-only report is also scheduled. An operator suggests changing the posting DD from DISP=OLD to DISP=SHR. How do you resolve the wait?

**Detailed answer**

First identify the waiter and the current holders from the exact data set name, JES or console messages, and site serialization tools. Determine whether the wait is an allocation enqueue or a failure after OPEN. Check the posting program's open mode, the CICS file definition and its status, other job windows, and the expected ownership of the cycle. Capture the actual cross-region and cross-system SHAREOPTIONS and verify which access mode each caller uses.

DISP affects allocation. It does not itself supply safe overlapping writers, consistent buffers, or record-level locking. If posting requires an exclusive offline update, coordinate a supported close or drain with CICS and the scheduling owners, check for other openers, and then submit the approved run. A waiting job that has not opened the file has a different recovery decision from a posting job that already made writes.

At handover give the holder, expected release time, downstream impact and stop criteria. After execution reconcile the changes, verify the right version was used, and ask the online owner to confirm reopening before resuming the dependent report.

**Follow-up questions**

- **What if the morning report has DISP=SHR and only opens for input?** Check the actual writer and catalog sharing rules and ask what snapshot consistency the report needs. Concurrent access may be permitted and still yield observations from different points in the update, which is insufficient for a controlled close-of-day report.
- **How do you separate a wait on allocation from a lock on one account?** An allocation failure appears before application I/O and names the resource or volume in the system output. Record contention is associated with an issued request and the site's access mode and lock diagnostics. Capture the time and operation before choosing a remedy.

Technical references. [IBM z/OS DFSMS · Cross-region share options](https://www.ibm.com/docs/en/zos/3.2.0?topic=sharing-cross-region-share-options) · [IBM z/OS DFSMS · RLS access rules](https://www.ibm.com/docs/en/zos/3.2.0?topic=sharing-rls-access-rules) · [IBM Enterprise COBOL · Using VSAM status codes](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=operations-using-vsam-status-codes-vsam-files-only)

#### SUP-07 · Investigate an interrupted close before selecting a recovery tool

Reported topic

The account writer was cancelled during a system incident. The next shift sees an improperly closed indication and a structural check with messages. A coworker proposes running VERIFY RECOVER while online users still have the file open. What is your response?

The Pune candidate lists a question about the purpose of IDCAMS VERIFY. The interrupted banking job, concurrent openers and choice of RECOVER are workshop details.

**Detailed answer**

Keep update and downstream release held and capture the original abend or cancel, time, job and step, cluster identity, messages and available backup version. Inventory openers on all relevant systems and coordinate with the application and storage owners. Preserve the incident evidence and follow the site's exclusive recovery procedure for the affected cluster, including any associated paths.

Use the messages to distinguish close or end-of-data issues from an ongoing defect. IDCAMS VERIFY can update cataloged end-of-data information. VERIFY RECOVER can complete or back out certain interrupted internal VSAM operations. These utilities do not reconcile missing accounts or reconstruct application changes. RECOVER requires the file to be closed elsewhere across the systems involved. An open elsewhere is a reason to stop and coordinate, not to force a job through.

After authorized handling, inspect EXAMINE index and data results for remaining structural issues. Reconcile a logical copy against the approved pre-image, source or journal. If corruption remains, preserve the source and restore or rebuild a separate version under the owning recovery procedure instead of issuing repeated commands.

**Follow-up questions**

- **EXAMINE reports no structural errors. Is it safe to resume the next batch?** Require both the structural evidence and business completeness checks. Compare the expected accounts, balances and durable application boundary before the owner releases the batch.
- **Does plain VERIFY make no changes?** IDCAMS VERIFY is a maintenance action. It can update catalog information on close. Preserve evidence before executing it and apply the runbook's access rules.

Related candidate accounts. [Capgemini Mainframe Developer candidate report · Pune, September 2012](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-pune-september-1-2012-no-offer-neutral-95c657d4/)

Technical references. [IBM z/OS DFSMS · Checking catalogs and data sets for problems](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-checking-problems-in-catalogs-data) · [IBM z/OS DFSMS · Processing improperly closed data sets with VERIFY](https://www.ibm.com/docs/en/zos/3.2.0?topic=recovery-using-verify-process-improperly-closed-data-sets) · [IBM z/OS DFSMS · IDCAMS REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro)

#### SUP-08 · Find why a customer lookup disagrees with the primary key

Workshop scenario

After an approved account name change, a direct read by account ID returns the new name. Searching through NAMEPATH misses that same account, while the other two training accounts are still available. How do you isolate the defect?

**Detailed answer**

Capture the caller and operation, exact base and path DSNs, the actual name bytes from the primary-key read, and the lookup key including its blank padding. Trace PATH to NAMEX and NAMEX back to the expected base. Compare the alternate-key layout KEYS(20 5) against positions 6 through 25. Check if the search used a different encoding, generation or key and whether duplicate names are valid in the NONUNIQUEKEY index.

If the base version and lookup bytes agree, examine when the AIX was built and what opens and changes followed. Check UPGRADE or NOUPGRADE and the path's update behavior if a writer used a path. UPGRADE applies to a built alternate index and the correct upgrade set. Check the change job's completion and any AIX-related messages. A failed lookup proves a disagreement to diagnose, with several possible causes.

Under the approved quiet window, build or restore the correct index from a consistent base. Validate lookups for the new and old names, the unaffected accounts, and key-to-account associations. Reopen consumers only when their expected path points to the verified index and base.

**Follow-up questions**

- **What proves the base report alone is insufficient?** A primary-key read and a path lookup traverse distinct structures. The first proves the base record exists. The second must prove that the AIX points to the same record through the expected alternate bytes.
- **What do you compare when a name maps to multiple accounts?** Check the complete set of primary keys expected for the full padded name and ensure every returned base row uses those name bytes. Compare membership instead of depending on a particular order among equal names.

Technical references. [IBM z/OS DFSMS · Using alternate indexes](https://www.ibm.com/docs/en/SSLTBW_2.4.0/pdf/idad400_v2r4.pdf#page=155) · [IBM z/OS DFSMS · Building an alternate index](https://www.ibm.com/docs/en/zos/3.2.0?topic=dai-building-alternate-index)

### 9–12 years

#### SUP-09 · Choose a recoverable boundary with partial writes and unproven receipts

Workshop scenario

After a failed posting run a private KSDS holds Grace's proposed balance, while Alan and Ada remain at opening values. Only some application receipts are durable, no publisher acknowledgement exists, and the downstream reporting window closes in 20 minutes. Which recovery strategy do you authorize?

**Detailed answer**

Freeze the publisher and preserve the partial target, its exact inputs, audit and JES spool. Establish the last verified pre-image and a trustworthy immutable candidate after mapping the disposition of each event. Some changed accounts prove writes occurred. They do not prove which complete transaction sequence ran. In a nontransactional batch, verify the application's durable boundary instead of assuming an ABEND rolled back earlier VSAM writes or that the latest checkpoint matches the file.

If the clean proposal is authenticated and reconciled, use the Module 03 model to load its absolute after-images into a fresh private target. Verify shape, every key, every balance, totals and evidence that no published version has escaped. The old partial target stays available for investigation. If there is no verifiable full successor, restore the approved pre-image separately and replay from the proven event boundary under the application's duplicate checks and journal rules.

Document the decision with the incident lead and business owner. Set a cutoff based on verification time and validated downstream dependencies. If the release criteria cannot be met, communicate the delay and keep the hold.

**Follow-up questions**

- **Why not replay every delta with REPLACE?** REPLACE controls what REPRO does for duplicate keys. It does not turn application debits and credits into exactly-once operations or remove unrelated records. The strategy depends on which events already affected the master.
- **Does the right 1,673.45 total make the candidate ready?** Require exact key membership and per-key amounts as well as the total. An offsetting error can produce an apparently correct sum. Match the causal run, inputs, audit and release requirement before activation.

Technical references. [IBM z/OS DFSMS · IDCAMS REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro) · [IBM Data Replication · VSAM units of recovery](https://www.ibm.com/docs/en/idr/11.4.0?topic=vssp-vsam-units-recovery) · [IBM z/OS DFSMS · IEBCOMPR utility](https://www.ibm.com/docs/en/SSLTBW_3.2.0/pdf/idau100_v3r2.pdf#page=61)

#### SUP-10 · Identify why KSDS batch latency doubled after month-end

Workshop scenario

The account load still completes, but elapsed time went from 10 to 22 minutes. A LISTCAT capture shows more CI and CA splits than last month and the night shift wants an immediate rebuild. How do you make a defensible recommendation?

**Detailed answer**

Compare the same operation, data-set version and measurement window. Break down elapsed time, CPU, I/O counts, response time, waits, workload overlap and input volume. Normalize splits by inserts or updates over that window and check whether a reorganization or catalog refresh changed the baseline. Compare key distribution, sequential versus direct access, and the active buffers and access mode. A raw historical total by itself does not identify the cause.

Examine whether growth or insert patterns caused space pressures, whether slower I/O coincided with contention or other jobs, and whether a new program changed batch access. Test one defensible factor at a time in a private representative copy. A proposed space or buffer adjustment needs both a measurable baseline and a correctness check. A planned unload and reload may recover physical layout, with an approved snapshot and AIX/path recovery if applicable.

Tell the duty owner what evidence supports or rejects each hypothesis, the action's expected gain, and its outage window and backout point. Compare both throughput and business output after a change before recommending regular tuning.

**Follow-up questions**

- **What if splits over the same interval stayed low while DASD response time rose?** Investigate storage latency, contention and the I/O access pattern with the storage team. An immediate reorganization is poorly supported by that evidence. Verify trend and compare with other files on the same storage resources.
- **What risk comes with a generous FREESPACE setting?** It reserves room for future inserts but can use more space and make scans read more CIs. Test against the actual load and access pattern before applying it to the production definition.

Technical references. [IBM OMEGAMON for Storage · Identify excessive CI and CA splits](https://www.ibm.com/docs/en/om-stor/5.5.0?topic=feature-identify-vsam-datasets-excessive-caci-splits) · [IBM Enterprise COBOL · Improving VSAM performance](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-improving-vsam-performance) · [IBM Support · IDCAMS LISTCAT record count discrepancy](https://www.ibm.com/support/pages/idcams-listcat-record-count-discrepancy)

#### SUP-11 · Recover a mixed-access file after a sysplex incident

Workshop scenario

Two CICS regions share the account KSDS under RLS. Following a sysplex incident some updates appear committed, one transaction is unresolved and the next batch REPRO wants to read the master. Who owns the decision and how do you establish a consistent extract point?

**Detailed answer**

Collect the base and path identities, sysplex and system member statuses, time window and the symptoms for each client. Identify the access mode, readers and writers, and the file's logging and recoverability setup. Ask the CICS or transaction manager owners for the unresolved unit status and log evidence. Establish whether batch activity used a recoverable transaction-manager path such as DFSMStvs or a nontransactional VSAM access model.

Coordinate the freeze or supported quiesce with the CICS, storage and application owners. RLS supplies record serialization and shared caching. Business consistency depends on the relevant unit and the exact access setup. IDCAMS REPRO opens in non-RLS mode even if an RLS DD keyword is present. An allowed mixed-mode open would still need a defined consistent point and authorized coordination. Avoid opening the production master opportunistically while the transaction outcome is unknown.

Identify the documented recovery owner and obtain confirmation of the resolved unit and durable changes. Request an approved consistent extract, and reconcile it with event receipts and the business date. Record who authorized reopening, which jobs can continue and what still requires investigation.

**Follow-up questions**

- **Does DISP=SHR make the AMS extract an RLS reader?** DISP controls allocation and REPRO uses non-RLS access. Check the supported mixed-access rule and consistency plan. Confirm the snapshot or quiet window with the owner before relying on the extract.
- **What evidence is needed before stating the cut reached a recoverable commit boundary?** Use the owning transaction manager's logged unit outcome with matched application receipts and the exact data-set version. Where mixed modes are present, separately reconcile effects outside that transaction unit.

Technical references. [IBM z/OS DFSMS · RLS access rules](https://www.ibm.com/docs/en/zos/3.2.0?topic=sharing-rls-access-rules) · [IBM z/OS DFSMS · IDCAMS REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro) · [IBM Data Replication · VSAM units of recovery](https://www.ibm.com/docs/en/idr/11.4.0?topic=vssp-vsam-units-recovery)

#### SUP-12 · Coordinate restore and cutover after a stale version reached consumers

Workshop scenario

The account job published a structurally valid but stale private KSDS. The settlement report consumed it, and CICS opens by both base key and name path. A backup is available from before the incident. How do you contain and recover without creating a second inconsistent release?

**Detailed answer**

Record the business date, incorrect cluster and path versions, publisher run and every acknowledged consumer, including online opens. Stop further consumption and retain the stale release and its report as evidence. Establish the authoritative snapshot, business point-in-time and required replay window. Confirm whether the backup holds a complete VSAM sphere or a logical record copy requiring new definitions and AIX/path rebuild. In either case validate that the source identity is the intended one.

Stage a distinct restored or rebuilt target and confirm key and record definitions, exact balances and key coverage, path relationships and online lookup behavior. Inventory batch and CICS bindings so an approved coordinated cutover moves all callers consistently. Define the backout point and the first action that makes backout require new business reconciliation. The settlement owner must decide whether to reverse, replace or restate the already-issued report.

Use a single identified release version and reconcile consumer acknowledgements to it. Document evidence, owner and stop conditions. Reopen consumers in the agreed order only after application, storage and settlement owners accept their checks.

**Follow-up questions**

- **What changes if the backup contains only the base cluster or a row copy?** Recover the full row set and explicitly rebuild and validate the proper AIX and path definitions on the target. The online name lookup is an independent acceptance check even when base reads and counts pass.
- **Why does changing the live DD back to yesterday's version fail to complete the incident?** It may restore a view for new jobs, while prior consumers still hold outputs from a different version. Resolve each consumer's already-applied effects and verify any new writes before selecting a backout.

Technical references. [IBM z/OS DFSMSdss · Dumping VSAM spheres](https://www.ibm.com/docs/en/SSLTBW_2.4.0/pdf/adru000_v2r4.pdf#page=77) · [IBM z/OS DFSMS · IDCAMS REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro) · [IBM z/OS DFSMS · Using alternate indexes](https://www.ibm.com/docs/en/SSLTBW_2.4.0/pdf/idad400_v2r4.pdf#page=155) · [IBM z/OS DFSMS · Checking catalogs and data sets for problems](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-checking-problems-in-catalogs-data)

## Mock interviews

Choose the row for your role and experience band. Answer the four scenarios and take one follow-up on each. Use your own examples when you have them, then compare your reasoning with the worked answers.

| Role | Experience | Scenarios |
| --- | --- | --- |
| Developer | 2–4 years | DEV-01, DEV-02, DEV-03, DEV-04 |
| Developer | 5–8 years | DEV-05, DEV-06, DEV-07, DEV-08 |
| Developer | 9–12 years | DEV-09, DEV-10, DEV-11, DEV-12 |
| Maintenance | 2–4 years | MNT-01, MNT-02, MNT-03, MNT-04 |
| Maintenance | 5–8 years | MNT-05, MNT-06, MNT-07, MNT-08 |
| Maintenance | 9–12 years | MNT-09, MNT-10, MNT-11, MNT-12 |
| Production Support | 2–4 years | SUP-01, SUP-02, SUP-03, SUP-04 |
| Production Support | 5–8 years | SUP-05, SUP-06, SUP-07, SUP-08 |
| Production Support | 9–12 years | SUP-09, SUP-10, SUP-11, SUP-12 |

Score one point each for naming the operation and its context, showing the evidence that drives your decision, choosing a safe next action with a stopping condition, and verifying the final state.

[Banking data and run guide](../banking/README.md) · [KSDS recovery evidence](../../modules/module-03-batch-recovery.html) · [Alternate-key and EXAMINE labs](../../modules/module-04-refresher.html)

## Source register

### Public candidate accounts

- This public account lists VSAM organizations and checking for an empty file as separate topics. It supplies no banking scenario or implementation details. [IBM Senior Mainframe Developer · candidate report, Chennai, December 2023](https://www.jointaro.com/interviews/companies/ibm/experiences/senior-mainframe-developer-chennai-december-20-2023-accepted-offer-positive-2156cc3a/)
- The account lists questions on VSAM duplicates, the COBOL file-status field, full control intervals, alternate indexes, file-attribute mismatches and IDCAMS VERIFY. [Capgemini Mainframe Developer · candidate report, Pune, September 2012](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-pune-september-1-2012-no-offer-neutral-95c657d4/)
- The candidate recalls explaining a simple COBOL program that uses a KSDS. The account gives the topic without code or a record layout. [IBM Applications Developer, Mainframes · candidate report, Bengaluru, November 2016](https://www.jointaro.com/interviews/companies/ibm/experiences/applications-developer-mainframes-bengaluru-november-1-2016-accepted-offer-positive-2434e1a9/)
- This first-person post names alternate indexes and their effect on retrieval performance. The post omits the interview location. [Ankit Raj · UST Mainframe Developer interview account](https://www.linkedin.com/posts/ankit-raj55_interviewexperience-ustglobal-mainframedeveloper-activity-7346746038809960449-pZqi)
- This first-person post describes questions about CI splits, CA splits in KSDS, and update performance. The post omits the interview location. [Ankit Raj · Citi Mainframe Developer interview account](https://www.linkedin.com/posts/ankit-raj55_interviewexperience-citibank-mainframedeveloper-activity-7346021053652979713-dkHi)
- The candidate explicitly recalls a question about recognizing and handling S0C7. VSAM is listed separately among the technologies covered. The workshop links the two in a bank record incident. [Tech Mahindra mainframe candidate account · Chennai, June 2021](https://www.jointaro.com/interviews/companies/tech-mahindra/experiences/mainframe-engineer-chennai-tamil-nadu-june-1-2021-accepted-offer-positive-d1b7ea21/)
- This candidate account names JCL restart options and COND parameters. The load prerequisites and KSDS recovery boundary are workshop additions. [NatWest Mainframe Support candidate account · Gurgaon, June 2017](https://www.jointaro.com/interviews/companies/natwest/experiences/mainframe-support-gurgaon-haryana-june-1-2017-accepted-offer-positive-9b7e834b/)

### Technical references

- The supported data set organizations and their logical access characteristics. [IBM z/OS DFSMS · VSAM data sets](https://www.ibm.com/docs/en/zos/3.2.0?topic=organizations-vsam-data-sets)
- Cluster organization, primary-key length and offset, record sizes, free space and reuse attributes. [IBM z/OS DFSMS · DEFINE CLUSTER optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dcp-optional-parameters)
- Two-character file status, the meanings of specific values and invalid-key and end-of-file behavior. [IBM Enterprise COBOL · File status and I/O conditions](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-common-processing-facilities)
- An optional second file-status item for VSAM feedback with its own record layout. [IBM Enterprise COBOL · Using VSAM status codes](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-using-vsam-status-codes-vsam-files-only)
- The OPEN-mode and SELECT OPTIONAL combinations for a VSAM file that has never held records. [IBM Enterprise COBOL · Opening an empty VSAM file](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=rrds-opening-empty-file)
- Supported combinations of file organization, open mode, access mode and I/O statement. [IBM Enterprise COBOL · Coding I/O statements for VSAM](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-coding-input-output-statements-vsam)
- Keyed READ, START and READ NEXT sequences, and alternate-key duplicate handling. [IBM Enterprise COBOL · Reading records from a VSAM file](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-reading-records-from-vsam-file)
- VSAM update statements and examples for sequential, random and dynamic access. [IBM Enterprise COBOL · Updating records in a VSAM file](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-updating-records-in-vsam-file)
- Specifies which prime key identifies the record for sequential, random or dynamic REWRITE. [IBM Enterprise COBOL Language Reference · REWRITE and the prime key](https://publibfp.dhe.ibm.com/epubs/pdf/igy6lr40.pdf#page=462)
- Declaring alternate record keys and explicitly allowing duplicate values. [IBM Enterprise COBOL · Using alternate keys](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=files-using-alternate-keys)
- Mapping the COBOL base assignment and derived alternate-path DD names to cataloged entries. [IBM Enterprise COBOL · Allocating VSAM files](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=unix-allocating-vsam-files)
- Alternate-key dimensions, nonunique records, AIX record sizing and upgrade behavior. [IBM z/OS DFSMS · DEFINE ALTERNATEINDEX optional parameters](https://www.ibm.com/docs/en/zos/3.2.0?topic=dap-optional-parameters-1)
- BLDINDEX prerequisites and the relationship between a loaded base cluster and an alternate index. [IBM z/OS DFSMS · Building an alternate index](https://www.ibm.com/docs/en/zos/3.2.0?topic=dai-building-alternate-index)
- Logical load and unload, key sequence, cataloged targets and sequential record attributes. [IBM z/OS DFSMS · Using REPRO to copy a VSAM data set](https://www.ibm.com/docs/en/zos/3.2.0?topic=set-using-repro-copy-vsam-data)
- Compiler and run-time considerations for VSAM file performance. [IBM Enterprise COBOL · Improving VSAM performance](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-improving-vsam-performance)
- Where a restarted job begins running and the scope of its step-level controls. [IBM z/OS · JCL RESTART parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=parameters-restart-parameter)
- CICS read-for-update, rewrite, unlock and record-busy behavior. [IBM CICS TS · Updating records](https://www.ibm.com/docs/en/cics-ts/6.x?topic=operations-updating-records)
- When recoverable file updates acquire locks and what the primary record identifier protects. [IBM CICS TS · Locking VSAM records in recoverable files](https://www.ibm.com/docs/en/cics-ts/6.x?topic=rrds-locking-vsam-records-in-recoverable-files)
- Explains how a DD name identifies the file to the application and the DSNAME selects the actual data set. [IBM z/OS · Using symbolic names with DD statements](https://www.ibm.com/docs/en/zos-basic-skills?topic=do-jcl-dd-statements-advantages-using-symbolic-names)
- Shows procedure defaults and effective values supplied by the calling JCL. [IBM z/OS JCL · Examples of defining and coding symbols](https://www.ibm.com/docs/en/zos/3.1.0?topic=symbols-examples-defining-coding-in-jcl)
- Sets out the indexed-file requirements and the effect of the FROM phrase. [IBM Enterprise COBOL · REWRITE statement](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=statements-rewrite-statement)
- Documents establishing the logical position of an indexed file and status for an unfulfilled relationship. [IBM Enterprise COBOL · START statement](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=statements-start-statement)
- Identifies catalog output for indexed structures, keys, record lengths, sharing and alternate index properties. [IBM z/OS DFSMS · Attributes group in LISTCAT output](https://www.ibm.com/docs/en/zos/3.2.0?topic=fields-att-attributes-group)
- Explains the asterisk that can mark potentially inaccurate catalog statistics. [IBM Support · IDCAMS LISTCAT record count discrepancy](https://www.ibm.com/support/pages/idcams-listcat-record-count-discrepancy)
- Explains the structure checks and completion codes of EXAMINE INDEXTEST DATATEST. [IBM Support · Collecting evidence for a broken VSAM data set or index](https://www.ibm.com/support/pages/collecting-documentation-broken-vsam-data-set-andor-index-trap-dump)
- Documents the logical copy and merge command for VSAM and sequential files. [IBM z/OS DFSMS · REPRO](https://www.ibm.com/docs/en/zos/3.2.0?topic=commands-repro)
- Explains path defaults and the effect of UPDATE and NOUPDATE on the upgrade set. [IBM z/OS DFSMS · DEFINE PATH optional parameters](https://www.ibm.com/docs/en/zos/3.1.0?topic=dpp-optional-parameters)
- Describes reading the base records in alternate-key sequence through a path. [IBM z/OS DFSMS · Printing the contents of a data set](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-printing-contents-data)
- Specifies which RLS and non-RLS opens may coexist and the restrictions on non-RLS output. [IBM z/OS DFSMS · RLS access rules](https://www.ibm.com/docs/en/zos/3.2.0?topic=sharing-rls-access-rules)
- Explains guarantees and application responsibilities under non-RLS sharing values. [IBM z/OS DFSMS · Cross-region share options](https://www.ibm.com/docs/en/zos/3.2.0?topic=sharing-cross-region-share-options)
- Defines CICS file resource attributes, data set associations, access and integrity choices. [IBM CICS TS · FILE resource definitions](https://www.ibm.com/docs/en/cics-ts/6.x?topic=attributes-file-resource-definitions)
- Documents the scope of backout for the current CICS unit of work and its recoverable resources. [IBM CICS TS · CICS backward recovery](https://www.ibm.com/docs/en/cics-ts/6.x?topic=processing-cics-backward-recovery-backout)
- Explains recoverability, logged forward recovery, and integrity concerns between CICS and non-CICS jobs. [IBM CICS TS · Recovery for VSAM files](https://www.ibm.com/docs/en/cics-ts/6.x?topic=files-recovery-vsam)
- Optional extended VSAM status and its component fields. [IBM Enterprise COBOL · Using VSAM status codes](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=operations-using-vsam-status-codes-vsam-files-only)
- Compiler-assisted checks for invalid numeric data during a controlled reproduction. [IBM Enterprise COBOL · NUMCHECK](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=options-numcheck)
- Record comparisons for matching sequential extracts. [IBM z/OS DFSMS · IEBCOMPR utility](https://www.ibm.com/docs/en/SSLTBW_3.2.0/pdf/idau100_v3r2.pdf#page=61)
- Choice of LISTCAT, EXAMINE, VERIFY and logical copies for different kinds of evidence. [IBM z/OS DFSMS · Checking catalogs and data sets for problems](https://www.ibm.com/docs/en/zos/3.2.0?topic=sets-checking-problems-in-catalogs-data)
- VERIFY access requirements, what RECOVER can correct, and the need for business reconciliation. [IBM z/OS DFSMS · Processing improperly closed data sets with VERIFY](https://www.ibm.com/docs/en/zos/3.2.0?topic=recovery-using-verify-process-improperly-closed-data-sets)
- Effects of the AIX upgrade attribute, path opens and rebuilding pointers that are missing from the alternate index. [IBM z/OS DFSMS · Using alternate indexes](https://www.ibm.com/docs/en/SSLTBW_2.4.0/pdf/idad400_v2r4.pdf#page=155)
- Measures split activity and explains when splits increase I/O. [IBM OMEGAMON for Storage · Identify excessive CI and CA splits](https://www.ibm.com/docs/en/om-stor/5.5.0?topic=feature-identify-vsam-datasets-excessive-caci-splits)
- Identifies the transaction manager's commit scope for recoverable VSAM. [IBM Data Replication · VSAM units of recovery](https://www.ibm.com/docs/en/idr/11.4.0?topic=vssp-vsam-units-recovery)
- A sphere dump includes the base, associated alternate indexes and paths. [IBM z/OS DFSMSdss · Dumping VSAM spheres](https://www.ibm.com/docs/en/SSLTBW_2.4.0/pdf/adru000_v2r4.pdf#page=77)
