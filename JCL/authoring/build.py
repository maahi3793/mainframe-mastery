"""Render reviewed JCL content packs with one shared teaching-page template."""
from pathlib import Path
import argparse,html,json,re
from source_checks import validate_module,read_job
from interview_workshop import counts,load_workshop,render_workshop,write_study_bank

TRACK=Path(__file__).resolve().parents[1]
ROOT=TRACK.parent
CATALOG=json.loads((TRACK/'authoring/catalog.json').read_text(encoding='utf-8'))
ENTRIES={x['number']:x for x in CATALOG['modules']}
escape=lambda value:html.escape(str(value),quote=True)


def inline(value):
    value=escape(value)
    value=re.sub(r'`([^`]+)`',r'<code class="inline">\1</code>',value)
    return re.sub(r'\*\*([^*]+)\*\*',r'<strong>\1</strong>',value)


def available_modules(selected=()):
    return [n for n,entry in ENTRIES.items() if n in selected or (TRACK/'modules'/entry['slug']).is_file()]


def navigation(number,published,home=False):
    base='modules/' if home else ''
    course='../index.html#roadmap' if home else '../../index.html#roadmap'
    home_url='index.html' if home else '../index.html'
    near=published if home and len(published)<=5 else [n for n in published if number is not None and abs(n-number)<=1]
    links=[f'<a href="{home_url}">JCL Home</a>']
    links.extend(f'<a href="{base}{escape(ENTRIES[n]["slug"])}">M{n:02}</a>' for n in near)
    links.extend([f'<a href="{home_url}#roadmap">All JCL Modules</a>',f'<a href="{course}">COBOL Course</a>'])
    return f'<nav class="top-nav" aria-label="Course"><div class="nav-inner"><a href="{home_url}" class="logo">⚡ Mainframe Mastery · JCL</a><div class="nav-links">'+''.join(links)+'</div></div><div class="progress-bar"><div class="progress-fill" id="progress"></div></div></nav>'


def module_navigation(number,published):
    previous=number-1
    next_number=number+1
    if previous in published:
        left=f'<a href="{escape(ENTRIES[previous]["slug"])}"><span class="nav-label">← Previous</span><span class="nav-title">Module {previous:02}: {escape(ENTRIES[previous]["title"])}</span></a>'
    else:
        left='<a href="../index.html"><span class="nav-label">← Track home</span><span class="nav-title">JCL Roadmap</span></a>'
    if next_number in ENTRIES:
        title=f'Module {next_number:02}: {escape(ENTRIES[next_number]["title"])}'
        if next_number in published:
            right=f'<a class="next" href="{escape(ENTRIES[next_number]["slug"])}"><span class="nav-label">Next lesson →</span><span class="nav-title">{title}</span></a>'
        else:
            right=f'<div class="next-planned"><span class="nav-label">Next lesson · Planned</span><span class="nav-title">{title}</span></div>'
    else:
        right=''
    return '<div class="module-nav">'+left+right+'</div>'


def head(title,home=False):
    shared='../css/styles.css' if home else '../../css/styles.css'
    local='css/jcl.css' if home else '../css/jcl.css'
    return f'<!DOCTYPE html><html lang="en"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0"><title>{escape(title)} · Mainframe Mastery</title><link href="https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@400;700&amp;family=Space+Grotesk:wght@400;500;700&amp;display=swap" rel="stylesheet"><link rel="stylesheet" href="{shared}"><link rel="stylesheet" href="{local}"></head><body class="jcl-track"><div class="bg-glow"></div>'


