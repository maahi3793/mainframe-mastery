"""Read the limited JCL forms used by these teaching examples.

This preserves source records and data boundaries. It is not a JES converter,
allocation checker, utility emulator or claim of target execution.
"""
from pathlib import Path
import re

JCL_NAME = r'[A-Z@#$][A-Z0-9@#$]{0,7}'
CATALOGED_LAB_PROCS = {'IGYWCL', 'IGYWCLG'}


def operand_fragment(text):
    quoted=False
    i=0
    while i<len(text):
        if text[i]=="'":
            if quoted and i+1<len(text) and text[i+1]=="'":
                i+=2
                continue
            quoted=not quoted
        elif text[i]==' ' and not quoted:
            return text[:i]
        i+=1
    return text


def parameter_parts(text):
    result=[]
    current=[]
    depth=0
    quoted=False
    i=0
    while i<len(text):
        ch=text[i]
        if ch=="'":
            current.append(ch)
            if quoted and i+1<len(text) and text[i+1]=="'":
                current.append("'")
                i+=2
                continue
            quoted=not quoted
        elif not quoted and ch=='(':
            depth+=1
            current.append(ch)
        elif not quoted and ch==')':
            depth-=1
            if depth<0:
                raise ValueError(f'Unmatched parenthesis: {text}')
            current.append(ch)
        elif not quoted and depth==0 and ch==',':
            result.append(''.join(current))
            current=[]
        else:
            current.append(ch)
        i+=1
    if quoted or depth:
        raise ValueError(f'Unfinished quoted value or group: {text}')
    result.append(''.join(current))
    return result


def unquote_value(value):
    if len(value)>=2 and value.startswith("'") and value.endswith("'"):
        return value[1:-1].replace("''", "'")
    return value


def parameter_value(text,keyword):
    prefix=keyword+'='
    for part in parameter_parts(text):
        if part.startswith(prefix):
            return unquote_value(part[len(prefix):])
    return None


def read_job(path):
    path=Path(path)
    raw=path.read_bytes()
    if raw.startswith(b'\xef\xbb\xbf') or b'\t' in raw:
        raise ValueError(f'Unexpected BOM/tab in {path}')
    text=raw.decode('ascii')
    lines=text.splitlines()
    if not lines or any(len(line)>71 for line in lines):
        raise ValueError(f'Expected short ASCII records within column 71: {path}')
    statements=[]
    records=[]
    pending=None
    stream=None
    for number,line in enumerate(lines,1):
        if stream is not None:
            delimiter=stream['delimiter']
            if line[:len(delimiter)]==delimiter:
                records.append({'line':number,'text':line,'kind':'Data delimiter'})
                stream=None
                continue
            if not (stream['form']=='*' and line.startswith('//')):
                stream['statement']['data'].append(line)
                records.append({'line':number,'text':line,'kind':'Input data'})
                continue
            stream=None
        if line.startswith('//*'):
            records.append({'line':number,'text':line,'kind':'JCL comment'})
            continue
        if line=='//':
            if pending is not None:
                raise ValueError(f'Null record interrupts continuation: {path}:{number}')
            records.append({'line':number,'text':line,'kind':'Null statement'})
            continue
        if not line:
            records.append({'line':number,'text':line,'kind':'Blank record'})
            continue
        condition = re.fullmatch(r'//(?:[A-Z@#$][A-Z0-9@#$]{0,7})? +IF +\((.+)\) +THEN *',line)
        branch = re.fullmatch(r'//(?:[A-Z@#$][A-Z0-9@#$]{0,7})? +(ELSE|ENDIF) *',line)
        if condition or branch:
            if pending is not None:
                raise ValueError(f'Condition interrupts a DD or statement continuation: {path}:{number}')
            operation = 'IF' if condition else branch.group(1)
            statements.append({'operation':operation,
                               'parameters':condition.group(1) if condition else ''})
            records.append({'line':number,'text':line,'kind':operation+' statement'})
            continue
        if pending is not None:
            if not line.startswith('// ') or not line[3:].strip():
                raise ValueError(f'Expected ordinary continuation: {path}:{number}')
            first=next(i for i,ch in enumerate(line[3:],3) if ch!=' ')
            if not 3<=first<=15:
                raise ValueError(f'Continuation must resume in columns 4–16: {path}:{number}')
            piece=operand_fragment(line[first:])
            pending['parameters']+=piece
            pending['physical_lines'].append(number)
            kind='Continuation'
        else:
            match=re.fullmatch(rf'//({JCL_NAME}(?:\.{JCL_NAME})?) +(JOB|EXEC|DD|PROC|PEND)(?: +(.+))? *',line)
            unnamed_dd=re.fullmatch(r'// +DD +(.+)',line)
            directive=re.fullmatch(r'// +(SET|PEND)(?: +(.+))? *',line)
            if match:
                name,operation,params=match.groups()
                if '.' in name and operation != 'DD':
                    raise ValueError(f'Only override DDs take qualified names: {path}:{number}')
                kind=operation+' statement'
            elif unnamed_dd:
                name,operation,params=None,'DD',unnamed_dd.group(1)
                kind='Concatenated DD'
            elif directive:
                name=None
                operation,params=directive.groups()
                kind=operation+' statement'
            else:
                raise ValueError(f'Unsupported record in the current example checker: {path}:{number}: {line}')
            piece=operand_fragment(params or '')
            pending={'name':name,'operation':operation,'parameters':piece,
                     'physical_lines':[number],'concatenation':[]}
        records.append({'line':number,'text':line,'kind':kind})
        if piece.endswith(','):
            continue
        parameter_parts(pending['parameters'])
        statements.append(pending)
        if pending['operation']=='DD':
            first=parameter_parts(pending['parameters'])[0]
            if first in ('*','DATA'):
                pending['data']=[]
                delimiter=parameter_value(pending['parameters'],'DLM') or '/*'
                stream={'statement':pending,'delimiter':delimiter,'form':first}
        pending=None
    if pending is not None or stream is not None:
        raise ValueError(f'Unfinished logical statement or input stream: {path}')
    jobs=[s for s in statements if s['operation']=='JOB']
    if len(jobs)!=1 or statements[0] is not jobs[0]:
        raise ValueError(f'Expected exactly one initial JOB statement: {path}')
    steps = steps_with_procedures(statements[1:], path)
    return {'text':text,'lines':lines,'records':records,'statements':statements,'job':jobs[0],'steps':steps}


