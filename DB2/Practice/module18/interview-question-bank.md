# Db2 Module 18 · Interview Workshop

36 scenarios and 72 answered follow-ups across three roles and 2–12 years.

Reported topic cards cite public candidate accounts from interviews in India. Each card identifies the topic the candidate reported. The scenarios, answers and follow-ups are written for this workshop, and the roles and experience bands indicate practice difficulty.

Give your answer before opening the solution. State the first action you would take, the Db2 or batch evidence you would collect, and what would let you continue. For a senior scenario, explain who owns the decision and how you would prove the outcome.

[Open the interactive workshop](../../modules/module-18-interviews.html).

## Developer

### 2–4 years

#### DEV-01 · Read an optional amount into COBOL

Reported topic

A COBOL batch lookup reads AMOUNT from BANK_TXN. A row with a parsed amount of 0.00 succeeds, while the row with malformed raw cents causes -305. Explain the fix and specify the three branches you would test using the original banking data.

The Bengaluru candidate reported being asked what SQLCODE -305 means and how to resolve it.

**Detailed answer**

Inspect the selected expression and the target host declaration together. The feed at source line 12 contains malformed raw cents, so the staged AMOUNT is SQL NULL. An embedded SELECT INTO that returns NULL needs an output indicator for that expression. Declare a signed small-integer indicator, for example PIC S9(4) COMP-5, and associate it with the packed-decimal output variable. Capture SQLCODE and SQLSTATE immediately after the statement. The reported -305 means a null result could not be assigned through the original output binding.

Handle the scalar result by checking SQL status first and the indicator for a successful row second. A negative indicator identifies the null condition. Route the malformed amount to the documented reject or review path and retain RAW_AMOUNT or the source record. Apply the amount rule only when the returned value is present. A parsed 0.00 can then be rejected by the separate positive-amount rule. A +100 result takes the missing-row path before the application consults any prior contents of the amount or indicator fields.

Test line 12, line 7, and an absent source line. Assert different decisions and evidence for all three. Run a valid nonzero control to catch a regression in the normal path.

Associate the indicator with the output expression

```text
EXEC SQL
    SELECT AMOUNT INTO :WS-AMOUNT :WS-AMOUNT-IND
    FROM BANK_TXN
    WHERE SOURCE_LINE = :WS-SOURCE-LINE
END-EXEC
```

**Follow-up questions**

- **What changes if the SELECT expression is a nullable SUM but the source column is defined NOT NULL?** The nullability of the returned expression controls the binding. An aggregate SUM over an empty qualifying input can return NULL to an existing output row. Use an indicator unless the approved query contract explicitly returns a substitute through COALESCE.
- **Why might the old value remain in the host area after a missing or null result?** Output fields can contain prior work-area data when the statement produces no assignable value. Use SQL status and indicator checks to determine whether the current statement yielded an amount before consuming it.