def block_html(block):
    kind=block['type']
    if kind=='p':return '<p>'+inline(block['text'])+'</p>'
    if kind=='list':
        tag='ol' if block.get('ordered') else 'ul'
        return f'<{tag}>'+''.join('<li>'+inline(x)+'</li>' for x in block['items'])+f'</{tag}>'
    if kind=='table':
        headers=''.join('<th>'+inline(x)+'</th>' for x in block['headers'])
        rows=''.join('<tr>'+''.join('<td>'+inline(x)+'</td>' for x in row)+'</tr>' for row in block['rows'])
        return '<div class="table-wrap"><table class="tbl"><thead><tr>'+headers+'</tr></thead><tbody>'+rows+'</tbody></table></div>'
    if kind=='code':
        return '<div class="code-block"><div class="code-header"><span class="code-title">'+escape(block['title'])+'</span></div><pre>'+escape(block['text'])+'</pre></div>'
    if kind=='callout':
        level=block.get('level','info')
        assert level in ('info','warn')
        return f'<div class="callout {level}"><strong>'+escape(block['title'])+':</strong> '+inline(block['text'])+'</div>'
    if kind=='flow':
        # Use the existing responsive stage grid for an arbitrary number of nodes.
        return '<div class="stage-flow">'+''.join('<div class="stage-card"><h4>'+escape(n['title'])+'</h4><p>'+inline(n['text'])+'</p></div>' for n in block['nodes'])+'</div>'
    raise ValueError('Unsupported block: '+kind)


def source_link(source):
    return '<a href="'+escape(source['url'])+'">'+escape(source['title'])+'</a>'


def render_jobs(number,bank,parsed):
    result=[]
    for index,(job,data) in enumerate(zip(bank['jobs'],parsed),1):
        source='\n'.join('<span class="cm">'+escape(row['text'])+'</span>' if row['kind']=='JCL comment' else escape(row['text']) for row in data['records'])+'\n'
        rows=''.join('<tr><td>'+str(x['line'])+'</td><td class="source-line">'+escape(data['lines'][x['line']-1])+'</td><td>'+inline(x['text'])+'</td></tr>' for x in job['explanations'])
        label='Cumulative job' if index==3 else f'Topic job {index}'
        output=''
        if job.get('output_file'):
            expected=(TRACK/f'Practice/module{number:02}'/job['output_file']).read_text(encoding='ascii')
            empty='<p><strong>Expected copied stream: zero records.</strong> System or utility diagnostics can still be present.</p>' if not expected else ''
            output='<p class="expected-label">Expected application text · not a captured target run</p>'+empty+'<div class="code-block"><div class="code-header"><span class="code-title">'+escape(job['output_file'])+'</span></div><pre data-expected="'+escape(job['output_file'])+'">'+escape(expected)+'</pre></div><p><a download href="../Practice/module'+f'{number:02}/'+escape(job['output_file'])+'">Download expected text</a>. Use the job-specific guide to distinguish logical records, record padding and spool presentation.</p>'
        for stream in job.get('additional_outputs', []):
            filename=stream['file']
            expected=(TRACK/f'Practice/module{number:02}'/filename).read_text(encoding='ascii')
            label=escape(stream['step']+' '+stream['ddname'])
            output+=f'<details><summary>Expected {label}</summary><p>{inline(stream["detail"])}</p>'
            output+='<p>Expected stream contains zero records.</p>' if not expected else ''
            output+=f'<div class="code-block"><div class="code-header"><span class="code-title">{escape(filename)}</span></div><pre data-expected="{escape(filename)}">{escape(expected)}</pre></div>'
            output+=f'<p><a download href="../Practice/module{number:02}/{escape(filename)}">Download expected {label}</a></p></details>'
        details=''
        for key,title in [('preparation','Before a target run'),('observations','What to inspect')]:
            if job.get(key):details+='<h4>'+title+'</h4><ul>'+''.join('<li>'+inline(x)+'</li>' for x in job[key])+'</ul>'
        result.append(f'<article class="job-section" id="{escape(job["id"])}"><span class="section-tag">// {label.upper()}</span><h3>{escape(job["title"])}</h3><p class="job-goal">{inline(job["purpose"])}</p><div class="download-row"><a download href="../jobs/module{number:02}/{escape(job["filename"])}">Download {escape(job["filename"])}</a></div><div class="code-block"><div class="code-header"><span class="code-title">{escape(job["filename"])} · FULL SOURCE</span></div><pre data-source="{escape(job["filename"])}">{source}</pre></div><h4>Line-by-line explanation</h4><div class="table-wrap"><table class="tbl line-table" data-explains="{escape(job["filename"])}"><thead><tr><th>Line</th><th>Physical source record</th><th>Meaning</th></tr></thead><tbody>{rows}</tbody></table></div><h4>Expected behavior</h4><p>{inline(job["expected"])}</p>{output}{details}</article>')
    return ''.join(result)


