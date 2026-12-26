"""Read role packs and render the interview workshop and study bank."""
from collections import Counter
from html import escape
import json
from urllib.parse import urlsplit


ROLES = {'developer':('Developer','DEV'), 'maintenance':('Maintenance','MNT'),
         'production-support':('Production Support','SUP')}
BANDS = {'2-4':'2–4 years', '5-8':'5–8 years', '9-12':'9–12 years'}
EVIDENCE = {'reported-topic':'Reported topic', 'workshop':'Workshop scenario'}
SLUG = 'module-18-interviews.html'
BANK = 'interview-question-bank.md'
PROVENANCE = ('The workshop draws on public accounts of mainframe interviews in India. Reported topic means a candidate account mentions the underlying question or topic. '
              'The scenario wording, detailed answers and follow-ups are written for this workshop. '
              'The suggested experience bands are practice levels. Public candidate accounts are self-reported, '
              'and many omit the exact wording, job level or follow-up questions.')
PRACTICE = ('Answer before opening the solution. State the prerequisite, name the JCL or system evidence '
            'you would check, then explain how you would verify the outcome. For senior scenarios, identify who '
            'owns the decision and what would make you stop a change or restart.')


def load_workshop(track, module=18):
    packs = []
    for role, (title, prefix) in ROLES.items():
        path = track/'content'/f'module{module:02}'/f'{role}.json'
        pack = json.loads(path.read_text(encoding='utf-8'))
        assert (pack['role'],pack['title']) == (role,title), path
        questions = pack['questions']
        assert Counter(question['band'] for question in questions) == dict.fromkeys(BANDS,4), path
        assert {question['id'] for question in questions} == {f'{prefix}-{n:02}' for n in range(1,13)}, path
        sources = {source['id']:source for source in pack['sources']}
        assert len(sources) == len(pack['sources']), ('Duplicate sources', path)
        for source in sources.values():
            url = urlsplit(source['url'])
            assert url.scheme in ('http','https') and url.hostname, source
            assert source['kind'] in ('reported','technical') and source['title'] and source['context'], source
        for question in questions:
            assert question['evidence'] in EVIDENCE and question['scenario'] and question['title'], question['id']
            assert sum(len(paragraph.split()) for paragraph in question['answer']) >= 110, question['id']
            assert len(question['followups']) >= 2, question['id']
            assert all(item['prompt'] and item['answer'] for item in question['followups']), question['id']
            kinds = {sources[ident]['kind'] for ident in question['source_ids']}
            assert 'technical' in kinds, question['id']
            if question['evidence'] == 'reported-topic':
                assert 'reported' in kinds, question['id']
            if 'snippet' in question:
                assert question['snippet']['label'] and question['snippet']['text'], question['id']
        packs.append(pack)
    scenarios = [question['scenario'].strip() for pack in packs for question in pack['questions']]
    assert len(set(scenarios)) == len(scenarios), 'Duplicate scenarios in role packs'
    return packs


def counts(packs):
    questions = [question for pack in packs for question in pack['questions']]
    return (len(questions), sum(len(question['followups']) for question in questions),
            sum(question['evidence']=='reported-topic' for question in questions))


def used_sources(packs):
    index = {}
    for pack in packs:
        used = {ident for question in pack['questions'] for ident in question['source_ids']}
        for source in pack['sources']:
            if source['id'] in used:
                index.setdefault(source['url'],source)
    return list(index.values())


def source_links(sources):
    return ' · '.join(f'<a href="{escape(item["url"])}">{escape(item["title"])}</a>' for item in sources)


