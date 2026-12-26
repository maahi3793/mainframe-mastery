# Db2 lesson authoring and verification

Run from the course root with Python 3. The builder uses the teaching block renderer and visual styles from the JCL track.

```text
python -B -X utf8 DB2/authoring/build_lessons.py
python -B -X utf8 DB2/authoring/verify.py
python -B -X utf8 JCL/authoring/check.py
```

The builder reads `DB2/content/moduleNN/lesson.json`, the source files in `DB2/labs/moduleNN/`, and each practice folder’s lab manifest, exercise bank and expected text files. It produces the static pages and guides in the Db2 track. The shared setup script builds from the original COBOL Module 15 text inputs and expected outcomes, including both rows that use transaction ID `00000008`.

Each lesson pack can declare an `execution` mode in its lab manifest. The default is `read-only`. Use `schema` for private table definitions and loads, or `transaction` for private tables and explicit unit-of-work boundaries. The final statement is the single result-table query. Use an authorized training schema, and follow the transaction labs' manual-commit and affected-row instructions on Db2.

For each standalone SQL lab, the checker loads the shared setup into a separate in-memory SQLite database. It enables foreign-key enforcement, keeps the original fixture read-only, and opens a local transaction after each explicit commit or rollback in a writable lab. It compares the last result table against the supplied file. All lesson modes have their line explanations and rendered self-checks verified. Use Db2 for z/OS to check host type behavior, diagnostics, placement and client transaction settings.

For `embedded-cobol` labs, the checker queries the seed with the source's embedded SELECT statements. If GnuCOBOL is installed, it replays those rows, missing-row status and NULL indicators through a temporary copy of each program and compares the application output and return code. To require the replay, run `python -B -X utf8 DB2/authoring/verify.py --require-cobc` in the same environment as `cobc`. That check covers the program logic driven by the fixture. On z/OS, the original members must still pass SQL processing, compilation, bind and execution.

The `db2-jcl` checks parse the three Module 08 decks and follow the same source member, object, DBRM, package, plan and output record across them. Use actual compile, binder, bind and runtime listings for host evidence. The published build and bind checklists show what to verify in those listings.

The `locking` manifests pair separately annotated Session A and Session B sources. The checker verifies the lab's setup, single-row update targets and post-rollback read-back using isolated SQLite sessions. For the read-back it omits the trailing Db2 isolation clause. The two-session sequence, lock waits, timeout reasons and deadlock outcomes require an approved Db2 for z/OS training run.

The `access-path` packs pair a locally checked banking result with a Db2 EXPLAIN script. The checker compares the EXPLAIN query with the lab's result-producing SELECT, checks the PLAN_TABLE evidence selection, and verifies that the private indexes preserve the result rows in SQLite. Record the access path reported by the host optimizer.

The `utilities` checks parse the DSNUTILB decks and compare the private objects, DD bindings and COPY-to-RECOVER handoff. The original banking account records provide the expected balance snapshot. Utility placement, listings, statistics and recovery require installed Db2 for z/OS and disposable training storage.

The `capstone-sql` labs run in one isolated SQLite database. The builder generates the clean-input setup from the original JCL clean file and verifies its lineage against the held source rows. The checker follows the committed Module 16 tables into Module 17, compares proposal balances to the COBOL and JCL reference outputs, checks the rollback observation and signed ledger legs, and confirms zero writes on replay. The authorizer permits writes only in the current module’s private namespace. Native behavior needs a Db2 training run. [Capstone evidence guide](../Practice/bank-capstone/README.md)

Module 18 reads three role packs from `DB2/content/module18/` and generates the interactive workshop and printable Markdown question bank. Each role pack has four scenarios in each of the three experience bands. Use `reported_basis` to state the topic confirmed by a linked public candidate account. Link technical references separately from candidate accounts. The Db2 workshop shares the JCL filter controls and card renderer.

[Db2 roadmap](../index.html) · [Shared fixture guide](../Practice/bank-fixture/README.md)
