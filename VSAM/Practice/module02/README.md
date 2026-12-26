# VSAM Module 02 · KSDS with COBOL

[Open the lesson](../../modules/module-02-cobol.html) for the source and line-by-line explanations.

## Prepare and run

Run the two read-only programs against the verified Module 01 cluster. Give the update program a fresh private copy. Compare the output and application return code.

[Banking data and run guide](../banking/README.md)

- Complete the Module 01 load and review its read-back of the three original account records. Keep the verified cluster and its FB34 proof file available.
- Open Practice/banking/README.md for the record layout, compile and run instructions, and the shared VS02RUN.jcl deck.
- Use your authorized training prefix. Prepare your private FB80 source library, program-object library and an empty separate cluster for VS02MUT. Plan the DD bindings before submitting any jobs.
- Confirm the three original records against the Module 01 verification output. Check the name, specification and record count of the baseline cluster and its FB34 proof.
- Run VS02GET against the baseline. Compare the two successful read lines and the key-only missing line. Verify RC 0.
- Run VS02BRW against the same baseline. Compare START status, the two delivered keys, EOF and the separate high-bound miss.
- Define and seed the private mutation cluster. Resolve BANKKSDS to that private DSN with DISP=OLD before running VS02MUT. Compare its eight messages, RC and the complete private cluster after CLOSE.
- Work through the 14 exercises. Predict the output or write down the diagnosis before using the self-check.

## Read exact account keys and handle a missing account

Use RANDOM access and test file status before consuming the buffer returned by a direct READ.

[VS02GET.cbl](../../labs/module02/VS02GET.cbl) · [Expected output](expected-keyed-read.txt)

Three READ lines. Known keys 10001 and 30003 return 00 with 000100000 and 000000000 cents. The absent key 99999 returns 23 without data. RC 0 confirms all three planned outcomes and clean close.

- Use the Module 01 read-back to verify ZUSER.VS01.V001.ACCTS and all three 34-byte records before this lab.
- Compile and link the supplied source with your site COBOL procedure. Run the member with BANKKSDS DD DSN=ZUSER.VS01.V001.ACCTS,DISP=SHR, substituting your approved training prefix.
- Record the requested key in the error and miss forms. The READ buffer is only a valid source of data on status 00.
- The leading zeros belong to a fixed-width cents value. A nine-digit zero is data on an existing account.
- Unexpected OPEN, READ or CLOSE status emits an ERROR line and makes the program return 8. The deliberate READ 23 is a passing test.

## Browse primary keys from an inclusive lower bound

Use DYNAMIC access, position with START and process records with READ NEXT while distinguishing a normal EOF from a failed position or read.

[VS02BRW.cbl](../../labs/module02/VS02BRW.cbl) · [Expected output](expected-browse.txt)

The START at 20002 returns 00. Next reads return 20002 and 30003 in that order, then EOF 10. A separate START at 99999 returns 23. The successful drill closes at RC 0.

- Use the Module 01 read-back to verify ZUSER.VS01.V001.ACCTS and all three 34-byte records before this lab.
- Compile and link the supplied source with your site COBOL procedure. Run the member with BANKKSDS DD DSN=ZUSER.VS01.V001.ACCTS,DISP=SHR, substituting your approved training prefix.
- An inclusive lower bound at 20002 omits Grace Hopper. The first READ NEXT supplies the record at the selected position.
- The EOF marker is printed once at 10. The 23 from the high-bound START is a separate, expected positioning result.
- A failed initial START suppresses READ NEXT. Unexpected read or close failures emit ERROR and return 8.

## Rehearse and reverse key-preserving updates on a private cluster

Exercise REWRITE, duplicate WRITE, DELETE and WRITE restoration for 30003. Check individual I/O outcomes, the effect of a rejected insert and the complete restored record.

[VS02MUT.cbl](../../labs/module02/VS02MUT.cbl) · [Expected output](expected-mutation.txt)

