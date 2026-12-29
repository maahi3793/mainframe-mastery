# Building and checking the CICS lessons

For a full site release, use the repository workflow after rebuilding the track. Run the library and SEO builders in order on a release copy, then refresh the library manifest so its file hashes include the final HTML. The hosting service supplies the Vercel Insights script at runtime.

From the course root, regenerate the CICS pages and practice guides, then check links, lesson artifacts and the banking fixture.

```text
python -B -X utf8 CICS/authoring/build_cics.py
python -B -X utf8 JCL/authoring/check.py
python -B -X utf8 CICS/authoring/verify.py
```

The checker verifies source display and line explanations, training outputs, private data set handoffs and the COBOL build and resource sequences. With GnuCOBOL on PATH it also runs the portable COBOL formatting with local stubs for CICS terminal commands, checks the exact expected buffers and confirms the exercise's intentional syntax error is rejected. To require those checks on a workstation with GnuCOBOL in Ubuntu, run:

```text
wsl -d Ubuntu -- python3 -B -X utf8 CICS/authoring/verify.py --require-cobc
```

## Screen and dialogue tests for Modules 04–06

The checker in [verify_dialog.py](verify_dialog.py) reads B04SET's fixed-column macro cards, checks the 24×80 field boundaries and validates the physical and symbolic library targets. It compares every BKSEED literal with the opening fixture and checks all three compile jobs, installation sequences and transaction routes.

With GnuCOBOL, the checker builds temporary test programs from the delivered COBOL. It substitutes the named input/output fields in the BMS layout, AID constants and EXEC CICS operations. Each simulated turn passes a fresh input vector to a new program invocation. The tests compare the computed results with the keyboard and recovery reference files. They include the three accounts, validation, state reset, Clear, PF3, PF5, failed receive, failed sends and a failed continuation. Every substitute and executable stays in the temporary test directory.

Use the [banking data and CICS host guide](../Practice/banking/README.md) for the native proof. Gather both real BMS products and the z/OS compiler and binder listings, record the installed resources and confirm actual terminal behavior in the authorized region. A host run establishes the 3270 data stream, keyboard handling, task attachment, resource resolution and command responses. The saved reference files describe the expected logical outcomes.

## File access and recovery checks for Modules 07–09

[verify_online.py](verify_online.py) checks the assembly and application routes, the read-only and recoverable resources, key offsets, lengths, seed request and expected final records. The existing verification command runs these checks for every build.

With GnuCOBOL available, each case runs a temporary copy of the delivered program with the two training COPY members, a model of the BMS fields, and local substitutes for EXEC CICS commands. The cases exercise exact keys, misses, inclusive ranges, PF navigation, failed reads and browse cleanup. The transfer checks compare complete record images, staged updates, insufficient funds, overflow, forced rollback, a repeated reference, and a failed screen send after commit. Each test starts with its own specified image.

To verify the host implementation, collect SDSF listings, active resource inquiries and a 3270 trace. Ask the owner for recovery and contention evidence and reconcile the released Module 09 pair with [C09CHECK](../labs/module09/C09CHECK.jcl). The local command substitutes model file results, terminal fields and unit-of-work decisions. VSAM access, real locking, region logging, backout and deployment require a host run.
