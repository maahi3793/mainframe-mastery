# Building and checking the VSAM lessons

From the course root, regenerate the VSAM lessons, practice guides and interview workshop, then check the published content and banking labs.

```text
python -B -X utf8 VSAM/authoring/build_vsam.py
python -B -X utf8 JCL/authoring/check.py
python -B -X utf8 VSAM/authoring/verify.py
```

The VSAM checker compares the rendered material with the lesson and practice sources. It traces Modules 01 and 03 through their bank record fixtures, including the one-row partial load and two blocked recovery paths. For Module 04, it checks the expected catalog definitions, alternate key extracted from the same records, and diagnostic commands. The local checks use the controls in these decks and run on local records.

For Module 05, it checks the three interview role packs, three experience bands per role, published answers, source links and offline question bank. The authoring packs distinguish public candidate reports from the banking practice scenarios written for the workshop.

With GnuCOBOL available, the checker compiles each of the three COBOL programs and runs it against a fresh temporary indexed file. It compares standard output and reads back all three persistent records afterward. Add `--require-cobc` to require this check. On Windows with GnuCOBOL installed in Ubuntu, the equivalent command from the course root is:

```text
wsl -d Ubuntu -- python3 -B -X utf8 VSAM/authoring/verify.py --require-cobc
```

Use the [banking data and run guide](../Practice/banking/README.md) for native z/OS execution. Check JES step results, IDCAMS and system messages, catalog properties, and native COBOL file status on the host. GnuCOBOL uses its own indexed-file implementation.
