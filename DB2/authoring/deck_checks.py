"""Check the artifact handoff in the Db2 build, bind and run lessons."""
import re

from build_lessons import TRACK, lab_paths, load_pack
from source_checks import parameter_value, read_job


def dd(step, name):
    return next(item for item in step["dds"] if item["name"] == name)


def dsn(step, name):
    return parameter_value(dd(step, name)["parameters"], "DSN")


def tso_command(step):
    return " ".join(line.rstrip().removesuffix("-").strip()
                    for line in dd(step, "SYSTSIN")["data"])


def check_decks(number, bank):
    source_number = bank["source_module"]
    _, source_bank, _ = load_pack(source_number)
    program = next(job for job in source_bank["jobs"] if job["id"] == bank["source_lab"])
    member = program["member"]
    assert source_bank["execution"] == "embedded-cobol"

    paths = [lab_paths(number, job) for job in bank["jobs"]]
    build, bind, run = [read_job(TRACK / path[0]) for path in paths]
    cbl, lked = build["steps"]
    pkg, plan = bind["steps"]
    runner, = run["steps"]

    for step, program_name in ((cbl, "IGYCRCTL"), (lked, "IEWL"),
                               (pkg, "IKJEFT1B"), (plan, "IKJEFT1B"),
                               (runner, "IKJEFT1B")):
        assert parameter_value(step["parameters"], "PGM") == program_name
    assert "STDSQL(NO)" in cbl["parameters"] and "OUTDD(APPLOG)" in cbl["parameters"]
    assert dsn(cbl, "SYSIN").endswith(f"({member})")
    dbrm_library = dsn(cbl, "DBRMLIB").removesuffix(f"({member})")
    assert dsn(cbl, "DBRMLIB") == f"{dbrm_library}({member})"
    assert dsn(cbl, "SYSLIN") == dsn(lked, "SYSLIN")
    assert dd(lked, "SYSLIN")["concatenation"][0]["data"] == [
        "  INCLUDE DB2LIB(DSNELI)", f"  NAME {member}"
    ]
    assert lked["conditions"] == ((f"{cbl['name']}.RC = 0", True),)
    assert plan["conditions"] == ((f"{pkg['name']}.RC = 0", True),)

    package_cmd, plan_cmd, run_cmd = map(tso_command, (pkg, plan, runner))
    systems = [re.search(r"DSN SYSTEM\(([^)]+)\)", command).group(1)
               for command in (package_cmd, plan_cmd, run_cmd)]
    assert len(set(systems)) == 1
    collection = re.search(r"BIND PACKAGE\(([^)]+)\)", package_cmd).group(1)
    plan_name = re.search(r"BIND PLAN\(([^)]+)\)", plan_cmd).group(1)
    assert f"MEMBER({member})" in package_cmd and f"LIBRARY('{dbrm_library}')" in package_cmd
    assert "ACTION(ADD)" in package_cmd and "ACTION(ADD)" in plan_cmd
    assert "QUALIFIER(" in package_cmd and "SQLERROR(NOPACKAGE)" in package_cmd
    assert f"PKLIST({collection}.{member})" in plan_cmd
    assert f"RUN PROGRAM({member}) PLAN({plan_name})" in run_cmd
    assert f"LIB('{dsn(lked, 'SYSLMOD')}')" in run_cmd
    assert dd(runner, "APPLOG")["parameters"] == "SYSOUT=*"

    _, source_evidence = lab_paths(source_number, program)
    assert (TRACK / paths[-1][1]).read_bytes().splitlines() == (TRACK / source_evidence).read_bytes().splitlines()
