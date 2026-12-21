"""Recompute the fixed-record fixtures used by the DFSORT and ICETOOL labs.

Only the control forms in the course decks are understood. Unsupported forms
fail the check. This is not a host sort, allocation test or syntax converter.
"""
from collections import defaultdict
from itertools import groupby, product
import re

from source_checks import parameter_parts, parameter_value


def directives(lines):
    pending = ''
    cards = defaultdict(list)
    for line in lines:
        card = line.strip()
        if not card or card.startswith('*'):
            continue
        pending += card
        if card.endswith(','):
            continue
        keyword, operands = pending.split(maxsplit=1)
        cards[keyword].append(operands)
        pending = ''
    assert not pending, 'Unfinished teaching control statement'
    return cards


def group(operands):
    assert operands.startswith('(') and operands.endswith(')'), operands
    return parameter_parts(operands[1:-1])


def field(record, start, length):
    offset, width = int(start)-1, int(length)
    assert offset >= 0 and width > 0 and offset+width <= len(record), (record, start, length)
    return record[offset:offset+width]


def character(operand):
    assert operand.startswith("C'") and operand.endswith("'"), operand
    return operand[2:-1].replace("''", "'")


def select(records, test):
    if test is None:
        return list(records)
    start, length, fmt, comparison, value = group(test)
    assert fmt == 'CH' and comparison == 'EQ', test
    return [record for record in records if field(record, start, length) == character(value)]


def build(record, specification):
    operands = iter(group(specification))
    return ''.join(character(first) if first.startswith("C'")
                   else field(record, first, next(operands)) for first in operands)


def reformat(records, operands):
    if operands.startswith('BUILD='):
        return [build(record, parameter_value(operands, 'BUILD')) for record in records]
    clauses = parameter_parts(operands)
    assert len(clauses) == 2 and all(clause.startswith('IFTHEN=') for clause in clauses), operands
    default, conditional = (clause[len('IFTHEN=('):-1] for clause in clauses)
    assert parameter_value(default, 'WHEN') == 'INIT', operands

    def overlay(record, clause):
        [item] = group(parameter_value(clause, 'OVERLAY'))
        start, constant = item.split(':', 1)
        offset, text = int(start)-1, character(constant)
        assert 0 <= offset < len(record), clause
        return record[:offset] + text + record[offset+len(text):]

    initialized = [overlay(record, default) for record in records]
    condition = parameter_value(conditional, 'WHEN')
    assert condition is not None
    return [overlay(record, conditional) if select([record], condition) else record
            for record in initialized]


def sort_fields(operands):
    parts = group(parameter_value(operands, 'FIELDS'))
    assert parts and len(parts) % 4 == 0, operands
    return list(zip(parts[::4], parts[1::4], parts[2::4], parts[3::4]))


def order(records, fields):
    ordered = list(records)
    for start, length, fmt, direction in reversed(fields):
        assert fmt in ('CH', 'ZD') and direction in ('A', 'D'), fields
        def key(record):
            value = field(record, start, length)
            return value.encode('cp037') if fmt == 'CH' else int(value)
        ordered.sort(key=key, reverse=direction == 'D')
    return ordered


def key_values(record, fields):
    return tuple(field(record, start, length) for start,length,_,_ in fields)


def merge_inputs(inputs, fields):
    combined = []
    for records in inputs:
        assert order(records, fields) == records, 'MERGE requires ordered teaching inputs'
        combined.extend(records)
    return order(combined, fields)


def sum_groups(records, keys, operands):
    start, length, fmt = group(parameter_value(operands, 'FIELDS'))
    assert fmt == 'ZD', operands
    offset, width = int(start)-1, int(length)
    totals = []
    for _, rows in groupby(records, lambda record: key_values(record, keys)):
        first, *rest = rows
        total = sum(int(field(record, start, length)) for record in [first, *rest])
        value = f'{total:0{width}d}'
        assert total >= 0 and len(value) == width, 'SUM fixture exceeds its unsigned field'
        totals.append(first[:offset]+value+first[offset+width:])
    return totals


