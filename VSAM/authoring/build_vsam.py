"""Publish the VSAM track using the course's shared lesson components."""
import json
from pathlib import Path
import sys


TRACK = Path(__file__).resolve().parents[1]
COURSE = TRACK.parent
sys.path.insert(0, str(COURSE / "DB2" / "authoring"))
from build_lessons import (bullets, escape, exercise_html, frame, hero, inline,
                           lab_paths, lab_sources, render_lab, section_html, source_link, unique_sources, write)
from vsam_workshop import MODULE as INTERVIEW_MODULE, NUMBER as INTERVIEW_NUMBER, authoring_packs, write_workshop


ROADMAP = [
    ("Create & Load a KSDS", "Define the record and key, load the original accounts with IDCAMS, then verify each record."),
    ("KSDS with COBOL", "Use keyed reads, ordered browsing and controlled updates on fresh copies of the account master."),
    ("KSDS Banking Batch & Recovery", "Verify a clean proposal, preserve a partial version and rebuild another private cluster from the frozen snapshot."),
    ("VSAM Refresher", "Compare the other data set types, build an alternate access path and read KSDS diagnostic evidence."),
    ("VSAM Interview Workshop", "Practise developer, maintenance and production support scenarios across 2–12 years of experience."),
]
LESSON_NUMBERS = range(1, 5)
LAB_PREPARATION = {
    "ksds-jcl": "Run the three JCL jobs in order with fresh private data set names. Check each named step and compare the logical records before continuing.",
    "ksds-cobol": "Run the two read-only programs against the verified Module 01 cluster. Give the update program a fresh private copy. Compare the output and application return code.",
    "ksds-recovery": "Check the upstream clean run, freeze the verified 34-byte proposal, and keep the partial and rebuilt clusters under different private names.",
    "vsam-refresher": "Use a fresh private qualifier for the three short jobs. Complete Module 01 first and retain its verified FB 34 account copy for the alternate index lab.",
}


def load_pack(number):
    module = f"module{number:02}"
    practice = TRACK / "Practice" / module
    files = [TRACK / "content" / module / "lesson.json", practice / "jobs.json", practice / "exercises.json"]
    return tuple(json.loads(path.read_text(encoding="utf-8-sig")) for path in files)


def navigation(number, lessons):
    if number > 1:
        previous = lessons[number - 1]
        left = (f'<a href="{escape(previous["slug"])}"><span class="nav-label">← Previous lesson</span>'
                f'<span class="nav-title">Module {number - 1:02} · {escape(previous["title"])}</span></a>')
    else:
        left = ('<a href="../index.html#roadmap"><span class="nav-label">← Track home</span>'
                '<span class="nav-title">VSAM Roadmap</span></a>')
    if number == len(ROADMAP):
        right = ('<a class="next" href="../index.html#roadmap"><span class="nav-label">Track home →</span>'
                 '<span class="nav-title">VSAM Roadmap</span></a>')
    elif number + 1 in lessons:
        following = lessons[number + 1]
        title = f"Module {number + 1:02} · {escape(following['title'])}"
        right = (f'<a class="next" href="{escape(following["slug"])}"><span class="nav-label">Next lesson →</span>'
                 f'<span class="nav-title">{title}</span></a>')
    else:
        title = f"Module {number + 1:02} · {escape(ROADMAP[number][0])}"
        right = (f'<div class="next-planned"><span class="nav-label">Next lesson · Planned</span>'
                 f'<span class="nav-title">{title}</span></div>')
    return f'<nav class="module-nav" aria-label="Lessons">{left}{right}</nav>'


def render_lesson(number, lesson, bank, exercises, lessons):
    title = f'VSAM Module {number:02} · {lesson["title"]}'
    intro = hero(f"VSAM Module {number:02}", lesson.get("hero_title", [lesson["title"]]), lesson["subtitle"])
    sources = {source["id"]: source for source in lesson["sources"]}
    sections = lesson["sections"]
    links = "".join(f'<a href="#{escape(section["id"])}">{escape(section["title"])}</a>'
                    for section in sections[::3])
    topics = "\n".join(section_html(section, sources) for section in sections)
    labs = "\n".join(render_lab(number, job, index, TRACK) for index, job in enumerate(bank["jobs"], 1))
    practice = "\n".join(exercise_html(index, task) for index, task in enumerate(exercises, 1))
    references = "".join(f'<li>{inline(source["context"])} {source_link(source)}</li>'
                         for source in unique_sources(lesson, bank))
    guide = f"../Practice/module{number:02}"
    notes = lesson.get("limitations", [])
    workbook = '<a download href="../Practice/banking/VS02RUN.jcl">Download the common run deck</a>' if number == 2 else ""
    return frame(title, f"""{intro}
<main>
<section>
  <nav class="section-nav" aria-label="On this page">{links}<a href="#labs">Three labs</a><a href="#practice">Practice</a></nav>
  <div class="callout info">
    <strong>Banking fixture and host setup</strong>
    <p>{inline(LAB_PREPARATION[bank['execution']])}</p>
    <a href="../Practice/banking/README.md">Banking data and run guide</a>
  </div>
</section>
<section id="objectives"><h2>What You Will <span class="highlight">Learn</span></h2>{bullets(lesson['objectives'])}</section>
{topics}
<section id="labs">
  <h2>Three Labs, <span class="highlight">Every Line Explained</span></h2>
  <div class="download-row"><a href="{guide}/README.md">Module practice guide</a>{workbook}</div>
  {labs}
</section>
<section id="practice">
  <h2>Practice <span class="highlight">Exercises</span></h2>
  <p>Predict the result and name the evidence you would check before opening each self-check.</p>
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
    <a href="../../DB2/Practice/bank-capstone/README.md">Banking evidence across tracks</a></p>
</section>
<section id="recap">
  <h2>What You Can Now <span class="highlight">Demonstrate</span></h2>
  {bullets(lesson['recap'])}{bullets(notes) if notes else ''}
</section>
<section id="references">
  <h2>Technical <span class="highlight">References</span></h2>
  <ul class="source-list">{references}</ul>
</section>
</main>
{navigation(number, lessons)}""", track_name="VSAM")


