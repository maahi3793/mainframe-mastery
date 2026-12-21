# JCL Module 17: Banking Batch Capstone

Open the [lesson](../../modules/module-17-bank.html). This module has two topic jobs and one cumulative job, full source explanations and fourteen practice exercises. Interview questions remain in Module 18.

## Jobs and expected behavior

| Job | Download | Suggested member | Source records | Expected behavior |
| --- | --- | --- | ---: | --- |
| J17BUILD | [J17P01_BUILD.jcl](../../jobs/module17/J17P01_BUILD.jcl) | `J17P01` | 20 | If both inner procedure steps return zero, RECPT SYSUT2 contains two records and the private PDSE contains BANK17. Keep the actual compiler, binder and directory evidence separately. |
| J17HOLD | [J17P02_HOLD.jcl](../../jobs/module17/J17P02_HOLD.jcl) | `J17P02` | 68 | PAY returns normal RC 4 with 12 read, 4 accepted and 8 rejected. The closing proposal totals 1673.45. HOLD SYSUT2 contains two hold reminders. |
| J17CLEAN | [J17C01_CLEAN.jcl](../../jobs/module17/J17C01_CLEAN.jcl) | `J17C01` | 60 | PAY returns normal RC 0. Four records are read and accepted, with zero rejected. CANDIDAT SYSUT2 contains two review reminders. |

Expected text is supplied for comparison; it is not captured JES output. No target execution, job ID or utility log is fabricated. Compare the job-specific record contract and allow for documented fixed-record padding and spool presentation. Keep actual system diagnostics separate from application text.

## Prepare your practice copies

1. Use your installation’s approved training job card and library. ACCT and other marked values are literal placeholders; replace them according to site rules.
2. Transfer ASCII source using the appropriate target text conversion and record handling. Keep columns, straight quotes and source boundaries intact.
3. Use the short member names in the table. A downloaded filename and the job name inside it are different identities.
4. Preserve the original examples. Make the intended changes in separate training copies.
5. Retrieve BANK17.cbl, the three jobs and the case-specific expected files. Allocate the approved private source and empty executable libraries.
6. Use the site-approved Enterprise COBOL procedure, LE runtime and IBM DFSORT setup. Replace literals for job accounting, library, disk and output class where required.
7. Use the original widths and in-stream fixtures as provided. Retain the submitted text and the versioned build identity. Review the output-class policy for the widest DD.

## Capstone files

- Compile the supplied QSAM adapter and bundled M15POST helper together. [Download the BANK17 source](BANK17.cbl)
- Compare the four original accepted rows in arrival order against the clean deck. [Download the clean transaction fixture](bank-clean-transactions.txt)
- Compare both COBOL versions locally or check four exported PAY DDs. [Download the comparison script](verify-bank17.py)

## Submit and inspect

1. Build with J17P01_BUILD.jcl. Capture the two inner step codes, the compiler and binder listings, the resulting member and the separate receipt.
2. Run J17P02_HOLD.jcl against that accepted build. Compare the PAY output evidence, ensure PAY was normal RC 4 and inspect the HOLD notice.
3. Run J17C01_CLEAN.jcl against the same opening snapshot and build. Compare PAY outputs, confirm normal RC 0 and inspect the CANDIDAT notice.
4. Use a separate run worksheet for each job. Compare exports with the case fixtures and reconcile both results independently before recording their review state.

### J17P01: Build the target banking program

Compile the adapted COBOL Module 15 source and bundled posting helper, then bind them as one versioned private BANK17 program object.

If both inner procedure steps return zero, RECPT SYSUT2 contains two records and the private PDSE contains BANK17. Keep the actual compiler, binder and directory evidence separately.

[Expected text](expected-build-receipt.txt).

**Before running**