def render_lesson(number,lesson,bank,exercises,parsed,published):
    sources={s['id']:s for s in lesson['sources']}
    titles=lesson.get('hero_title',[lesson['title']])
    doc=head(f'JCL Module {number:02} — {lesson["title"]}')+navigation(number,published)
    doc+=f'<header class="hero"><div class="badge">JCL Module {number:02} · Lesson {number} of 17</div><h1 class="main-title">'+ '<br>'.join(escape(t) for t in titles)+'</h1><p class="subtitle">'+inline(lesson['subtitle'])+'</p></header><main>'
    nav=lesson['sections'][::max(1,len(lesson['sections'])//5)][:6]
    clean_title=lambda title:re.sub(r'^\d+\.\s*','',title)
    doc+='<section><div class="section-nav">'+''.join('<a href="#'+escape(s['id'])+'">'+escape(clean_title(s['title']))+'</a>' for s in nav)+'<a href="#jobs">Three jobs</a><a href="#practice">Practice</a></div><div class="callout info"><strong>Source and execution:</strong> these training templates must be adapted to your site. Supplied output is expected content, not a captured z/OS run. Interview questions remain reserved for Module 18.</div></section>'
    doc+='<section id="objectives"><span class="section-tag">// LEARNING GOALS</span><h2>What You Will <span class="highlight">Learn</span></h2><ul>'+''.join('<li>'+inline(x)+'</li>' for x in lesson['objectives'])+'</ul></section>'
    for index,section in enumerate(lesson['sections'],1):
        title=clean_title(section['title'])
        doc+='<section id="'+escape(section['id'])+'"><span class="section-tag">// '+str(index)+'. '+escape(title).upper()+'</span><h2>'+escape(title)+'</h2>'
        doc+=''.join(block_html(b) for b in section['blocks'])
        refs=section.get('source_ids',[])
        if refs:doc+='<p class="source-note">Technical reading: '+'; '.join(source_link(sources[s]) for s in refs)+'.</p>'
        doc+='</section>'
    doc+='<section id="jobs"><span class="section-tag">// TWO TOPIC JOBS + ONE CUMULATIVE JOB</span><h2>Three Jobs, <span class="highlight">Every Line Explained</span></h2><p>Read the complete source, predict the result, then trace each record in the explanation table. Download the original source rather than copying table line numbers.</p><p>Use the <a href="../Practice/module'+f'{number:02}/README.md">practice guide</a> for site assumptions, member names, preparation, submission and the output to inspect.</p>'
    for resource in lesson.get('resources', []):
        doc+=f'<p>{inline(resource["detail"])} <a download href="../Practice/module{number:02}/{escape(resource["file"])}">{escape(resource["label"])}</a></p>'
    doc+=render_jobs(number,bank,parsed)+'</section><section id="practice"><span class="section-tag">// APPLY AND VERIFY</span><h2>Practice <span class="highlight">Exercises</span></h2><p>Try each task before opening its self-check. Preserve the original source and use your training copies. Damaged examples can be diagnosed on paper without submission.</p>'
    for index,task in enumerate(exercises,1):
        doc+=f'<article class="practice-item" id="{escape(task["id"])}"><h3>{index}. {escape(task["title"])}</h3><p>{inline(task["task"])}</p><details><summary>Check your work</summary><div class="solution"><p>{inline(task["self_check"])}</p></div></details></article>'
    doc+='<div class="download-row"><a download href="../Practice/module'+f'{number:02}/practice-exercises.md">Exercises and self-checks</a><a download href="../Practice/module'+f'{number:02}/run-evidence-template.md">Run evidence worksheet</a></div></section>'
    bridge_label='Module 17 banking guide' if 17 in published else 'Module 17 connection plan'
    doc+='<section id="capstone-connection"><span class="section-tag">// THE SAME BANKING APPLICATION</span><h2>Connect the <span class="highlight">Capstones</span></h2><p>'+inline(lesson['capstone_connection'])+'</p><p><a href="../Practice/capstone-bridge.md">'+bridge_label+'</a> · <a href="../../modules/module-15-integration.html#capstone">COBOL banking capstone</a></p></section>'
    doc+='<section id="recap"><span class="section-tag">// LEARNING CHECK</span><h2>What You Can Now <span class="highlight">Demonstrate</span></h2><ul>'+''.join('<li>'+inline(x)+'</li>' for x in lesson['recap'])+'</ul>'
    if lesson.get('limitations'):doc+='<h3>Boundaries to remember</h3><ul>'+''.join('<li>'+inline(x)+'</li>' for x in lesson['limitations'])+'</ul>'
    doc+='</section><section id="references"><span class="section-tag">// TECHNICAL READING</span><h2>Source <span class="highlight">References</span></h2><p class="small-note">References support technical behavior; they do not establish that a target execution occurred.</p><ul class="source-list">'
    unique={s['url']:s for s in lesson['sources']+bank.get('sources',[])}
    doc+=''.join('<li>'+source_link(s)+' — '+inline(s['context'])+'</li>' for s in unique.values())+'</ul><div class="download-row"><a href="../Practice/module'+f'{number:02}/README.md">Full practice guide</a><a download href="../Practice/module'+f'{number:02}/jobs.json">Line explanation data</a></div></section></main>'
    doc+=module_navigation(number,published)+f'<footer><p>Mainframe Mastery · JCL Module {number:02} · {escape(lesson["title"])}</p></footer><script src="../../js/main.js"></script></body></html>'
    (TRACK/'modules'/lesson['slug']).write_text(doc,encoding='utf-8')


def write_guides(number,lesson,bank,exercises,parsed):
    practice=TRACK/f'Practice/module{number:02}'
    lines=[f'# JCL Module {number:02}: {lesson["title"]}','','Open the [lesson](../../modules/'+lesson['slug']+'). This module has two topic jobs and one cumulative job, full source explanations and fourteen practice exercises. Interview questions remain in Module 18.','','## Jobs and expected behavior','','| Job | Download | Suggested member | Source records | Expected behavior |','| --- | --- | --- | ---: | --- |']
    for job,data in zip(bank['jobs'],parsed):
        member=job.get('member',job['id'])
        lines.append('| '+data['job']['name']+' | ['+job['filename']+f'](../../jobs/module{number:02}/'+job['filename']+') | `'+member+'` | '+str(len(data['lines']))+' | '+job['expected'].replace('|','\\|')+' |')
    lines.extend(['','Expected text is supplied for comparison; it is not captured JES output. No target execution, job ID or utility log is fabricated. Compare the job-specific record contract and allow for documented fixed-record padding and spool presentation. Keep actual system diagnostics separate from application text.','','## Prepare your practice copies',''])
    base=['Use your installation’s approved training job card and library. ACCT and other marked values are literal placeholders; replace them according to site rules.','Transfer ASCII source using the appropriate target text conversion and record handling. Keep columns, straight quotes and source boundaries intact.','Use the short member names in the table. A downloaded filename and the job name inside it are different identities.','Preserve the original examples. Make the intended changes in separate training copies.']
    for index,text in enumerate(base+lesson.get('preparation',[]),1):lines.append(f'{index}. {text}')
    if lesson.get('resources'):
        lines.extend(['','## Capstone files',''])
        lines.extend(f'- {resource["detail"]} [{resource["label"]}]({resource["file"]})'
                     for resource in lesson['resources'])
    lines.extend(['','## Submit and inspect',''])
    steps=lesson.get('run_steps',[])
    for index,text in enumerate(steps,1):lines.append(f'{index}. {text}')
    if not steps:lines.append('Submit one reviewed training member through your approved ISPF/TSO route, retain its actual JES identity, and inspect the processed JCL, step results and relevant program output.')
    for job in bank['jobs']:
        lines.extend(['',f'### {job["id"]}: {job["title"]}','',job['purpose'],'',job['expected'],''])
        if job.get('output_file'):lines.append('[Expected text]('+job['output_file']+').')
        if job.get('additional_outputs'):lines.append('')
        for stream in job.get('additional_outputs', []):
            lines.append(f'- {stream["detail"]} [Expected {stream["step"]} {stream["ddname"]}]({stream["file"]})')
        for key,title in [('preparation','Before running'),('observations','Inspect')]:
            if job.get(key):lines.extend(['',f'**{title}**','']+[f'- {x}' for x in job[key]])
    lines.extend(['','## Notes and limits','']+[f'- {x}' for x in lesson.get('notes',[])+lesson.get('limitations',[])])
    lines.extend(['','## Practice','','Complete [the fourteen exercises](practice-exercises.md) and compare your explanation with their self-checks. Use the [run worksheet](run-evidence-template.md) for actual target evidence. Keep it marked Not run until execution occurs.','','## Banking connection','',lesson['capstone_connection'],'','[Read the Module 17 banking guide](../capstone-bridge.md).','','## Technical references',''])
    unique={s['url']:s for s in lesson['sources']+bank.get('sources',[])}
    lines.extend('- ['+s['title']+']('+s['url']+') — '+s['context'] for s in unique.values())
    (practice/'README.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')
    md=[f'# JCL Module {number:02}: exercises and self-checks','','Try each learning task before reading the self-check. These are lesson exercises; interview preparation is reserved for Module 18.','']
    for index,task in enumerate(exercises,1):md.extend([f'## {index}. {task["title"]}','',task['task'],'','**Self-check**','',task['self_check'],''])
    (practice/'practice-exercises.md').write_text('\n'.join(md),encoding='utf-8')
    worksheet=[f'# JCL Module {number:02}: run evidence','','Initial status: **Not run**. Fill observations only after an actual training-system submission.','','| Field | Observed evidence |','| --- | --- |','| Job source and revision | |','| Environment and approved job card | |','| Mainframe data set/member | |','| Actual job name and JES ID | |','| Input/resource identities | |','| Processed JCL matches intended source | |','| Each step’s result and diagnostic location | |','| Expected versus observed application records | |','| Data attributes or allocation observations | |','| Differences and their explanation | |','| Evidence retained at | |','| Next action | |','']
    (practice/'run-evidence-template.md').write_text('\n'.join(worksheet),encoding='utf-8')


def update_navigation(published):
    for number in published:
        path=TRACK/'modules'/ENTRIES[number]['slug']
        text=path.read_text(encoding='utf-8')
        text,count=re.subn(r'<nav class="top-nav".*?</nav>',lambda _:navigation(number,published),text,count=1,flags=re.S)
        assert count==1,path
        text,count=re.subn(r'<div class="module-nav">.*?</div>\s*<footer>',lambda _:module_navigation(number,published)+'<footer>',text,count=1,flags=re.S)
        assert count==1,path
        if number==2 and 3 in published:
            before='Next comes Module 03: JOB &amp; EXEC Statements. It will develop the meaning and use of their parameters.'
            after='Continue with <a href="module-03-job-exec.html">Module 03: JOB &amp; EXEC Statements</a> to develop the meaning and use of their parameters.'
            text=text.replace(before,after)
        path.write_text(text,encoding='utf-8')


def update_home(published):
    latest=max(n for n in published if n<=17)
    featured=18 if 18 in published else latest
    jobs=0;exercises=0
    for n in published:
        practice=TRACK/f'Practice/module{n:02}'
        if (practice/'jobs.json').exists():jobs+=len(json.loads((practice/'jobs.json').read_text(encoding='utf-8'))['jobs'])
        if (practice/'exercises.json').exists():exercises+=len(json.loads((practice/'exercises.json').read_text(encoding='utf-8')))
    doc=head('JCL Course — Lessons First, Interview Workshop Last',True)+navigation(None,published,True)
    feature_copy=('Practise scenario-based questions for developer, maintenance and production support roles across 2–12 years of experience.'
                  if featured==18 else 'Work through the published lessons in order. Each has two topic jobs, one cumulative job, every source record explained, expected results and practice self-checks.')
    doc+=f'<header class="hero"><div class="badge">JCL Track · {len(published)} Modules Available</div><h1 class="main-title">Control the Job.<br>Understand the Run.</h1><p class="subtitle">Build JCL skills through worked jobs and practice, then apply them in the banking capstone and interview workshop.</p></header><main><section><span class="section-tag">// PRACTICAL LEARNING</span><h2>Continue with <span class="highlight">{escape(ENTRIES[featured]["title"])}</span></h2><p>{feature_copy}</p><div class="stats"><div class="stat"><div class="stat-num">{len([n for n in published if n<=17])} / 17</div><div class="stat-label">Teaching modules available</div></div><div class="stat"><div class="stat-num">{jobs}</div><div class="stat-label">Worked jobs available</div></div><div class="stat"><div class="stat-num">{exercises}</div><div class="stat-label">Practice exercises available</div></div><div class="stat"><div class="stat-num">18</div><div class="stat-label">Final interview module</div></div></div><a class="btn" href="modules/{escape(ENTRIES[featured]["slug"])}">Open JCL Module {featured:02} →</a><a class="btn secondary" href="modules/module-01-intro.html">Start with Module 01</a></section>'
    doc+='<section><span class="section-tag">// EXPLANATION → WORKED JOBS → PRACTICE</span><h2>The Teaching <span class="highlight">Format</span></h2><div class="card-grid"><div class="card"><h4>Learn the mechanism</h4><p>Concepts, resource relationships, technical references and the reason behind each statement.</p></div><div class="card"><h4>Trace three jobs</h4><p>Complete source, physical-line explanations, expected behavior and target observations.</p></div><div class="card"><h4>Practise and verify</h4><p>Focused tasks, self-checks and a worksheet that distinguishes predictions from real execution evidence.</p></div></div><p>Module 18 is reserved for role-based interviews after the seventeen teaching modules. Examples require the target installation’s approved resources and job-card settings; supplied expected text is not a captured z/OS run.</p></section>'
    doc+='<section id="roadmap"><span class="section-tag">// 17 LESSONS + FINAL INTERVIEW WORKSHOP</span><h2>The JCL <span class="highlight">Roadmap</span></h2><p>Available modules have an Open link. Planned entries describe the remaining teaching sequence.</p><div class="roadmap">'
    for n,entry in ENTRIES.items():
        ready=n in published
        doc+=f'<div class="roadmap-item {"done" if ready else "planned"}" id="jcl-module-{n:02}"><span class="module-num">JCL MODULE {n:02} · {"AVAILABLE" if ready else "PLANNED"}</span><h4>{escape(entry["title"])}</h4><p>{escape(entry["description"])}</p>'
        if ready:doc+=f'<a href="modules/{escape(entry["slug"])}">Open Module {n:02} →</a>'
        elif n==17:doc+='<a href="Practice/capstone-bridge.md">Read the capstone connection plan</a>'
        doc+='</div>'
    if 17 in published:
        banking_text='JCL Module 17 builds and runs a target adapter of the COBOL Module 15 application. Its two fixtures exercise a held proposal and a clean proposal, with four separate outputs to reconcile.'
        banking_action='<a href="modules/module-17-bank.html">Open the JCL banking capstone</a>'
        home_summary='Its capstone uses the COBOL banking application.'
    else:
        banking_text='JCL Module 17 will build the batch flow around the COBOL Module 15 rules and fixtures, with target preparation, data bindings, reconciliation and recovery.'
        banking_action='<a href="Practice/capstone-bridge.md">Read the JCL Module 17 plan</a>'
        home_summary='Its capstone will connect to the COBOL banking application.'
    doc+='</div></section><section id="banking"><span class="section-tag">// CONNECT THE TWO CAPSTONES</span><h2>One Banking Application, <span class="highlight">Two Perspectives</span></h2><p>'+banking_text+'</p><div class="download-row"><a href="../modules/module-15-integration.html#capstone">COBOL banking capstone</a>'+banking_action+'</div></section></main><footer><p>Mainframe Mastery · JCL Track · Learn first, practise interviews last</p></footer><script src="../js/main.js"></script></body></html>'
    (TRACK/'index.html').write_text(doc,encoding='utf-8')
    path=ROOT/'index.html';text=path.read_text(encoding='utf-8')
    current_title = escape(ENTRIES[featured]['title'])
    feature_intro = f'<p>The final module is the {current_title}.' if featured==18 else f'<p>The latest lesson covers {current_title}.'
    course_card = (f'<h4>JCL · Modules 01–{featured:02} Available</h4>'
                   f'{feature_intro} Follow the JCL track from the first job through the banking capstone.</p>'
                   f'<a href="JCL/modules/{ENTRIES[featured]["slug"]}">Open JCL Module {featured:02} →</a>')
    text,count=re.subn(r'<h4>JCL · Modules? .*? Available</h4>\s*<p>.*?</p>\s*<a href="JCL/modules/[^\"]+">Open JCL Module \d+ →</a>',lambda _:course_card,text,count=1,flags=re.S)
    assert count==1,path
    text=re.sub(
        r'The JCL track now includes Modules [^.]+\. Its capstone [^.]+\.',
        f'The JCL track now includes Modules 01–{featured:02} with {jobs} worked jobs. {home_summary}',
        text,count=1,
    )
    path.write_text(text,encoding='utf-8')


def write_interview_workshop(packs,published):
    title='JCL Module 18 · Interview Workshop'
    styles='<link rel="stylesheet" href="../../css/interview-workshop.css"><link rel="stylesheet" href="../css/workshop.css">'
    page=head(title).replace('</head>',styles+'</head>')+navigation(18,published)
    page+=render_workshop(packs,inline)+module_navigation(18,published)
    page+='<footer><p>Mainframe Mastery · JCL Module 18 · Interview Workshop</p></footer><script src="../../js/main.js"></script><script src="../js/interview-workshop.js"></script></body></html>'
    (TRACK/'modules'/ENTRIES[18]['slug']).write_text(page,encoding='utf-8')
    write_study_bank(TRACK,packs)


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--modules',type=int,nargs='+',required=True)
    parser.add_argument('--validate-only',action='store_true')
    args=parser.parse_args()
    selected=sorted(set(args.modules))
    assert all(3<=n<=18 for n in selected),'Select structured teaching modules 03–17 or the Module 18 workshop.'
    packs={n:validate_module(TRACK,n) for n in selected if n<18}
    workshop=load_workshop(TRACK) if 18 in selected else None
    for n,(lesson,bank,tasks,parsed) in packs.items():
        assert lesson['slug']==ENTRIES[n]['slug']
        print(f'Module {n:02}: {len(lesson["sections"])} sections, {len(bank["jobs"])} jobs, {sum(len(p["lines"]) for p in parsed)} source records, {len(tasks)} exercises')
    if workshop:
        questions,followups,reported=counts(workshop)
        print(f'Module 18: {questions} scenarios, {followups} answered follow-ups, {reported} reported-topic scenarios')
    if args.validate_only:return
    published=available_modules(selected)
    for n,pack in packs.items():
        render_lesson(n,*pack,published)
        write_guides(n,*pack)
    if workshop:write_interview_workshop(workshop,published)
    update_navigation(published)
    update_home(published)
    print('Rendered the complete batch and updated shared navigation once.')


if __name__=='__main__':main()
