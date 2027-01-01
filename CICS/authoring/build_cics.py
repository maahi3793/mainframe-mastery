"""Publish the CICS lessons using the shared Mainframe Mastery lesson components."""
import json
from pathlib import Path
import sys


TRACK = Path(__file__).resolve().parents[1]
COURSE = TRACK.parent
sys.path.insert(0, str(COURSE / "DB2" / "authoring"))
from build_lessons import (bullets, escape, exercise_html, frame, hero, inline,
                           lab_paths, lab_sources, render_lab, section_html, source_link, unique_sources, write)


LESSON_NUMBERS = range(1, 16)
ROADMAP = [
    ("CICS from Zero", "Open a 3270 session, run the banking demonstration and inspect the transaction and program."),
    ("Host Tools and Project Setup", "Use ISPF, submit jobs, read SDSF output, and prepare source and build libraries."),
    ("First COBOL CICS Build", "Translate, compile and link-edit a COBOL transaction, install it and repair a failed build."),
    ("BMS Screens and Map Builds", "Assemble a physical map and its COBOL copybook for a banking screen."),
    ("Pseudo-conversational Programming", "Pass screen state between tasks and handle terminal input and exit keys."),
    ("Command and Error Handling", "Handle CICS responses and distinguish business outcomes from runtime errors."),
    ("Read the Banking KSDS", "Connect a CICS FILE definition to the account master and read by account key."),
    ("Browse and Page Through Accounts", "Read ordered ranges, show one page at a time and close each browse."),
    ("Updates, Locks, and Recovery", "Implement recoverable changes and test contention, syncpoint and rollback."),
    ("Program Structure and Data Passing", "Separate screen and business logic with LINK, XCTL, COMMAREA and channels."),
    ("Temporary and Transient Data Queues", "Use queues for training state and output and test their recovery behavior."),
    ("COBOL, CICS, and Db2", "Build and bind an online bank history inquiry and inspect its Db2 resource mapping."),
    ("Debugging and Production Triage", "Trace CICS commands, interpret messages and listings, and localize a failure."),
    ("Enterprise Change and Release", "Rehearse impact review, build, promotion, smoke test and backout."),
    ("Security, Operations, and Handover", "Investigate an access failure, read operational evidence and hand off an incident."),
    ("Banking Capstone", "Deliver a recoverable transfer and reconcile the account image with JCL and Db2."),
    ("Interview Workshop", "Practise developer, maintenance and production support scenarios across 2–12 years."),
]
LAB_PREPARATION = {
    "cics-terminal": "Use your authorized CICS training region and the banking demonstration installed by its owner. Record the region and transaction with each observation.",
    "cics-host": "Use your training account and private qualifiers. Keep the original account source available and record the JES job ID for each submission.",
    "cics-build": "Use the site's COBOL CICS build procedure, private build libraries and authorized deployment workflow. The region owner can perform the privileged installation steps.",
    "cics-bms": "Use the Module 02 libraries, the site's map and COBOL procedures, and a private 24x80 terminal in an authorized development region. Build both forms of the map before compiling its consumer.",
    "cics-state": "Keep the approved Module 04 map set installed. Use the generated copybook from that same build. Record the input key, AID, returned state and screen for each turn.",
    "cics-errors": "Keep the same BMS map and private account fixture. Record the command, primary response, secondary detail where defined, and the next action. Use the controlled training tests below.",
    "cics-ksds": "Use the verified Module 02 BANKIN and private host libraries. Have the owner assign a fresh account cluster and a read-only FILE in the training region. Check the deployment against B04SET.",
    "cics-browse": "Keep the Module 07 read-only account file open for browsing. Assemble B08SET and compile the matching program against its generated map before deployment. Capture each page on a 24×80 screen.",
    "cics-recovery": "Use a pair of fresh local training clusters. Get the owner’s confirmation of effective backout protection on both files and of the transaction settings before PF6 or PF5. Record the reference and independent before and after images.",
    "cics-programs": "Use the installed read-only BQACCT from Module 07, COPYLIB(BKACCT), the supplied BK10REQ and private Module 02 libraries. Reserve all three terminal routes before installing. Retain each accepted program for the next lab.",
    "cics-queues": "Start with the unchanged BQ07 accounts, BKACCT and owner-reserved private queue names. Have the owner confirm local TS routing, the two intrapartition destinations, trigger levels and effective recovery before testing dequeue or rollback.",
    "cics-db2": "Use the held Db2 bank fixture, the matched Module 04 B04SET release and an approved training CICS Db2 attachment. Reserve private build, collection and plan names. Obtain resource and bind reviews before releasing BQ12.",
    "cics-debug": "Use the opening BQACCT and BKACCT in an isolated local training region. Reserve BQ13, the optional owner-controlled BF13 route and the missing FILE name. Bring the matching object listing and arrange the private four-card batch replay. Use the supplied desk case when live debugging is unavailable.",
    "cics-release": "Reserve BQ14, BNKQ14 and two isolated private release routes. Stage each version of BK14VIEW under the correct member name and confirm the owner has an entry gate, a drain check and a backout path before admitting test traffic.",
    "cics-operations": "Use private BQ15, the unchanged three opening records, an agreed training region and an approved role matrix. Arrange independent control and retest evidence with the operator. Use the supplied synthetic timeline when observation privileges are unavailable.",
}


