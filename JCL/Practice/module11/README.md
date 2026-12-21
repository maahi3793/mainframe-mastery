# JCL Module 11: Procedures & Symbolic Parameters

Open the [lesson](../../modules/module-11-procedures.html). This module has two topic jobs and one cumulative job, full source explanations and fourteen practice exercises. Interview questions remain in Module 18.

## Jobs and expected behavior

| Job | Download | Suggested member | Source records | Expected behavior |
| --- | --- | --- | ---: | --- |
| J11SYM | [J11P01_SYMBOLS.jcl](../../jobs/module11/J11P01_SYMBOLS.jcl) | `J11P01` | 22 | After a successful target run, FIRST/COPY SYSUT2 contains the first two lines of expected-symbols-text.txt. SECOND/COPY SYSUT2 contains its last two lines. These are distinct spool data sets even if the two calls resolve to the same class. |
| J11OVR | [J11P02_DDOVR.jcl](../../jobs/module11/J11P02_DDOVR.jcl) | `J11P02` | 27 | After SEED and READIT/COPY both complete successfully, READIT/COPY SYSUT2 shows the three rows in expected-dd-override-text.txt in source order. The temporary input was created with FB80 attributes, and its reader requests deletion on receipt. |
| J11BANK | [J11C01_BANKPROC.jcl](../../jobs/module11/J11C01_BANKPROC.jcl) | `J11C01` | 35 | After DEPOSIT, REVIEW/PREVIEW and REVIEW/VERIFY complete successfully, the two independent SYSUT2 streams show the same five rows. Compare PREVIEW with lines 1–5 and VERIFY with lines 6–10 of expected-bank-proc-text.txt. The held-proposal sentence is planning text for COBOL Module 15. Only IEBGENER executes here. |

Expected text is supplied for comparison; it is not captured JES output. No target execution, job ID or utility log is fabricated. Compare the job-specific record contract and allow for documented fixed-record padding and spool presentation. Keep actual system diagnostics separate from application text.

## Prepare your practice copies

1. Use your installation’s approved training job card and library. ACCT and other marked values are literal placeholders; replace them according to site rules.
2. Transfer ASCII source using the appropriate target text conversion and record handling. Keep columns, straight quotes and source boundaries intact.
3. Use the short member names in the table. A downloaded filename and the job name inside it are different identities.
4. Preserve the original examples. Make the intended changes in separate training copies.

## Submit and inspect

1. Submit J11P01_SYMBOLS.jcl. Expand FIRST and SECOND, compare both COPY SYSUT2 outputs against the appropriate two-row oracle slices, and record the resolved SYSOUT operands.
2. Submit J11P02_DDOVR.jcl. Check SEED, locate READIT/COPY, and compare the inherited DSN, overridden disposition and three output rows.
3. Submit J11C01_BANKPROC.jcl. Use the DEPOSIT result and the expanded order of PREVIEW and VERIFY to confirm the intended dependency. Compare each procedure SYSUT2 against its own five-row range.
4. Record the actual JES job IDs, source and expanded JCL, return codes, overrides, output observations and site-specific adjustments in the run worksheet.

### J11P01: Call one procedure with two symbol bindings

Invoke one local copy procedure twice, first with its default output class and then with a caller-supplied symbol. Bind separate in-stream inputs to the same inner DD interface.

After a successful target run, FIRST/COPY SYSUT2 contains the first two lines of expected-symbols-text.txt. SECOND/COPY SYSUT2 contains its last two lines. These are distinct spool data sets even if the two calls resolve to the same class.

[Expected text](expected-symbols-text.txt).

**Before running**

- Use an authorized z/OS training system. Replace ACCT and choose approved JOB class and message class settings. Set LABCLASS to an approved SYSOUT class so the SECOND/COPY text can be retrieved.
- Keep each qualified COPY.ROWS DD and its data together, after the invoking EXEC and after any other changes for that call. Transfer as text without tabs or a byte-order mark.

**Inspect**

- Locate FIRST with procedure step COPY, then SECOND with procedure step COPY. Record both normal outcomes and copy the two SYSUT2 streams in call order for comparison.
- Inspect the effective SYSUT2 operand under each invocation. FIRST inherits the PROC default of SYSOUT=* and SECOND gets the explicit LABCLASS value. Identical routing under the sample defaults still leaves two separately identified outputs.
- Verify that the first call cannot see the second call's input and vice versa. Utility diagnostics use SYSPRINT.

