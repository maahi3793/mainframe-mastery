"""Compare BANK17 locally or verify text exports from a z/OS training run."""
import argparse
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory


PRACTICE = Path(__file__).resolve().parent
COURSE = PRACTICE.parents[2]
ORIGINAL = COURSE / 'Practice/module15'
OUTPUTS = {
    'ACCTOUT': ('bank-accounts-proposed.txt', 34),
    'REPORT': ('bank-report.txt', 132),
    'REJECTS': ('bank-rejects.txt', 400),
    'AUDIT': ('bank-audit.txt', 256),
}
CASES = {'held': (4, ORIGINAL / 'bank-transactions.txt'),
         'clean': (0, PRACTICE / 'bank-clean-transactions.txt')}


def text_records(path):
    return [line.rstrip(' ') for line in path.read_text(encoding='ascii').splitlines()]


def fixed_records(path, width):
    data = path.read_bytes()
    if len(data) % width:
        raise ValueError(f'{path.name} has a partial {width}-byte record')
    return [data[i:i+width].decode('ascii').rstrip(' ') for i in range(0,len(data),width)]


def checked_input(path, width):
    rows = path.read_bytes().splitlines()
    for index, row in enumerate(rows,1):
        if len(row) != width or not row.isascii() or not all(32 <= byte <= 126 for byte in row):
            raise ValueError(f'{path.name} row {index} must be exactly {width} printable ASCII bytes')
    return rows


def validate_outputs(case, actual):
    for ddname, observed in actual.items():
        expected = text_records(PRACTICE / f'expected-{case}-{ddname.lower()}.txt')
        if observed != expected:
            detail = next((f'at record {n}' for n, (a,b) in enumerate(zip(observed, expected),1) if a != b),
                          f'with {len(observed)} records instead of {len(expected)}')
            raise ValueError(f'{case} {ddname} differs {detail}')


def run_program(executable, directory, rc, environment):
    result = subprocess.run([str(executable)], cwd=directory, env=environment,
                            capture_output=True, text=True, timeout=30)
    if result.returncode != rc:
        raise ValueError(f'{executable.name} returned {result.returncode}, expected {rc}\n'
                         f'{result.stdout}{result.stderr}')
    return result.stdout.strip()


def compare_locally(cobc, cases):
    master = checked_input(ORIGINAL / 'bank-accounts.txt',34)
    executable_suffix = '.exe' if os.name == 'nt' else ''
    with TemporaryDirectory(prefix='course-bank17-') as temporary:
        root = Path(temporary)
        base_binary = root / ('module15'+executable_suffix)
        target_binary = root / ('bank17'+executable_suffix)
        subprocess.run([cobc,'-x','-Wall','-debug','-I',str(COURSE/'programs/copybooks'),
                        '-o',str(base_binary),str(COURSE/'programs/M15C01_BANK.cbl')],check=True)
        subprocess.run([cobc,'-x','-Wall','-debug','-std=ibm','-fno-arithmetic-osvs',
                        '-fstatic-call','-o',str(target_binary),str(PRACTICE/'BANK17.cbl')],check=True)
        for case in cases:
            rc, transaction_file = CASES[case]
            transactions = checked_input(transaction_file,28)
            base = root / (case+'-original')
            target = root / (case+'-adapter')
            base.mkdir()
            target.mkdir()
            for name, dd, records in (('bank-accounts.txt','ACCTIN',master),
                                      ('bank-transactions.txt','TXNIN',transactions)):
                (base/name).write_bytes(b'\n'.join(records)+b'\n')
                (target/dd).write_bytes(b''.join(records))
            environment = {**os.environ, 'COB_FILE_PATH':str(target)}
            environment.update({f'DD_{dd}':str(target/dd) for dd in ('ACCTIN','TXNIN',*OUTPUTS)})
            base_output = run_program(base_binary,base,rc,{**os.environ,'COB_FILE_PATH':str(base)})
            target_output = run_program(target_binary,target,rc,environment)
            if base_output != target_output:
                raise ValueError(f'{case} application status messages differ')
            base_records = {dd:text_records(base/name) for dd,(name,_) in OUTPUTS.items()}
            target_records = {dd:fixed_records(target/dd,width) for dd,(_,width) in OUTPUTS.items()}
            validate_outputs(case,base_records)
            validate_outputs(case,target_records)
            if ((target/'ACCTIN').read_bytes() != b''.join(master)
                    or (target/'TXNIN').read_bytes() != b''.join(transactions)):
                raise ValueError(f'{case} original input bytes changed')
            counts = ', '.join(f'{dd} {len(lines)}' for dd,lines in target_records.items())
            print(f'{case}: matching RC {rc} and records ({counts}).')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--cobc',default='cobc',help='GnuCOBOL compiler command for the local check')
    parser.add_argument('--case',choices=CASES,help='one fixture, or both with a local compiler')
    parser.add_argument('--observed',type=Path,help='directory containing the four ASCII DD text exports')
    args = parser.parse_args()
    if args.observed and not args.case:
        parser.error('--observed requires --case held or --case clean')
    try:
        if args.observed:
            actual = {dd:text_records(args.observed / (dd+'.txt')) for dd in OUTPUTS}
            validate_outputs(args.case, actual)
            print(f'{args.case}: all four DD exports match the fixture records.')
        else:
            compare_locally(args.cobc,[args.case] if args.case else CASES)
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        parser.exit(1,f'{error}\n')


if __name__ == '__main__':
    main()