def load_pack(number):
    directory = f"module{number:02}"
    practice = TRACK / "Practice" / directory
    paths = [TRACK / "content" / directory / "lesson.json", practice / "jobs.json", practice / "exercises.json"]
    lesson, bank, exercises = (json.loads(path.read_text(encoding="utf-8-sig")) for path in paths)
    for job in bank["jobs"]:
        for path, source in lab_sources(number, job):
            if path.suffix == ".bms":
                source.setdefault("source_column", "BMS macro")
            elif path.suffix == ".cpy":
                source.setdefault("source_column", "COBOL copybook")
            elif path.suffix == ".sql":
                source.setdefault("source_column", "SQL source")
            elif path.suffix == ".txt":
                source.setdefault("source_column", "Host step")
    return lesson, bank, exercises


def navigation(number, lessons):
    if number > 1:
        previous = lessons[number - 1]
        left = (f'<a href="{escape(previous["slug"])}"><span class="nav-label">← Previous lesson</span>'
                f'<span class="nav-title">Module {number - 1:02} · {escape(previous["title"])}</span></a>')
    else:
        left = ('<a href="../index.html#roadmap"><span class="nav-label">← Track home</span>'
                '<span class="nav-title">CICS Roadmap</span></a>')
    title = f"Module {number + 1:02} · {escape(ROADMAP[number][0])}"
    if number + 1 in lessons:
        following = lessons[number + 1]
        right = (f'<a class="next" href="{escape(following["slug"])}"><span class="nav-label">Next lesson →</span>'
                 f'<span class="nav-title">{title}</span></a>')
    else:
        right = (f'<div class="next-planned"><span class="nav-label">Next lesson · Planned</span>'
                 f'<span class="nav-title">{title}</span></div>')
    return f'<nav class="module-nav" aria-label="Lessons">{left}{right}</nav>'


def render_lesson(number, lesson, bank, exercises, lessons):
    title = f'CICS Module {number:02} · {lesson["title"]}'
    intro = hero(f"CICS Module {number:02}", lesson.get("hero_title", [lesson["title"]]), lesson["subtitle"])
    sections = lesson["sections"]
    sources = {source["id"]: source for source in lesson["sources"]}
    links = "".join(f'<a href="#{escape(section["id"])}">{escape(section["title"])}</a>' for section in sections[::3])
    topics = "\n".join(section_html(section, sources) for section in sections)
    labs = "\n".join(render_lab(number, job, index, TRACK) for index, job in enumerate(bank["jobs"], 1))
    practice = "\n".join(exercise_html(index, task) for index, task in enumerate(exercises, 1))
    references = "".join(f'<li>{inline(source["context"])} {source_link(source)}</li>'
                         for source in unique_sources(lesson, bank))
    guide = f"../Practice/module{number:02}"
    limits = lesson.get("limitations", [])
    return frame(title, f"""{intro}
<main>
<section>
  <nav class="section-nav" aria-label="On this page">{links}<a href="#labs">Three labs</a><a href="#practice">Practice</a></nav>
  <div class="callout info">
    <strong>Banking fixture and host setup</strong>
    <p>{inline(LAB_PREPARATION[bank['execution']])}</p>
    <a href="../Practice/banking/README.md">Banking data and host guide</a>
  </div>
</section>
<section id="objectives"><h2>What You Will <span class="highlight">Learn</span></h2>{bullets(lesson['objectives'])}</section>
{topics}
<section id="labs">
  <h2>Three Labs, <span class="highlight">Every Line Explained</span></h2>
  <div class="download-row"><a href="{guide}/README.md">Module practice guide</a></div>
  {labs}
</section>
<section id="practice">
  <h2>Practice <span class="highlight">Exercises</span></h2>
  <p>Predict the evidence you will see, then check your reasoning against the worked self-check.</p>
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
    <a href="../../JCL/Practice/capstone-bridge.md">JCL banking guide</a> ·
    <a href="../../VSAM/Practice/banking/README.md">Banking KSDS fixture</a></p>
</section>
<section id="recap">
  <h2>What You Can Now <span class="highlight">Demonstrate</span></h2>
  {bullets(lesson['recap'])}{bullets(limits) if limits else ''}
</section>
<section id="references">
  <h2>Technical <span class="highlight">References</span></h2>
  <ul class="source-list">{references}</ul>
</section>
</main>
{navigation(number, lessons)}""", track_name="CICS")


