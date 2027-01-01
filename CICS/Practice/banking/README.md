# Banking data and CICS host guide

The three opening accounts come from COBOL Module 15. Module 01 displays a read-only snapshot through an instructor-installed transaction. Module 02 stages the original rows in a private sequential data set. Module 03 builds an independent COBOL transaction from the same fixture. Opening balances drive the first build, and the JCL and Db2 proposals remain another point in the same project. [Original opening records](../../../Practice/module15/bank-accounts.txt) · [VSAM banking guide](../../../VSAM/Practice/banking/README.md) · [Banking capstone bridge](../../../JCL/Practice/capstone-bridge.md) · [Db2 banking evidence](../../../DB2/Practice/bank-capstone/README.md)

| Columns | Field | Opening values |
| ---: | --- | --- |
| 1–5 | Account ID, five characters | `10001`, `20002`, `30003` |
| 6–25 | Name, right-padded to 20 characters | Grace Hopper, Alan Turing, Ada Lovelace |
| 26–34 | Nine unsigned display digits in cents | `000100000`, `000050000`, `000000000` |

The amount displayed on 3270 is 1000.00, 500.00, or 0.00. The supplied welcome programs embed the opening snapshot and format it for display. Online access through a CICS FILE resource starts later in the course.

## Arrange the training environment

Use the site-approved z/OS training account, a 3270 terminal session to its CICS TS region, and TSO/ISPF with access to your own JES output in SDSF. Record the region identifier when you sign on. Your training contact provides job-card values, the cataloged build procedure, the approved storage allocation, and the route to install test resources and load programs. Where resource administration is delegated, prepare the definitions and collect the approved installation evidence from the region owner.

| Example | Purpose |
| --- | --- |
| `ZUSER.CICS.TRN.SOURCE` | FB 80 COBOL source members |
| `ZUSER.CICS.TRN.COPYLIB` | FB 80 copy members |
| `ZUSER.CICS.TRN.JCL` | FB 80 submitted job members |
| `ZUSER.CICS.TRN.BANKIN` | Private sequential FB 34 opening records from the staging lab |
| `ZUSER.CICS.TRN.LOAD` | Program-object PDSE used by the learner's binder |
| Region-visible application library | The site routes the accepted program object to this library through DFHRPL, a dynamic LIBRARY, or its promotion workflow |

