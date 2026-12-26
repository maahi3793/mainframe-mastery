"""Build the Db2 lesson pages, practice guides and course roadmap."""
import json
from pathlib import Path
import sys

from capstone_fixture import CAPSTONE, clean_setup_sql
from fixture import FIXTURE, TRACK, setup_sql

ROOT = TRACK.parent
# Share the JCL teaching blocks with the other mainframe track.
sys.path.insert(0, str(ROOT / "JCL" / "authoring"))
from build import block_html, escape, inline, source_link
from db2_workshop import MODULE as INTERVIEW_MODULE, authoring_packs, write_workshop


ROADMAP = [
    ("Introduction to Db2 for z/OS", "Locate the subsystem and schema, read master and input rows, and identify the original file-to-table mapping."),
    ("SELECT, Filters & Data Types", "Use predicates, fixed-scale money, character identifiers and NULL to build a review list."),
    ("Joins & Aggregation", "Match account and transaction rows at the right grain and reconcile the banking totals."),
    ("Tables, Keys & Constraints", "Model tables, an intake area and the business keys that protect posted data."),
    ("Data Changes & Transactions", "Write targeted changes and control the unit of work with COMMIT and ROLLBACK."),
    ("Advanced SQL & Reconciliation", "Use subqueries, set operations and common table expressions to compare batch evidence."),
    ("Embedded SQL in COBOL", "Map host variables and indicators, use the SQL communication area and handle results."),
    ("Compile, Bind & Run", "Trace the DBRM, package, plan and execution environment from source to a batch run."),
    ("Cursors & Batch Processing", "Open, fetch and close a cursor while processing a controlled input stream."),
    ("SQLCODE Diagnostics", "Separate empty results, warnings, data errors, unavailable resources and failed SQL statements."),
    ("Locking, Isolation & Deadlocks", "Use evidence to identify contention and reason about read consistency."),
    ("Checkpoints, Restart & Rerun Safety", "Use durable units of work and control rows to replay a failed batch safely."),
    ("Indexes & Access Paths", "Read EXPLAIN evidence and connect predicates, indexes and statistics to a plan."),
    ("Utilities & Recovery", "Relate LOAD, UNLOAD, RUNSTATS, COPY, REORG and RECOVER to operational evidence."),
    ("Deployment & Production Changes", "Plan schema and package changes, verification and recovery in a scheduled release."),
    ("Banking Capstone I · Stage & Reconcile", "Preserve the COBOL input and outcomes and reconcile the held and clean JCL runs."),
    ("Banking Capstone II · Post & Recover", "Use the same contract to design Db2-backed posting, restart and recovery checks."),
    ("Db2 Interview Workshop", "Practise scenarios for developer, maintenance and production support roles across 2–12 years of experience."),
]


LAB_PREPARATION = {
    "schema": "The labs create private M04_ tables. Use fresh names in your approved training schema and keep the BANK_ fixture tables available as inputs. Check statement diagnostics before comparing the last SELECT.",
    "transaction": "Run in a single manual-commit session using fresh private M{number:02}_ tables. Follow the lab’s affected-row checks before issuing COMMIT or ROLLBACK, then compare the last SELECT.",
    "embedded-cobol": "Use the Db2 SQL coprocessor or approved precompiler, bind the resulting DBRM, and run on the training subsystem. The package needs the qualifier for the shared banking tables. Compare the application DISPLAY records and the program outcome separately.",
    "db2-jcl": "Run the build, bind and execution jobs in order. Use approved private libraries and Db2 names. Verify the artifacts and step results at each handoff before submitting the next job.",
    "locking": "Use two independently connected sessions with autocommit off and private training tables. Run one labeled gate at a time using the lab’s schedule. Roll back both sessions before comparing the final baseline.",
    "access-path": "Run the banking query and compare its rows. Use the separate Db2 EXPLAIN script with a private PLAN_TABLE to record the optimizer’s chosen path for that same query.",
    "utilities": "Verify the private database, table space and data set names before submitting each utility job. Confirm the lab’s SQL prerequisites, accepted utility completion and application rows before moving on.",
    "capstone-sql": "Use the same private training schema for all six capstone labs, in order. Keep completed staging tables for Module 17. Run each statement with autocommit off and check affected rows before each commit.",
}


def lab_preparation(number, bank):
    return LAB_PREPARATION.get(bank.get("execution"), "").format(number=number)