def question_html(role, question, sources, inline):
    ident = question['id']
    selected = [sources[key] for key in question['source_ids']]
    reported = [item for item in selected if item['kind']=='reported']
    technical = [item for item in selected if item['kind']=='technical']
    evidence = question['evidence']
    badge_class = ' class="reported"' if evidence=='reported-topic' else ''
    label = EVIDENCE[evidence]
    doc = [f'<article id="{ident}" class="question" data-role="{role}" data-band="{question["band"]}" data-evidence="{evidence}">',
           f'<div class="q-meta"><span>{ident}</span><span{badge_class}>{label}</span></div>',
           f'<h4 class="question-title">{escape(question["title"])}</h4>',
           f'<p class="question-prompt">{inline(question["scenario"])}</p>']
    if reported:
        if basis := question.get('reported_basis'):
            doc.append('<p class="q-source"><strong>Reported topic</strong> '+inline(basis)+'</p>')
        doc.append('<p class="q-source">Related candidate accounts. '+source_links(reported)+'</p>')
    doc.append('<details class="workshop-answer"><summary>Read the detailed answer</summary><div class="answer-body">')
    doc.extend('<p>'+inline(paragraph)+'</p>' for paragraph in question['answer'])
    if snippet := question.get('snippet'):
        doc.extend((f'<h5>{escape(snippet["label"])}</h5>',
                    f'<pre class="question-code"><code>{escape(snippet["text"])}</code></pre>'))
    doc.append('<h5>Follow-up questions</h5><dl class="workshop-followups">')
    for item in question['followups']:
        doc.append(f'<dt>{inline(item["prompt"])}</dt><dd>{inline(item["answer"])}</dd>')
    doc.extend(('</dl>','<p class="q-source">Technical references. '+source_links(technical)+'</p>',
                '</div></details></article>'))
    return '\n'.join(doc)


def options(items):
    return ''.join(f'<option value="{escape(key)}">{escape(value)}</option>' for key,value in items.items())


def render_workshop(packs, inline, *, track_name='JCL', provenance=PROVENANCE, practice=PRACTICE,
                    search_hint='Try GDG, DISP or restart', capstone_slug='module-17-bank.html',
                    practice_rounds='', module=18):
    question_count, followup_count, reported = counts(packs)
    jumps = ''.join(f'<a href="#{role}">{title}</a>' for role,(title,_) in ROLES.items())
    if practice_rounds:
        jumps += '<a href="#mock-interviews">Mock interviews</a>'
    title = escape(track_name)
    doc = [f'<header class="hero"><div class="badge">{title} Module {module:02} · Interview Workshop</div>'
           f'<h1 class="main-title">{title} Interview<br>Workshop</h1>'
           '<p class="subtitle">Developer, maintenance and production support scenarios for 2–12 years of experience</p></header>',
           '<main class="workshop jcl-workshop"><section id="question-bank">',
           f'<h2>Question <span class="highlight">Bank</span></h2><p>{question_count} scenarios with detailed answers and {followup_count} answered follow-ups. {reported} scenarios draw on topics named in public candidate accounts.</p>',
           f'<p>{inline(provenance)}</p><p>{inline(practice)}</p>',
           '<nav class="workshop-nav" aria-label="Workshop roles">'+jumps+'<a href="#workshop-sources">Sources</a></nav>',
           f'<p><a download href="../Practice/module{module:02}/{BANK}">Download the full question bank</a></p>',
           '<div class="workshop-toolbar" id="workshop-tools" hidden><div class="filter-grid">',
           '<label>Role<select id="role-filter">'+options({'all':'All roles',**{r:t for r,(t,_) in ROLES.items()}})+'</select></label>',
           '<label>Experience<select id="band-filter">'+options({'all':'All bands',**BANDS})+'</select></label>',
           '<label>Evidence<select id="evidence-filter">'+options({'all':'All scenarios',**EVIDENCE})+'</select></label>',
           f'<label class="search-label">Search the questions and answers<input type="search" id="question-search" placeholder="{escape(search_hint)}"></label>',
           '</div><div class="toolbar-actions"><button type="button" id="show-answers">Open visible answers</button>'
           '<button type="button" id="hide-answers">Close visible answers</button>'
           '<button type="button" id="reset-filters">Clear filters</button></div></div>',
           f'<p id="result-count" class="result-count" aria-live="polite">Showing {question_count} of {question_count} scenarios</p>',
           '<p class="empty-state" id="empty-results" hidden>No scenarios match. Clear the search or broaden a filter.</p></section>']
    for pack in packs:
        role = pack['role']
        sources = {source['id']:source for source in pack['sources']}
        doc.append(f'<section id="{role}" class="workshop-role"><h2>{pack["title"]}</h2>')
        for band, label in BANDS.items():
            doc.append(f'<div class="workshop-band"><h3>{label}</h3>')
            doc.extend(question_html(role,question,sources,inline) for question in pack['questions'] if question['band']==band)
            doc.append('</div>')
        doc.append('</section>')
    if practice_rounds:
        doc.append(practice_rounds)
    doc.append('<section id="workshop-sources"><h2>Sources</h2>')
    sources = used_sources(packs)
    for kind, heading in (('reported','Public candidate accounts'),('technical','Technical references')):
        doc.append(f'<h3>{heading}</h3><ul class="source-index">')
        for source in sources:
            if source['kind']==kind:
                doc.append(f'<li>{inline(source["context"])} {source_links([source])}</li>')
        doc.append('</ul>')
    doc.append(f'<p><a href="../index.html#roadmap">Review the {title} lessons</a> · '
               f'<a href="{escape(capstone_slug)}">Revisit the banking capstone</a></p></section></main>')
    return '\n'.join(doc)


