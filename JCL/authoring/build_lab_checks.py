"""Check the dependencies and output contracts of the build and banking labs.

The separate Module 17 verifier executes the COBOL sources locally. Here we
check that the JCL stages those same inputs and binds the intended outputs.
Cataloged compiler procedures are represented by their documented step names.
"""
import re

from source_checks import parameter_value


def dsn(dd):
    return parameter_value(dd['parameters'],'DSN') or parameter_value(dd['parameters'],'DSNAME')


def inline_program(source):
    code = '\n'.join(record[7:] for record in source['data'])
    names = re.findall(r'(?m)^PROGRAM-ID\. ([A-Z0-9]+)\.$',code)
    cases = re.findall(r'(?m)^ +MOVE ([04]) TO RETURN-CODE$',code)
    displays = re.findall(r"(?m)^ +DISPLAY '([^']+)'$",code)
    assert len(names) == len(cases) == 1 and displays, 'Unexpected inline build lab source'
    assert re.search(r'(?m)^END PROGRAM '+names[0]+r'\.$',code),names[0]
    return names[0], (int(cases[0]), displays)


class BuildArtifacts:
    def __init__(self):
        self.objects = {}
        self.programs = {}
        self.link_dds = {}

    def run(self, step, dds):
        """Return documented nominal results when the step is a build lab."""
        parameters, name = step['parameters'], step['name']
        procedure = parameter_value(parameters,'PROC')
        program = parameter_value(parameters,'PGM')
        if procedure in ('IGYWCL','IGYWCLG'):
            result = {f'{name}.COBOL':0, f'{name}.LKED':0}
            source = dds['COBOL.SYSIN']
            if 'data' not in source:
                output = dds['LKED.SYSLMOD']
                assert procedure == 'IGYWCL'
                source_base = dsn(source).removesuffix('.SOURCE(BANK17)')
                assert dsn(source) == source_base+'.SOURCE(BANK17)'
                assert dsn(output) == source_base+'.LOAD(BANK17)'
                assert parameter_value(output['parameters'],'DISP') == 'OLD'
                return result, None
            member, contract = inline_program(source)
            assert member == parameter_value(parameters,'GOPGM'), member
            if procedure == 'IGYWCLG':
                assert parameter_value(dds['GO.SYSOUT']['parameters'],'SYSOUT') is not None
                result[f'{name}.GO'] = contract[0]
                return result, contract[1]
            library = parameter_value(parameters,'PGMLIB')
            assert library.startswith('&&'), library
            self.programs[(library,member)] = contract
            return result, None
        if program == 'IGYCRCTL':
            identity = dsn(dds['SYSLIN'])
            assert identity.startswith('&&') and identity not in self.objects, identity
            self.objects[identity] = inline_program(dds['SYSIN'])
            return {name:0}, None
        if program == 'IEWBLINK':
            member, contract = self.objects[dsn(dds['SYSLIN'])]
            match = re.fullmatch(r'(&&[A-Z0-9]+)\(([A-Z0-9]+)\)',dsn(dds['SYSLMOD']))
            assert match and match[2] == member, member
            self.link_dds[(name,'SYSLMOD')] = contract
            return {name:0}, None
        if program and program.startswith('*.'):
            contract = self.link_dds[tuple(program[2:].split('.'))]
        elif 'STEPLIB' in dds:
            contract = self.programs.get((dsn(dds['STEPLIB']),program))
        else:
            contract = None
        if contract:
            assert parameter_value(dds['SYSOUT']['parameters'],'SYSOUT') is not None
            return {name:contract[0]}, contract[1]
        return None


def bank_case(track, name, dds, read, additional):
    originals = track.parent/'Practice/module15'
    practice = track/'Practice/module17'
    master = read('ACCTIN')
    transactions = read('TXNIN')
    assert master == (originals/'bank-accounts.txt').read_text(encoding='ascii').splitlines()
    assert all(len(row)==34 for row in master) and all(len(row)==28 for row in transactions)
    held = (originals/'bank-transactions.txt').read_text(encoding='ascii').splitlines()
    clean = (practice/'bank-clean-transactions.txt').read_text(encoding='ascii').splitlines()
    assert transactions in (held,clean), 'Unexpected input population for BANK17 lab'
    case = 'held' if transactions == held else 'clean'
    library = dsn(dds['STEPLIB'])
    assert library.endswith('.LOAD') and not library.startswith('&&'), library
    outputs = {'ACCTOUT':34,'REPORT':132,'REJECTS':400,'AUDIT':256}
    comparison_files = {(name,dd):f'expected-{case}-{dd.lower()}.txt' for dd in outputs}
    assert {(item['step'],item['ddname']):item['file'] for item in additional} == comparison_files
    for dd, width in outputs.items():
        parameters = dds[dd]['parameters']
        dcb = parameter_value(parameters,'DCB').strip('()')
        assert parameter_value(parameters,'SYSOUT') is not None, dd
        assert parameter_value(dcb,'RECFM') == 'FB' and int(parameter_value(dcb,'LRECL')) == width, dd
    return 4 if case == 'held' else 0