The balance changes from 000000000 to 000012345 and returns to zero. Duplicate WRITE produces 22 and READ after DELETE produces 23. The restore read matches all 34 original bytes. After a successful close the private copy has all three original account records and RC 0.

- Define the new private training cluster ZUSER.VS02.R001.MUTKSDS with INDEXED, KEYS(5 0) and RECORDSIZE(34 34) under an authorized prefix. Keep the Module 01 master as your baseline.
- Use IDCAMS REPRO INDATASET(ZUSER.VS01.V001.CHECK) OUTDATASET(ZUSER.VS02.R001.MUTKSDS) to seed the empty private cluster from the verified FB34 read-back. Confirm three original records before compiling and running the exercise.
- Bind BANKKSDS DD DSN=ZUSER.VS02.R001.MUTKSDS,DISP=OLD and verify the allocation in the expanded run deck. Run only with exclusive ownership of the lab copy.
- The seeded account starts at zero. 000012345 is 123.45 in currency units because the stored field is whole cents.
- The duplicate insert uses the original full row. Reading 000012345 after status 22 proves the failed insert preserved the rewritten row.
- If the program stops with RC 8, keep the private copy for diagnosis. Rebuild a fresh private copy from the read-back before attempting the drill again.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

The original COBOL bank accounts form the read-only VSAM master. The missing-account and zero-balance examples use the same identities as COBOL Module 15. The reversible update rehearses Ada's proposed 123.45 on a new cluster, preserving the JCL Module 17 evidence for Module 03's proposal recovery.

## Technical references

- File name and external allocation-name mapping. [IBM Enterprise COBOL — ASSIGN clause](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=section-assign-clause)
- Indexed cluster definition, key position and data attributes. [IBM z/OS — Define a key-sequenced cluster in a catalog](https://www.ibm.com/docs/en/zos/3.1.0?topic=dce-define-key-sequenced-cluster-in-catalog-example-7)
- VSAM indexed files and supported record-access modes. [IBM Enterprise COBOL — File organization and input-output devices](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-file-organization-input-output-devices)
- Sequential, random and dynamic access. [IBM Enterprise COBOL — ACCESS MODE clause](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=section-access-mode-clause)
- File status storage and updates. [IBM Enterprise COBOL — FILE STATUS clause](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=section-file-status-clause)
- Table of file-status values and their context. [IBM Enterprise COBOL — Common processing facilities](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=operations-common-processing-facilities)
- Direct and sequential record retrieval. [IBM Enterprise COBOL — Reading records from a VSAM file](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=files-reading-records-from-vsam-file)
- Positioning conditions and the comparison phrase. [IBM Enterprise COBOL — START statement](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=statements-start-statement)
- Usable VSAM verbs by organization, access and OPEN mode. [IBM Enterprise COBOL — Coding input and output statements for VSAM files](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=files-coding-input-output-statements-vsam)
- Data set allocation and disposition. [IBM z/OS — DISP parameter](https://www.ibm.com/docs/en/zos/3.1.0?topic=statement-disp-parameter)
- How REWRITE identifies the existing record under indexed access. [IBM Enterprise COBOL — Replacing records in a VSAM file](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=files-replacing-records-in-vsam-file)
- Insertion and duplicate primary-key conditions. [IBM Enterprise COBOL — WRITE for indexed files](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=statement-write-indexed-files)
- Keyed deletion under random or dynamic access. [IBM Enterprise COBOL — Deleting records from a VSAM file](https://www.ibm.com/docs/en/cobol-zos/6.3.0?topic=files-deleting-records-from-vsam-file)
- Passing the application return value to its caller. [IBM Enterprise COBOL — Using the RETURN-CODE special register](https://www.ibm.com/docs/en/cobol-zos/6.5.0?topic=information-using-return-code-special-register)
- Supplied compilation and link-edit procedure. [IBM Enterprise COBOL — Compile and link-edit with IGYWCL](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=procedure-compile-link-edit-igywcl)