def lesson_numbers():
    numbers = sorted(int(path.parent.name.removeprefix("module"))
                     for path in (TRACK / "content").glob("module[0-9][0-9]/lesson.json"))
    assert numbers and numbers == list(range(1, numbers[-1] + 1)), "Publish lessons in order"
    return numbers


def load_pack(number):
    module = f"module{number:02}"
    practice = TRACK / "Practice" / module
    paths = [TRACK / "content" / module / "lesson.json", practice / "jobs.json",
             practice / "exercises.json"]
    return tuple(json.loads(path.read_text(encoding="utf-8-sig")) for path in paths)


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8", newline="\n")


def frame(title, content, home=False, workshop=False, track_name="Db2"):
    root = "../" if home else "../../"
    track_home = "index.html" if home else "../index.html"
    workshop_style = f'\n  <link rel="stylesheet" href="{root}JCL/css/workshop.css">' if workshop else ""
    workshop_script = f'\n<script src="{root}JCL/js/interview-workshop.js"></script>' if workshop else ""
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{escape(title)} · Mainframe Mastery</title>
  <link href="https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@400;700&amp;family=Space+Grotesk:wght@400;500;700&amp;display=swap" rel="stylesheet">
  <link rel="stylesheet" href="{root}css/styles.css">
  <link rel="stylesheet" href="{root}JCL/css/jcl.css">{workshop_style}
</head>
<body class="jcl-track">
<div class="bg-glow"></div>
<nav class="top-nav" aria-label="Course">
  <div class="nav-inner">
    <a href="{track_home}" class="logo">Mainframe Mastery · {escape(track_name)}</a>
    <div class="nav-links">
      <a href="{track_home}#roadmap">All {escape(track_name)} Modules</a>
      <a href="{root}JCL/index.html">JCL Track</a>
      <a href="{root}index.html#roadmap">COBOL Course</a>
    </div>
  </div>
  <div class="progress-bar"><div class="progress-fill" id="progress"></div></div>
</nav>
{content}
<footer><p>Mainframe Mastery · {escape(title)}</p></footer>
<script src="{root}js/main.js"></script>{workshop_script}
</body>
</html>
"""


def hero(label, titles, subtitle):
    heading = "<br>".join(map(escape, titles))
    return f"""<header class="hero">
  <div class="badge">{escape(label)}</div>
  <h1 class="main-title">{heading}</h1>
  <p class="subtitle">{inline(subtitle)}</p>
</header>"""


def bullets(items):
    return "<ul>" + "".join(f"<li>{inline(item)}</li>" for item in items) + "</ul>"


def listing(filename, data, role):
    return f"""<div class="code-block">
  <div class="code-header"><span class="code-title">{escape(filename)}</span></div>
  <pre data-{role}="{escape(filename)}">{escape(data)}</pre>
