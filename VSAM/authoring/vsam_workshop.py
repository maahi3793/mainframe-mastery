"""Load, render and verify the KSDS interview workshop."""
from html import escape

from interview_workshop import BANK, BANDS, counts, load_workshop, render_workshop, write_study_bank


NUMBER = 5
MODULE = {"title": "VSAM Interview Workshop", "slug": "module-05-interviews.html"}
PROVENANCE = (
    "Reported topic cards link to public candidate accounts and describe the question or subject the candidate listed. "
    "These are self-reports. Where a report names VSAM and another topic separately, the card says so. "
    "The banking cases, answers and follow-ups are workshop adaptations, and the experience bands set the practice difficulty."
)
PRACTICE = (
    "Answer aloud before opening the worked solution. Identify the exact file operation, the cluster or PATH, "
    "the evidence you need and the next action. For a senior scenario, name who owns the decision "
    "and what would make you stop a release, rerun or cutover."
)
ROUND_GUIDANCE = (
    "Choose the row for your role and experience band. Answer the four scenarios and take one follow-up on each. "
    "Use your own examples when you have them, then compare your reasoning with the worked answers."
)
ANSWER_GUIDANCE = (
    "Score one point each for naming the operation and its context, showing the evidence that drives your decision, "
    "choosing a safe next action with a stopping condition, and verifying the final state."
)
BANKING_GUIDE = "../Practice/banking/README.md"


def authoring_packs(track):
    packs = load_workshop(track, NUMBER)
    assert counts(packs)[:2] == (36, 72)
    for pack in packs:
        sources = {source["id"]: source for source in pack["sources"]}
        reported = 0
        for question in pack["questions"]:
            is_reported = question["evidence"] == "reported-topic"
            has_source = any(sources[ident]["kind"] == "reported" for ident in question["source_ids"])
            assert is_reported == has_source == bool(question.get("reported_basis", "").strip()), question["id"]
            assert len(question["followups"]) == 2, question["id"]
            reported += is_reported
        assert reported, pack["role"]
    return packs


def rounds(packs):
    return [
        (pack["title"], label, [question["id"] for question in pack["questions"] if question["band"] == band])
        for pack in packs for band, label in BANDS.items()
    ]


def render_rounds(entries):
    rows = []
    for role, band, ids in entries:
        links = " · ".join(f'<a href="#{ident}">{ident}</a>' for ident in ids)
        rows.append(f'<tr><th scope="row">{escape(role)}</th><td>{escape(band)}</td><td>{links}</td></tr>')
    return f"""<section id="mock-interviews">
<h2>Mock interviews</h2>
<p>{escape(ROUND_GUIDANCE)}</p>
<div class="table-wrap"><table class="tbl">
<thead><tr><th scope="col">Role</th><th scope="col">Experience</th><th scope="col">Scenarios</th></tr></thead>
<tbody>{''.join(rows)}</tbody></table></div>
<p>{escape(ANSWER_GUIDANCE)}</p>
<p><a href="{BANKING_GUIDE}">Banking data and run guide</a> ·
<a href="module-03-batch-recovery.html">KSDS recovery evidence</a> ·
<a href="module-04-refresher.html">Alternate-key and EXAMINE labs</a></p>
</section>"""


def write_workshop(track, packs, inline):
    entries = rounds(packs)
    offline = [
        "## Mock interviews", "", ROUND_GUIDANCE, "",
        "| Role | Experience | Scenarios |", "| --- | --- | --- |",
        *(f"| {role} | {band} | {', '.join(ids)} |" for role, band, ids in entries),
        "", ANSWER_GUIDANCE, "",
        "[Banking data and run guide](../banking/README.md) · "
        "[KSDS recovery evidence](../../modules/module-03-batch-recovery.html) · "
        "[Alternate-key and EXAMINE labs](../../modules/module-04-refresher.html)", "",
    ]
    write_study_bank(track, packs, track_name="VSAM", provenance=PROVENANCE, practice=PRACTICE,
                     module=NUMBER, slug=MODULE["slug"], practice_rounds=offline)
    return render_workshop(packs, inline, track_name="VSAM", provenance=PROVENANCE, practice=PRACTICE,
                           search_hint="Try status 23, PATH or restart", capstone_slug="module-03-batch-recovery.html",
                           module=NUMBER, practice_rounds=render_rounds(entries))


def verify_workshop(track, packs, page, html):
    offline = (track / "Practice" / f"module{NUMBER:02}" / BANK).read_text(encoding="utf-8")
    expected = {q["id"]: (pack["role"], q["band"], q["evidence"])
                for pack in packs for q in pack["questions"]}
    assert page.interviews == expected and page.interview_answers == len(expected)
    assert html.count("<dt>") == html.count("<dd>") == counts(packs)[1]
    assert {"mock-interviews", "workshop-sources", "evidence-filter", "question-search"} <= page.ids
    assert f"VSAM Module {NUMBER:02} · Interview Workshop" in html
    assert f"../Practice/module{NUMBER:02}/{BANK}" in page.refs
    assert f"../../modules/{MODULE['slug']}" in offline
    for pack in packs:
        sources = {source["id"]: source for source in pack["sources"]}
        for question in pack["questions"]:
            ident = question["id"]
            assert f'#### {ident} · ' in offline and question["scenario"] in offline, ident
            assert all(paragraph in offline for paragraph in question["answer"]), ident
            assert all(followup["answer"] in offline for followup in question["followups"]), ident
            for source_id in question["source_ids"]:
                assert sources[source_id]["url"] in offline and sources[source_id]["url"] in page.refs, ident
            if basis := question.get("reported_basis"):
                assert basis in offline and question["evidence"] == "reported-topic", ident
    for role, band, ids in rounds(packs):
        assert f"| {role} | {band} | {', '.join(ids)} |" in offline, (role, band)