def write_guides(number, lesson, bank, exercises):
    directory = TRACK / "Practice" / f"module{number:02}"
    heading = f"# VSAM Module {number:02} · {lesson['title']}"
    lines = [
        heading, "", f"[Open the lesson](../../modules/{lesson['slug']}) for the source and line-by-line explanations.",
        "", "## Prepare and run", "", LAB_PREPARATION[bank["execution"]], "",
        "[Banking data and run guide](../banking/README.md)", "",
    ]
    for item in lesson.get("preparation", []) + lesson.get("run_steps", []):
        lines.append(f"- {item}")
    for job in bank["jobs"]:
        _, output = lab_paths(number, job)
        links = [f"[{spec.get('source_label') or spec.get('label') or path.name}](../../{path.as_posix()})"
                 for path, spec in lab_sources(number, job)]
        links.append(f"[Expected output]({output.name})")
        lines += ["", f"## {job['title']}", "", job["purpose"], "", " · ".join(links), "", job["expected"], ""]
        lines += [f"- {item}" for item in job["preparation"] + job["observations"]]
    lines += ["", "## Practice", "", "[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)",
              "", "## Banking connection", "", lesson["capstone_connection"], "", "## Technical references", ""]
    lines += [f'- {source["context"]} [{source["title"]}]({source["url"]})'
              for source in unique_sources(lesson, bank)]
    write(directory / "README.md", "\n".join(lines) + "\n")

    practice = [heading, "", "Attempt each exercise before reading its self-check.", ""]
    for index, task in enumerate(exercises, 1):
        practice += [f"## {index}. {task['title']}", "", task["task"], "",
                     "**Self-check**", "", task["self_check"], ""]
    write(directory / "practice-exercises.md", "\n".join(practice))
    worksheet = [
        heading, "", "| Field | Observed evidence |", "| --- | --- |",
        "| Source revision, lab ID and private run identifier | |",
        "| Cluster, input/output data sets and DD names | |",
        "| Record width, key length, offset and count | |",
        "| JES step outcome or COBOL file status and return code | |",
        "| Observed logical records and differences | |",
        "| Recovery decision and supporting evidence | |", "",
    ]
    write(directory / "run-evidence-template.md", "\n".join(worksheet))


def render_home(lessons):
    cards = []
    for number, (title, description) in enumerate(ROADMAP, 1):
        ready = number in lessons
        status = "Available" if ready else "Planned"
        css_class = "done" if ready else "planned"
        link = f'<a href="modules/{escape(lessons[number]["slug"])}">Open Module {number:02} →</a>' if ready else ""
        cards.append(f'<article class="roadmap-item {css_class}" id="vsam-module-{number:02}">'
                     f'<span class="module-num">VSAM Module {number:02} · {status}</span>'
                     f'<h3>{escape(title)}</h3><p>{escape(description)}</p>{link}</article>')
    intro = hero(f"VSAM · Modules 01–{max(lessons):02} available", ["VSAM", "KSDS"],
                 "Build and recover a keyed banking file, then practise KSDS interview scenarios based on the same project.")
    return frame("VSAM Track", f"""{intro}
<main>
<section>
  <h2>Start with <span class="highlight">Module 01</span></h2>
  <p>Each of the first four lessons includes three worked labs, source explanations, expected outputs and fourteen exercises with self-checks. Module 05 closes the track with the interview workshop.</p>
  <a class="btn" href="modules/{escape(lessons[1]['slug'])}">Start Module 01 →</a>
  <a class="btn secondary" href="modules/{escape(INTERVIEW_MODULE['slug'])}">Open the Interview Workshop →</a>
</section>
<section id="banking">
  <h2>The <span class="highlight">Shared Banking Data</span></h2>
  <p>Use the original three opening accounts and the proposed accounts from the held and clean batch runs.</p>
  <div class="download-row">
    <a href="Practice/banking/README.md">Banking data and run guide</a>
    <a href="../JCL/Practice/capstone-bridge.md">JCL banking guide</a>
    <a href="../DB2/index.html">Db2 track</a>
  </div>
</section>
<section id="roadmap">
  <h2>The VSAM <span class="highlight">Roadmap</span></h2>
  <div class="roadmap">{''.join(cards)}</div>
</section>
</main>""", home=True, track_name="VSAM")


def main():
    packs = {number: load_pack(number) for number in LESSON_NUMBERS}
    lessons = {number: pack[0] for number, pack in packs.items()}
    interview = authoring_packs(TRACK)
    lessons[INTERVIEW_NUMBER] = INTERVIEW_MODULE
    for number, (lesson, bank, exercises) in packs.items():
        write(TRACK / "modules" / lesson["slug"], render_lesson(number, lesson, bank, exercises, lessons))
        write_guides(number, lesson, bank, exercises)
    workshop = write_workshop(TRACK, interview, inline)
    workshop_title = f"VSAM Module {INTERVIEW_NUMBER:02} · Interview Workshop"
    write(TRACK / "modules" / INTERVIEW_MODULE["slug"],
          frame(workshop_title, workshop + "\n" + navigation(INTERVIEW_NUMBER, lessons),
                workshop=True, track_name="VSAM"))
    write(TRACK / "index.html", render_home(lessons))
    print(f"Built {len(packs)} VSAM lessons and the interview workshop with the roadmap and practice guides.")


if __name__ == "__main__":
    main()