</div>"""


def lab_paths(number, job):
    module = f"module{number:02}"
    return Path("labs", module, job["filename"]), Path("Practice", module, job["output_file"])


def lab_sources(number, job):
    primary, _ = lab_paths(number, job)
    return [(primary, job), *(
        (primary.with_name(source["filename"]), source)
        for source in job.get("additional_sources", [])
    )]


def companion_links(bank, lessons):
    execution = bank.get("execution")
    if execution == "embedded-cobol" and 8 in lessons:
        return [("modules/" + lessons[8]["slug"], "Build, bind and run guide")]
    if execution == "db2-jcl":
        number = bank["source_module"]
        _, sources, _ = load_pack(number)
        source = next(job for job in sources["jobs"] if job["id"] == bank["source_lab"])
        path, _ = lab_paths(number, source)
        return [(path.as_posix(), f"COBOL source for {source['member']}")]
    if execution == "capstone-sql":
        return [("Practice/bank-capstone/README.md", "COBOL, JCL and Db2 evidence guide"),
                ("Practice/bank-capstone/clean-input.sql", "Clean JCL input setup")]
    return []


def render_lab_source(source_path, spec, track=TRACK):
    source_text = (track / source_path).read_text(encoding="ascii")
    source = source_text.splitlines()
    source_column = spec.get("source_column") or {
        ".sql": "SQL source", ".cbl": "COBOL source", ".jcl": "JCL source", ".txt": "Input record",
    }[source_path.suffix]
    rows = []
    for entry in spec["explanations"]:
        line = entry["line"]
        rows.append(f'<tr><td>{line}</td><td class="source-line">{escape(source[line - 1])}</td>'
                    f'<td>{inline(entry["text"])}</td></tr>')
    label = spec.get("source_label") or spec.get("label")
    heading = f"  <h4>{escape(label)}</h4>\n" if label else ""
    return f"""{heading}  <div class="download-row"><a download href="../{source_path.as_posix()}">Download {escape(source_path.name)}</a></div>
  {listing(source_path.name, source_text, 'source')}
  <h4>Line-by-line explanation</h4>
  <div class="table-wrap">
    <table class="tbl line-table" data-explains="{escape(source_path.name)}">
      <thead><tr><th scope="col">Line</th><th scope="col">{source_column}</th><th scope="col">Meaning</th></tr></thead>
      <tbody>{''.join(rows)}</tbody>
    </table>
  </div>"""


def render_lab(number, job, sequence, track=TRACK):
    _, output_path = lab_paths(number, job)
    expected = (track / output_path).read_text(encoding="ascii")
    sources = "\n".join(render_lab_source(path, spec, track) for path, spec in lab_sources(number, job))
    label = f"Topic lab {sequence}" if sequence < 3 else "Cumulative lab"
    return f"""<article class="job-section" id="{escape(job['id'])}">
  <span class="section-tag">{label}</span>
  <h3>{escape(job['title'])}</h3>
  <p class="job-goal">{inline(job['purpose'])}</p>
  <h4>Before you run</h4>
  {bullets(job['preparation'])}
{sources}
  <h4>Expected result</h4>
  <p>{inline(job['expected'])}</p>
  {listing(output_path.name, expected, 'expected')}
  <div class="download-row"><a download href="../{output_path.as_posix()}">Download expected result</a></div>
  <h4>What to inspect</h4>
  {bullets(job['observations'])}
</article>"""


def section_html(section, sources):
    content = "".join(block_html(block) for block in section["blocks"])
    refs = " · ".join(source_link(sources[key]) for key in section.get("source_ids", []))
    reading = f'<p class="source-note">{refs}</p>' if refs else ""
    return f'<section id="{escape(section["id"])}"><h2>{escape(section["title"])}</h2>{content}{reading}</section>'


def exercise_html(index, task):
    return f"""<article class="practice-item" id="{escape(task['id'])}">
  <h3>{index}. {escape(task['title'])}</h3>
  <p>{inline(task['task'])}</p>
  <details><summary>Check your work</summary><div class="solution"><p>{inline(task['self_check'])}</p></div></details>
</article>"""


def lesson_navigation(number, lessons):
    if number > 1:
        previous = lessons[number - 1]
        left = (f'<a href="{escape(previous["slug"])}"><span class="nav-label">← Previous lesson</span>'
                f'<span class="nav-title">Module {number - 1:02} · {escape(previous["title"])}</span></a>')
    else:
        left = ('<a href="../index.html#roadmap"><span class="nav-label">← Track home</span>'
                '<span class="nav-title">Db2 Roadmap</span></a>')
    if number == len(ROADMAP):
        return f'<nav class="module-nav" aria-label="Lessons">{left}</nav>'
    next_number = number + 1
    title = f'Module {next_number:02} · {escape(ROADMAP[number][0])}'
    if next_number in lessons:
        right = (f'<a class="next" href="{escape(lessons[next_number]["slug"])}">'
                 f'<span class="nav-label">Next lesson →</span><span class="nav-title">{title}</span></a>')
    else:
        right = (f'<div class="next-planned"><span class="nav-label">Next lesson · Planned</span>'
                 f'<span class="nav-title">{title}</span></div>')
    return f'<nav class="module-nav" aria-label="Lessons">{left}{right}</nav>'


def unique_sources(lesson, bank):
    return {source["url"]: source for source in lesson["sources"] + bank.get("sources", [])}.values()


def render_lesson(number, lesson, bank, exercises, lessons):
    title = f'Db2 Module {number:02} · {lesson["title"]}'
    intro = hero(f"Db2 Module {number:02}", lesson.get("hero_title", [lesson["title"]]), lesson["subtitle"])
    sources = {source["id"]: source for source in lesson["sources"]}
    sections = lesson["sections"]
    links = "".join(f'<a href="#{escape(section["id"])}">{escape(section["title"])}</a>'
                    for section in sections[::3])
    topics = "\n".join(section_html(section, sources) for section in sections)
    labs = "\n".join(render_lab(number, job, index) for index, job in enumerate(bank["jobs"], 1))
    practice = "\n".join(exercise_html(index, task) for index, task in enumerate(exercises, 1))
    references = "".join(f'<li>{inline(source["context"])} {source_link(source)}</li>'
                         for source in unique_sources(lesson, bank))
    guide = f"../Practice/module{number:02}"
    boundaries = lesson.get("limitations", [])
    limits_html = f'<h3>Boundaries to remember</h3>{bullets(boundaries)}' if boundaries else ""
    lab_note = lab_preparation(number, bank)
    lab_note_html = f'<p>{inline(lab_note)}</p>\n  ' if lab_note else ""
    companion_html = "".join(f'\n    <a href="../{escape(path)}">{escape(label)}</a>'
                             for path, label in companion_links(bank, lessons))
    setup_text = ("Use the shared banking fixture before running the labs. The expected files describe "
                  "training evidence or application records."
                  if bank.get("execution") in ("embedded-cobol", "db2-jcl", "locking", "utilities") else
                  "Use the shared banking fixture before running any SQL in the lab. The supplied tables show the expected logical results.")
    return frame(title, f"""{intro}
