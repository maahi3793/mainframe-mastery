# Banking KSDS fixture and run guide

Use the same opening accounts as the COBOL, JCL and Db2 lessons. Module 01 loads them into a keyed account master. Module 02 reads the master and tests writes in a private copy. Module 03 rehearses recovery of a separate proposal file using the JCL banking outputs. [COBOL account input](../../../Practice/module15/bank-accounts.txt) · [JCL banking capstone](../../../JCL/Practice/capstone-bridge.md) · [Cross-track banking evidence](../../../DB2/Practice/bank-capstone/README.md)

## Fixed records and key

| Positions | Length | Field | COBOL form |
| --- | ---: | --- | --- |
| 1–5 | 5 | Account identifier and unique primary key | `PIC X(5)` |
| 6–25 | 20 | Account name padded on the right | `PIC X(20)` |
| 26–34 | 9 | Unsigned display digits holding cents | `PIC 9(9)` |

Define the cluster with `KEYS(5 0)` because the IDCAMS offset starts at zero. Use `RECORDSIZE(34 34)` and a matching COBOL record layout. The work files used for staging and comparison are sequential FB 34. Transfer text to the host with the site-approved conversion and record handling. Check actual record length and decoded text after transfer. [IBM KSDS definition example](https://www.ibm.com/docs/en/zos/3.1.0?topic=dce-define-key-sequenced-cluster-in-catalog-example-7) · [IBM VSAM file statements](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-coding-input-output-statements-vsam)

| Key | Name | Opening balance | Proposed balance |
| --- | --- | ---: | ---: |
| 10001 | Grace Hopper | 1000.00 | 900.00 |
| 20002 | Alan Turing | 500.00 | 650.00 |
| 30003 | Ada Lovelace | 0.00 | 123.45 |

## Run the COBOL labs on z/OS

1. Complete Module 01 and keep the verified cluster `ZUSER.VS01.V001.ACCTS` and comparison file `ZUSER.VS01.V001.CHECK`, using your approved substitute names. The copy contains the three opening records in key order.
2. Place each fixed-format program in a private FB 80 source library. Use members `VS02GET`, `VS02BRW` and `VS02MUT`. Preallocate a private program-object PDSE for `LOAD` with your site's binder allocation. Replace `QUAL` and the job card in [VS02RUN.jcl](VS02RUN.jcl). Use the site's approved `IGYWCL` procedure and LE library configuration.
3. Select `VS02GET` or `VS02BRW` with `COBMEM`. Point `BANKDS` to the verified account master and keep `KSDDIS=SHR`. Both programs open the file for input. Compare their application messages and return codes with the lab references.
4. For `VS02MUT`, define an empty private cluster such as `ZUSER.VS02.R001.MUTKSDS`. Use the same key and record settings as Module 01 and your approved storage allocation. Load it once with IDCAMS `REPRO INDATASET(ZUSER.VS01.V001.CHECK) OUTDATASET(ZUSER.VS02.R001.MUTKSDS)`, using your actual names. Verify three records. Set `BANKDS` to this private cluster and `KSDDIS=OLD` before submitting the update program. After a normal run, compare all three records with the original opening snapshot.
5. Retain the compile and binder listings, the run step completion code, and each `DISPLAY` record. If the approved compiler options route `DISPLAY` to a different DD, allocate and inspect that DD. [IBM IGYWCL procedure](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=procedure-compile-link-edit-igywcl)

### Common run deck explained

| Line | Meaning |
| ---: | --- |
| 1 | Start the training job with site-approved accounting and spool classes. |
| 2 | Complete the job card and request the messages needed for the build and execution evidence. |
| 3 | Select a program member for both the build and the run. |
| 4 | Set the private qualifier for the source and program-object libraries. |
| 5 | Select the cataloged KSDS cluster. |
| 6 | Use shared allocation for the input labs. Set the private mutation copy and exclusive allocation together for the update lab. |
| 7 | Invoke the site-approved COBOL compile and link-edit procedure. |
| 8 | Override the compiler input with the selected source member. |
| 9 | Bind into the selected member of the private program-object library. |
| 10 | Proceed only when both the compilation and link-edit complete at RC 0. Verify these internal step names against the site's procedure. |
| 11 | Run the selected program that was built in this job. |
| 12 | Resolve the program from the private library. |
| 13 | Connect the COBOL assignment `BANKKSDS` to the selected cluster. |
| 14 | Allocate the standard application message stream. |
| 15 | Close the execution gate. |

## Verify the proposal before rehearsing recovery

The original held run reads 12 records, accepts 4 and rejects 8. Its JCL `PAY` step returns 4 and routes to `HOLD`. The clean run reads 4 records, accepts all 4, and routes RC 0 to `CANDIDAT` for review. The three proposed records match across both cases, so comparing record content alone cannot distinguish the two statuses. Tie the export to the clean job ID, input, step completion and four output streams before freezing it for the recovery lab. [Held notice](../../../JCL/Practice/module17/expected-held-notice.txt) · [Clean notice](../../../JCL/Practice/module17/expected-clean-notice.txt) · [Expected proposed records](../../../Practice/module15/expected-bank-accounts-proposed.txt)

The recovery sequence preserves a partial private version and builds a separate candidate from the frozen absolute values. Compare all three recovered records and keep each data set name in the run evidence.

[VSAM roadmap](../../index.html) · [Local checks](../../authoring/README.md)