### J11P02: Override selected DD parameters

Seed a temporary file and change two existing DD parameters on a procedure invocation. Inspect which operands the caller changes and which remain inherited from the procedure.

After SEED and READIT/COPY both complete successfully, READIT/COPY SYSUT2 shows the three rows in expected-dd-override-text.txt in source order. The temporary input was created with FB80 attributes, and its reader requests deletion on receipt.

[Expected text](expected-dd-override-text.txt).

**Before running**

- Use an authorized z/OS training system. Replace ACCT and adapt JOB fields and SYSDA to approved site values. Confirm that the effective SYSOUT class is browsable.
- In READIT, keep COPY.SYSUT1 before COPY.SYSUT2, matching their order inside the COPY procedure step. Keep the scratch DSN temporary and the producer and consumer in the same submission.

**Inspect**

- Use the expanded listing to confirm that COPY.SYSUT1 retained DSN=&&M11ROWS but now requests DISP=(OLD,DELETE). Locate COPY.SYSUT2 and confirm it uses SYSOUT=*.
- Inspect the outcomes and sysout for SEED and READIT/COPY. Compare three payload rows and locate disposition messages if the installation reports them.

### J11C01: Run two procedure steps for bank evidence review

Seed a scratch evidence manifest, invoke a two-step review procedure under an explicit producer gate, and override DDs on the two internal steps in their template order.

After DEPOSIT, REVIEW/PREVIEW and REVIEW/VERIFY complete successfully, the two independent SYSUT2 streams show the same five rows. Compare PREVIEW with lines 1–5 and VERIFY with lines 6–10 of expected-bank-proc-text.txt. The held-proposal sentence is planning text for COBOL Module 15. Only IEBGENER executes here.

[Expected text](expected-bank-proc-text.txt).

**Before running**

- Use an authorized z/OS training system. Replace ACCT and apply approved JOB class, message class and SYSDA settings. Confirm PRINTCLS=H is approved and browsable for VERIFY, or substitute the approved output class. Keep the local procedure definitions and temporary data in this job.
- Keep REVIEW's override sequence PREVIEW then VERIFY. The first reader receives and passes temporary work; the second reader requests final deletion.

**Inspect**

- Read the expanded listing with the external REVIEW label and the internal PREVIEW and VERIFY names. Inspect the changed output operand on PREVIEW and the changed input disposition on VERIFY.
- Compare PREVIEW with oracle lines 1–5 and VERIFY with oracle lines 6–10 in two separate SYSUT2 streams. Record both step outcomes and compare payload counts. The copies show evidence routing. The banking design would additionally need business-balance checks and a publication approval.
- If DEPOSIT does not return zero, inspect DEPOSIT before looking for either procedure stream. An intended bypass is different from missing spool after an eligible execution.

## Notes and limits

- Jobs use ordinary IEBGENER copies and temporary training disks. The illustrations of cataloged procedures and INCLUDE are reference fragments for an approved site library setup.
- The expected text preserves visible record order and omits right-padding. The combined text for J11P01 and J11C01 represents two streams with documented boundaries.
- Capture the actual procedure-step identity and resolved data definitions along with the output. A matching text file alone cannot establish the host's class routing or allocation.
- The three labs use non-nested in-stream procedures and sequential IEBGENER copying. The lesson introduces nested and cataloged processing with reference snippets.
- Whether a class is approved and browsable, the library search configuration, allocation, and JES retention depend on the installation. Expected text is source-derived. Target results require an actual run.
- The cumulative manifest lab demonstrates procedure reuse and evidence routing. Module 17 needs an approved target build, data bindings, reconciliation and release policy for the banking application.

## Practice

Complete [the fourteen exercises](practice-exercises.md) and compare your explanation with their self-checks. Use the [run worksheet](run-evidence-template.md) for actual target evidence. Keep it marked Not run until execution occurs.

## Banking connection

J11C01 uses a reusable two-step procedure to copy review evidence while retaining explicit DD ownership and the scratch file lifecycle. COBOL Module 15 owns the banking record layouts and the intentional code-4 held-proposal case. Module 17 can carry the procedure version, target executable, exact inputs, qualified step outcomes and reconciliation alongside its publication decision.