def write_guides(number, lesson, bank, exercises):
    directory = TRACK / "Practice" / f"module{number:02}"
    heading = f"# CICS Module {number:02} · {lesson['title']}"
    lines = [heading, "", f"[Open the lesson](../../modules/{lesson['slug']}) for the line-by-line explanations.",
             "", "## Prepare and run", "", LAB_PREPARATION[bank["execution"]], "",
             "[Banking data and host guide](../banking/README.md)", ""]
    lines.extend(f"- {item}" for item in lesson.get("preparation", []) + lesson.get("run_steps", []))
    for job in bank["jobs"]:
        _, output = lab_paths(number, job)
        links = [f"[{spec.get('source_label') or spec.get('label') or path.name}](../../{path.as_posix()})"
                 for path, spec in lab_sources(number, job)]
        links.append(f"[Expected result]({output.name})")
        lines += ["", f"## {job['title']}", "", job["purpose"], "", " · ".join(links), "", job["expected"], ""]
        lines += [f"- {entry}" for entry in job["preparation"] + job["observations"]]
    lines += ["", "## Practice", "",
              "[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)",
              "", "## Banking connection", "", lesson["capstone_connection"], "", "## Technical references", ""]
    lines.extend(f'- {source["context"]} [{source["title"]}]({source["url"]})'
                 for source in unique_sources(lesson, bank))
    write(directory / "README.md", "\n".join(lines) + "\n")

    practice = [heading, "", "Attempt each exercise before reading its self-check.", ""]
    for index, task in enumerate(exercises, 1):
        practice += [f"## {index}. {task['title']}", "", task["task"], "", "**Self-check**", "", task["self_check"], ""]
    write(directory / "practice-exercises.md", "\n".join(practice))
    worksheet = [heading, "", "| Field | Observed evidence |", "| --- | --- |",
                 "| Training region, application, transaction ID and program | |",
                 "| Source and copybook members, revision, and target library | |",
                 "| JES job name and ID, step results, and relevant listing lines | |",
                 "| Resource inquiry and expected runtime version | |",
                 "| Terminal input, actual output, and differences | |",
                 "| Expected failure, evidence and corrective action | |", ""]
    write(directory / "run-evidence-template.md", "\n".join(worksheet))


def render_home(lessons):
    cards = []
    for number, (title, description) in enumerate(ROADMAP, 1):
        ready = number in lessons
        status = "Available" if ready else "Planned"
        css_class = "done" if ready else "planned"
        link = f'<a href="modules/{escape(lessons[number]["slug"])}">Open Module {number:02} →</a>' if ready else ""
        cards.append(f'<article class="roadmap-item {css_class}" id="cics-module-{number:02}">'
                     f'<span class="module-num">CICS Module {number:02} · {status}</span>'
                     f'<h3>{escape(title)}</h3><p>{escape(description)}</p>{link}</article>')
    intro = hero(f"CICS · Modules 01–{max(lessons):02} available", ["CICS", "Transaction Server"],
                 "Build a 3270 banking application, trace a failed inquiry, release a new balance display and prove that the right training roles can still use it.")
    return frame("CICS Track", f"""{intro}
<main>
<section>
  <h2>Start with <span class="highlight">Module 01</span></h2>
  <p>Each lesson includes three labs, line-by-line explanations, expected results and fourteen exercises with self-checks. The interview workshop follows the teaching modules.</p>
  <a class="btn" href="modules/{escape(lessons[1]['slug'])}">Start Module 01 →</a>
</section>
<section id="banking">
  <h2>The <span class="highlight">Shared Banking Project</span></h2>
  <p>Follow Grace, Alan and Ada from a COBOL screen to a read-only KSDS. Page through the three accounts, then use an isolated copy to test rollback, posting and duplicate protection.</p>
  <div class="download-row">
    <a href="Practice/banking/README.md">Banking data and host guide</a>
    <a href="../VSAM/index.html">VSAM track</a>
    <a href="../DB2/index.html">Db2 track</a>
  </div>
</section>
<section id="roadmap">
  <h2>The CICS <span class="highlight">Roadmap</span></h2>
  <div class="roadmap">{''.join(cards)}</div>
</section>
</main>""", home=True, track_name="CICS")


def main():
    packs = {number: load_pack(number) for number in LESSON_NUMBERS}
    lessons = {number: pack[0] for number, pack in packs.items()}
    for number, (lesson, bank, exercises) in packs.items():
        write(TRACK / "modules" / lesson["slug"], render_lesson(number, lesson, bank, exercises, lessons))
        write_guides(number, lesson, bank, exercises)
    write(TRACK / "index.html", render_home(lessons))
    print(f"Built {len(lessons)} CICS lessons, the roadmap and practice guides.")


if __name__ == "__main__":
    main()
