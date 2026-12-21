"""Check utility lab deck controls, recovery handoffs and fixture evidence."""
import re

from build_lessons import TRACK, lab_paths, lab_sources
from deck_checks import dd
from fixture import fixture_rows
from source_checks import parameter_value, read_job


def control_text(step):
    records = dd(step, "SYSIN")["data"]
    return " ".join(record.strip().upper() for record in records if record.strip())


def matches(pattern, text):
    match = re.search(pattern, text)
    assert match, (pattern, text)
    return match[1]


def check_utility_labs(number, bank):
    controls = {}
    subsystems = set()
    utility_ids = set()
    accounts = fixture_rows()["BANK_ACCOUNT"]
    opening_snapshot = "\n".join(["ACCOUNT_ID|BALANCE", *(
        f"{account}|{balance:.2f}" for account, _, balance in accounts
    )])
    opening_total = f"ACTUAL_ROWS|OPENING_TOTAL\n{len(accounts)}|{sum(balance for _, _, balance in accounts):.2f}"
    companions = []

    for lab_index, job in enumerate(bank["jobs"]):
        _, output_path = lab_paths(number, job)
        output = (TRACK / output_path).read_text(encoding="ascii")
        assert (opening_total if lab_index == 1 else opening_snapshot) in output, output_path
        companion, = [path for path, _ in lab_sources(number, job) if path.suffix == ".sql"]
        companions.append(" ".join((TRACK / companion).read_text(encoding="ascii").upper().split()))
        for path, _ in lab_sources(number, job):
            if path.suffix != ".jcl":
                continue
            for step in read_job(TRACK / path)["steps"]:
                parameters = step["parameters"]
                assert parameter_value(parameters, "PGM") == "DSNUTILB", path
                subsystem, utility_id = parameter_value(parameters, "PARM").split(",")[:2]
                assert utility_id not in utility_ids, (path, utility_id)
                utility_ids.add(utility_id)
                subsystems.add(subsystem)
                dd(step, "SYSPRINT")
                control = control_text(step)
                operation = control.split()[0]
                assert operation not in controls, (path, operation)
                controls[operation] = (control, step)

    assert len(subsystems) == 1
    assert {"UNLOAD", "RUNSTATS", "COPY", "RECOVER"} <= controls.keys()

    unload, unload_step = controls["UNLOAD"]
    table = matches(r"\bFROM TABLE\s+(\w+\.M14_\w+)", unload)
    for keyword in ("UNLDDN", "PUNCHDDN"):
        name = matches(rf"\b{keyword}\s*\(?\s*([A-Z0-9]+)\b", unload)
        dd(unload_step, name)

    copy, copy_step = controls["COPY"]
    object_name = matches(r"\bCOPY TABLESPACE\s+(\w+\.\w+)", copy)
    assert "FULL YES" in copy, copy
    copy_dd = matches(r"\bCOPYDDN\s*\(?\s*([A-Z0-9]+)\b", copy)
    copy_dsn = parameter_value(dd(copy_step, copy_dd)["parameters"], "DSN")
    assert copy_dsn
    stats = controls["RUNSTATS"][0]
    assert f"RUNSTATS TABLESPACE {object_name}" in stats, stats
    recover = controls["RECOVER"][0]
    assert f"RECOVER TABLESPACE {object_name}" in recover, recover
    assert matches(r"\bTOCOPY\s+['\"]?([A-Z0-9.]+)", recover) == copy_dsn
    if "REBUILD" in controls:
        rebuild, rebuild_step = controls["REBUILD"]
        assert f"TABLESPACE {object_name}" in rebuild, rebuild
        recover_step = controls["RECOVER"][1]["name"]
        assert rebuild_step["conditions"] == ((f"{recover_step}.RC = 0", True),), rebuild_step["name"]

    setup, verify_stats, verify_recovery = companions
    owner, member = table.split(".")
    database, space = object_name.split(".")
    assert f"CREATE TABLE {table}" in setup and f"IN {object_name}" in setup, setup
    assert "FROM ZTRAIN.BANK_ACCOUNT" in setup, setup
    assert f"FROM {table}" in verify_stats and "FROM SYSIBM.SYSTABLES" in verify_stats
    assert f"CREATOR = '{owner}' AND NAME = '{member}'" in verify_stats
    assert f"DBNAME = '{database}' AND TSNAME = '{space}'" in verify_stats
    assert f"DSNAME = '{copy_dsn}'" in verify_recovery and "FROM SYSIBM.SYSCOPY" in verify_recovery
    assert f"DBNAME = '{database}' AND TSNAME = '{space}'" in verify_recovery
    assert f"UPDATE {table}" in verify_recovery
