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

These inquiries use the frozen 34-byte opening rows in BKSEED. Module 02's BANKIN establishes byte alignment. Module 06's diagnostic command has its own controlled resource precondition. Module 07 will introduce online key access to the actual banking KSDS.