<main>
<section>
  <nav class="section-nav" aria-label="On this page">{links}<a href="#labs">Three labs</a><a href="#practice">Practice</a></nav>
  <div class="callout info">
    <strong>Training setup</strong>
    <p>{setup_text}</p>
    <a href="../Practice/bank-fixture/README.md">Banking fixture guide</a>
  </div>
</section>
<section id="objectives"><h2>What You Will <span class="highlight">Learn</span></h2>{bullets(lesson['objectives'])}</section>
{topics}
<section id="labs">
  <h2>Three Labs, <span class="highlight">Every Line Explained</span></h2>
  <p>Predict the result, then trace the source and compare each row. The first two labs isolate concepts and the third brings them together.</p>
  {lab_note_html}<div class="download-row">
    <a href="{guide}/README.md">Module practice guide</a>
    <a download href="../Practice/bank-fixture/setup.sql">Download shared setup SQL</a>{companion_html}
  </div>
  {labs}
</section>
<section id="practice">
  <h2>Practice <span class="highlight">Exercises</span></h2>
  <p>Try each task with the banking fixture or on paper before opening its self-check.</p>
  {practice}
  <div class="download-row">
    <a download href="{guide}/practice-exercises.md">Exercises and self-checks</a>
    <a download href="{guide}/run-evidence-template.md">Run evidence worksheet</a>
  </div>
</section>
<section id="capstone-connection">
  <h2>Banking <span class="highlight">Capstone Connection</span></h2>
  <p>{inline(lesson['capstone_connection'])}</p>
  <p><a href="../../modules/module-15-integration.html#capstone">COBOL banking capstone</a> ·
    <a href="../../JCL/Practice/capstone-bridge.md">JCL banking guide</a></p>
</section>
<section id="recap">
  <h2>What You Can Now <span class="highlight">Demonstrate</span></h2>
  {bullets(lesson['recap'])}{limits_html}
</section>
<section id="references">
  <h2>Technical <span class="highlight">References</span></h2>
  <ul class="source-list">{references}</ul>
