# Building and checking the CICS lessons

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