Related candidate accounts. [Tech Mahindra Mainframe Developer · candidate report, Bengaluru, January 2025](https://www.glassdoor.co.in/Interview/Tech-Mahindra-Mainframe-Developer-Interview-Questions-EI_IE135932.0%2C13_KO14%2C33.htm)

Technical references. [IBM Db2 for z/OS · COBOL host and indicator declarations](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-declaring-host-variables-indicator-variables-in-cobol) · [IBM Db2 for z/OS · SQLCODE -305](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-305) · [IBM Db2 for z/OS · SQLCODE +100](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-100)

#### DEV-02 · Find transfers with no destination account

Reported topic

An earlier question asked candidates to find employees without a department. Adapt that pattern to the held bank feed. Return transfers whose destination is absent from the account master, and explain how you would preserve a separate finding for a missing destination value.

The Bengaluru candidate reported a SQL task to find employees without an associated department. The Surat candidate reported a question comparing inner and left outer joins.

**Detailed answer**

Define the output grain as one row per source transaction, with the input ordinal in the result. Limit the outer table to transfer records. For a supplied destination ID, use a correlated NOT EXISTS against the account master key. The expected unmatched supplied destination in the original held input is 99999 on source line 5. Using the source ordinal, transaction ID, and destination in the output provides enough evidence to trace the result back to the feed.

Decide how to classify NULL as a separate case. The unmatched-ID query explicitly requires a nonnull destination, and a separate validation can report transfers with a null destination. Deposits and withdrawals have no destination account in the normalized data, so the operation predicate prevents those rows from inflating either transfer finding. A LEFT JOIN with a null test on the joined account's non-nullable key is another valid form. Test the match key on the right hand side and keep the preserved transfer predicates in their intended scope.

Check a valid transfer, the unknown destination, a synthetic transfer with a missing destination in a private fixture, and a deposit. Compare exact ordinals and classifications.

Find supplied destination IDs absent from the master

```text
SELECT T.SOURCE_LINE, T.TXN_ID, T.TO_ACCOUNT
FROM BANK_TXN AS T
WHERE T.OPERATION = 'T' AND T.TO_ACCOUNT IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM BANK_ACCOUNT AS A
                  WHERE A.ACCOUNT_ID = T.TO_ACCOUNT)
ORDER BY T.SOURCE_LINE;
```

**Follow-up questions**

- **If the transfer points to an existing account but the source and destination are the same, does this detect it?** Both sides identify the same valid master row, so the existence check passes. The business validation needs an additional equality test on the source and destination keys and should retain its own reason.
- **What makes NOT IN risky when the subquery can return NULL?** A null comparison can make the predicate unknown, which the WHERE clause filters out. Use NOT EXISTS for the keyed check, and make the treatment of a null key in the outer input explicit.

Related candidate accounts. [Tech Mahindra Mainframe Developer · candidate report, Bengaluru, January 2025](https://www.glassdoor.co.in/Interview/Tech-Mahindra-Mainframe-Developer-Interview-Questions-EI_IE135932.0%2C13_KO14%2C33.htm) · [Capgemini Mainframe Developer · candidate report, Surat City, September 2024](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-surat-city-september-1-2024-no-offer-positive-8a12f7d0/)

Technical references. [IBM Db2 for z/OS · EXISTS predicate](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=predicates-exists-predicate) · [IBM Db2 for z/OS · Outer joins](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=table-outer-joins)

#### DEV-03 · Separate singleton lookup and unique-key failures

Reported topic

A banking program issues SELECT INTO using transaction ID 00000008, then an unrelated journal insert fails with -803. The reviewer asks whether both errors can be resolved by choosing the first matching row. Show what to inspect and how you would change each statement's design.

The Bengaluru candidate reported being asked how to resolve SQLCODEs -811 and -803.

**Detailed answer**

Treat the two statements as separate contracts. The singleton query can produce -811 because transaction ID 00000008 belongs to held source positions 8 and 9. Find the exact rows with a read-only query, retaining the original source position and payload. If one input record is intended, select using its immutable run and source-line key. If the business operation needs every occurrence, use a row-set query or cursor. An arbitrary first row would discard evidence from the other delivered record.

For -803, capture the target table, operation, reported index or constraint details, and the attempted key. Identify the enforced columns in the catalog and compare the existing record to the input using the relevant business identity and payload. An exact previously committed receipt can support an approved replay path. A different payload under the same key is a conflict and requires escalation through the data contract. A mistaken identifier interpretation needs a corrected key in design and a controlled migration where applicable.

Prove both cases separately with the two preserved staging rows and a private journal that already contains a receipt. Verify the incident handling preserves the raw input and the original diagnostic.

**Follow-up questions**

- **When would FETCH FIRST 1 ROW ONLY be defensible?** It is defensible when the agreed output is one selected winner and the query defines a total ordering using a stable tie-breaker. Document selection and test ties. A unique-lookup contract still requires proof that the target identifies one intended row.
- **Would a duplicate-key error prove a prior successful release?** Check the durable receipt, matching payload, ledger effects, and batch decision together. A unique-key failure establishes a conflict with an existing key, which can belong to a different input or a different business path.

Related candidate accounts. [IBM Senior Mainframe Developer · candidate report, Bengaluru, September 2022](https://www.jointaro.com/interviews/companies/ibm/experiences/senior-mainframe-developer-bengaluru-september-1-2022-accepted-offer-positive-9d99a6b1/)

Technical references. [IBM Db2 for z/OS · SQLCODE -811](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-811) · [IBM Db2 for z/OS · SQLCODE -803](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-803) · [IBM Db2 for z/OS · Db2 keys](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-db2-keys)

#### DEV-04 · Map Db2 column types to a COBOL interface

Reported topic

You add a retrieval of a five-character account identifier, an optional display name, a DECIMAL(9,2) balance, an INTEGER processing ordinal and a DATE. Explain the COBOL categories you use and how you would catch broken field mappings before the first real batch runs.

Tech Mahindra candidates reported questions on corresponding COBOL and Db2 types, including how to declare SQL integer, fixed and varying strings, and dates in COBOL.

**Detailed answer**

Read the actual column definition and generate or inspect the DCLGEN for the target subsystem. Preserve a CHAR(5) identifier in a five-character host field so leading zeros survive. For a VARCHAR name, use Db2's varying-string group structure with a supported binary length item and a data item sized for the maximum length in bytes. Associate an indicator with the optional output. Keep its length and state distinct from the fixed account ID. Use a supported signed binary host for INTEGER, and map DECIMAL(9,2) to seven integer digits and two fractional digits in a signed packed decimal such as PIC S9(7)V99 COMP-3.

Decide the date string format at the interface and use an explicit supported representation, for example a ten-character ISO value obtained through CHAR with a specified ISO format. Audit the order and type of every selected expression against the corresponding INTO item. Join expressions, casts, or schema changes can change the effective result type and nullability.

Test short and maximum-length names, nullable results, a leading-zero identifier, 123.45 and a negative balance if valid, the maximum ordinal, and a calendar date. Check conversion diagnostics, full host storage and the emitted record layout.

**Follow-up questions**

- **Would you use an edited currency picture as the SQL money host?** Retrieve into the packed numeric host and move into a separate edited picture for output formatting. Keep the scale and sign through computation and independently verify the formatting convention.
- **Why compare generated declarations during an additive schema change?** They reveal column lengths, positional assumptions, and nullable attributes used by both readers. Test explicit column lists and preserve old consumer output before you route work to the new version.

Related candidate accounts. [Tech Mahindra Senior Mainframe Engineer · candidate report, Bangalore Rural, April 2024](https://www.jointaro.com/interviews/companies/tech-mahindra/experiences/senior-mainframe-engineer-bangalore-rural-karnataka-april-1-2024-no-offer-positive-4478bf39/) · [Tech Mahindra Mainframe Developer · candidate report, Bengaluru, January 2025](https://www.glassdoor.co.in/Interview/Tech-Mahindra-Mainframe-Developer-Interview-Questions-EI_IE135932.0%2C13_KO14%2C33.htm)

Technical references. [IBM Db2 for z/OS · COBOL host and indicator declarations](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-declaring-host-variables-indicator-variables-in-cobol) · [IBM Db2 for z/OS · Generating declarations with DCLGEN](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=definitions-generating-table-view-declarations-by-using-dclgen)

### 5–8 years

#### DEV-05 · Design the fetch loop across commit boundaries

Reported topic

A COBOL batch cursor reads accepted held transactions, commits every two processed items, and may have to restart after the job ends unexpectedly. Describe OPEN and FETCH handling, when WITH HOLD matters, and how the program recovers the next source position.

The Bengaluru candidate reported questions about the cursor lifecycle. A Capgemini candidate in India also described a situational cursor question without giving its wording.

**Detailed answer**

Choose an input snapshot and stable ordering before writing the loop. Declare the cursor with an explicit ORDER BY on a unique source position, including the run identifier in the input restriction. Before OPEN, set the start key from the committed checkpoint. For each FETCH, branch on SQL status first. Consume a returned row once, handle +100 as end of the result, and escalate other conditions through the program's diagnostic path, including warnings relevant to the data contract. CLOSE once the cursor is finished.

A held cursor can remain open across a successful COMMIT in the supported batch attachment. With a forward-only held cursor the next FETCH can continue. Without HOLD, close and reopen at the right boundary. Treat restart in a new run as a new cursor problem. After a rollback or program failure, reopen using the same immutable input identity and a strict position predicate after the last durable checkpoint. Write the effects, receipt, and checkpoint in one unit so they agree after a failure.

Test an empty result, two successful commits, end-of-data after the final row, and failures before and after a commit. Reconcile the receipts and effects by input key.

**Follow-up questions**

- **Which order should you compare against the older COBOL audit?** The original audit follows transaction-ID order, while this cursor resumes by held source position. Preserve explicit identifiers and compare the accepted set and effects by key. Use like-for-like ordering if the audit consumer treats sequence as part of the contract.
- **What if one batch first commits its data, then separately commits the checkpoint?** Failure between the commits leaves durable effects and an earlier checkpoint. Keep them in one unit or enforce an explicit recovery protocol centered on idempotent receipt identity, and test the failure window.

Related candidate accounts. [Tech Mahindra Mainframe Developer · candidate report, Bengaluru, January 2025](https://www.glassdoor.co.in/Interview/Tech-Mahindra-Mainframe-Developer-Interview-Questions-EI_IE135932.0%2C13_KO14%2C33.htm) · [Capgemini Mainframe Developer · candidate report, India, January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/)

Technical references. [IBM Db2 for z/OS · Executing SQL with a row cursor](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=cursor-executing-sql-statements-by-using-row) · [IBM Db2 for z/OS · Held and non-held cursors](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=cursors-held-non-held) · [IBM Db2 for z/OS · SQLCODE +100](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-100) · [IBM Db2 for z/OS · COMMIT](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-commit)

#### DEV-06 · Prove the running load module and package came from one build

Reported topic

Your new COBOL program compiles successfully and a BIND job returned zero. The first static SQL request fails in the test batch job. Explain the artifact chain and distinguish an investigation for -805 from one for -818.

Candidates reported questions on preparing Db2 programs, how COBOL and Db2 interact through JCL, and explaining BIND parameters.

**Detailed answer**

Trace one source level through SQL processing, object generation and link-edit, along with the corresponding DBRM. The coprocessor build supplies the DBRM for BIND PACKAGE. Record the target subsystem, collection, package identity or version, consistency token and important bind options. Verify the batch attachment command and its plan or eligible package list, then determine which executable the actual load library search path resolved. Compare that evidence to the release manifest and build listing.

With -805, save the diagnostic tokens and reason. Determine why the required package or token could not be located in the runtime plan and location. Check whether it was bound on the intended subsystem and is reachable through the configured package list. With -818, check the relationship between the internal identifier of the load module and the bind derived from the DBRM. Use the exact matched executable and DBRM pair from the verified build. A normal compile result cannot establish the identity of what the JCL ran.

Prove the repair with a controlled read-only input in the intended environment and compare SQL result, diagnostics, JCL outcome and key fields. Keep both the successful build record and failing evidence for release review.

**Follow-up questions**

- **Where do QUALIFIER and APPLCOMPAT fit into the release evidence?** Record both with the package manifest. Check how unqualified static object references were resolved and confirm that the SQL features and compatibility behavior tested match the bound package's APPLCOMPAT.
- **Can an approved rebind alone fix a newly generated consistency token?** Validate which DBRM produced the executable and which package the job needs. A REBIND of an existing package uses its stored SQL, so a changed build commonly requires a coordinated BIND from the matching DBRM and the corresponding executable deployment.

Related candidate accounts. [Capgemini Mainframe Developer · candidate report, India, March 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-march-1-2025-no-offer-negative-34485e13/) · [Mphasis Senior Software Engineer · candidate report, India, March 2025](https://www.jointaro.com/interviews/companies/mphasis/experiences/senior-software-engineer-india-march-1-2025-accepted-offer-positive-2890e0b9/) · [IBM Senior Mainframe Developer · candidate report, Chennai, December 2023](https://www.jointaro.com/interviews/companies/ibm/experiences/senior-mainframe-developer-chennai-december-20-2023-accepted-offer-positive-2156cc3a/)

Technical references. [IBM Db2 for z/OS · SQL coprocessor preparation](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=preparation-processing-sql-statements-by-using-db2-coprocessor) · [IBM Db2 for z/OS · BIND PACKAGE](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=commands-bind-package-dsn) · [IBM Db2 for z/OS · BIND PLAN](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=commands-bind-plan-dsn) · [IBM Db2 for z/OS · SQLCODE -805](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-805) · [IBM Db2 for z/OS · SQLCODE -818](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-818) · [IBM Db2 for z/OS · APPLCOMPAT bind option](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=services-applcompat)

#### DEV-07 · Design a controlled retry for lock contention

Reported topic

Two batch workers post transfers involving the same two accounts. They obtain locks in opposite orders and an UPDATE fails with -911. Explain the smallest safe retry unit, prevention options, and what you would change if the attachment reported -913 instead.

A Capgemini candidate reported a question on resolving -911. The Mphasis candidate reported discussion of isolation levels and actual SQLCODE experience.

**Detailed answer**

Preserve the first code, SQLSTATE, reason, resource, input key, and transaction boundary. Verify the reason before calling it a deadlock or timeout. For a -911 rollback, return to the last durable unit from the checkpoint and retry only under an approved bounded policy. Reopen cursors based on the recovery contract. With -913, establish the attachment's actual unit-of-work status before continuing. That failed statement can leave the outcome of prior activity unresolved to the caller, so reach a known state with the application's transaction owner before retrying.

Keep the transfer debit, credit, receipt and checkpoint in one Db2 unit of work. Acquire both account resources in a consistent application-wide order, such as ascending account key, across writers that share the contract. Use predicates that target the intended keys and keep the unit short enough to avoid unnecessary lock duration. Choose isolation according to the protection the business calculation requires. A weaker read option is an unsafe default for a balance used to make a posting decision.

Exercise both opposite-order and coordinated-order training cases. Verify atomic balances, a single receipt, checkpoint accuracy and bounded retry behavior under repeat failures.

**Follow-up questions**

- **Which scope is safe to retry after a confirmed rollback?** Retry the entire recoverable business unit represented by the last checkpoint. A transfer requires its paired postings and receipt to agree. Earlier committed units remain a separate scope and need independent replay protection.
- **What if a timeout coincides with a lost response to COMMIT?** Treat commit disposition as uncertain until the durable receipt, checkpoint and posting evidence can be read in a fresh session. Use the exact run and input identity before choosing replay or escalation.

Related candidate accounts. [Capgemini Mainframe Developer · candidate report, India, January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/) · [Mphasis Senior Software Engineer · candidate report, India, March 2025](https://www.jointaro.com/interviews/companies/mphasis/experiences/senior-software-engineer-india-march-1-2025-accepted-offer-positive-2890e0b9/)

Technical references. [IBM Db2 for z/OS · SQLCODE -911](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-911) · [IBM Db2 for z/OS · SQLCODE -913](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-913) · [IBM Db2 for z/OS · Isolation clause](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statement-isolation-clause) · [IBM Db2 for z/OS · COMMIT](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-commit) · [IBM Db2 for z/OS · ROLLBACK](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-rollback)

#### DEV-08 · Reconcile input sets and preserve two transfer legs

Reported topic

The clean delivery has four rows and the held delivery has four accepted rows. A teammate compares counts and uses UNION to combine posting legs. Design a query-level reconciliation that finds a changed clean payload and preserves every legitimate leg.

The Tech Mahindra candidate in Bangalore Rural reported writing queries with joins and subqueries. The Mphasis candidate reported a question contrasting UNION and joins.

**Detailed answer**

Use the held lineage and raw input payload as the reconciliation key. Derive the held accepted set from its outcome. Stage the independent clean file with its own feed position and corresponding held position. Run EXCEPT in each direction on the held position and raw record. A replaced payload at the same position can create one difference on each side while both counts remain four. Verify input key uniqueness or compare counts at the intended grain because set comparisons without ALL eliminate duplicate rows. Preserve the held rejected rows and their reasons for the separate release decision.

For postings, build signed debit and credit rows at the grain of transaction and leg. Append the leg streams with UNION ALL, then group by account. Four accepted transactions produce five signed legs here, including the two for the 200.00 transfer. A join serves a separate purpose when attaching account names or outcome attributes by key. Compare the leg count and then each account balance against the original evidence.

Expect an unchanged set match, a rejected held case and a clean candidate. Test an altered record with identical input counts to prove the difference query sees it.

**Follow-up questions**

- **What does the zero transfer delta at portfolio level establish?** It shows that the signed internal transfer legs cancel in the total. Compare the destination and source account balances as well, since a debit and credit booked to wrong accounts can also net to zero.
- **Why run both directions of EXCEPT?** Each result finds rows present on one side and absent on the other. Both are required to distinguish a missing row, an extra row, and a replacement under a stable position.

Related candidate accounts. [Tech Mahindra Senior Mainframe Engineer · candidate report, Bangalore Rural, April 2024](https://www.jointaro.com/interviews/companies/tech-mahindra/experiences/senior-mainframe-engineer-bangalore-rural-karnataka-april-1-2024-no-offer-positive-4478bf39/) · [Mphasis Senior Software Engineer · candidate report, India, March 2025](https://www.jointaro.com/interviews/companies/mphasis/experiences/senior-software-engineer-india-march-1-2025-accepted-offer-positive-2890e0b9/)

Technical references. [IBM Db2 for z/OS · Fullselect and set operators](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=queries-fullselect) · [IBM Db2 for z/OS · EXISTS predicate](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=predicates-exists-predicate) · [IBM Db2 for z/OS · Db2 keys](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-db2-keys)

### 9–12 years

#### DEV-09 · Prove which composite index improves a scaled batch query

Workshop scenario

A nightly statement restricts a stage by RUN_ID and reads an ordered SOURCE_LINE range. The sample is fast, but at production scale the job exceeds its window after a release. Design a reproducible investigation and explain how you would decide whether an index belongs in the release.

**Detailed answer**

Correlate the failing job step with the precise statement identity, package version, comparison period, data profile, actual host-value ranges and concurrency. Compare elapsed time, CPU, getpages and lock wait where available. Distinguish a larger workload or sort from different access path selection. Capture the baseline using the relevant plan and an appropriately authorized EXPLAIN path. Use representative volumes and skew, including short and long source ranges. Repeat with the same stats snapshot when isolating the effect of a candidate change.

A candidate key with RUN_ID first and SOURCE_LINE second fits the equality and range predicates in that order. Verify the selected index and MATCHCOLS in PLAN_TABLE together with access type, sort indicators and other plan operations. If the values span most of the table, the optimizer can favor a scan. Include insert and maintenance costs and test for impact to shared workloads. An index proposal should identify ownership, creation window and backout evidence for the plan and object.

Require identical result keys, ordering and counts in the comparison. Approve the candidate only after measured workload behavior and operational costs meet the agreed thresholds.

**Follow-up questions**

- **Can an EXPLAIN result show an index will lower elapsed time?** It describes a selected access path for that context. Verify runtime metrics under controlled representative conditions, including concurrency and realistic host values, before making a timing commitment.
- **What should the team capture before requesting RUNSTATS and a rebind?** Preserve current statistics, package and plan identity, baseline metrics and plan rows. Agree on the binding scope and access-path comparison method, and establish how to restore the prior behavior if another workload regresses.

Technical references. [IBM Db2 for z/OS · PLAN_TABLE](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-plan-table) · [IBM Db2 for z/OS · Matching index scan](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=dx-matching-index-scan-matchcols0) · [IBM Db2 for z/OS · Maintaining database statistics](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statistics-maintaining-db2-database) · [IBM Db2 for z/OS · BIND PACKAGE](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=commands-bind-package-dsn) · [IBM Db2 for z/OS · Saving and switching access paths](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=change-saving-switching-previous-access-paths)

#### DEV-10 · Make restart safe even if COMMIT acknowledgement is lost

Workshop scenario

The bank posting step stops directly after issuing COMMIT. The scheduler reports failure and a file delivery adapter submits the clean input again. Design the application decision using the stable input identity, and specify your tests for committed, rolled-back, and conflicting receipt states.

**Detailed answer**

Design a durable receipt keyed by the approved delivery identity and source position, with stable input comparison fields and a recorded outcome. Choose that identity before either run and keep the source immutable throughout retry. Preserve the original ledger-leg keys. In one Db2 unit of work, claim the run using a controlled state transition, post both effects of each transfer, write the receipts, and advance the committed boundary or completion marker. Use uniqueness together with the explicit application claim to prevent two workers from silently accepting the same item.

On uncertain commit disposition, reconcile the state through a fresh consistent read. With intact completed receipts, matching payload, balances and checkpoint, treat the repeat as a verified no-op. When none of the unit survived and the prior state is proved, reprocess the entire unit from the durable cutoff. If evidence conflicts or only part of the expected state is visible, preserve it and route to an authorized investigation. A JCL step restart selects where execution resumes. The application has to prove the durable work boundary separately.

Test failure before receipt, after uncommitted changes, and just after a successful commit response is lost. Add a changed-payload case under an existing key and a simultaneous claimant in training.

**Follow-up questions**

- **Where does an external confirmation file belong in this design?** A Db2 commit covers its recoverable Db2 work. If file publication is separate, use a durable delivery state or transactional outbox, idempotent delivery keys and independent reconciliation before final eligibility.
- **What prevents five correctly signed legs from being posted for the wrong feed?** Verify the approved run state, each receipt's original lineage and exact payload, and the expected role of each signed leg. Validate the three account balances and the full source coverage after closing the unit.

Technical references. [IBM Db2 for z/OS · Db2 keys](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-db2-keys) · [IBM Db2 for z/OS · COMMIT](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-commit) · [IBM Db2 for z/OS · ROLLBACK](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-rollback) · [IBM z/OS · JCL RESTART parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=parameters-restart-parameter)

#### DEV-11 · Release a new SQL package while old COBOL remains in service

Workshop scenario

A new COBOL reader needs an optional review column and an SQL feature at a higher APPLCOMPAT. Old nightly consumers must keep running while the rollout proceeds. Design the release stages, evidence for compatibility, and the backout path if the new reader fails.

**Detailed answer**

Build a compatibility matrix covering subsystem capabilities, the old and new executable identifiers, package collections or versions, old and new column lists, and effective application compatibility settings. Add the optional schema field through the approved release process, with the physical materialization and object-state checks appropriate to the actual ALTER. Keep named projections and stable keys for both readers. Stage the candidate DBRM and matched executable together, bind at the supported compatibility level, and prove plan/package routing in the allocation and application logs.

Run both readers against the same immutable banking snapshots. Compare row keys, reject semantics and totals, including NULL and duplicate cases. Collect access-path evidence and validate migration or backfill counts. Promote only after the owners agree on the effective window, evidence and recovery target. Preserve the last known executable and package route when both are needed for continuity.

If the new reader fails, stop routing it, reestablish the earlier tested pairing and reconcile the effects already committed. PLANMGMT can help recover a retained package copy for a qualifying access-path regression. Handle committed data and schema changes under their approved compensation or recovery plans.

**Follow-up questions**

- **Does raising a subsystem function level automatically make the new SQL safe for each old package?** Check the activated subsystem level and each package's APPLCOMPAT. Test package and SQL behavior at its effective level, including coexistence and access path changes affecting older applications.
- **Could the prior package still be unusable after a schema release?** Yes, if an object or interface it depends on has changed incompatibly or become unavailable. Include the prior exact artifact pair against the expanded schema in rehearsal and confirm the actual object state before invoking backout.

Technical references. [IBM Db2 for z/OS · APPLCOMPAT bind option](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=services-applcompat) · [IBM Db2 for z/OS · Adding a column](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-adding-column-table) · [IBM Db2 for z/OS · BIND PACKAGE](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=commands-bind-package-dsn) · [IBM Db2 for z/OS · Saving and switching access paths](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=change-saving-switching-previous-access-paths) · [IBM Db2 for z/OS · COMMIT](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-commit)

#### DEV-12 · Preserve rank and tie semantics during an SQL report migration

Reported topic

You are replacing a sorted COBOL report with Db2 SQL. The bank wants every accepted held record whose amount is the second-highest distinct value, and downstream readers depend on reproducible ordering. Explain tie meaning, how you filter the ranking, and what would make you stop the rollout.

The Chennai candidate reported a SQL exercise to find the second-highest salary.

**Detailed answer**

Clarify the deliverable with the report owner. Filter to accepted rows with a present amount before ranking, joining staging to outcomes by immutable source line. DENSE_RANK ordered by descending signed business amount or movement amount, as specified, gives equal amounts the same rank without gaps. For this exercise AMOUNT is the transaction movement amount. Put the ranking expression in a derived query or CTE, then filter rank 2 in the outer query. Keep source position in the result, and use it only in the outer ordering so distinct records with the same amount share their rank. With fewer than two distinct valid amounts, the result is empty.

The original accepted held movements are 200.00, 123.45, 100.00 and 50.00. The second-highest returns 123.45 at held source line 11. Compare the old and new outputs on the identical frozen feed, including a tie at the highest and second-highest amounts, invalid amount, one distinct amount, and an empty report. Use isolated companion outputs and compare membership, formatting and ordering by source key.

Block promotion if the results, dispositions, or ordering differ from the approved contract. Preserve field definitions, run identity and SQL version so the comparison can be reconstructed.

Find all accepted records at the second distinct amount

```text
WITH RANKED AS (
  SELECT T.SOURCE_LINE, T.TXN_ID, T.AMOUNT,
         DENSE_RANK() OVER (ORDER BY T.AMOUNT DESC) AS AMOUNT_RANK
  FROM BANK_TXN AS T
  JOIN BANK_OUTCOME AS O ON O.SOURCE_LINE = T.SOURCE_LINE
  WHERE O.STATUS = 'A' AND T.AMOUNT IS NOT NULL
)
SELECT SOURCE_LINE, TXN_ID, AMOUNT
FROM RANKED WHERE AMOUNT_RANK = 2
ORDER BY SOURCE_LINE;
```

**Follow-up questions**

- **How does the answer change if the requirement is one deterministic runner-up row?** Agree on tie-breaking criteria before implementation. Use ROW_NUMBER over a total ordering such as amount descending and source line ascending, then take row 2. That contract can return an amount equal to the winner when two top rows tie.
- **Why can a successful shadow report on the held run coexist with a release hold?** The report deliberately reads the four accepted records. It can reconcile its values while the run still retains eight rejects and stays on HOLD. Record report validation and publishing authority independently.

Related candidate accounts. [IBM Senior Mainframe Developer · candidate report, Chennai, December 2023](https://www.jointaro.com/interviews/companies/ibm/experiences/senior-mainframe-developer-chennai-december-20-2023-accepted-offer-positive-2156cc3a/)

Technical references. [IBM Db2 for z/OS · OLAP specifications](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=expressions-olap-specifications) · [IBM Db2 for z/OS · Fullselect and set operators](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=queries-fullselect) · [IBM Db2 for z/OS · Db2 keys](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-db2-keys)

## Maintenance

### 2–4 years

#### MNT-01 · Fix a NULL that an old host field cannot represent

Reported topic

A COBOL maintenance patch adds AMOUNT to an existing Db2 read. The program fails with -305 at held input position 12. The previous good row still has a usable amount in host storage. How do you repair the interface and prove the branch behaves correctly?

The Bengaluru Tech Mahindra candidate reports being asked to diagnose and resolve SQLCODE -305.

**Detailed answer**

Read the failing statement and SQLCA while they refer to that FETCH or SELECT INTO. In this fixture line 12 exists and its parsed amount is SQL NULL because the original numeric field was malformed. The failure is an attempted null assignment to an output variable without an indicator. Confirm the projection order so the indicator goes on the correct expression. An outer join or an SQL expression can introduce nullability even when a source column is defined NOT NULL.

Declare a signed SMALLINT indicator, for example PIC S9(4) COMP-5, and associate it with the amount variable in the INTO list. Check the statement outcome and indicator before consuming the amount. With a successful read, this stored NULL is indicated by -1. Classify other indicator values with the applicable SQL diagnostics. Substitute zero only if that equivalence is part of the approved business rule. Preserve the original raw field and reject reason.

Test an accepted value, an actual zero and the null row. Put the null after a valid amount to expose reuse of stale storage. Separately test an absent singleton key and its +100 branch.

Associate the indicator with the nullable result

```text
EXEC SQL
  SELECT AMOUNT
    INTO :WS-AMOUNT :WS-AMOUNT-IND
    FROM BANK_TXN
   WHERE SOURCE_LINE = :WS-SOURCE-LINE
END-EXEC
```

**Follow-up questions**

- **Would initializing the amount field before every fetch clear the failure?** Initialization can reveal accidental reuse. Db2 still needs the indicator to represent a NULL output. Use a valid previous amount that differs from the initialized value so the test exposes stale data and unintended coercion.
- **When would you accept COALESCE(AMOUNT, 0)?** Use it for a specific output whose approved definition treats missing values as zero. Retain null and original bytes in the diagnostic and reject evidence.

Related candidate accounts. [Tech Mahindra Mainframe Developer candidate report · Bengaluru · January 2025](https://www.glassdoor.co.in/Interview/Tech-Mahindra-Mainframe-Developer-Interview-Questions-EI_IE135932.0%2C13_KO14%2C33.htm)

Technical references. [IBM Db2 for z/OS · SQLCODE -305](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-305) · [IBM Db2 for z/OS · COBOL host and indicator declarations](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-declaring-host-variables-indicator-variables-in-cobol) · [IBM Db2 for z/OS · SQLCODE +100](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-100)

#### MNT-02 · Restore rows lost after an outer join change

Reported topic

A maintenance change adds WHERE O.STATUS = 'A' to a left join used by an intake report. The held output drops from 12 rows to 4. The requirement is to show all input rows, with accepted outcome columns populated when available. What would you change and verify?

The Surat Capgemini candidate lists inner versus left outer joins among the interview questions.

**Detailed answer**

Define the intended row grain first. The report is driven by incoming records, so the input is the preserved side. WHERE O.STATUS = 'A' is evaluated after the join. It excludes rows with other statuses and null-extended rows whose comparison evaluates unknown. That might suit an accepted-only report. Here it violates the coverage requirement.

Move the accepted-outcome restriction into ON and join on the established source identity. For this held fixture the identity is SOURCE_LINE. If a table holds multiple fixtures, include the batch identifier. Transaction ID 00000008 occurs on source lines 8 and 9, so using it as the join key can multiply matches. Provide the reject reason through an explicitly scoped outcome join if another report needs it.

For the held data, verify 12 result rows, 4 matching accepted outcomes and 8 preserved inputs missing an accepted match. Verify the clean feed’s four inputs and accepted matches too. Count the nullable right-side key separately from all result rows. Compare source keys in both directions so duplicate joins cannot conceal lost inputs.

Preserve intake rows and attach accepted outcomes

```text
SELECT T.SOURCE_LINE, T.TXN_ID, O.STATUS
FROM BANK_TXN AS T
LEFT JOIN BANK_OUTCOME AS O
  ON O.SOURCE_LINE = T.SOURCE_LINE
 AND O.STATUS = 'A'
ORDER BY T.SOURCE_LINE;
```

**Follow-up questions**

- **How would you include only transactions with accepted outcomes?** Use an inner join with the accepted status and the correct key. Verify one match per intended source occurrence and document the accepted-only output contract.
- **Why does COUNT(O.SOURCE_LINE) differ from COUNT(*)?** The outer join preserves left-side rows even when the right-side key is null. The column count excludes those null values and counts the matches for this particular query.

Related candidate accounts. [Capgemini Mainframe Developer candidate report · Surat · September 2024](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-surat-city-september-1-2024-no-offer-positive-8a12f7d0/)

Technical references. [IBM Db2 for z/OS · Outer joins](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=table-outer-joins) · [IBM Db2 for z/OS · COUNT](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=functions-count)

#### MNT-03 · Decide which duplicate a maintenance change may remove

Reported topic

A ticket asks you to remove duplicates after a lookup by TXN_ID failed. In banking staging, 00000008 appears on positions 8 and 9. A downstream team needs a unique reconciliation input. How do you maintain both contracts?

The January 2025 Capgemini candidate reports being asked for SQL to remove duplicate rows from a table.

**Detailed answer**

Inspect the two occurrences by source position and raw payload, then read their outcome evidence. They share a transaction ID, and each retains a separate rejected occurrence. A singleton query on the ID can yield -811. That diagnostic tells you the predicate found multiple result rows. The rejection records establish how the original run treated each arrival.

Keep the immutable feed and its rejection trail. For one-occurrence diagnostics, qualify by run and source position. For the downstream interface, agree its exact grain and business eligibility, then derive a separate projection keyed for that contract. A request to deduplicate an approved disposable copy also needs a survivor rule with a stable tie-break. Preview survivor and excluded keys, affected count and expected totals before any write.

Test the two original records, identical payloads at distinct source positions, a valid single match and a missing ID. Reconcile output keys and amounts as well as counts. Enforce uniqueness on the approved target grain once its semantics are established.

Inspect repeated business IDs

```text
SELECT TXN_ID, COUNT(*) AS OCCURRENCES
FROM BANK_TXN
GROUP BY TXN_ID
HAVING COUNT(*) > 1;
```

**Follow-up questions**

- **Would SELECT DISTINCT fix the singleton error?** It removes equal projected rows. Different projected values can still produce multiple rows. Collapsing equal projections can also hide original occurrences, so choose the agreed unique key or a cursor when multiple results are intended.
- **How does -803 differ from -811 in this case?** The singleton read raises -811 when several rows qualify. A write raises -803 when it would violate an enforced uniqueness rule. Inspect the specific index and its key columns.

Related candidate accounts. [Capgemini Mainframe Developer candidate report · India · January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/)

Technical references. [IBM Db2 for z/OS · SQLCODE -811](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-811) · [IBM Db2 for z/OS · SQLCODE -803](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-803)

#### MNT-04 · Repair an extra row at cursor end

Reported topic

An inherited single-row FETCH loop prints the final account twice after a paragraph is moved. With an empty result it prints one initialized record. Trace the cursor sequence and design the smallest repair and regression test.

The Bengaluru Tech Mahindra candidate reports a cursor lifecycle question. The January 2025 Capgemini account also identifies a cursor scenario.

**Detailed answer**

Trace OPEN, each FETCH, the reporting paragraph and CLOSE in execution order. Reporting should happen after Db2 delivers a row that meets the application’s warning policy. On +100 at the end of single-row fetches, stop before consuming the output variables. They may still hold an earlier record. Look for a status variable being checked too late or overwritten by another SQL statement.

Move report creation inside the successful delivery branch. Handle no-data as an explicit end state and send failed fetches through the existing error path. Save the original diagnostic before cleanup. Close a cursor that was successfully opened, and preserve the program’s existing unit-of-work contract.

Test an empty fixture, one row and three distinct rows. Compare emitted account IDs and counts as well as the return status. With the standard account fixture expect exactly three ordered report rows. Add a controlled fetch-error test so a partial file cannot look like a complete result.

**Follow-up questions**

- **What if the program commits between groups?** Review WITH HOLD and the applicable attachment and commit behavior. After a process restart, reopen from the durable key saved by the application. Cursor position is runtime state.
- **Can every nonzero SQLCODE be treated as end of data?** Use the documented end-of-data condition for the fetch style. Classify other warnings and errors using SQLCODE, SQLSTATE and the relevant SQLCA fields so a failure cannot quietly truncate a report.

Related candidate accounts. [Tech Mahindra Mainframe Developer candidate report · Bengaluru · January 2025](https://www.glassdoor.co.in/Interview/Tech-Mahindra-Mainframe-Developer-Interview-Questions-EI_IE135932.0%2C13_KO14%2C33.htm) · [Capgemini Mainframe Developer candidate report · India · January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/)

Technical references. [IBM Db2 for z/OS · FETCH statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-fetch) · [IBM Db2 for z/OS · SQLCODE +100](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-100) · [IBM Db2 for z/OS · Held and non-held cursors](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=cursors-held-non-held) · [IBM Db2 for z/OS · SQL communication fields in COBOL](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=catiss-defining-sql-communications-area-sqlstate-sqlcode-in-cobol)

### 5–8 years

#### MNT-05 · Trace the executable and package actually promoted

Reported topic

An inherited loader returns -818 after a copybook-only release. Another region reports -805 on the same job name. Explain how the program reaches Db2, which artifacts you compare, and how you make a controlled fix.

The March 2025 Capgemini candidate describes scenario questions on how COBOL-Db2 programs run and how they interact with JCL.

**Detailed answer**

Start with the executed job and resolved procedure. Record the actual load member and library search order, subsystem or location, attachment, plan and package collection. Find the compiler or coprocessor and binder listings, produced DBRM, binding output and release identity. Static SQL depends on the executable and bound database request originating from a compatible preparation.

Classify the two diagnostics separately. The -818 indicates that consistency information in the application and bound request differs. The -805 reports a failed package lookup for the requested identity or consistency token in context. Examine the reason code, package list, collection and actual load token. Matching member names across libraries provide little proof of identical contents, and procedures can resolve differently by region.

Use the copybook dependency list to determine which modules to reprepare. Build a matched load and DBRM, bind the corresponding package under the approved collection, and run a focused smoke test through the same launch path. Retain the prior compatible executable and package so you can restore the pair if the change fails.

**Follow-up questions**

- **Would REBIND always repair the mismatch?** REBIND starts from a package definition that already exists. Determine which runtime or preparation artifact diverged before using a rebuild, BIND of the matched DBRM, REBIND or restoration of the previous pair.
- **What would you add to the regression run?** Check the full launch path in each target region, a real static SQL statement and a null and success case. Keep the actual job ID, load location, package identity and the statement diagnostic with the output.

Related candidate accounts. [Capgemini Mainframe Developer candidate report · India · March 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-march-1-2025-no-offer-negative-34485e13/)

Technical references. [IBM Db2 for z/OS · SQL coprocessor preparation](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=preparation-processing-sql-statements-by-using-db2-coprocessor) · [IBM Db2 for z/OS · SQLCODE -805](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-805) · [IBM Db2 for z/OS · SQLCODE -818](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-818)

#### MNT-06 · Widen a decimal while the old file contract is active

Reported topic

A legacy extract reads DECIMAL(9,2) into S9(7)V99 COMP-3 and sends a fixed output record to two consumers. A new contract needs DECIMAL(11,2). What changes, and how do both versions coexist?

The Tech Mahindra senior candidate in Bangalore Rural reports being asked about equivalent COBOL and Db2 data types and their sizes.

**Detailed answer**

Check catalog precision, scale and nullability, then review the COBOL host declaration and indicator independently of the external file. A direct signed packed mapping for DECIMAL(9,2) is S9(7)V99 COMP-3, which uses five bytes. DECIMAL(11,2) needs S9(9)V99 COMP-3, which uses six. Review arithmetic intermediates and edited output fields. A wider host can still feed a narrow field or shift following fields in a group.

Identify affected copybook consumers, DBRMs, packages and load artifacts. Regenerate or review DCLGEN and inspect intentional deviations. Agree a compatibility plan. For example, keep the existing external record for values in its supported domain and give the new record a distinct version and route after consumer sign-off. Define an explicit exception for a value outside the old format’s capacity.

Rehearse positive, negative, null, zero and boundary values, including the first value beyond the former range. Verify maintained record lengths and offsets, each consumer’s interpretation, and the package-to-load pairing on each route before promotion.

**Follow-up questions**

- **What changes for a nullable amount?** Use an indicator separate from the packed data. Include null, zero and valid nonzero tests. Agree the business handling and serial representation of null independently of decimal width.
- **Does DCLGEN update the downstream file contract?** DCLGEN supplies host-language declarations for a Db2 object. Inventory and verify the output file, record lengths, consumers and deployed executables through the change process.

Related candidate accounts. [Tech Mahindra Senior Mainframe Engineer candidate report · Bangalore Rural · April 2024](https://www.jointaro.com/interviews/companies/tech-mahindra/experiences/senior-mainframe-engineer-bangalore-rural-karnataka-april-1-2024-no-offer-positive-4478bf39/)

Technical references. [IBM Db2 for z/OS · COBOL host and indicator declarations](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-declaring-host-variables-indicator-variables-in-cobol) · [IBM Db2 for z/OS · Generate declarations with DCLGEN](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=definitions-generating-table-view-declarations-by-using-dclgen) · [IBM Db2 for z/OS · SQL coprocessor preparation](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=preparation-processing-sql-statements-by-using-db2-coprocessor)

#### MNT-07 · Backfill a classification while old readers remain active

Workshop scenario

An existing banking outcome table gains a nullable display classification. Older readers still use STATUS. The release must populate the new value gradually and resume after an interruption. Design the rollout and evidence.

**Detailed answer**

List callers and inspect their SQL projections, host records and insert contracts. Prefer an additive rollout using explicit column lists. Keep existing readers supported while the new field is populated. Derive it from authoritative outcome rows and define handling for absent or unexpected outcomes. Send ambiguous cases to review before enabling the new reader.

In the training copy, preflight by run and source line. Update bounded keyed ranges whose new field is still null. Check the intended source outcome and affected count for each unit. Record the coverage key and changes in the same commit. Before reusing that key, compare the immutable payload and outcome. Already populated classifications with a conflicting meaning require investigation.

Run old and new readers side by side. Expect four accepted and eight rejected source occurrences in the held fixture, with both records of 00000008 retained. Expect four accepted records in the clean fixture. Compare source keys and amounts as well as counts. Rehearse an interrupted range and prove exactly which work a later run picks up.

**Follow-up questions**

- **What if the first rerun updates zero rows?** Zero can be correct for a completed range. Verify the durable coverage record and read back keys and values, because an unintended run or changed input can also make the predicate qualify zero rows.
- **How do you retire the old representation?** Wait for evidence that the authorized readers and writers moved to the new contract. Treat removal as a separate change with tested compatibility and recovery points.

Technical references. [IBM Db2 for z/OS · Add a column](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-adding-column-table) · [IBM Db2 for z/OS · GET DIAGNOSTICS](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-get-diagnostics) · [IBM Db2 for z/OS · Unit of work](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recovery-unit-work)

#### MNT-08 · Handle contention while preserving release evidence

Reported topic

Two inherited writers contend on the same banking control row. A proposed maintenance fix makes the release comparison read WITH UR and retries failed updates immediately after -911. What change would you approve and what would you test?

The January 2025 Capgemini candidate reports a question about resolving SQLCODE -911.

**Detailed answer**

Capture the Db2 reason and resource for -911, the application identity and last confirmed commit. Db2 rolled back the current recoverable unit in this case. Earlier work committed by the job can still exist. Establish the effective keys, lock order, statement duration and transaction scope before choosing a SQL or scheduling change.

Keep release evidence on verified committed input. WITH UR can read a value that is later rolled back. Even cursor stability can let separate statements observe different committed versions when data is changing. Prefer a completed immutable input version and prove every read in the report uses that version. Evaluate isolation and lock footprint for any remaining live control read.

If retry is permitted, bound it and resume from durable, reconciled state. Rehearse two writers with an agreed update order. Verify each rollback boundary, then test a retry that could otherwise repeat an already applied source row. Measure contention and compare report completeness and release markers before and after the change.

**Follow-up questions**

- **What if the client never received the COMMIT response?** Treat the outcome as uncertain. Check the completion key, row-level receipts and available durable transaction evidence before resuming. A client error alone cannot establish the transaction outcome.
- **When is WITH UR still suitable?** It can suit an explicitly approximate diagnostic display when the owner accepts transient values. Use validated committed evidence for any release or posting decision.

Related candidate accounts. [Capgemini Mainframe Developer candidate report · India · January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/)

Technical references. [IBM Db2 for z/OS · SQLCODE -911](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-911) · [IBM Db2 for z/OS · Isolation clause](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statement-isolation-clause) · [IBM Db2 for z/OS · Unit of work](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recovery-unit-work)

### 9–12 years

#### MNT-09 · Review a rebind regression and keep a usable fallback

Workshop scenario

A maintained reconciliation package becomes slower after statistics collection and REBIND. An emergency proposal asks for access path reuse everywhere and a switch back if the batch window is missed. Explain your review and required evidence.

**Detailed answer**

Pin the subsystem, collection, package and statement. Compare baseline and candidate EXPLAIN rows for the same query and a relevant data distribution. Check join order, access type, matching columns, sorts and index selection. Correlate with elapsed time, CPU, getpages, row counts and overlap with locks or utilities. The timeline of the release establishes when to investigate, and workload evidence establishes the cause.

Review EXPLAIN, APREUSE and APCOMPARE options and inspect statement-level outcomes. The reuse policy can warn or reject when prior paths cannot be reused. If the site uses PLANMGMT(EXTENDED), inspect the available package copies and verify that a usable previous copy agrees with current application and schema dependencies. Arrange an authorized, rehearsed REBIND PACKAGE with SWITCH(PREVIOUS) only if those conditions are met. Plan any data or executable restoration separately.

Set measurable acceptance and fallback criteria before touching deployment. Compare business output keys and balances, test production-like volume, capture runtime package identity and have the authorized Db2 owner approve the change.

**Follow-up questions**

- **What evidence helps if a bind rejects path reuse?** Keep the bind messages and collect applicable EXPLAIN information. Review the required and candidate paths, index availability, SQL shape and statistics. Test an alternative before accepting the changed path.
- **What if the prior index was dropped?** Validate the saved package copy against current objects. If its dependencies are absent or unusable, work with the DBA on an alternate fallback before proceeding.

Technical references. [IBM Db2 for z/OS · PLAN_TABLE](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-plan-table) · [IBM Db2 for z/OS · Reusing and comparing access paths](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=change-reusing-comparing-access-paths-bind-rebind) · [IBM Db2 for z/OS · Switching to previous access paths](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=change-saving-switching-previous-access-paths)

#### MNT-10 · Gate deployment on the effective schema and package compatibility

Workshop scenario

A Db2 ALTER to widen a banking column completed, but definition evidence shows a pending change and the new COBOL package needs a later APPLCOMPAT. Older online readers must stay available. What must be checked before activation?

**Detailed answer**

Start with the exact ALTER clause, table space attributes, catalog and object status. Some definition changes remain pending until materialization. Establish with the DBA whether REORG is needed, the drain and switch implications, and which objects and packages are affected. Confirm the column definition available to the target SQL after the documented operation.

Inventory old and new loads, DBRMs, packages, plan routes, copybooks and file interfaces. Check active function level and package APPLCOMPAT separately. Establish syntax and behavior dependencies, then bind the candidate under the authorized setting and route. Preserve the old reader’s tested projections and value ranges where the coexistence contract requires them.

Rehearse materialization and both routes in a clone with boundary values. Record ownership, the locking window, recovery evidence and stop criteria. If the new package fails after the definition is committed, identify whether restoring old routing, forward repair, or coordinated data restoration addresses each affected object. Base that decision on the rehearsed compatibility and recovery plan.

**Follow-up questions**

- **Can changing APPLCOMPAT materialize the pending column?** APPLCOMPAT determines application SQL compatibility. Use the documented Db2 operation for materialization and verify the effective definition and object state separately.
- **Would SHRLEVEL CHANGE eliminate outage planning?** Online REORG can still require serialization during its switch. Evaluate potential drains and availability impact for the actual object and workload, then schedule accordingly.

Technical references. [IBM Db2 for z/OS · Pending data definition changes](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=design-pending-data-definition-changes) · [IBM Db2 for z/OS · REORG with pending changes](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tablespace-reorganization-pending-definition-changes) · [IBM Db2 for z/OS · APPLCOMPAT bind option](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=services-applcompat)

#### MNT-11 · Choose a recovery point for the full posting contract

Workshop scenario

A release rehearsal changes balances, receipts and a batch checkpoint in one commit. Someone proposes RECOVER of only the account table space to an earlier copy after a reconciliation defect. What would you recommend to the change owner and DBA?

**Detailed answer**

Map the consistency group. This rehearsal needs balances, signed legs, one receipt per accepted occurrence and a batch marker that describes their committed state. Identify their table spaces and indexes and trace any outputs consumed outside Db2. If only balances go back, the remaining receipts or marker can describe a different durable state.

Preserve the affected evidence and establish the recovery objective with the owner. Compare a governed compensating change against coordinated point-in-time recovery. If recovery is justified, confirm compatible copies and log coverage, the exact shared point, whether each related object can reach it, and expected index and object states. Rehearse the plan with a disposable copy and record the dependent verification steps.

After restoration check row-level coverage for receipts, legs and accounts, and verify the checkpoint matches their actual state. Compare account-level values against known good evidence, then reconcile outputs already delivered with their owners. Require the appropriate release checks and a restart test from verified durable state before allowing more posting.

**Follow-up questions**

- **Why might the newest COPY be a poor target?** Its consistency attributes and time may differ from the boundary the application must restore. Check the recovery option, image-copy scope and logs, application commit evidence, and the other affected objects.
- **What keeps the gate closed after RECOVER?** An unmatched receipt, balance, leg or checkpoint, a blocking object state, unresolved downstream effects, or an unverified source version. Preserve the recovery listings and reconcile each discrepancy.

Technical references. [IBM Db2 for z/OS · Consistency at point-in-time recovery](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=utility-data-consistency-point-in-time-recoveries) · [IBM Db2 for z/OS · Point-in-time recovery](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recover-point-in-time-recovery) · [IBM Db2 for z/OS · Unit of work](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recovery-unit-work)

#### MNT-12 · Keep separate release decisions for equal proposals

Workshop scenario

Both capstone runs propose balances 900.00, 650.00 and 123.45. A maintenance team wants a common release gate because both total 1,673.45. Design the regression comparator and explain why the decisions remain distinct.

**Detailed answer**

The held run starts with twelve source rows, retains eight rejects and accepts four. The clean run accepts all four of its source records. Their accepted business effects agree, which explains the common account balances. Preserve run identity, input ordinal and raw bytes so both rejected occurrences of 00000008 remain visible in the held audit.

Compare each run’s input, accepted and rejected keys in both directions. Check the mapped source bytes and signed effects for every accepted receipt. The four accepted transactions generate five signed legs because an internal transfer contributes both debit and credit. Verify the portfolio total and each account balance, then match the COBOL audit, JCL notice and Db2 disposition before determining release eligibility.

Rehearse a missing clean record, a changed record at the same source position and offsetting errors that leave the portfolio total unchanged. Prove the held route has no training posting effects. Rehearse rollback and positive clean execution, then replay the exact clean identity and verify zero additional receipts, zero additional ledger legs and zero balance mutations.

**Follow-up questions**

- **Would comparing only TXN_ID reveal a missing repeated record?** A set of IDs can hide multiple occurrences. Compare the position and raw payload under the correct input version. Clean records have their own file ordinal as well as the corresponding held ordinal.
- **What does rollback need to restore in the private posting rehearsal?** Verify the opening balance of each account, the absence of attempted receipts and legs, and the batch marker awaiting work. After a successful commit, verify the recorded effects and input identity before treating retry as a no-op.

Technical references. [IBM Db2 for z/OS · Unit of work](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recovery-unit-work) · [IBM Db2 for z/OS · COUNT](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=functions-count) · [IBM Db2 for z/OS · SQLCODE -803](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-803)

## Production Support

### 2–4 years

#### SUP-01 · Triage an unavailable resource from the batch log

Workshop scenario

An overnight COBOL step ends with application RC 12. Its last application message shows SQLCODE -904. The scheduler offers an immediate rerun and downstream publication is waiting. What evidence do you capture before deciding?

**Detailed answer**

Hold publication and record the scheduler run, JES JOBID, failing step, time, subsystem, program and resolved input version. Find the first failing SQL message near the application error. Capture SQLCODE, SQLSTATE and the reason, resource type and resource name from the message or saved SQLCA. Keep any relevant console message and format the saved SQLCA with the site's DSNTIAR route if available. The RC is the program's outcome and can combine several underlying failures.

A -904 means Db2 could not execute that statement because a required resource was unavailable. Look up the exact reason and resource type with the DBA or storage owner. Identify current status and any utility or storage activity on that object. For a FETCH failure, Db2 closes the cursor. Confirm the state of earlier writes from the application log and committed checkpoints before choosing a recovery entry point.

Record the verified cause, owner, next check and dependent jobs in the incident. Resume after the resource owner confirms availability and the application owner confirms the safe checkpoint and comparison totals.

**Follow-up questions**

- **Which information makes two -904 incidents distinct?** The failing statement, subsystem, reason, resource type and resource name. The same SQLCODE can refer to different objects and different availability problems, so route by those tokens and current object status.
- **The scheduler shows the step started cleanly. What else proves success?** Verify the actual application result and durable data evidence. A submitted or started step says nothing about the completed SQL or downstream publication decision.

Technical references. [IBM Db2 for z/OS · SQLCODE -904](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=esc-904) · [IBM Db2 for z/OS · SQLCA in COBOL](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=catiss-defining-sql-communications-area-sqlstate-sqlcode-in-cobol) · [IBM Db2 for z/OS · Using DSNTIAR](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=dsntiar-scenario-using) · [IBM Db2 for z/OS · Unit of work](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recovery-unit-work)

#### SUP-02 · Investigate SQLCODE -305 without changing the input

Reported topic

A support batch displays SQLCODE -305 when it reads the banking held feed. The previous source row was processed successfully. A teammate suggests setting every missing amount to zero and restarting. What do you check and report?

A Tech Mahindra Mainframe Engineer candidate in Bengaluru recalls being asked to explain SQLCODE -305 and its remedy. The banking source positions, triage and restart decision are workshop additions.

**Detailed answer**

Capture the failed SELECT or FETCH, SQLSTATE, module version and row key before executing any diagnostic SQL through the same application. SQLCODE -305 with SQLSTATE 22002 indicates a NULL result reached a host field with no indicator. Trace the actual projection and its indicator association. Even a base column declared NOT NULL can be null-extended by an outer join. Treat the existing host value as unusable after failure.

In the training fixture, line 12 has a malformed raw amount and a null parsed amount. Line 7 contains a genuine numeric zero. Preserve the original line and the reject evidence for the owner. Report which join or projection yielded NULL and reproduce in training with a valid positive amount, numeric zero and a null amount before accepting a signed indicator and an explicit missing-value branch.

Check earlier committed state, journal receipts and output release status with the run owner. Record the approved defect correction or data disposition before rerunning from the durable application boundary.

**Follow-up questions**

- **What role does a negative indicator have in this lab?** For the ordinary NULL result it is -1. Use the null-specific branch and keep the host value out of arithmetic. Check statement warnings and errors before consuming any host fields.
- **How would you confirm the fix leaves an actual zero usable?** Run the line 7 versus line 12 cases. Verify successful SQL and a zero indicator for the numeric zero, and a successful NULL-aware read with a negative indicator for line 12 before routing the malformed record.

Related candidate accounts. [Tech Mahindra Mainframe Engineer candidate account · Bengaluru, January 2025](https://www.jointaro.com/interviews/companies/tech-mahindra/experiences/mainframe-engineer-bengaluru-karnataka-january-1-2025-no-offer-positive-9c4394db/)

Technical references. [IBM Db2 for z/OS · SQLCODE -305](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=codes-305) · [IBM Db2 for z/OS · Declaring COBOL host variables and indicators](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-declaring-host-variables-indicator-variables-in-cobol) · [IBM Db2 for z/OS · SQLCA in COBOL](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=catiss-defining-sql-communications-area-sqlstate-sqlcode-in-cobol)

#### SUP-03 · Read -805 and -818 after an executable promotion

Workshop scenario

A promoted COBOL/Db2 program fails at its first static SQL call. One LPAR reports -805 and another reports -818. Operations sees a package with the expected name. How do you organise the evidence?

**Detailed answer**

Pause further promotion and save the job listing, subsystem, plan, actual load-library resolution and release manifest for each environment. For -805, capture the package identity tokens, the plan and the reason code. A package of the same name can be in a different collection or location, excluded by the effective plan package list, or lack the consistency token sought by the executable. Ask the bind owner to compare the exact package identity.

For -818, capture the two Db2 internal timestamps and named DBRM from the diagnostic. Follow the promoted executable and the DBRM used for the bind back to the same approved precompile build. Check for library precedence, a stale member, a failed bind or an inconsistent deployment between the environments. A fresh bind using the wrong DBRM can keep the failure in place.

Agree one matching executable and package deployment with the release owner, then verify a small read-only smoke test and application results in the same resolved execution context before releasing dependent work.

**Follow-up questions**

- **Which three release artifacts would you match first?** The load member that actually executed, the DBRM from its build and the bound package selected by the actual plan. Include the relevant collection, location and token when comparing their identities.
- **Can you assume no state changed because first SQL failed?** Check the application's order of operations and job history. Other steps, external files or previous units may already have changed state before this failure.

Technical references. [IBM Db2 for z/OS · SQLCODE -805](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-805) · [IBM Db2 for z/OS · SQLCODE -818](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-818) · [IBM Db2 for z/OS · BIND PACKAGE](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=commands-bind-package-dsn)

#### SUP-04 · Explain disappearing rows in the overnight reconciliation

Reported topic

A monitoring query shows one fewer held input than the spool after joining transaction rows to outcome rows. Both stores are available read-only to support. Prove where coverage was lost without changing either table.

A NatWest Mainframe Support candidate in Gurgaon reports SQL joins in the technical round. The discrepancy, tables and reconciliation procedure are workshop additions.

**Detailed answer**

Start by confirming the same input version, run ID and committed read scope in both stores. Count the original transaction rows before any join. Then preserve each source position with a left join to the outcome on its run and source position. Put the run alignment into the join condition. If the outcome side is filtered in the WHERE clause, missing rows can disappear again. Report each unmatched source position and the raw record identity.

Compare COUNT(*) of the left-joined result with COUNT of a non-null outcome key and with accepted and rejected counts. Check that the outcome key is unique and repeat a coverage comparison in the reverse direction to detect unexpected outcomes. Joining on transaction ID alone can distort the held feed because positions 8 and 9 carry the same ID.

Use twelve input rows, four accepts and eight rejects as the cleanly reconciled held baseline. Route the specific missing or duplicate positions to the producer and keep publication held until the relevant evidence is accounted for.

**Follow-up questions**

- **Can identical aggregate counts hide a mismatch?** Yes. One missing source and one repeated source can offset in totals. Compare identities and uniqueness, including a reverse check for outcomes with no input.
- **Why count a right-side non-null key?** COUNT of that key counts matched outcomes. The null-extended rows still contribute to COUNT(*) and reveal preserved inputs without matching evidence.

Related candidate accounts. [NatWest Mainframe Support candidate account · Gurgaon, June 2017](https://www.jointaro.com/interviews/companies/natwest/experiences/mainframe-support-gurgaon-haryana-june-1-2017-accepted-offer-positive-9b7e834b/)

Technical references. [IBM Db2 for z/OS · Joined tables](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=add-ways-join-data-from-more-than-one-table) · [IBM Db2 for z/OS · COUNT aggregate function](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=functions-count)

### 5–8 years

#### SUP-05 · Recover the right unit after -911 or -913

Reported topic

The evening writer fails with -911 and reason 00C90088 while overlapping an online update. The next run reports -913 and reason 00C9008E. Explain what to collect, which changes are at risk and how to decide on a retry.

A Capgemini Mainframe Developer candidate reporting an interview in India recalls being asked how to resolve -911. The comparison to -913 and the support response are workshop additions.

**Detailed answer**

Save the first SQL diagnostic, reason token, resource identity, time and statement for each run. Correlate them with holder and waiter observations and the active job or transaction on that resource. 00C90088 identifies a deadlock and 00C9008E a timeout. Document the overlap and whether the failure is reproducible across work on the same accounts, partitions or utilities.

A -911 reports rollback of the current unit to the previous commit. Previously committed work can remain durable. A -913 reports statement failure and requires confirming the application or attachment's unit-of-work disposition. In particular, Db2 closes the cursor when the failed statement was FETCH. Use the logs and committed checkpoint or receipt evidence to determine which unit is eligible for replay.

Pause automation if the boundary or holder is uncertain. Agree a bounded retry with the application owner after the blocker is resolved. For repeats, review ordering of account access, access paths and schedule overlap with the DBA; confirm the fix against both financial totals and affected source identities.

**Follow-up questions**

- **Would increasing the timeout resolve a deadlock?** It changes how long requests can wait and may affect service time. A cycle still needs resolution. Review the wait chain and transaction design with the DBA.
- **What evidence would you preserve after a successful retry?** Record the last committed position, retried source range and receipt keys. Compare balances, row counts and dependent release status with the expected result.

Related candidate accounts. [Capgemini Mainframe Developer candidate account · India, January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/)

Technical references. [IBM Db2 for z/OS · SQLCODE -911](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-911) · [IBM Db2 for z/OS · SQLCODE -913](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-913) · [IBM Db2 for z/OS · Monitoring concurrency and locks](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=performance-monitoring-concurrency-locks) · [IBM Db2 for z/OS · Unit of work](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recovery-unit-work)

#### SUP-06 · Choose a JES restart after several committed chunks

Reported topic

A batch processed an immutable feed, committed several chunks, then ended partway through the next chunk. The proposed restart begins at PAY. Its input was a passed temporary data set in the original job. Decide what to rebuild and what to replay.

The NatWest Mainframe Support report names JCL restart choices. A Pune Capgemini mainframe candidate also names restart as a topic. The checkpoint and replay case is new.

**Detailed answer**

Get the exact original input version and stage controls from the failed job. Read the steps that actually ran, their outputs and disposition. At a deferred restart, the original job's passed temporary input may be unavailable. Decide with application operations how to reproduce the staging input from the retained original source, or use the approved permanent restart snapshot if one exists. Compare row identities and counts before the resumed PAY step.

Reconcile the application's committed checkpoint with durable receipts and verify the in-flight unit's disposition. For a consistent checkpoint and receipts, choose the next unprocessed source identity in the application's prescribed order. Preserve the same batch key and retry boundary, and handle non-Db2 artifacts such as partially written reports under their own recovery rules. An earlier successful COMMIT can survive a failing job step.

Record the restart point, exact input and expected deltas with the scheduler and application owner. Keep dependents held until receipts, journal effects and published outputs are consistent.

**Follow-up questions**

- **What if the checkpoint and receipts disagree?** Keep the restart on hold. Compare committed evidence under the same batch identity with the owner and reconcile the gap before choosing a source boundary.
- **What if the old file is unavailable but it can be recreated today?** Use a recreated input only after proving that its exact content, order and identity match the retained source. Current production data can yield a different feed.

Related candidate accounts. [NatWest Mainframe Support candidate account · Gurgaon, June 2017](https://www.jointaro.com/interviews/companies/natwest/experiences/mainframe-support-gurgaon-haryana-june-1-2017-accepted-offer-positive-9b7e834b/) · [Capgemini Mainframe Developer candidate account · Pune, February 2022](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-pune-february-1-2022-accepted-offer-positive-d5c4bcc7/)

Technical references. [IBM z/OS · JCL RESTART parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=parameters-restart-parameter) · [IBM Db2 for z/OS · Unit of work](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recovery-unit-work) · [IBM Db2 for z/OS · COMMIT statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-commit)

#### SUP-07 · Separate a slow access path from a long wait

Workshop scenario

The same Db2 batch extract took 20 minutes last week and 95 minutes after a maintenance weekend. A colleague wants an immediate REBIND because today's EXPLAIN shows a scan. What measurements and artifact versions do you compare?

**Detailed answer**

Capture both executions' subsystem, package and statement identity, input volume, qualified object names, elapsed time, CPU, I/O and suspension breakdown from the available accounting and job records. Separate a change in work per row from time spent waiting on locks, storage or a concurrent utility. Compare the actual workload and parameter ranges with the supposedly comparable run.

For a static statement, obtain evidence for the package and version that executed, including retained plan evidence from the known good run if present. Use EXPLAIN and PLAN_TABLE data to compare the access type, matching columns and index name in context. A fresh EXPLAIN of pasted text can use today's statistics, current attributes and a different optimization context. Check bind and RUNSTATS timing against the incident window.

Present the measured difference to the DBA and application owner before a package change. Validate any approved action using the same representative input, per-account result comparison and agreed elapsed-time and contention bounds.

**Follow-up questions**

- **The new query scans a tiny lookup table. Is that enough evidence of a regression?** No. Check table size, number of executions, I/O and elapsed breakdown. A scan may be inexpensive; another operation can consume the missing time.
- **Which metrics keep a tuning fix from trading off integrity?** Compare each output key and amount, duplicate and reject counts, commit checkpoints, and the publication decision, alongside CPU, time and concurrency effects.

Technical references. [IBM Db2 for z/OS · EXPLAIN statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-explain) · [IBM Db2 for z/OS · PLAN_TABLE](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-plan-table) · [IBM Db2 for z/OS · Maintaining database statistics](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statistics-maintaining-db2-database) · [IBM Db2 for z/OS · Monitoring concurrency and locks](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=performance-monitoring-concurrency-locks)

#### SUP-08 · Handle a COPY-pending write failure

Workshop scenario

A private training table space was loaded with LOG NO and no inline image copy. A read succeeds, but the next required update fails with -904. The table space is reported COPY-pending. Explain your action and verification.

**Detailed answer**

Record the named object, member or partition scope, exact SQL diagnostic and pending status. Review the LOAD control cards and completion listing for LOG mode, inline-copy options and actual results. The reported state is consistent with a LOG NO load without a usable inline copy. A successful read of the loaded rows can coexist with restricted writes and reduced recovery capability.

Hold the dependent write, retain the loaded input and ask the DBA to choose a supported recovery-base action. In the stated example, an approved full image copy of the affected scope with the required consistency rules can establish the recovery base and clear the restriction. Confirm the copy identity, registered catalog entry, completion and resulting object status. Do not override the status just to get the scheduler moving.

After verification, check that the original update produced no effects and that any earlier units are understood. Reconcile the loaded input and cleared status before restarting the affected unit under the approved runbook.

**Follow-up questions**

- **Why capture the copy's actual object and partition?** A file with a plausible name can belong to the wrong object or coverage. Verify its catalog identity and copy scope against the resource reported by Db2.
- **Would a successful SELECT justify releasing the waiting update?** Use the restriction and recovery evidence as separate checks. Confirm the supported image copy and allowed update status before resuming the write.

Technical references. [IBM Db2 for z/OS · SQLCODE -904](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=esc-904) · [IBM Db2 for z/OS · DISPLAY DATABASE](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=commands-display-database-db2) · [IBM Db2 for z/OS · Resetting COPY-pending status](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=utility-resetting-copy-pending-status) · [IBM Db2 for z/OS · SYSIBM.SYSCOPY catalog table](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-syscopy)

### 9–12 years

#### SUP-09 · Decide recovery after a lost COMMIT response

Workshop scenario

After a Db2 posting batch sends COMMIT, the connection drops before the caller sees the reply. One outward file may already have been handed to a downstream consumer. Lead the incident and decide how to resume safely.

**Detailed answer**

Pause automatic retries and release of dependent work. Preserve the batch business key, source version, statements, connection diagnostics, times and downstream delivery evidence. Get the application owner and DBA to establish the committed state from an approved independent read of the marker, receipt set, journals and balances for that exact key. The connection failure leaves the application without the reply that it expected.

Make the decision from durable state and a verified ownership boundary. If the marker, all required receipts and effects agree, treat that unit as posted and reconcile the outward file without reapplying it. If the owner confirms the unit rolled back and all of those effects are absent, approve replay of the identical input with the existing idempotency guard. Hold partial, ambiguous or different-key evidence while responsible owners investigate.

Resolve file delivery independently with the downstream owner. Confirm delivery and consumption receipts or the consumer's duplicate protection before resending anything. Record the evidence, decision, owner and next validation checkpoints in the incident.

**Follow-up questions**

- **You see a POSTED flag but fewer receipts than expected. What next?** Hold replay and release. Compare the intended transaction scope and the exact input and receipt identities. Investigate whether the marker was committed in a different unit or you are reading inconsistent evidence.
- **How do you confirm neither side posted twice?** Compare unique batch and source receipts, account legs and final balances on the database side. On the consumer side inspect receipt identifiers and accepted effects for the original and any later delivery.

Technical references. [IBM Db2 for z/OS · COMMIT statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-commit) · [IBM Db2 for z/OS · Unit of work](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recovery-unit-work)

#### SUP-10 · Coordinate recovery of balances, receipts and checkpoints

Workshop scenario

A bad batch posted after a verified image copy. Someone proposes recovering just the account-balance table space to last night's copy. Receipts and the checkpoint are in other table spaces, and valid transactions followed the bad batch. Compare recovery options and design the release gate.

**Detailed answer**

Establish the incident interval, exact affected objects and application identities, later valid writes and any external effects. Preserve the evidence and stop dependent publication where appropriate. With the DBA, inventory copies, log availability, recovery points, partitions, indexes, dependent objects and other workloads that would be affected. Confirm the tolerated data-loss window and recovery time with the business owner.

An isolated balance recovery can create a mismatch with receipts and checkpoints, and it can lose later legitimate work. Have the owners compare a scoped compensating application change with recovery to a consistent point across the required objects plus verified replay of later valid work. Verify the option's prerequisites on the target subsystem, including the effects on object and index states. Preserve evidence of the prior and final states.

Rehearse where possible. Release after verified index and object status, consistent marker and receipt coverage, per-account balance deltas and reconciled external delivery. Record the approved decision and residual exceptions.

**Follow-up questions**

- **Why does the newest full image copy alone provide insufficient evidence?** Identify the intended business recovery point, the prior copy and log chain, related object time alignment and subsequent transactions that must survive.
- **What if the recovered tables reconcile but a settlement file is already consumed?** Give that file its own incident workstream. Coordinate with its owner to reconcile acknowledged and applied effects, then agree an authorized correction or replay with end-to-end duplicate protection.

Technical references. [IBM Db2 for z/OS · Point-in-time recovery](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recover-point-in-time-recovery) · [IBM Db2 for z/OS · Data consistency for point-in-time recoveries](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=utility-data-consistency-point-in-time-recoveries) · [IBM Db2 for z/OS · SYSIBM.SYSCOPY catalog table](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-syscopy)

#### SUP-11 · Defend a banking hold when the proposed balance matches

Reported topic

The COBOL/JCL held case returns PAY RC 4 and the clean case returns PAY RC 0. Both proposals total 1673.45. The release owner asks whether the JCL gate can be changed to let the held case pass while the team clears eight rejects.

A NatWest Mainframe Support candidate reports questions on JCL COND parameters. The held-versus-clean banking release decision is an adaptation using the course's COBOL, JCL and Db2 capstones.

**Detailed answer**

Confirm the business meaning of PAY's return codes with the application owner. In this capstone 4 leads to HOLD and 0 leads to CANDIDAT, which permits candidate review. Read the actual executed branch and DD outputs. If COND is used, a true test bypasses the step. For release, a positive named-step IF with separate reconciliation and authorization checks makes the dependency explicit. Keep the real held batch at the documented hold.

The held input contains twelve positions, four accepts and eight rejects. The clean file contains the four accepted records, and its four outputs can be reconciled without the eight rejected occurrences. Both proposals match because the accepted effects coincide. Compare per-account amounts, audit identities, the reject stream, input version and control disposition. Preserve the two held duplicate occurrences at positions 8 and 9.

Explain the hold and options to the owner. The Db2 Module 17 post is a private rehearsal with its own gate. Business publication requires the authorised decision and completed independent evidence.

**Follow-up questions**

- **Can RC 0 from a downstream JCL step overrule the hold?** A downstream utility code has its own meaning. Follow the named PAY and reconciliation gates and the signed release decision for the relevant input version.
- **What should a shift handoff say while leaving the batch held?** List the batch version, PAY and branch evidence, exact input/accept/reject counts, both duplicate positions, remaining approvals, and the owner expected to act on each exception.

Related candidate accounts. [NatWest Mainframe Support candidate account · Gurgaon, June 2017](https://www.jointaro.com/interviews/companies/natwest/experiences/mainframe-support-gurgaon-haryana-june-1-2017-accepted-offer-positive-9b7e834b/)

Technical references. [IBM z/OS · EXEC COND parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=execution-bypassing-executing-steps-based-return-codes) · [IBM z/OS · Using IF/THEN/ELSE/ENDIF](https://www.ibm.com/docs/en/zos/3.1.0?topic=steps-using-ifthenelseendif-statement-construct) · [IBM Db2 for z/OS · COUNT aggregate function](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=functions-count) · [IBM Db2 for z/OS · Unit of work](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recovery-unit-work)

#### SUP-12 · Recover a cursor batch when a commit changes its state

Reported topic

After a release shortened a cursor-driven writer's commit interval, support starts seeing -501 near chunk boundaries. Operations wants to add WITH HOLD everywhere. How would you diagnose the regression and protect restart?

Capgemini's Pune candidate lists cursors and restart among the topics asked. The mid-cursor commit, support plan and WITH HOLD follow-up are authored.

**Detailed answer**

Capture the first -501 along with cursor name, SQL statement, job step, package version and trace surrounding OPEN, FETCH, CLOSE, COMMIT and rollback. A -501 shows FETCH or CLOSE found the cursor closed. Check for a commit after OPEN on a non-held cursor, a failed OPEN, a prior explicit close or a unit ending through error handling. Confirm what changed in last night's release and which chunk effects are already durable.

Evaluate the exact cursor and attachment with the developers and DBA. A suitable held cursor can remain open across a commit in a continuing application. Full rollback or task termination still affects the live cursor and restart relies on durable progress. Review lock duration and the intended access path before broadening use of WITH HOLD. Capture the input ordering key and committed receipt checkpoint as part of the supported recovery procedure.

Prove the correction in a monitored run with a chunk boundary, an injected error and a resumed attempt. Check cursor status, exact receipts, account balances and downstream publication before widening release.

**Follow-up questions**

- **Can a held cursor restore its position after a failed address space restarts?** Use the durable checkpoint and a stable deterministic key to reopen at the next eligible record. Runtime cursor position needs the original live application.
- **Which two effects would you check if commit frequency changes?** Compare lock contention and elapsed cost, then confirm the committed unit boundaries and checkpoint still match receipt coverage. Include a failure near the new boundary.

Related candidate accounts. [Capgemini Mainframe Developer candidate account · Pune, February 2022](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-pune-february-1-2022-accepted-offer-positive-d5c4bcc7/)

Technical references. [IBM Db2 for z/OS · SQLCODE -501](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=codes-501) · [IBM Db2 for z/OS · Held and non-held cursors](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=cursors-held-non-held) · [IBM Db2 for z/OS · COMMIT statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-commit) · [IBM Db2 for z/OS · Unit of work](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recovery-unit-work)

## Mock interviews

Use one row as a mock interview. Give each initial answer aloud, take a follow-up, then compare your reasoning with the worked answer.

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

Score each answer on four points. Identify the symptom and its context, cite the evidence that changes your decision, choose an action with a clear stopping condition, and name the checks that verify the final state.

[Banking capstone evidence guide](../bank-capstone/README.md)

## Source register

### Public candidate accounts

- The Bengaluru candidate entry reports questions about -305, Db2-to-COBOL types, finding employees without a department, and the cursor lifecycle. [Tech Mahindra Mainframe Developer · candidate report, Bengaluru, January 2025](https://www.glassdoor.co.in/Interview/Tech-Mahindra-Mainframe-Developer-Interview-Questions-EI_IE135932.0%2C13_KO14%2C33.htm)
- The candidate reports being asked how inner and left outer joins differ, as well as a cursor question. [Capgemini Mainframe Developer · candidate report, Surat City, September 2024](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-surat-city-september-1-2024-no-offer-positive-8a12f7d0/)
- The candidate names troubleshooting SQLCODEs -811 and -803 as interview topics. [IBM Senior Mainframe Developer · candidate report, Bengaluru, September 2022](https://www.jointaro.com/interviews/companies/ibm/experiences/senior-mainframe-developer-bengaluru-september-1-2022-accepted-offer-positive-9d99a6b1/)
- The candidate describes a scenario-based interview covering joins and subqueries, and names a question about corresponding COBOL and Db2 data types and sizes. [Tech Mahindra Senior Mainframe Engineer · candidate report, Bangalore Rural, April 2024](https://www.jointaro.com/interviews/companies/tech-mahindra/experiences/senior-mainframe-engineer-bangalore-rural-karnataka-april-1-2024-no-offer-positive-4478bf39/)
- The candidate names a second-highest-salary SQL exercise and a Db2 compilation question. [IBM Senior Mainframe Developer · candidate report, Chennai, December 2023](https://www.jointaro.com/interviews/companies/ibm/experiences/senior-mainframe-developer-chennai-december-20-2023-accepted-offer-positive-2156cc3a/)
- The candidate reports scenarios about how COBOL–Db2 programs work, including their interaction with JCL. [Capgemini Mainframe Developer · candidate report, India, March 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-march-1-2025-no-offer-negative-34485e13/)
- The candidate reports a question on diagnosing -911, a cursor scenario, and a SQL question about duplicate records. [Capgemini Mainframe Developer · candidate report, India, January 2025](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-india-january-1-2025-no-offer-positive-b2bbfd81/)
- The candidate reports topics on Db2 binding options, isolation, SQLCODE experience, COBOL type conversion and how UNION differs from a join. [Mphasis Senior Software Engineer · candidate report, India, March 2025](https://www.jointaro.com/interviews/companies/mphasis/experiences/senior-software-engineer-india-march-1-2025-accepted-offer-positive-2890e0b9/)
- This Mainframe Support candidate in Gurgaon reported SQL joins, JCL restart choices and COND parameters. The banking data, shift handover and advice are adaptations. [NatWest Mainframe Support candidate account · Gurgaon, June 2017](https://www.jointaro.com/interviews/companies/natwest/experiences/mainframe-support-gurgaon-haryana-june-1-2017-accepted-offer-positive-9b7e834b/)
- The candidate reports an explanation and resolution question for SQLCODE -305, plus Db2 types, cursor lifecycle and restart topics. The production incident is an adaptation. [Tech Mahindra Mainframe Engineer candidate account · Bengaluru, January 2025](https://www.jointaro.com/interviews/companies/tech-mahindra/experiences/mainframe-engineer-bengaluru-karnataka-january-1-2025-no-offer-positive-9c4394db/)
- The candidate names null indicators, cursors, Db2 queries and restart as interview topics. The public account gives topics without exact cursor or restart prompts. [Capgemini Mainframe Developer candidate account · Pune, February 2022](https://www.jointaro.com/interviews/companies/capgemini/experiences/mainframe-developer-pune-february-1-2022-accepted-offer-positive-d5c4bcc7/)

### Technical references

- Host representations for integers, packed decimals and fixed or varying strings, along with small-integer indicator fields. [IBM Db2 for z/OS · COBOL host and indicator declarations](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-declaring-host-variables-indicator-variables-in-cobol)
- Generation of declarations from table or view definitions and use in embedded SQL applications. [IBM Db2 for z/OS · Generating declarations with DCLGEN](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=definitions-generating-table-view-declarations-by-using-dclgen)
- Assigning a null result to an output variable when its indicator is missing. [IBM Db2 for z/OS · SQLCODE -305](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-305)
- No data and end-of-data boundaries, including SELECT INTO and FETCH. [IBM Db2 for z/OS · SQLCODE +100](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-100)
- Existence tests evaluated through a subquery. [IBM Db2 for z/OS · EXISTS predicate](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=predicates-exists-predicate)
- Preserved-side rows and null extension in outer joins. [IBM Db2 for z/OS · Outer joins](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=table-outer-joins)
- Multiple rows in a singleton SELECT INTO or a scalar-subquery context. [IBM Db2 for z/OS · SQLCODE -811](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-811)
- A write conflicts with uniqueness enforced by an index or constraint. [IBM Db2 for z/OS · SQLCODE -803](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-803)
- Primary, unique and foreign keys for evidence tables and posting ledgers. [IBM Db2 for z/OS · Db2 keys](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-db2-keys)
- DECLARE, OPEN, FETCH, terminal conditions, and CLOSE for one-row cursor processing. [IBM Db2 for z/OS · Executing SQL with a row cursor](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=cursor-executing-sql-statements-by-using-row)
- Held cursor position after commit, closure conditions and restart limitations. [IBM Db2 for z/OS · Held and non-held cursors](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=cursors-held-non-held)
- Build products of the integrated SQL processing path and their use during preparation. [IBM Db2 for z/OS · SQL coprocessor preparation](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=preparation-processing-sql-statements-by-using-db2-coprocessor)
- DBRM binding, collections, package options, and package identification. [IBM Db2 for z/OS · BIND PACKAGE](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=commands-bind-package-dsn)
- Plan and package-list relationships used by the Db2 attachment runtime. [IBM Db2 for z/OS · BIND PLAN](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=commands-bind-plan-dsn)
- Missing or unreachable package identity and reason-specific diagnosis. [IBM Db2 for z/OS · SQLCODE -805](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-805)
- Mismatch between the internal build timestamp in an application and the value associated with binding its DBRM. [IBM Db2 for z/OS · SQLCODE -818](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-818)
- Rollback of the current unit after deadlock or timeout and reason information. [IBM Db2 for z/OS · SQLCODE -911](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-911)
- Unsuccessful statement after deadlock or timeout and the need to confirm transaction disposition. [IBM Db2 for z/OS · SQLCODE -913](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=codes-913)
- Statement isolation options, restrictions and observable consistency. [IBM Db2 for z/OS · Isolation clause](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statement-isolation-clause)
- UNION ALL, UNION, INTERSECT and EXCEPT semantics. [IBM Db2 for z/OS · Fullselect and set operators](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=queries-fullselect)
- Rating tied values with DENSE_RANK, RANK or ROW_NUMBER, and filtering the result in an outer query. [IBM Db2 for z/OS · OLAP specifications](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=expressions-olap-specifications)
- Reading plan provenance, access type, chosen index, matching columns and sort details. [IBM Db2 for z/OS · PLAN_TABLE](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-plan-table)
- Matching leading index columns and interpreting MATCHCOLS. [IBM Db2 for z/OS · Matching index scan](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=dx-matching-index-scan-matchcols0)
- Catalog statistics used in access path selection and the operational impact of collecting them. [IBM Db2 for z/OS · Maintaining database statistics](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statistics-maintaining-db2-database)
- Durability and the end of a unit of recovery. [IBM Db2 for z/OS · COMMIT](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-commit)
- Reversal of uncommitted work and cursor effects. [IBM Db2 for z/OS · ROLLBACK](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-rollback)
- Step restart controls and their scope at the job level. [IBM z/OS · JCL RESTART parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=parameters-restart-parameter)
- Package compatibility behavior and its relationship to subsystem function levels. [IBM Db2 for z/OS · APPLCOMPAT bind option](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=services-applcompat)
- Column addition, existing rows, and considerations for application compatibility. [IBM Db2 for z/OS · Adding a column](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-adding-column-table)
- PLANMGMT package copies and the scope of switching an access path back. [IBM Db2 for z/OS · Saving and switching access paths](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=change-saving-switching-previous-access-paths)
- Cursor positioning, result delivery, end of data and warnings. [IBM Db2 for z/OS · FETCH statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-fetch)
- COBOL program access to SQLCA, SQLCODE and SQLSTATE. [IBM Db2 for z/OS · SQL communication fields in COBOL](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=catiss-defining-sql-communications-area-sqlstate-sqlcode-in-cobol)
- Affected-row counts and conditions associated with a statement. [IBM Db2 for z/OS · GET DIAGNOSTICS](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-get-diagnostics)
- Application changes, commit points and the scope of rollback. [IBM Db2 for z/OS · Unit of work](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recovery-unit-work)
- Bind-time reuse policies, warnings and errors, and EXPLAIN evidence. [IBM Db2 for z/OS · Reusing and comparing access paths](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=change-reusing-comparing-access-paths-bind-rebind)
- Conditions under which an ALTER operation remains pending. [IBM Db2 for z/OS · Pending data definition changes](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=design-pending-data-definition-changes)
- Materialization of pending changes and serialization implications. [IBM Db2 for z/OS · REORG with pending changes](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tablespace-reorganization-pending-definition-changes)
- Effect of recovery point, copy attributes and related objects. [IBM Db2 for z/OS · Consistency at point-in-time recovery](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=utility-data-consistency-point-in-time-recoveries)
- Recovery targets and potential index status consequences. [IBM Db2 for z/OS · Point-in-time recovery](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=recover-point-in-time-recovery)
- Row counts and the treatment of null expression results. [IBM Db2 for z/OS · COUNT](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=functions-count)
- Unavailable resource diagnostics, including reason code, resource type, resource name and cursor FETCH behavior. [IBM Db2 for z/OS · SQLCODE -904](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=esc-904)
- How an application can turn a saved SQLCA into a readable diagnostic message. [IBM Db2 for z/OS · Using DSNTIAR](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=dsntiar-scenario-using)
- A null output assigned to a host field without an indicator. [IBM Db2 for z/OS · SQLCODE -305](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=codes-305)
- Inner and outer join row preservation. [IBM Db2 for z/OS · Joined tables](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=add-ways-join-data-from-more-than-one-table)
- Observation of lock contention and suspension. [IBM Db2 for z/OS · Monitoring concurrency and locks](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=performance-monitoring-concurrency-locks)
- EXPLAIN for a statement, existing package or cached dynamic SQL under supported conditions. [IBM Db2 for z/OS · EXPLAIN statement](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=statements-explain)
- COPY-pending after LOG NO LOAD and the full image copy recovery path. [IBM Db2 for z/OS · Resetting COPY-pending status](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=utility-resetting-copy-pending-status)
- Catalog identity of image copies and recovery events. [IBM Db2 for z/OS · SYSIBM.SYSCOPY catalog table](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=tables-syscopy)
- Reported status of table and index spaces. [IBM Db2 for z/OS · DISPLAY DATABASE](https://www.ibm.com/docs/en/db2-for-zos/13.0.0?topic=commands-display-database-db2)
- Return-code tests that bypass an EXEC step when their conditions evaluate true. [IBM z/OS · EXEC COND parameter](https://www.ibm.com/docs/en/zos/3.2.0?topic=execution-bypassing-executing-steps-based-return-codes)
- Examples of named-step conditions and job-branch processing. [IBM z/OS · Using IF/THEN/ELSE/ENDIF](https://www.ibm.com/docs/en/zos/3.1.0?topic=steps-using-ifthenelseendif-statement-construct)
- FETCH or CLOSE was attempted on a cursor that is not open. [IBM Db2 for z/OS · SQLCODE -501](https://www.ibm.com/docs/en/db2-for-zos/12.0.0?topic=codes-501)