Use the approved qualifiers consistently in JCL and in your run evidence. Keep actual sign-on secrets out of worksheets and screenshots. Transfer source and data with the approved host text conversion. Check bytes and record layout on the host before diagnosing program behavior. [IBM CICS application installation](https://www.ibm.com/docs/en/cics-ts/6.x?topic=applications-installing-application-programs)

## Prepare the Module 01 demonstration

The trainer or region owner prepares transaction `BQ01` and program `BNKQ01` before learners start the first lesson. Use the instructor build and resource steps, then record a known-good terminal run and the region in which the transaction is installed. Learners use `BQ03` and `BNKQ03` for their own Module 03 build and installation. [Instructor compile deck](../../labs/module03/C03BOOT.jcl) · [Instructor resource and run steps](../../labs/module03/C03BOOT_RDO.txt)

For optional diagnostic examples, the trainer can supply a permitted read-only inquiry capture or designate an unused transaction ID in the training region. A learner can complete the evidence comparison with that capture if operations commands are restricted.

## Follow the host build and deployment

1. Place the delivered COBOL member in the private source library. Read through the fixed-format source and update only the regional names and procedure overrides described in the lab.
2. Submit the provided cataloged-procedure job. Follow the compiler input, the integrated CICS translation and COBOL compilation, and the binder step. Review the resolved JCL, step completion codes, compiler diagnostics and link-edit listing in SDSF. [IBM DFHZITCL sample JCL](https://www.ibm.com/docs/en/cics-ts/6.x?topic=programs-sample-jcl-install-cobol-application)
3. Verify the accepted member and output library. Confirm how the program object reaches the library searched by the target region. The installed PROGRAM and TRANSACTION definitions and the program object are separate artifacts.
4. Follow the deployment worksheet to define and install the private training resources. Record what CEMT inquiry or the corresponding site tool shows. Type the assigned transaction ID from a clear CICS screen and compare the displayed version and account balances. For later refreshes, use the site's permitted method for those resources. [IBM resource definitions](https://www.ibm.com/docs/en/cics-ts/6.x?topic=resources-how-you-can-define-cics)
5. When reproducing the Module 03 build failure, use the exercise's scratch member and target. Capture the diagnostic, fix the source, and prove the accepted program on 3270 after the controlled refresh.

The downloadable outputs are reference results. A native run record includes the real JES job IDs, procedure steps, object library, region, resource names and terminal observations. [CICS roadmap](../../index.html) · [Local authoring checks](../../authoring/README.md)

## Build and release the shared BMS inquiry

Use a private 24×80 training session and reserve the following resource names with the region owner. The three transactions share the physical map set installed in Module 04. An instructor can promote that layout once and distribute the matching generated member to all authorized learners.

| Module | Stage these members | Build and install |
| --- | --- | --- |
| [04 · Screen](../../modules/module-04-bms-screens.html) | SOURCE(B04SET), SOURCE(BNKQ04), COPYLIB(BKSEED) | Generate COPYLIB(B04SET) and LOAD(B04SET), bind BNKQ04 and install BNKD04. Run BQ04. |
| [05 · Inquiry](../../modules/module-05-pseudo-conversational.html) | SOURCE(BNKQ05), COPYLIB(BQSTATE), matching B04SET and BKSEED, plus the site's DFHAID | Bind BNKQ05 and install BNKD05. BQ05 accepts an account ID, remembers a match and ends on PF3. |
| [06 · Diagnostics](../../modules/module-06-command-errors.html) | SOURCE(BNKQ06) and the same four copy members | Bind BNKQ06 and install BNKD06. BQ06 adds a controlled PF5 drill and a separate example trace. |

1. **Prepare the members.** Stage the supplied text in the FB 80 source, copy and job libraries. Preserve the padded bank literals. Check the BMS continuation in column 72 and the next operand in column 16. Use the member names above and assigned JCL member names of up to eight characters. Enter the approved JOB card and replace the private data set qualifiers consistently.
2. **Assemble the screen.** Submit [C04L01_MAP.jcl](../../labs/module04/C04L01_MAP.jcl) using the site's DFHMAPS or equivalent. Inspect the expanded procedure for two macro passes, the generated COBOL copybook and the linked physical map set. Keep both B04SET products at one revision. [IBM map assembly](https://www.ibm.com/docs/en/cics-ts/6.x?topic=map-assembling)
3. **Compile each consumer.** Submit the build deck for [04](../../labs/module04/C04L02_BUILD.jcl), [05](../../labs/module05/C05L02_BUILD.jcl) or [06](../../labs/module06/C06L02_BUILD.jcl). Match the site's procedure step names, copy-library chain, integrated translator and binder. Substitute the installed CICS library prefix for CICSTS63.CICS. In SDSF record the step results, diagnostics, private binder target, job ID and listing time. Hold promotion when a required step is bypassed or fails site acceptance.
4. **Promote and install.** Route accepted program objects to the region-visible library through the site's release process. For the first install in an assigned, empty CSD group use the region-owner worksheets for [BQ04](../../labs/module04/C04L03_INSTALL.txt), [BQ05](../../labs/module05/C05L02_DEPLOY.txt) or [BQ06](../../labs/module06/C06L02_DEPLOY.txt). Enter each CEDA or CEMT command separately. NOTE records describe operator actions. Confirm the development region, active program, transaction route and shared map before the smoke test.
5. **Prove the change.** Verify the BQ04 preview, then run [the BQ05 keyboard sequence](../../labs/module05/C05L03_KEYS.txt) and [the BQ06 recovery drill](../../labs/module06/C06L03_RECOVER.txt). For the optional PF5 command, obtain trainer approval for an isolated, undefined local FILE named BQ6MISS and access to the approved diagnostic destination. Where training access is unavailable, work through the supplied [reference trace](../module06/expected-recovery.txt) and label the result as a desk exercise.

### Repeat builds and backout

Check existing definitions, library search order and task activity with the owner. For an idle, locally managed private program the owner can use the Module 03 refresh procedure, for example `CEMT SET PROGRAM(BNKQ05) NEWCOPY`, then inquire and verify the revised behavior. Bundle-managed resources follow their own deployment lifecycle. A changed layout requires a coordinated release of the regenerated map pair and rebuilt consumers. [IBM program refresh options](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-cemt-set-program)

If a promotion fails, have the owner stop entry to the private route. Save the listings and live resource evidence, restore the last accepted compatible artifacts through the release process and repeat the smoke test. A first install may be withdrawn through the owner's approved procedure. Coordinate the shared map set with the other learners before a rollback.

These inquiries use the frozen 34-byte opening rows in BKSEED. Module 02's BANKIN establishes byte alignment. Module 06's diagnostic command has its own controlled resource precondition.

## Modules 07–09 on the training host

Start with the [Module 02 staging job](../../labs/module02/C02L02_STAGE.jcl) and verify the three ascending FB 34 rows in BANKIN against the original. Use fresh assigned names and record each substitution. An owner can perform the resource worksheets under the site's change process. Every NOTE line describes an action. Keep the private files and region local to the exercise.

| Module | Stage and submit in ISPF | Deploy and prove in CICS |
| --- | --- | --- |
| [07 · Direct read](../module07/README.md) | Load V007.ACCTS from BANKIN. Stage COPYLIB(BKACCT), generated B04SET, BQSTATE, DFHAID and SOURCE(BNKQ07). | Have the owner open BQACCT in BNKF07, confirm READ and BROWSE, install BNKD07 and test BQ07. |
| [08 · Ordered browse](../module08/README.md) | Assemble SOURCE(B08SET). Keep LOAD(B08SET) and COPYLIB(B08SET) from that run. Build SOURCE(BNKQ08) with the new map, BKACCT, BQSTATE and DFHAID. | Promote both objects, install BNKD08 and test BQ08 using BQACCT. Trace the two pages and finish with PF3. |
| [09 · Transfer](../module09/README.md) | Load fresh V009.ACCTS and V009.ONCE. Use the Module 07 copy members and SOURCE(BNKQ09). Require effective backout on both resources and the private transaction. | The owner verifies BQ9ACCT and BQ9ONCE in BNKF09 and accepts BNKD09. In BQ09 retype 10001 for each PF action. Reconcile PF6 before PF5, then check replay from a fresh task. |

Use the same SDSF build checks and promotion route as Modules 04–06. Compare the expanded DFHMAPS or DFHZITCL steps with your site's procedure, including the COPY concatenation, binder library and object date. Keep file groups out of routine program refreshes. The owner verifies the actual FILE names and DSNAMEs at runtime, including any startup DD overrides. The sample qualifier is ZUSER.CICS.TRN.

The labs use separate generations for inquiry and posting. For each new Module 09 attempt reserve a fresh matched pair and repeat the opening controls. Have the owner drain both FILEs and verify recovery completion and release before any offline C09CHECK inspection. Restore online access as a pair after the inspection. Keep the original opening records, request reference, task identifiers and the verified before and after images with the worksheet.

## Modules 10–12 on the training host

Reuse the approved upstream copybooks, maps, read-only account file and held Db2 banking fixture. Reserve all private names, groups, queues, collections and plans with the region owner or DBA before running any installation or bind step. Keep online experiments isolated from the held batch data.

| Module | Reference data & libraries | Stage, build & bind | Transactions / resources & acceptance evidence |
| --- | --- | --- | --- |
| [10 · Program structure and data passing](../module10/README.md) | Installed read-only `BQACCT` (Module 07), `COPYLIB(BKACCT)`, supplied `COPYLIB(BK10REQ)` (38-byte interface: 7-byte request + 31-byte reply), private Module 02 libraries. | Build and retain each accepted program in order using [C10L01_BUILD.jcl](../../labs/module10/C10L01_BUILD.jcl) (`BNKQ10`, `BKR10`), [C10L02_BUILD.jcl](../../labs/module10/C10L02_BUILD.jcl) (`BKT10`), and [C10L03_BUILD.jcl](../../labs/module10/C10L03_BUILD.jcl) (`BKC10`). | Follow [C10L01_HOST.txt](../../labs/module10/C10L01_HOST.txt), [C10L02_HOST.txt](../../labs/module10/C10L02_HOST.txt), and [C10L03_HOST.txt](../../labs/module10/C10L03_HOST.txt) to install the three distinct groups and routes (`BQ10` LINK, `BQ1X` XCTL handoff, `BQ1C` channel/container adapter). Verify CICS response, separate business outcome, leading zeroes, and terminal spacing. |
| [11 · Temporary and transient data queues](../module11/README.md) | Unchanged `BQ07` accounts, `BKACCT`, and owner-reserved private queue names (ordinary TD, logically recoverable TD, and temporary storage queue). | Build [C11L01_BUILD.jcl](../../labs/module11/C11L01_BUILD.jcl) (`BNKQ11`), [C11L02_BUILD.jcl](../../labs/module11/C11L02_BUILD.jcl) (`BNKD11`), and [C11L03_BUILD.jcl](../../labs/module11/C11L03_BUILD.jcl) (`BNKR11`). | Have the owner confirm local TS routing, both intrapartition destinations, trigger levels, and effective recovery before executing [C11L01_RUN.txt](../../labs/module11/C11L01_RUN.txt), [C11L02_RUN.txt](../../labs/module11/C11L02_RUN.txt), and [C11L03_RUN.txt](../../labs/module11/C11L03_RUN.txt). Record repeatable TS item reads, destructive TD reads, queue depth before/after rollback and replay, and confirm replay does not trigger another banking update. |
| [12 · COBOL, CICS, and Db2](../module12/README.md) | Held Db2 banking fixture (`DB2/Practice/bank-fixture/setup.sql`: 3 masters, 12 inputs, 11 distinct IDs, 4 accepted / 8 rejected), matched Module 04 `B04SET` release, and approved training CICS Db2 attachment. Keep distinct from Module 09's private transfer. | Run baseline check [C12L01_CHECK.sql](../../labs/module12/C12L01_CHECK.sql), compile/link-edit `BNKQ12` via [C12L02_BUILD.jcl](../../labs/module12/C12L02_BUILD.jcl), and bind the static package and plan via [C12L02_BIND.jcl](../../labs/module12/C12L02_BIND.jcl) with DBA review. | Confirm route/attachment with [C12L01_ROUTE.txt](../../labs/module12/C12L01_ROUTE.txt), deploy via [C12L03_DEPLOY.txt](../../labs/module12/C12L03_DEPLOY.txt), and run [C12L03_TEST.txt](../../labs/module12/C12L03_TEST.txt) on `BQ12`. Verify Grace (9 rows), Alan (2), Ada (2), accepted transfer in both views, line 7 zero vs. line 12 `NULL`, duplicate IDs at lines 8 & 9, normal EOF, and unknown-account miss. |

## Modules 13–15 on the training host

All three modules reuse the unchanged three opening 34-byte records (`10001` Grace `1000.00`, `20002` Alan `500.00`, `30003` Ada `0.00`, total `1500.00`) from `BQACCT` and `BKACCT`. Never seed altered balances from Module 09's private transfer or the held batch history into these exercises. Restricted region actions, trace triggers, library switches and access changes belong to the approved region owner.

| Module | Training resources & staging | Build, replay & control decks | Evidence & acceptance gate |
| --- | --- | --- | --- |
| [13 · Debugging and production triage](../module13/README.md) | Opening `BQACCT`, `BKACCT`, private `BQ13`, optional owner-controlled `BF13`, deliberately absent `BQ13MISS`, and matching object listing. Keep the fourth `X` card strictly in the batch drill. | Build `BNKQ13` with [C13L01_BUILD.jcl](../../labs/module13/C13L01_BUILD.jcl) and run the four-card batch replay [BK13PLAY.cbl](../../labs/module13/BK13PLAY.cbl) via [C13L03_PLAY.jcl](../../labs/module13/C13L03_PLAY.jcl). | Record host steps in [C13L01_HOST.txt](../../labs/module13/C13L01_HOST.txt), compare first-failure `RESP`/`RESP2` traces via [C13L02_TRACE.txt](../../labs/module13/C13L02_TRACE.txt) and [C13L02_CASES.txt](../../labs/module13/C13L02_CASES.txt), and localize the desk `ASRA` case in [C13L03_CASE.txt](../../labs/module13/C13L03_CASE.txt) (3 valid rows, 1 held row). |
| [14 · Enterprise change and release](../module14/README.md) | Private `BQ14`, `BNKQ14`, and two isolated private release libraries holding `BK14A.cpy` (`A1`, `1000.00`) and `BK14B.cpy` (`B2`, `1,000.00`) staged separately as `BK14VIEW` without overwriting each other. | Scope changes in [C14L01_SCOPE.txt](../../labs/module14/C14L01_SCOPE.txt), build both identifiable objects with [C14L02_MAKEA.jcl](../../labs/module14/C14L02_MAKEA.jcl) and [C14L02_MAKEB.jcl](../../labs/module14/C14L02_MAKEB.jcl), and promote/back out with [C14L03_COPY.jcl](../../labs/module14/C14L03_COPY.jcl). | Confirm version checks in [C14L02_CHECK.txt](../../labs/module14/C14L02_CHECK.txt), owner-controlled drain/route gates in [C14L03_ROUTE.txt](../../labs/module14/C14L03_ROUTE.txt), and full `A1` → `B2` → restored `A1` smoke checks in [C14L03_TEST.txt](../../labs/module14/C14L03_TEST.txt) across Grace, Alan, Ada, absent ID and invalid ID. |
| [15 · Security, operations, and handover](../module15/README.md) | Private `BQ15`, unchanged three opening records, agreed training region (`TRAIN1`, `INC1507`, `R15A`), and approved role matrix (`CTRL`, `VIEW`, `LIMITED`, `RECON`). | Build `BNKQ15` with [C15L01_BUILD.jcl](../../labs/module15/C15L01_BUILD.jcl) and stage owner-only setup in [C15L01_DEPLOY.txt](../../labs/module15/C15L01_DEPLOY.txt). | Classify refusals using [C15L02_ROLES.txt](../../labs/module15/C15L02_ROLES.txt) and [C15L02_EVENTS.txt](../../labs/module15/C15L02_EVENTS.txt) (`VIEW` attach fail, `LIMITED` expected file refusal, `RECON` failed business control, `CTRL` working path), and document the `09:15 UTC` handover and retest via [C15L03_REGION.txt](../../labs/module15/C15L03_REGION.txt) and [C15L03_CASE.txt](../../labs/module15/C15L03_CASE.txt) proving both authorized access and continued expected denials. |
