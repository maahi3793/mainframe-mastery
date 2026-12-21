# Batch authoring for the JCL course

This workflow separates technical content from presentation. Collect and review two or three related modules first, then render them together with the same builder. A single batch updates the roadmap and navigation.

## Source files

For each teaching module `NN`, prepare:

- `JCL/content/moduleNN/lesson.json`: title, objectives, sections, technical references, preparation, run steps, recap and limits.
- `JCL/jobs/moduleNN/*.jcl`: three complete jobs, kept as original ASCII source.
- `JCL/Practice/moduleNN/jobs.json`: job metadata and one explanation per physical source record.
- `JCL/Practice/moduleNN/expected-*.txt`: explicitly expected content, including an empty file when zero records are expected. These are not captured target logs.
- `JCL/Practice/moduleNN/exercises.json`: tasks and self-checks.

Keep references beside the section they support through `source_ids`. Reuse a shared source where it applies, but review each module's particular behavior. Formatting reuse is not a substitute for checking syntax, utility contracts or data handling.

## Lesson data

A lesson contains `module`, `slug`, `title`, `hero_title`, `subtitle`, `objectives`, `sections`, `sources`, `preparation`, `run_steps`, `notes`, `recap`, `capstone_connection` and `limitations`.

Each section has `id`, `title`, `blocks` and `source_ids`. Supported block types are:

| Type | Fields |
| --- | --- |
| `p` | `text` |
| `list` | `items`, optional `ordered` |
| `table` | `headers`, `rows` |
| `code` | `title`, `text` |
| `callout` | `level` (`info` or `warn`), `title`, `text` |
| `flow` | `nodes`, each containing `title` and `text` |

Text is plain text with optional backticks for inline code and pairs of asterisks for emphasis. The builder escapes HTML. Code blocks are explanatory unless their surrounding text explicitly identifies a complete job. The downloadable `.jcl` files are the submission sources.

`jobs.json` follows the existing Module 02 schema: a `jobs` array with `id`, `filename`, `title`, `purpose`, `expected`, `explanations` and `output_file`, plus a `sources` array. Optional `member`, `preparation` and `observations` add useful guide details. Each explanation has a one-based `line` and `text`. An `output_file` can be null when a job intentionally produces no copied application text.

Exercises are an array of `id`, `title`, `task` and `self_check` records. Source IDs are local to each module. Add the module title and future navigation entry to `catalog.json`.

## Build a batch

Run from the course root with standard Python 3:

```text
python JCL/authoring/build.py --modules 3 4 5 --validate-only
python JCL/authoring/build.py --modules 3 4 5
python JCL/authoring/check.py
```

The first command checks the structured inputs and source/explanation coverage. The second renders all selected lessons, guides, exercise copies and worksheets, then updates published-module navigation and the JCL roadmap once. The final command checks generated content and local links. No external Python packages are required.

Review each module's job behavior independently. Compare expected payloads with the actual source or its documented record transformation. Use a local browser preview to inspect one shared layout and each module's distinctive diagrams, tables and controls. Do not call a source checker a JES converter or imply execution on z/OS.

Modules 01 and 02 retain their existing lesson bodies. The shared builder updates their navigation and the published next-lesson link. Structured teaching modules use the format above.

## Build the interview workshop

Use `python JCL/authoring/build.py --modules 18` to update the workshop, Markdown bank and navigation from the three role packs in `JCL/content/module18`. Each pack covers the three experience bands. Keep candidate recollections in sources marked `reported` and technical explanations under `technical` references. A reported-topic question cites a public account for its underlying topic. The answer and follow-ups belong to the workshop. Run `python JCL/authoring/check.py` after rebuilding.

## Saving the reviewed result

Build in an isolated staging copy of the course. Before copying reviewed files into the original folder, check that the originals have not changed since staging, back up the existing pages being replaced, and verify the copied files by hash. Do that once for the complete batch.