def write_study_bank(track, packs, *, track_name='JCL', provenance=PROVENANCE, practice=PRACTICE,
                     practice_rounds=(), module=18, slug=SLUG):
    question_count, followup_count, _ = counts(packs)
    lines = [f'# {track_name} Module {module:02} · Interview Workshop','',
             f'{question_count} scenarios and {followup_count} answered follow-ups across three roles and 2–12 years.','',
             provenance,'',practice,'',f'[Open the interactive workshop](../../modules/{slug}).','']
    for pack in packs:
        sources = {source['id']:source for source in pack['sources']}
        lines.extend(['## '+pack['title'],''])
        for band,label in BANDS.items():
            lines.extend(['### '+label,''])
            for question in pack['questions']:
                if question['band'] != band:
                    continue
                lines.extend([f'#### {question["id"]} · {question["title"]}','',EVIDENCE[question['evidence']],'',
                              question['scenario'],''])
                if basis := question.get('reported_basis'):
                    lines.extend([basis,''])
                lines.extend(['**Detailed answer**',''])
                for paragraph in question['answer']:
                    lines.extend([paragraph,''])
                if snippet := question.get('snippet'):
                    lines.extend([snippet['label'],'','```text',snippet['text'],'```',''])
                lines.extend(['**Follow-up questions**',''])
                for item in question['followups']:
                    lines.extend([f'- **{item["prompt"]}** {item["answer"]}'])
                lines.append('')
                for kind, label_source in (('reported','Related candidate accounts'),('technical','Technical references')):
                    links = [f'[{sources[key]["title"]}]({sources[key]["url"]})' for key in question['source_ids']
                             if sources[key]['kind']==kind]
                    if links:
                        lines.extend([f'{label_source}. '+ ' · '.join(links),''])
    lines.extend(practice_rounds)
    lines.extend(['## Source register',''])
    for kind,heading in (('reported','Public candidate accounts'),('technical','Technical references')):
        lines.extend(['### '+heading,''])
        for source in used_sources(packs):
            if source['kind']==kind:
                lines.append(f'- {source["context"]} [{source["title"]}]({source["url"]})')
        lines.append('')
    folder = track/'Practice'/f'module{module:02}'
    folder.mkdir(parents=True,exist_ok=True)
    (folder/BANK).write_text('\n'.join(lines),encoding='utf-8')