def collect_steps(statements, path):
    steps=[]
    current=None
    conditions=[]
    for statement in statements:
        if statement['operation']=='IF':
            conditions.append((statement['parameters'], True))
            current = None
        elif statement['operation']=='ELSE':
            if not conditions or not conditions[-1][1]:
                raise ValueError(f'ELSE without a matching THEN: {path}')
            conditions[-1] = (conditions[-1][0], False)
            current = None
        elif statement['operation']=='ENDIF':
            if not conditions:
                raise ValueError(f'ENDIF without IF: {path}')
            conditions.pop()
            current = None
        elif statement['operation']=='EXEC':
            current = {**statement, 'dds':[], 'conditions':tuple(conditions)}
            steps.append(current)
        elif statement['operation']=='DD':
            if current is None:
                raise ValueError(f'DD before an EXEC: {path}')
            if statement['name'] is not None:
                current['dds'].append(statement)
            elif current['dds']:
                current['dds'][-1]['concatenation'].append(statement)
            else:
                raise ValueError(f'Unnamed DD without a preceding named DD: {path}')
        elif statement['operation'] == 'SET':
            steps.append(statement)
            current = None
        else:
            raise ValueError(f'Unexpected {statement["operation"]} while collecting steps: {path}')
    if conditions:
        raise ValueError(f'IF without ENDIF: {path}')
    names = [s['name'] for s in steps if s['operation'] == 'EXEC']
    if len(set(names))!=len(names):
        raise ValueError(f'Duplicate step names: {path}')
    for step in (s for s in steps if s['operation'] == 'EXEC'):
        if len(set(s['name'] for s in step['dds']))!=len(step['dds']):
            raise ValueError(f'Duplicate named DDs in {path}:{step["name"]}')
    return steps


def symbol_values(parameters):
    pairs = (part.split('=', 1) for part in parameter_parts(parameters) if part)
    return {name:unquote_value(value) for name, value in pairs}


def substitute_symbols(parameters, symbols):
    return re.sub(rf'(?<!&)&({JCL_NAME})\.?', lambda match: symbols[match[1]], parameters)


def resolve_dd_symbols(dd, symbols):
    return {**dd, 'parameters':substitute_symbols(dd['parameters'], symbols),
            'concatenation':[resolve_dd_symbols(item, symbols) for item in dd['concatenation']]}


def merge_override(original, override):
    """Merge the ordinary keyword replacements used in the procedure labs."""
    keywords = dict(part.split('=', 1) for part in parameter_parts(override['parameters']))
    parameters = [part for part in parameter_parts(original['parameters'])
                  if part.split('=', 1)[0] not in keywords]
    parameters.extend(f'{name}={value}' for name, value in keywords.items())
    return {**original, 'parameters':','.join(parameters)}