def joined_records(cards, read):
    assert cards['JOIN'] == ['UNPAIRED,F1,F2'], cards['JOIN']
    sides = []
    for side in ('F1','F2'):
        [operands] = [card for card in cards['JOINKEYS'] if parameter_value(card, 'FILE') == side]
        start, length, direction = group(parameter_value(operands, 'FIELDS'))
        assert direction == 'A', operands
        rows = defaultdict(list)
        for record in read('SORTJN'+side):
            rows[field(record, start, length)].append(record)
        sides.append(rows)
    left, right = sides
    [operands] = cards['REFORMAT']
    indicator, left_pos, left_length, right_pos, right_length = group(parameter_value(operands, 'FIELDS'))
    assert indicator == '?' and left_pos.startswith('F1:') and right_pos.startswith('F2:'), operands
    fill = character(parameter_value(operands, 'FILL'))
    assert len(fill) == 1, operands
    joined = []
    for key in sorted(left.keys() | right.keys(), key=lambda value: value.encode('cp037')):
        for first, second in product(left.get(key, [None]), right.get(key, [None])):
            f1 = field(first, left_pos[3:], left_length) if first is not None else fill*int(left_length)
            f2 = field(second, right_pos[3:], right_length) if second is not None else fill*int(right_length)
            mark = 'B' if first is not None and second is not None else '1' if first is not None else '2'
            joined.append(mark+f1+f2)
    return joined


def output_groups(records, groups):
    written = {}
    used = set()
    for operands in groups:
        name = parameter_value(operands, 'FNAMES')
        assert name and name not in written, operands
        selector = parameter_value(operands, 'INCLUDE')
        projection = parameter_value(operands, 'BUILD')
        if 'SAVE' in parameter_parts(operands):
            assert operands == groups[-1] and selector is None, operands
            chosen = [record for index, record in enumerate(records) if index not in used]
        else:
            assert selector, operands
            positions = [index for index, record in enumerate(records) if select([record], selector)]
            used.update(positions)
            chosen = [records[index] for index in positions]
        written[name] = [build(record, projection) for record in chosen] if projection else chosen
    return written


def dfsort_fixture(dds, read):
    cards = directives(dds['SYSIN']['data'])
    supported = {'INCLUDE','INREC','SORT','MERGE','SUM','OPTION','OUTREC','OUTFIL','JOINKEYS','JOIN','REFORMAT'}
    assert cards.keys() <= supported, cards.keys() - supported
    options = {part for card in cards.get('OPTION', []) for part in parameter_parts(card)}
    if 'MERGE' in cards:
        [operands] = cards['MERGE']
        keys = sort_fields(operands)
        records = merge_inputs([read('SORTIN01'), read('SORTIN02')], keys)
        if 'SUM' in cards:
            assert 'ZDPRINT' in options
            [operands] = cards['SUM']
            records = sum_groups(records, keys, operands)
    else:
        assert 'SUM' not in cards, 'SUM in these labs is exercised with MERGE'
        records = joined_records(cards, read) if 'JOINKEYS' in cards else read('SORTIN')
        if 'INCLUDE' in cards:
            [operands] = cards['INCLUDE']
            records = select(records, parameter_value(operands, 'COND'))
        if 'INREC' in cards:
            [operands] = cards['INREC']
            records = reformat(records, operands)
        if 'SORT' in cards:
            [operands] = cards['SORT']
            keys = sort_fields(operands)
            records = order(records, keys)
            if 'EQUALS' not in options:
                for _, tied in groupby(records, lambda record: key_values(record, keys)):
                    assert len(set(tied)) == 1, 'Distinct equal-key lab rows require explicit stable ordering'
        else:
            assert 'COPY' in options, cards
    if 'OUTREC' in cards:
        [operands] = cards['OUTREC']
        records = reformat(records, operands)
    if 'OUTFIL' in cards:
        return output_groups(records, cards['OUTFIL'])
    return {'SORTOUT':records}


def icetool_fixture(dds, read):
    written = {}
    rc = 0
    pending = ''
    for card in dds['TOOLIN']['data']:
        card = card.strip()
        if not card or card.startswith('*'):
            continue
        if card.endswith('-'):
            pending += card[:-1].rstrip()+' '
            continue
        match = re.fullmatch(
            r"COUNT FROM\((\w+)\)(?: USING\((\w+)\))? (?:WRITE\((\w+)\) TEXT\('([^']*)'\) DIGITS\((\d+)\)|(NOTEMPTY RC4))",
            pending+card)
        assert match, ('Unsupported teaching ICETOOL control', pending+card)
        pending = ''
        source, control, ddname, label, width, threshold = match.groups()
        records = read(source)
        if control:
            filter_cards = directives(dds[control+'CNTL']['data'])
            assert filter_cards.keys() == {'INCLUDE'}, filter_cards
            [operands] = filter_cards['INCLUDE']
            records = select(records, parameter_value(operands, 'COND'))
        if threshold:
            rc = max(rc, 4 if records else 0)
        else:
            count = f'{len(records):0{int(width)}d}'
            assert len(count) == int(width), card
            written[ddname] = [label+count]
    assert not pending, 'Unfinished teaching ICETOOL operator'
    return written, rc
