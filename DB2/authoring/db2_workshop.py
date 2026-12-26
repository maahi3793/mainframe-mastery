"""Render and check Db2 Module 18 using the course's interview workshop components."""
from html import escape

from interview_workshop import BANK, BANDS, ROLES, SLUG, counts, load_workshop, render_workshop, write_study_bank


MODULE = {"title": "Db2 Interview Workshop", "slug": SLUG}
PROVENANCE = (
    "Reported topic cards cite public candidate accounts from interviews in India. "
    "Each card identifies the topic the candidate reported. The scenarios, answers and follow-ups "
    "are written for this workshop, and the roles and experience bands indicate practice difficulty."
)
PRACTICE = (
    "Give your answer before opening the solution. State the first action you would take, "
    "the Db2 or batch evidence you would collect, and what would let you continue. "
    "For a senior scenario, explain who owns the decision and how you would prove the outcome."
)
ROUND_GUIDANCE = (
    "Use one row as a mock interview. Give each initial answer aloud, take a follow-up, "
    "then compare your reasoning with the worked answer."
)
ANSWER_GUIDANCE = (
    "Score each answer on four points. Identify the symptom and its context, cite the evidence that changes your decision, "
    "choose an action with a clear stopping condition, and name the checks that verify the final state."
)


def authoring_packs(track):
    sources = track / "content" / "module18"
    if not any((sources / f"{role}.json").is_file() for role in ROLES):
        return []
    packs = load_workshop(track)
    question_count, followups, _ = counts(packs)
    assert (question_count, followups) == (36, 72)
    for pack in packs:
        reported = [q for q in pack["questions"] if q["evidence"] == "reported-topic"]
        assert reported and all(q.get("reported_basis", "").strip() for q in reported), pack["role"]
        assert all(len(q["followups"]) == 2 for q in pack["questions"]), pack["role"]
    return packs


def interview_rounds(packs):
    return [
        (pack["title"], label, [question["id"] for question in pack["questions"] if question["band"] == band])
        for pack in packs for band, label in BANDS.items()
    ]


def render_rounds(rounds):
    rows = []
    for role, band, ids in rounds:
        links = " · ".join(f'<a href="#{escape(ident)}">{escape(ident)}</a>' for ident in ids)
        rows.append(f'<tr><th scope="row">{escape(role)}</th><td>{escape(band)}</td><td>{links}</td></tr>')
    return f"""<section id="mock-interviews">
<h2>Mock interviews</h2>
<p>{escape(ROUND_GUIDANCE)}</p>
<div class="table-wrap"><table class="tbl">
<thead><tr><th scope="col">Role</th><th scope="col">Experience</th><th scope="col">Scenarios</th></tr></thead>
<tbody>{''.join(rows)}</tbody></table></div>
<p>{escape(ANSWER_GUIDANCE)}</p>
<p>Review the held and clean run evidence before the banking scenarios. <a href="../Practice/bank-capstone/README.md">Banking capstone evidence guide</a></p>
</section>"""


def write_workshop(track, packs, inline):
    rounds = interview_rounds(packs)
    offline = [
        "## Mock interviews", "", ROUND_GUIDANCE, "",
        "| Role | Experience | Scenarios |", "| --- | --- | --- |",
        *(f"| {role} | {band} | {', '.join(ids)} |" for role, band, ids in rounds),
        "", ANSWER_GUIDANCE, "", "[Banking capstone evidence guide](../bank-capstone/README.md)", "",
    ]
    write_study_bank(track, packs, track_name="Db2", provenance=PROVENANCE, practice=PRACTICE,
                     practice_rounds=offline)
    return render_workshop(packs, inline, track_name="Db2", provenance=PROVENANCE, practice=PRACTICE,
                           search_hint="Try SQLCODE, package, or restart",
                           capstone_slug="module-17-post-recover.html", practice_rounds=render_rounds(rounds))


def verify_workshop(track, packs, page, html):
    offline = (track / "Practice" / "module18" / BANK).read_text(encoding="utf-8")
    expected = {q["id"]: (pack["role"], q["band"], q["evidence"])
                for pack in packs for q in pack["questions"]}
    assert page.interviews == expected and page.interview_answers == len(expected)
    assert html.count("<dt>") == html.count("<dd>") == counts(packs)[1]
    assert "mock-interviews" in page.ids and "workshop-sources" in page.ids
    for pack in packs:
        sources = {source["id"]: source for source in pack["sources"]}
        for q in pack["questions"]:
            assert f'#### {q["id"]} · ' in offline and q["scenario"] in offline, q["id"]
            assert all(paragraph in offline for paragraph in q["answer"]), q["id"]
            assert all(followup["answer"] in offline for followup in q["followups"]), q["id"]
            assert all(sources[ident]["url"] in offline for ident in q["source_ids"]), q["id"]
            if basis := q.get("reported_basis"):
                assert basis in offline and q["evidence"] == "reported-topic", q["id"]
    for role, band, ids in interview_rounds(packs):
        assert f"| {role} | {band} | {', '.join(ids)} |" in offline