def expand_procedure(call, procedure, caller_symbols):
    defaults, proc_steps = procedure
    assignments = parameter_parts(call['parameters'])[1:]
    symbols = {**caller_symbols, **symbol_values(defaults), **symbol_values(','.join(assignments))}
    overrides = {dd['name']:dd for dd in call['dds']}
    defined_order = [step['name']+'.'+dd['name'] for step in proc_steps for dd in step['dds']]
    supplied_order = [name for name in overrides if name in defined_order]
    assert supplied_order == [name for name in defined_order if name in overrides], (
        'Override the procedure DDs in their original order', call['name'])
    for step in proc_steps:
        assert step['operation'] == 'EXEC' and not step['conditions'], ('Unsupported lab PROC step', step)
        dds = {}
        prefix = step['name']+'.'
        for dd in step['dds']:
            qualified = prefix+dd['name']
            incoming = resolve_dd_symbols(dd, symbols)
            if qualified in overrides:
                incoming = merge_override(incoming, overrides.pop(qualified))
            dds[dd['name']] = incoming
        for qualified in list(overrides):
            if qualified.startswith(prefix):
                name = qualified[len(prefix):]
                dds[name] = {**overrides.pop(qualified), 'name':name}
        for name, dd in list(dds.items()):
            alias = parameter_value(dd['parameters'], 'DDNAME')
            if alias:
                assert alias in dds and 'data' in dds[alias], ('Expected a caller data stream', alias)
                dds[name] = {**dds.pop(alias), 'name':name}
        yield {**step, 'name':call['name']+'.'+step['name'], 'dds':list(dds.values()),
               'parameters':substitute_symbols(step['parameters'], symbols), 'conditions':call['conditions']}
    assert not overrides, ('Unknown procedure DD overrides', list(overrides))


def steps_with_procedures(statements, path):
    outer = []
    procedures = {}
    start = None
    for statement in statements:
        operation = statement['operation']
        if operation == 'PROC':
            assert start is None and statement['name'] not in procedures, ('Invalid PROC definition', path)
            start = statement
            body = []
        elif operation == 'PEND':
            assert start is not None, ('Unexpected PEND', path)
            procedures[start['name']] = (start['parameters'], collect_steps(body, path))
            start = None
        elif start is not None:
            body.append(statement)
        else:
            outer.append(statement)
    assert start is None, ('PROC without PEND', path)
    steps = []
    symbols = {}
    for step in collect_steps(outer, path):
        parameters = substitute_symbols(step['parameters'], symbols)
        if step['operation'] == 'SET':
            symbols.update(symbol_values(parameters))
            continue
        call = {**step, 'parameters':parameters,
                'dds':[resolve_dd_symbols(dd, symbols) for dd in step['dds']]}
        procedure = parameter_value(parameters, 'PROC')
        if procedure in procedures:
            steps.extend(expand_procedure(call, procedures[procedure], symbols))
        else:
            assert not procedure or procedure in CATALOGED_LAB_PROCS, ('Unknown lab procedure', procedure)
            steps.append(call)
    return steps


def validate_module(track,number):
    import json
    track=Path(track)
    content=track/f'content/module{number:02}'
    practice=track/f'Practice/module{number:02}'
    lesson=json.loads((content/'lesson.json').read_text(encoding='utf-8'))
    bank=json.loads((practice/'jobs.json').read_text(encoding='utf-8'))
    exercises=json.loads((practice/'exercises.json').read_text(encoding='utf-8'))
    assert lesson['module']==number
    assert len(bank['jobs'])==3,number
    assert len(exercises)==14,number
    assert [x['id'] for x in exercises]==[f'E{i:02}' for i in range(1,15)]
    assert len(lesson['sections'])>=10,number
    section_ids=[x['id'] for x in lesson['sections']]
    reserved={'jobs','practice','recap','references','capstone-connection','objectives'}
    assert len(set(section_ids))==len(section_ids) and not set(section_ids)&reserved,section_ids
    assert not any('interview' in x for x in section_ids)
    sources={s['id']:s for s in lesson['sources']}
    assert len(sources)==len(lesson['sources'])
    allowed={'p','list','table','code','callout','flow'}
    for section in lesson['sections']:
        assert set(section.get('source_ids',[]))<=set(sources),section['id']
        for block in section['blocks']:
            assert block['type'] in allowed,block
            if block['type']=='table':
                assert all(len(row)==len(block['headers']) for row in block['rows']),section['id']
    parsed=[]
    for job in bank['jobs']:
        result=read_job(track/f'jobs/module{number:02}'/job['filename'])
        assert [x['line'] for x in job['explanations']]==list(range(1,len(result['lines'])+1)),job['id']
        assert all(x['text'] for x in job['explanations']),job['id']
        if job.get('output_file'):
            (practice/job['output_file']).read_text(encoding='ascii')
        for output in job.get('additional_outputs', []):
            assert re.fullmatch(r'expected-[a-z0-9-]+\.txt', output['file']), output
            assert {'step','ddname','file','detail'} <= output.keys(), output
            (practice/output['file']).read_text(encoding='ascii')
        parsed.append(result)
    return lesson,bank,exercises,parsed
