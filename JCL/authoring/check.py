"""Check rendered content and the source-to-expected-record contracts.

The record-flow check covers the specific utility controls used in the labs.
It does not allocate data sets, interpret arbitrary controls or run a job.
"""
from pathlib import Path
from html.parser import HTMLParser
from operator import eq, ge, gt, le, lt, ne
from urllib.parse import urlsplit,unquote
import json,re
from source_checks import validate_module,parameter_parts,parameter_value
from sort_lab_checks import dfsort_fixture, icetool_fixture
from build_lab_checks import BuildArtifacts, bank_case
from interview_workshop import BANK, SLUG, counts, load_workshop

TRACK=Path(__file__).resolve().parents[1]
ROOT=TRACK.parent
COMPARE = {'EQ':eq, 'GE':ge, 'GT':gt, 'LE':le, 'LT':lt, 'NE':ne, '=':eq}


class Page(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.ids=set();self.refs=[];self.sources={};self.expected={}
        self.pre=None;self.table=None;self.rows=0;self.tables={};self.exercises=0
        self.interviews={};self.interview_answers=0
    def handle_starttag(self,tag,attrs):
        attrs=dict(attrs)
        if 'id' in attrs:
            assert attrs['id'] not in self.ids,('Duplicate ID',attrs['id'])
            self.ids.add(attrs['id'])
        for field in ('href','src'):
            if field in attrs:self.refs.append(attrs[field])
        if tag=='pre':
            for field,target in [('data-source',self.sources),('data-expected',self.expected)]:
                if field in attrs:self.pre=(field,attrs[field]);target[attrs[field]]=''
        if tag=='table' and 'data-explains' in attrs:self.table=attrs['data-explains'];self.rows=0
        if tag=='tr' and self.table:self.rows+=1
        if tag=='article' and 'practice-item' in attrs.get('class','').split():self.exercises+=1
        if tag=='article' and 'data-evidence' in attrs:
            self.interviews[attrs['id']]=(attrs['data-role'],attrs['data-band'],attrs['data-evidence'])
        if tag=='details' and attrs.get('class')=='workshop-answer':self.interview_answers+=1
    def handle_endtag(self,tag):
        if tag=='pre':self.pre=None
        if tag=='table' and self.table:self.tables[self.table]=self.rows-1;self.table=None
    def handle_data(self,text):
        if self.pre:
            kind,name=self.pre
            (self.sources if kind=='data-source' else self.expected)[name]+=text


def data_set_name(dd):
    return (parameter_value(dd['parameters'], 'DSN')
            or parameter_value(dd['parameters'], 'DSNAME'))


def referback_key(reference, current_step):
    parts = reference[2:].split('.')
    if len(parts) == 1:
        parts.insert(0, current_step)
    return tuple(parts)


def resolve_name(name, current_step, definitions):
    if not name or not name.startswith('*.'):
        return name
    key = referback_key(name, current_step)
    assert key in definitions, ('Expected an earlier data set referback', name)
    return definitions[key]


def read_records(source, identity, stored):
    if 'data' in source:
        return source['data']
    if parameter_parts(source['parameters'])[0] == 'DUMMY':
        return []
    assert identity in stored, ('Input has no earlier teaching copy', identity)
    return stored[identity]


def gate_is_true(expression, completed):
    """Evaluate the step-qualified comparisons used on these normal paths."""
    results = []
    for term in re.split(r'\s*(?:&|\bAND\b)\s*', expression):
        match = re.fullmatch(r'([A-Z0-9@#$]+(?:\.[A-Z0-9@#$]+)?)\.(RC|RUN|ABEND)(?:\s*(=|EQ|GE|GT|LE|LT|NE)\s*(\d+|TRUE|FALSE))?',term)
        assert match, ('Unrecognised lab gate', term)
        step, field, comparison, value = match.groups()
        assert step in completed, ('Gate names an unknown or later step', term)
        if field == 'RC':
            assert comparison in COMPARE and value and value.isdigit(), term
            result = completed[step] is not None and COMPARE[comparison](completed[step], int(value))
        else:
            assert comparison in (None, '=', 'EQ') and value in (None, 'TRUE', 'FALSE'), term
            occurred = field == 'RUN' and completed[step] is not None
            result = occurred == (value != 'FALSE')
        results.append(result)
    return all(results)


def cond_bypasses(parameters, completed):
    condition = parameter_value(parameters, 'COND')
    if condition in (None, 'EVEN'):
        return False
    if condition == 'ONLY':
        return True  # The checked paths have no abnormal completions.
    pattern = r'\((\d+),(EQ|GE|GT|LE|LT|NE),([A-Z0-9@#$]+)\)'
    match = re.fullmatch(pattern, condition)
    assert match, ('Unsupported lab COND', condition)
    code, comparison, step = match.groups()
    assert step in completed, ('COND names an unknown or later step', condition)
    return completed[step] is not None and COMPARE[comparison](int(code), completed[step])


def generation_identity(name, catalog, job_offsets, bias, opening_new=False):
    if not isinstance(name, str) or name.startswith('&&'):
        return name
    match = re.fullmatch(r'([A-Z0-9@#$.]+)\(([+-]?\d+)\)', name)
    assert match, ('Expected an isolated temporary data set or lab GDG', name)
    base, relative = match.groups()
    assert base in catalog, ('Expected an earlier DEFINE for this lab GDG', name)
    latest = catalog[base]
    assert bias in ('JOB', 'STEP'), ('Lab GDGs require explicit GDGBIAS', name)
    anchor = job_offsets.setdefault(base, latest) if bias == 'JOB' else latest
    generation = anchor+int(relative)
    if opening_new:
        assert generation == latest+1 and latest < 3, ('Unexpected generation or lab retention boundary', name)
    else:
        assert 1 <= generation <= latest, ('Generation is not present on the checked path', name)
    return base, generation


def visible_copy_contract(job, additional=()):
    stored={}
    definitions = {}
    explicit_attributes = set()
    completed = {}
    allocated = set()
    visible=None
    catalog = {}
    job_offsets = {}
    build = BuildArtifacts()
    bias = parameter_value(job['job']['parameters'], 'GDGBIAS')
    restart = parameter_value(job['job']['parameters'], 'RESTART')
    assert not restart or restart in {step['name'] for step in job['steps']}, restart
    for step in job['steps']:
        name = step['name']
        if restart:
            if name != restart:
                completed[name] = None
                continue
            restart = None
        if (not all(gate_is_true(expression, completed) == branch for expression, branch in step['conditions'])
                or cond_bypasses(step['parameters'], completed)):
            completed[name] = None
            continue
        pgm=parameter_value(step['parameters'],'PGM')
        dds={dd['name']:dd for dd in step['dds']}
        built = build.run(step, dds)
        if built is not None:
            results, displayed = built
            completed.update(results)
            if displayed is not None:
                if visible is None:
                    visible = []
                visible.extend(displayed)
            continue
        data_dds = [dds[dd] for dd in ('ACCTIN','TXNIN')] if pgm == 'BANK17' else step['dds']
        for dd in data_dds:
            if pgm != 'IEBGENER' or dd['name'] != 'SYSUT1':
                assert not dd['concatenation'], ('Only input concatenation is checked', dd['name'])
            identity = resolve_name(data_set_name(dd), name, definitions)
            attributes = parameter_value(dd['parameters'],'DCB') or ''
            if attributes.startswith('*.'):
                key = referback_key(attributes, name)
                assert key in explicit_attributes, ('DCB requires an earlier explicit DCB', attributes)
            elif attributes.startswith('(') and '=' in attributes and 'data' not in dd:
                explicit_attributes.add((name, dd['name']))
            if identity:
                opening_new = (pgm == 'IEBGENER' and dd['name'] == 'SYSUT2' and isinstance(identity, str)
                               and not identity.startswith('&&'))
                if opening_new:
                    assert parameter_value(dd['parameters'], 'DISP') == '(NEW,CATLG,DELETE)', dd
                definitions[(name, dd['name'])] = generation_identity(identity, catalog, job_offsets, bias, opening_new)

        def read(ddname):
            source = dds[ddname]
            records = read_records(source, definitions.get((name, ddname)), stored)
            if pgm == 'SORT' and 'data' in source:
                return [record.ljust(80) for record in records]
            records = list(records)
            for item in source['concatenation']:
                identity = resolve_name(data_set_name(item), name, definitions)
                identity = generation_identity(identity, catalog, job_offsets, bias)
                records.extend(read_records(item, identity, stored))
            return records

        rc = 0
        member = None
        outputs = {}
        if pgm == 'IEFBR14':
            for ddname, dd in dds.items():
                identity = definitions[(name, ddname)]
                assert identity.startswith('&&') and parameter_value(dd['parameters'], 'DISP') == '(NEW,PASS)', dd
                allocated.add(identity)
        elif pgm == 'IDCAMS':
            control = dds['SYSIN'].get('data', [])
            command = ' '.join(line.strip().removesuffix('-').strip() for line in control)
            rc, outputs = idcams_fixture(command, dds, read, catalog)
        elif pgm == 'IEBGENER':
            assert set(dds) == {'SYSUT1','SYSUT2','SYSPRINT','SYSIN'}, name
            control = [record.strip() for record in dds['SYSIN'].get('data', [])]
            if control:
                assert len(control) == 2 and control[0] == 'GENERATE MAXNAME=1', control
                match = re.fullmatch(r'MEMBER +NAME=([A-Z0-9@#$]{1,8})', control[1])
                assert match, control
                member = match[1]
            outputs = {'SYSUT2':read('SYSUT1')}
        elif pgm == 'IEBCOPY':
            copy, select = [record.strip() for record in dds['SYSIN']['data']]
            assert copy == 'COPY OUTDD=SYSUT2,INDD=SYSUT1', copy
            match = re.fullmatch(r'SELECT MEMBER=\(\(([A-Z0-9@#$]+),([A-Z0-9@#$]+)\)\)', select)
            assert match, select
            source = definitions[(name, 'SYSUT1')]
            outputs = {'SYSUT2':stored[source+'('+match[1]+')']}
            member = match[2]
        elif pgm == 'SORT':
            outputs = dfsort_fixture(dds, read)
        elif pgm == 'ICETOOL':
            outputs, rc = icetool_fixture(dds, read)
        elif pgm == 'BANK17':
            rc = bank_case(TRACK, name, dds, read, additional)
        else:
            raise AssertionError(('Unsupported record-flow example', pgm))

        for ddname, records in outputs.items():
            dd = dds[ddname]
            if parameter_value(dd['parameters'], 'SYSOUT') is not None:
                if visible is None:
                    visible = []
                visible.extend(records)
            elif parameter_parts(dd['parameters'])[0] != 'DUMMY':
                identity = definitions[(name, ddname)]
                disposition = parameter_value(dd['parameters'], 'DISP') or 'NEW'
                status = parameter_parts(disposition.strip('()'))[0]
                if isinstance(identity, tuple):
                    catalog[identity[0]] = identity[1]
                if status == 'NEW':
                    allocated.add(identity)
                if status == 'OLD':
                    assert identity in allocated, ('Expected earlier allocation for output', identity)
                if member:
                    identity += '('+member+')'
                if status == 'MOD':
                    records = stored.get(identity, []) + records
                stored[identity] = records
            if pgm == 'SORT':
                dcb = parameter_value(dd['parameters'], 'DCB')
                if dcb:
                    lrecl = parameter_value(dcb.strip('()'), 'LRECL')
                    assert lrecl is None or all(len(record) == int(lrecl) for record in records), (ddname,lrecl)
        completed[name] = rc
    return None if visible is None else [x.rstrip(' ') for x in visible]


def idcams_fixture(command, dds, read, catalog):
    repro = re.fullmatch(r'REPRO INFILE\(([A-Z0-9@#$]+)\) OUTFILE\(([A-Z0-9@#$]+)\)', command)
    if repro:
        return 0, {repro[2]:read(repro[1])}
    assert set(dds) == {'SYSIN','SYSPRINT'}
    rc = re.fullmatch(r'SET +MAXCC *= *(4|8)', command)
    define = re.fullmatch(r'DEFINE +(?:GDG|GENERATIONDATAGROUP) +\(NAME\(([A-Z0-9@#$.]+)\) LIMIT\(3\) NOEMPTY NOSCRATCH NOPURGE NOEXTENDED\)', command)
    assert rc or define, ('Unsupported lab IDCAMS command', command)
    if define:
        assert define[1] not in catalog, ('Expected a fresh GDG base', define[1])
        catalog[define[1]] = 0
    return int(rc[1]) if rc else 0, {}


def main():
    pages={}
    for path in ROOT.rglob('*.html'):
        text=path.read_text(encoding='utf-8')
        assert '\ufffd' not in text,path
        page=Page();page.feed(text);pages[path.resolve()]=page
    checked=0
    for path,page in pages.items():
        for ref in page.refs:
            url=urlsplit(ref)
            if url.scheme or url.netloc:continue
            target=(path.parent/unquote(url.path)).resolve() if url.path else path
            assert target.is_relative_to(ROOT.resolve()) and target.exists(),(path,ref)
            if url.fragment and target.suffix=='.html':assert unquote(url.fragment) in pages[target].ids,(path,ref)
            checked+=1
    for path in TRACK.rglob('*.md'):
        text=path.read_text(encoding='utf-8')
        assert '\ufffd' not in text,path
        for ref in re.findall(r'\[[^\]]+\]\(([^)\s]+)\)',text):
            url=urlsplit(ref)
            if url.scheme or url.netloc:continue
            target=(path.parent/unquote(url.path)).resolve() if url.path else path.resolve()
            assert target.is_relative_to(ROOT.resolve()) and target.exists(),(path,ref)
            checked+=1
    records=0;exercises=0;module_count=0
    for content in sorted((TRACK/'content').glob('module*/lesson.json')):
        number=int(content.parent.name[6:])
        lesson,bank,tasks,parsed=validate_module(TRACK,number)
        page=pages[(TRACK/'modules'/lesson['slug']).resolve()]
        assert len(page.sources)==3 and page.exercises==len(tasks)==14,number
        assert not any('interview' in ident for ident in page.ids),number
        guide=(TRACK/f'Practice/module{number:02}/README.md').read_text(encoding='utf-8')
        md=(TRACK/f'Practice/module{number:02}/practice-exercises.md').read_text(encoding='utf-8')
        for job,data in zip(bank['jobs'],parsed):
            assert page.sources[job['filename']]==data['text'].replace('\r\n','\n'),job['filename']
            assert page.tables[job['filename']]==len(data['lines']),job['filename']
            additional = job.get('additional_outputs', [])
            expected_records=visible_copy_contract(data, additional)
            if job.get('output_file'):
                expected=(TRACK/f'Practice/module{number:02}'/job['output_file']).read_text(encoding='ascii')
                assert page.expected[job['output_file']]==expected
                assert expected_records==[x.rstrip(' ') for x in expected.splitlines()],job['filename']
            else:assert expected_records is None,job['filename']
            for output in additional:
                expected = (TRACK/f'Practice/module{number:02}'/output['file']).read_text(encoding='ascii')
                assert page.expected[output['file']] == expected, output['file']
                assert output['file'] in guide, output['file']
            records+=len(data['lines'])
        for task in tasks:
            assert task['task'] in md and task['self_check'] in md,task['id']
        assert 'not captured JES output' in guide
        exercises+=len(tasks);module_count+=1
    published=[p for p in (TRACK/'modules').glob('module-*.html')]
    for number,slug in [(1,'module-01-intro.html'),(2,'module-02-syntax.html')]:
        legacy=pages[(TRACK/'modules'/slug).resolve()]
        bank=json.loads((TRACK/f'Practice/module{number:02}/jobs.json').read_text(encoding='utf-8'))
        for job in bank['jobs']:
            source=(TRACK/f'jobs/module{number:02}'/job['filename']).read_text(encoding='ascii')
            assert legacy.sources[job['filename']]==source.replace('\r\n','\n'),job['filename']
            assert legacy.tables[job['filename']]==len(source.splitlines()),job['filename']
    home=(TRACK/'index.html').read_text(encoding='utf-8')
    assert home.count('roadmap-item done')==len(published)
    assert home.count('roadmap-item planned')==18-len(published)
    print(f'PASS: {len(pages)} HTML pages, {checked} local links/assets/fragments, unique IDs and readable UTF-8')
    print(f'PASS: {module_count} content packs, {module_count*3} jobs, {records} exact source/explanation rows, {exercises} exercises')
    print('PASS: normal-path payloads agree with expected files, including utility copies, fixed-record sorts and counts')
    print('PASS: expected-text embedding, exercise Markdown, roadmap publication states and generated navigation')
    workshop=TRACK/'modules'/SLUG
    if workshop.is_file():
        validate_interview_workshop(workshop,pages[workshop.resolve()])
    print('LIMIT: Static content and record-flow checks do not certify JES conversion, allocation or z/OS execution.')


def validate_interview_workshop(path,page):
    packs=load_workshop(TRACK)
    questions,followups,reported=counts(packs)
    offline=(TRACK/'Practice/module18'/BANK).read_text(encoding='utf-8')
    html=path.read_text(encoding='utf-8')
    expected={item['id']:(pack['role'],item['band'],item['evidence'])
              for pack in packs for item in pack['questions']}
    assert page.interviews==expected and page.interview_answers==questions
    assert html.count('<dt>')==html.count('<dd>')==followups
    assert 'modules/module-18-interviews.html' in (TRACK/'index.html').read_text(encoding='utf-8')
    assert 'module-18-interviews.html' in (TRACK/'modules/module-17-bank.html').read_text(encoding='utf-8')
    for pack in packs:
        for question in pack['questions']:
            assert f'#### {question["id"]} ·' in offline
            assert question['scenario'] in offline
            assert all(paragraph in offline for paragraph in question['answer'])
            assert all(item['prompt'] in offline and item['answer'] in offline for item in question['followups'])
    print(f'PASS: Module 18 matches the role packs, with {questions} scenarios, {followups} follow-ups and {reported} reported-topic cards')


if __name__=='__main__':main()