[Read the Module 17 connection plan](../capstone-bridge.md).

## Technical references

- [IBM — Using a procedure](https://www.ibm.com/docs/en/zos/3.2.0?topic=procedures-using-procedure) — In-stream and procedure library invocation and expansion.
- [IBM — Defining and nullifying JCL symbols](https://www.ibm.com/docs/en/zos/3.1.0?topic=symbols-defining-nullifying-jcl) — SET, PROC and EXEC assignments, defaults and scope.
- [IBM — Examples of defining and coding symbols in JCL](https://www.ibm.com/docs/en/zos/3.1.0?topic=symbols-examples-defining-coding-in-jcl) — Runnable patterns for EXEC overrides and qualified caller data.
- [IBM — Using symbols in nested procedures](https://www.ibm.com/docs/en/zos/3.1.0?topic=symbols-using-in-nested-procedures) — Overrides and substitution across nested invocations.
- [IBM — Determining equivalent JCL](https://www.ibm.com/docs/en/zos/3.1.0?topic=symbols-determining-equivalent-jcl) — Resolves symbols and includes quoting, ampersands and simultaneous substitution.
- [IBM — Using symbols before fixed code](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=90) — Period delimiters and unsigned GDG references.
- [IBM — Coding symbols in JCL](https://www.ibm.com/docs/en/zos/3.1.0?topic=symbols-coding-in-jcl) — Eligible locations and restrictions.
- [IBM — Using symbols in JES in-stream data](https://www.ibm.com/docs/en/zos/3.2.0?topic=symbols-using-in-jes-in-stream-data) — Difference between job conversion and optional in-stream data substitution.
- [IBM — Modifying procedures](https://www.ibm.com/docs/en/zos/3.1.0?topic=symbols-modifying-procedures) — Relationship between symbol substitution and statement-level overrides.
- [IBM — Modifying procedure EXEC parameters](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=73) — Qualified and unqualified PARM and TIME behavior.
- [IBM — Overriding and adding DD statements](https://www.ibm.com/docs/en/zos/3.1.0?topic=procedures-overriding-adding-dd-statements) — DD qualification, override order, additions and DDNAME handling.
- [IBM — Rules for modifying OUTPUT JCL or DD parameters](https://www.ibm.com/docs/en/zos/3.1.0?topic=statements-rules-modifying-output-jcl-dd-parameters) — Parameter precedence, nullification and inherited UNIT or VOL.
- [IBM — DD location in JCL](https://www.ibm.com/docs/en/zos/2.5.0?topic=d-location-in-jcl-3) — Where to place overriding, additional and caller-side in-stream DD statements.
- [IBM — DDNAME parameter location in the JCL](https://www.ibm.com/docs/en/zos/3.1.0?topic=dp-location-in-jcl-1) — Forward DD resolution and warning on absent or earlier targets.
- [IBM — JCLLIB statement location and considerations](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=427) — Placement and limits, and cataloging and availability of private libraries.
- [IBM — JCLLIB parameter field](https://www.ibm.com/docs/en/zos/3.1.0?topic=d-parameter-field-6) — ORDER search behavior and permitted library names.
- [IBM — INCLUDE statement location and limitations](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=422) — Location and prohibited statement types.
- [IBM — Examples of the INCLUDE statement](https://www.ibm.com/docs/en/zos/3.1.0?topic=description-examples-include-statement) — Shared statements and substitution at the include location.
- [IBM — Program library definition and search order](https://www.ibm.com/docs/en/zos/3.2.0?topic=batch-program-library-definition-search-order) — STEPLIB, JOBLIB and the system library search order.
- [IBM — JOBLIB DD location in the JCL](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=339) — Job-level placement and restrictions within procedures.
- [IBM — Relational-expression keywords](https://www.ibm.com/docs/en/zos/3.2.0?topic=field-relational-expression-keywords) — Step-qualified and procedure-step-qualified return-code tests.
- [IBM — IEBGENER utility](https://www.ibm.com/docs/en/zos-basic-skills?topic=utilities-iebgener-utility-generate-copy-sequential-data-set) — Selecting required DDs for unedited record copies.