- Prepare and verify a private FB80 source library and a separate empty executable PDSE for the same version under approved training allocation.
- Transfer BANK17.cbl as fixed-format COBOL source with the site code-page translation. Preserve all sequence and code columns. Store it as ZUSER.JCL17.V001.SOURCE(BANK17).
- Use the approved private qualifiers and confirm the local IGYWCL procedure, names of inner steps and supported options before submission.

**Inspect**

- Inspect JESJCL, the compiler and binder listings, both individual condition codes and the exact BANK17 load member.
- Retain source and version identity, full build job ID, options and binder entry information before either run. If a build fails, select a fresh private version and keep the failure evidence.

### J17P02: Run the original fixture and retain a held proposal

Run the original COBOL Module 15 fixture through the actual target program and retain a held proposal separately from the master.

PAY returns normal RC 4 with 12 read, 4 accepted and 8 rejected. The closing proposal totals 1673.45. HOLD SYSUT2 contains two hold reminders.

[Expected text](expected-held-notice.txt).

- 3 logical records. Compare payload after removing only fixed-record end padding. [Expected PAY ACCTOUT](expected-held-acctout.txt)
- 11 logical records. Compare payload after removing only fixed-record end padding. [Expected PAY REPORT](expected-held-report.txt)
- 8 logical records. Compare payload after removing only fixed-record end padding. [Expected PAY REJECTS](expected-held-rejects.txt)
- 4 logical records. Compare payload after removing only fixed-record end padding. [Expected PAY AUDIT](expected-held-audit.txt)

**Before running**

- Require an accepted J17P01 build of BANK17 in the exact ZUSER.JCL17.V001.LOAD library. Use the same private version in both runs.
- Use a held or browseable class that preserves these fixed logical records through width 400. Confirm the local DFSORT library, LE runtime access and disk unit.
- Keep the deck with the run evidence. Preflight original widths before substituting any rows. The OUTREC trims only known fixture transport padding.

**Inspect**

- Check ACCTSTG and TXNSTG for zero, and PAY for normal RC 4 with HOLD reached. The later IEBGENER code cannot change the meaning of PAY.
- Compare all four PAY outputs. Both occurrences of 00000008 must appear in REJECTS at original ordinals 8 and 9. The last malformed amount must remain visible.
- Retain the actual job ID, source snapshot, load library, all emitted DD records and the hold notice for review.

### J17C01: Run the clean fixture and review a release candidate

Run the same BANK17 build against the separate clean sample and reconcile a proposal for manual review.

PAY returns normal RC 0. Four records are read and accepted, with zero rejected. CANDIDAT SYSUT2 contains two review reminders.

[Expected text](expected-clean-notice.txt).

- 3 logical records. Compare payload after removing only fixed-record end padding. [Expected PAY ACCTOUT](expected-clean-acctout.txt)
- 11 logical records. Compare payload after removing only fixed-record end padding. [Expected PAY REPORT](expected-clean-report.txt)
- 0 logical records. Compare payload after removing only fixed-record end padding. [Expected PAY REJECTS](expected-clean-rejects.txt)
- 4 logical records. Compare payload after removing only fixed-record end padding. [Expected PAY AUDIT](expected-clean-audit.txt)

**Before running**

- Require an accepted J17P01 build of BANK17 in the exact ZUSER.JCL17.V001.LOAD library. Use the same private version in both runs.
- Use a held or browseable class that preserves these fixed logical records through width 400. Confirm the local DFSORT library, LE runtime access and disk unit.
- Keep the deck with the run evidence. Preflight original widths before substituting any rows. The OUTREC trims only known fixture transport padding.

**Inspect**

- Check both staging steps and PAY for zero and verify that CANDIDAT ran.
- Compare PAY REPORT, AUDIT and ACCTOUT to their files. Closing total is 1673.45 and the report shows RECONCILIATION: OK.
- Confirm that REJECTS has zero logical rows. A site can suppress an empty spool stream. Use actual run evidence with the zero report count to distinguish an empty stream from failed output.
- Retain the four DD comparisons, actual RCs and independent reconciliation before marking the proposal a candidate. This job binds no active ledger.