</section>
</main>
{lesson_navigation(number, lessons)}""")


def write_guides(number, lesson, bank, exercises, lessons):
    directory = TRACK / "Practice" / f"module{number:02}"
    heading = f"# Db2 Module {number:02} · {lesson['title']}"
    lab_note = lab_preparation(number, bank)
    locking_lab = bank.get("execution") == "locking"
    access_path_lab = bank.get("execution") == "access-path"
    utility_lab = bank.get("execution") == "utilities"
    capstone_lab = bank.get("execution") == "capstone-sql"
    native_lab = bank.get("execution") in ("embedded-cobol", "db2-jcl", "utilities")
    evidence_check = ("Review the execution diagnostics and compare the expected application records or build evidence."
                      if native_lab else
                      "Inspect tool status and compare result columns, row order, amounts and nulls with the corresponding file.")
    if locking_lab:
        evidence_check = "Record the actual outcome at each gate and compare the ordered baseline after both rollbacks."
    if access_path_lab:
        evidence_check = "Compare the banking result rows and record the observed access path for each EXPLAIN query number."
    if utility_lab:
        evidence_check = "Retain each utility listing and compare the documented row checks before continuing."
    if capstone_lab:
        evidence_check = "Keep each committed prerequisite and verify the held and clean evidence before moving to the next lab."
    guide = [
        heading, "",
        f"[Open the lesson](../../modules/{lesson['slug']}) for the full {'source' if native_lab else 'SQL'} and physical-line explanations.",
        "", "## Prepare and run", "",
        "1. Load the [shared banking fixture](../bank-fixture/README.md) in your approved training schema.",
        f"2. {lab_note or 'Open the SQL file for each lab in your site’s approved Db2 SQL tool and execute it in that schema.'}",
        f"3. {evidence_check}",
    ]
    for path, label in companion_links(bank, lessons):
        guide += ["", f"[{label}](../../{path})"]
    if lesson.get("preparation"):
        guide += ["", "### Module preparation", ""] + [f"- {item}" for item in lesson["preparation"]]
    if lesson.get("run_steps"):
        guide += ["", "### Module run steps", ""] + [f"- {item}" for item in lesson["run_steps"]]
    for job in bank["jobs"]:
        _, expected = lab_paths(number, job)
        source_label = "Lab source" if native_lab else "SQL source"
        evidence_label = "Expected evidence" if native_lab or locking_lab else "Expected table"
        links = [f"[{spec.get('source_label') or spec.get('label') or source_label}](../../{path.as_posix()})"
                 for path, spec in lab_sources(number, job)]
        links.append(f"[{evidence_label}]({expected.name})")
        guide += ["", f"## {job['title']}", "", job["purpose"], "",
                  " · ".join(links),
                  "", job["expected"], "", "### Before you run", ""]
        guide += [f"- {item}" for item in job["preparation"]]
        guide += ["", "### Inspect", ""] + [f"- {item}" for item in job["observations"]]
    notes = lesson.get("notes", []) + lesson.get("limitations", [])
    if notes:
        guide += ["", "## Notes and boundaries", ""] + [f"- {item}" for item in notes]
    guide += ["", "## Practice", "",
              "[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)",
              "", "## Banking connection", "", lesson["capstone_connection"], "",
              "[COBOL capstone](../../../modules/module-15-integration.html#capstone) · [JCL banking guide](../../../JCL/Practice/capstone-bridge.md)",
              "", "## Technical references", ""]
    guide += [f'- {s["context"]} [{s["title"]}]({s["url"]})' for s in unique_sources(lesson, bank)]
    write(directory / "README.md", "\n".join(guide) + "\n")

    tasks = [heading, "", "Attempt each exercise before reading its self-check.", ""]
    for index, task in enumerate(exercises, 1):
        tasks += [f"## {index}. {task['title']}", "", task["task"], "",
                  "**Self-check**", "", task["self_check"], ""]
    write(directory / "practice-exercises.md", "\n".join(tasks))
    worksheet = [heading, "", "Status before execution: **Not run**.", "",
                 "| Field | Observed evidence |", "| --- | --- |",
                 "| Lab ID and SQL revision | |", "| Subsystem, location and current schema | |",
                 "| Client or batch job ID and listing | |", "| Fixture version and input counts | |",
                 "| SQL status and diagnostics | |", "| Columns, row count and ordering | |",
                 "| Money, null and identifier display | |", "| Differences from expected results | |",
                 "| Evidence location and follow-up | |", ""]
    if bank.get("execution") == "transaction":
        worksheet[-2:-2] = ["| Client commit mode and session identity | |",
                             "| Expected and observed affected rows before commit | |",
                             "| COMMIT or ROLLBACK result and verified state | |"]
    if bank.get("execution") in ("embedded-cobol", "db2-jcl"):
        worksheet[-2:-2] = ["| Source revision, DBRM member and load library member | |",
                             "| Collection, package, plan and bind qualifier | |",
                             "| Step diagnostics, application output and return code | |"]
    if locking_lab:
        worksheet[-2:-2] = ["| Session A and B identities and commit settings | |",
                             "| Gate, active unit of work and statement isolation | |",
                             "| Wait, timeout or deadlock diagnostics | |",
                             "| Rollback confirmation and baseline in a fresh unit | |"]
    if access_path_lab:
        worksheet[-2:-2] = ["| Query number and PLAN_TABLE owner | |",
                             "| Access type, index, and matching columns | |",
                             "| Index definition and statistics at EXPLAIN time | |"]
    if utility_lab:
        worksheet[-2:-2] = ["| Utility ID, JOB ID and step result | |",
                             "| Database, table space and saved data set name | |",
                             "| Utility messages, object status and application row checks | |"]
    if capstone_lab:
        worksheet[-2:-2] = ["| Held and clean input lineage and gate decisions | |",
                             "| Account-level reconciliation and balance total | |",
                             "| Affected rows, transaction boundary and replay evidence | |"]
    write(directory / "run-evidence-template.md", "\n".join(worksheet))


def render_home(lessons):
    cards = []
    for number, (title, description) in enumerate(ROADMAP, 1):
        planned = number not in lessons
        status = "Planned" if planned else "Available"
        classes = "planned" if planned else "done"
        link = "" if planned else f'<a href="modules/{escape(lessons[number]["slug"])}">Open Module {number:02} →</a>'
        cards.append(f"""<article class="roadmap-item {classes}" id="db2-module-{number:02}">
  <span class="module-num">Db2 Module {number:02} · {status}</span>
  <h3>{escape(title)}</h3><p>{escape(description)}</p>{link}