## Notes and limits

- Choose the matching case for the observed-export checker. Keep SYSOUT and LE messages outside the four data comparisons.
- The source and output views are logical records. Preserve original bytes and use the target code-page translation.
- Local execution verified fixture parity including normal RC 4 and RC 0. The Enterprise COBOL build, binder, JES and runtime deployment remain unverified on z/OS.
- The decks produce proposals and review evidence. They do not post a ledger, coordinate concurrent updates, or implement a durable commit or restart checkpoint.

## Practice

Complete [the fourteen exercises](practice-exercises.md) and compare your explanation with their self-checks. Use the [run worksheet](run-evidence-template.md) for actual target evidence. Keep it marked Not run until execution occurs.

## Banking connection

BANK17 adapts the actual COBOL Module 15 banking capstone and posts through the same proposal logic and M15POST helper. The original fixture is still held at RC 4, while a separate clean fixture reaches RC 0 against the same opening accounts. Compile and bind the target source, preserve all original transaction rows and audit/reject identities, then reconcile all four result streams before any review decision.

[Read the Module 17 banking guide](../capstone-bridge.md).

## Technical references

- [IBM — FILE-CONTROL entries](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=environment-example-file-control-entries) — Names and organizations for QSAM.
- [IBM — Defining QSAM files and records](https://www.ibm.com/docs/en/SS6SG3_6.5/pdf/pgmvs.pdf#page=207) — Matching external names, FD and record format.
- [IBM — Choosing static or dynamic calls](https://www.ibm.com/docs/en/SS6SG3_6.5/pdf/pgmvs.pdf#page=843) — How NODYNAM binds literal calls.
- [IBM — RETURN-CODE special register](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=registers-return-code) — Passing program completion to a caller or operating system.
- [IBM — Compile and link-edit procedure IGYWCL](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=procedure-compile-link-edit-igywcl) — Compiler, binder, object handoff, and caller source DD.
- [IBM — Enterprise COBOL Version 5 and 6 option changes](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=cecv5v6-compiler-option-changes-in-enterprise-cobol-version-5-version-6) — Compiler option changes including removal of LIB.
- [IBM — Modifying procedures](https://www.ibm.com/docs/en/zos/3.1.0?topic=symbols-modifying-procedures) — Qualified DD overrides and retained parameters.
- [IBM — Allocating space for a PDSE](https://www.ibm.com/docs/en/zos/3.2.0?topic=pdse-allocating-space) — Identifying an executable library allocation.
- [IBM — DFSORT processing](https://www.ibm.com/docs/en/zos/3.2.0?topic=works-dfsort-processing) — Processing copy and reformatting in distinct stages.
- [IBM — DD * parameter](https://www.ibm.com/docs/en/SSLTBW_3.1.0/pdf/ieab600_v3r1.pdf#page=141) — In-stream data declarations and delimiters.
- [IBM — Enterprise COBOL 6.5 Programming Guide, Defining sort and merge data sets](https://www.ibm.com/docs/en/SS6SG3_6.5/pdf/pgmvs.pdf#page=275) — Internal DFSORT, work files, library, diagnostic DD and completion.
- [IBM — Program library search](https://www.ibm.com/docs/en/zos/3.2.0?topic=batch-program-library-definition-search-order) — Job and step executable search.
- [IBM — JCL IF relational-expression keywords](https://www.ibm.com/docs/en/zos/3.2.0?topic=field-relational-expression-keywords) — Qualified RC and absent prior code behavior.
- [IBM — JES data sets](https://www.ibm.com/docs/en/zos/3.1.0?topic=punches-jes2-system-data-sets) — Job log, expanded statements and processing messages.
- [IBM — JCL requirements and restrictions on deferred step restart](https://www.ibm.com/docs/en/zos/2.5.0?topic=restart-jcl-requirements-restrictions-deferred-step) — Re-establishing retained data, intended inputs and valid restart state.