</article>""")
    intro = hero(f"Db2 for z/OS · Modules 01–{max(lessons):02} available", ["Db2 for z/OS"],
                 "Read and reconcile the same banking data you processed in the COBOL and JCL tracks.")
    capstone_link = ('\n    <a href="Practice/bank-capstone/README.md">COBOL, JCL and Db2 capstone evidence</a>'
                     if 16 in lessons else "")
    workshop_link = (f'\n  <a class="btn secondary" href="modules/{INTERVIEW_MODULE["slug"]}">Open Interview Workshop →</a>'
                     if 18 in lessons else "")
    return frame("Db2 Track", f"""{intro}
<main>
<section>
  <h2>Start with <span class="highlight">Module 01</span></h2>
  <p>Each published lesson has three worked labs, line-by-line explanations, expected results and fourteen practice exercises with self-checks. The interview workshop follows the seventeen teaching modules.</p>
  <a class="btn" href="modules/{escape(lessons[1]['slug'])}">Start Module 01 →</a>{workshop_link}
</section>
<section id="banking">
  <h2>The <span class="highlight">Shared Banking Fixture</span></h2>
  <p>Work from the same three accounts, twelve transaction records and COBOL acceptance and rejection evidence carried into the JCL capstone.</p>
  <div class="download-row">
    <a href="Practice/bank-fixture/README.md">Read the fixture guide</a>
    <a download href="Practice/bank-fixture/setup.sql">Download setup SQL</a>
    <a href="../JCL/Practice/capstone-bridge.md">JCL banking guide</a>{capstone_link}
  </div>
</section>
<section id="roadmap">
  <h2>The Db2 <span class="highlight">Roadmap</span></h2>
  <div class="roadmap">
    {''.join(cards)}
  </div>
</section>
</main>""", home=True)


def main():
    packs = {number: load_pack(number) for number in lesson_numbers()}
    lessons = {number: pack[0] for number, pack in packs.items()}
    interview = authoring_packs(TRACK)
    if interview:
        lessons[18] = INTERVIEW_MODULE
    write(FIXTURE / "setup.sql", setup_sql())
    if 16 in lessons:
        write(CAPSTONE / "clean-input.sql", clean_setup_sql())
    for number, (lesson, bank, exercises) in packs.items():
        write(TRACK / "modules" / lesson["slug"], render_lesson(number, lesson, bank, exercises, lessons))
        write_guides(number, lesson, bank, exercises, lessons)
    if interview:
        body = write_workshop(TRACK, interview, inline)
        navigation = lesson_navigation(18, lessons)
        page = frame("Db2 Module 18 · Interview Workshop", body + "\n" + navigation, workshop=True)
        write(TRACK / "modules" / INTERVIEW_MODULE["slug"], page)
    write(TRACK / "index.html", render_home(lessons))
    workshop_note = " and the interview workshop" if interview else ""
    print(f"Built {len(packs)} Db2 lessons{workshop_note}, the roadmap, practice guides and the shared banking fixture.")


if __name__ == "__main__":
    main()
