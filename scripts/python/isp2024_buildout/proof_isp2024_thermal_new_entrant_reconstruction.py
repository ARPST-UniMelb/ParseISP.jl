# ---
# jupyter:
#   jupytext:
#     cell_metadata_filter: -all
#     formats: scripts/python/isp2024_buildout//ipynb,scripts/python/isp2024_buildout//py:percent
#     text_representation:
#       extension: .py
#       format_name: percent
#       format_version: '1.3'
#       jupytext_version: 1.19.5
#   kernelspec:
#     display_name: .venv
#     language: python
#     name: python3
# ---

# %% [markdown]
# # ISP 2024 thermal New Entrant reconstruction
#
# ## Finding
#
# The simplest source-backed route is in the 2024 Core workbook: Dispatchable
# Built gives cumulative MW built by Core technology and subregion. Capacity and
# Dispatchable Retired provide an exact cross-check. Subtract the two named 200 MW
# hydrogen-gas projects recorded as built during the horizon, then map the remaining
# Flexible gas MW to PLEXOS OCGT options.
#
# The released PLEXOS inputs distinguish OCGT-large (265 MW) and OCGT-small
# (49 MW). Most active subregions allow only large OCGT; GG allows both sizes. The
# IASR cost tables make large OCGT cheaper in every checked scenario/year/cost-zone
# comparison. The 2023 ISP Methodology, p. 50, supplies the at-least-50%-of-a-unit
# rule for fossil builds, including OCGT. Those rules give a repeatable two-size
# reconstruction. GG's aggregate Core MW does not disclose the optimizer's actual
# large/small split, so that reconstructed split is not a released candidate-level
# PLEXOS result.
#
# Biomass has one 30 MW candidate size. Core's cumulative biomass additions are
# exact multiples of 30 MW and stay within the PLEXOS limit of three units. CCGT,
# CCGT-with-CCS and H2 reciprocating New Entrant objects have zero Max Units Built
# in the released models; no other thermal Core category has an active New Entrant
# candidate.
#
# The proof supports a simple source-backed reconstruction for all three scenarios.
# It does not claim that reconstructed GG unit counts are the optimizer's observed
# choice: Core aggregates the two sizes, and released PLEXOS XMLs contain inputs,
# not solved unit counts.

# %%
from __future__ import annotations

import math
import os
import re
import warnings
import xml.etree.ElementTree as ET
from collections import defaultdict
from datetime import date
from pathlib import Path

import pandas as pd
from openpyxl import load_workbook

warnings.filterwarnings(
    "ignore",
    message="Data Validation extension is not supported and will be removed",
    category=UserWarning,
    module="openpyxl.worksheet._reader",
)

try:
    from IPython.display import display
except ImportError:
    display = print

pd.set_option("display.max_columns", 24)
pd.set_option("display.width", 180)
pd.set_option("display.float_format", lambda value: f"{value:.6f}")

SCENARIOS = {
    "Progressive Change": (
        "2024 ISP - Progressive Change - Core.xlsx",
        "2024 ISP Model/2024 ISP Progressive Change/2024 ISP Progressive Change Model.xml",
    ),
    "Step Change": (
        "2024 ISP - Step Change - Core.xlsx",
        "2024 ISP Model/2024 ISP Step Change/2024 ISP Step Change Model.xml",
    ),
    "Green Energy Exports": (
        "2024 ISP - Green Energy Exports - Core.xlsx",
        "2024 ISP Model/2024 ISP Green Energy Exports/2024 ISP Green Energy Exports Model.xml",
    ),
}
CDP = "CDP14"
CORE_THERMAL = {
    "Black coal",
    "Brown coal",
    "Mid-merit gas",
    "Flexible gas with CCS",
    "Flexible gas",
    "Other renewable fuels",
}
CORE_KEY = ["scenario", "subregion", "core_technology", "financial_year"]
FY_RE = re.compile(r"^\d{4}-\d{2}$")
TOL = 0.05
XML_NS = "{http://tempuri.org/MasterDataSet.xsd}"
SUBREGIONS = {
    "NQ",
    "CQ",
    "GG",
    "SQ",
    "NNSW",
    "CNSW",
    "SNW",
    "SNSW",
    "VIC",
    "CSA",
    "SESA",
    "TAS",
}


def repository_root() -> Path:
    starts = [Path.cwd().resolve()]
    if "__file__" in globals():
        starts.insert(0, Path(__file__).resolve().parent)
    for start in starts:
        for candidate in (start, *start.parents):
            if (candidate / "Project.toml").is_file():
                return candidate
    raise FileNotFoundError("ParseISP repository root not found")


REPO_ROOT = repository_root()
DATA_ROOT = Path(
    os.environ.get("PISP_ISP24_DATA_ROOT", REPO_ROOT / "data" / "ISP24")
).expanduser()
DOWNLOAD = DATA_ROOT / "pisp-downloads"
IASR = DOWNLOAD / "2024-isp-inputs-and-assumptions-workbook.xlsx"
CORE_ROOT = DOWNLOAD / "Core"
assert IASR.is_file(), "2024 Inputs and Assumptions workbook is missing"
print("Edition: 2024 ISP; Core selector:", CDP)
print("Scenarios:", ", ".join(SCENARIOS))

# %% [markdown]
# ## 1. Core gives the aggregate build total directly
#
# Dispatchable Built is cumulative Core MW, not candidate-level PLEXOS output.
# For each later FY, verify Capacity = opening Capacity + cumulative Built +
# cumulative (negative) Retired. Then the New Entrant target is Core Built less
# named projects that Core records as post-baseline builds.


# %%
def read_core(path: Path, sheet: str, scenario: str) -> tuple[pd.DataFrame, list[str]]:
    wb = load_workbook(path, read_only=True, data_only=True)
    try:
        rows = list(wb[sheet].iter_rows(values_only=True))
    finally:
        wb.close()
    years = [x for x in rows[2][4:] if isinstance(x, str) and FY_RE.fullmatch(x)]
    records = []
    for row in rows[3:]:
        if row[0] != CDP or row[3] not in CORE_THERMAL:
            continue
        for j, fy in enumerate(years, 4):
            records.append(
                {
                    "scenario": scenario,
                    "subregion": str(row[2]),
                    "core_technology": str(row[3]),
                    "financial_year": fy,
                    "mw": 0.0 if row[j] is None else float(row[j]),
                }
            )
    df = pd.DataFrame(records)
    if df.empty or df.duplicated(CORE_KEY).any():
        raise AssertionError(f"Missing or duplicate {CDP} keys in {sheet}")
    return df, years


core = {
    sheet: {} for sheet in ("Capacity", "Dispatchable Built", "Dispatchable Retired")
}
core_years = {}
for scenario, (core_name, _) in SCENARIOS.items():
    path = CORE_ROOT / core_name
    for sheet, by_scenario in core.items():
        by_scenario[scenario], years = read_core(path, sheet, scenario)
        if sheet == "Capacity":
            core_years[scenario] = years

capacity = pd.concat(core["Capacity"].values(), ignore_index=True)
built = pd.concat(core["Dispatchable Built"].values(), ignore_index=True)
retired = pd.concat(core["Dispatchable Retired"].values(), ignore_index=True)
opening_year = {s: min(ys, key=lambda x: int(x[:4])) for s, ys in core_years.items()}
opening = pd.concat(
    [
        capacity[(capacity.scenario == s) & (capacity.financial_year == fy)]
        for s, fy in opening_year.items()
    ],
    ignore_index=True,
)[["scenario", "subregion", "core_technology", "mw"]].rename(
    columns={"mw": "opening_mw"}
)
moves = (
    built.merge(
        retired, on=CORE_KEY, suffixes=("_built", "_retired"), validate="one_to_one"
    )
    .merge(capacity, on=CORE_KEY, validate="one_to_one")
    .merge(
        opening, on=["scenario", "subregion", "core_technology"], validate="many_to_one"
    )
)
moves["error_mw"] = moves.mw - moves.opening_mw - moves.mw_built - moves.mw_retired
core_check = moves.groupby("scenario", as_index=False).agg(
    checked_fy_rows=("error_mw", "size"),
    maximum_absolute_error_mw=("error_mw", lambda x: x.abs().max()),
)
assert core_check.maximum_absolute_error_mw.max() <= TOL
display(core_check)

# %% [markdown]
# ## 2. Subtract named thermal projects built during the horizon
#
# IASR and PLEXOS identify SA Hydrogen Turbine (CSA, 200 MW, 1 December 2025) and
# Kogan Gas (SQ, 200 MW, 1 July 2026). Their dated PLEXOS Units records align with
# the corresponding Core Built increments. The other named and retired capacity is
# already represented in Core's opening stock or movement outputs.


# %%
def rows(root: ET.Element, table: str) -> list[dict[str, str]]:
    return [
        {c.tag.removeprefix(XML_NS): c.text or "" for c in row}
        for row in root.findall(XML_NS + table)
    ]


def property_reader(path: Path):
    root = ET.parse(path).getroot()
    objects = {
        int(r["object_id"]): r
        for r in rows(root, "t_object")
        if r.get("class_id") == "2"
    }
    prop_rows = rows(root, "t_property")
    properties = {int(r["property_id"]): r for r in prop_rows}
    system = {
        int(r["membership_id"]): int(r["child_object_id"])
        for r in rows(root, "t_membership")
        if r.get("parent_class_id") == "1" and r.get("child_class_id") == "2"
    }
    starts = {
        int(r["data_id"]): date.fromisoformat(r["date"][:10])
        for r in rows(root, "t_date_from")
    }
    ends = {
        int(r["data_id"]): date.fromisoformat(r["date"][:10])
        for r in rows(root, "t_date_to")
    }
    data = defaultdict(lambda: defaultdict(list))
    for r in rows(root, "t_data"):
        oid = system.get(int(r["membership_id"]))
        p = properties.get(int(r["property_id"]))
        if (
            oid is None
            or p is None
            or p["name"] not in {"Units", "Max Capacity", "Max Units Built"}
        ):
            continue
        did = int(r["data_id"])
        data[oid][p["name"]].append((starts.get(did), ends.get(did), float(r["value"])))
    # The released Core parser treats an absent effective-dated property record as
    # zero; PLEXOS class defaults can be sentinel values (for example 1e30).
    defaults = {name: 0.0 for name in ("Units", "Max Capacity", "Max Units Built")}

    def at(oid: int, name: str, when: date) -> float:
        active = [
            (start or date.min, value)
            for start, end, value in data[oid][name]
            if (start is None or start <= when) and (end is None or when <= end)
        ]
        if not active:
            return defaults.get(name, 0.0)
        latest = max(start for start, _ in active)
        values = {value for start, value in active if start == latest}
        if len(values) != 1:
            raise AssertionError(
                f"Conflicting PLEXOS {name} values for {objects[oid]['name']}"
            )
        return values.pop()

    return objects, at


def fy_end(fy: str) -> date:
    return date(int(fy[:4]) + 1, 6, 30)


projects = {
    "SA Hydrogen Turbine": ("CSA", "Flexible gas"),
    "Kogan Gas": ("SQ", "Flexible gas"),
}
source_project_rows = {}
wb = load_workbook(IASR, read_only=True, data_only=True)
try:
    summary_rows = list(wb["Existing Gen Data Summary"].iter_rows(values_only=True))
finally:
    wb.close()
for name in projects:
    matches = [r for r in summary_rows if len(r) > 7 and r[1] == name]
    if len(matches) != 1:
        raise AssertionError(f"Expected one IASR source row for {name}")
    source_project_rows[name] = {
        "subregion": matches[0][4],
        "capacity_mw": float(matches[0][7]),
        "technology": matches[0][6],
    }
    assert source_project_rows[name]["subregion"] == projects[name][0]

project_rows = []
candidate_rows = []
candidate_core = {
    "OCGT Large": "Flexible gas",
    "OCGT Small": "Flexible gas",
    "Biomass": "Other renewable fuels",
    "CCGT": "Mid-merit gas",
    "CCGT with CCS": "Flexible gas with CCS",
    "H2 Reciprocating Engine": None,
}
for scenario, (_, model_name) in SCENARIOS.items():
    model_path = DOWNLOAD / model_name
    objs, at = property_reader(model_path)
    by_name = {o["name"]: oid for oid, o in objs.items()}
    for name, (subregion, core_tech) in projects.items():
        oid = by_name[name]
        for fy in core_years[scenario][1:]:
            when = fy_end(fy)
            units = at(oid, "Units", when)
            cap = at(oid, "Max Capacity", when)
            if units > 0 and not math.isclose(
                cap, source_project_rows[name]["capacity_mw"], abs_tol=1e-6
            ):
                raise AssertionError(
                    f"IASR/PLEXOS capacity mismatch: {name}, Core FY {fy}, "
                    f"IASR={source_project_rows[name]['capacity_mw']}, PLEXOS={cap}"
                )
            project_rows.append(
                {
                    "scenario": scenario,
                    "subregion": subregion,
                    "core_technology": core_tech,
                    "financial_year": fy,
                    "project": name,
                    "project_mw": units * cap,
                }
            )
    for oid, obj in objs.items():
        for suffix, core_tech in candidate_core.items():
            ending = " " + suffix
            if not obj["name"].endswith(ending):
                continue
            subregion = obj["name"][: -len(ending)]
            if subregion not in SUBREGIONS:
                continue
            size = at(oid, "Max Capacity", date(2052, 6, 30))
            for fy in core_years[scenario][1:]:
                candidate_rows.append(
                    {
                        "scenario": scenario,
                        "subregion": subregion,
                        "candidate": suffix,
                        "core_technology": core_tech,
                        "financial_year": fy,
                        "unit_size_mw": size,
                        "max_units_built": at(oid, "Max Units Built", fy_end(fy)),
                    }
                )
            break

projects_df = pd.DataFrame(project_rows)
options = pd.DataFrame(candidate_rows)
if projects_df.empty or options.empty:
    raise AssertionError("Missing named-project or candidate PLEXOS data")
fixed = projects_df.groupby(CORE_KEY, as_index=False).project_mw.sum()
targets = built.merge(fixed, on=CORE_KEY, how="left", validate="one_to_one")
targets["project_mw"] = targets.project_mw.fillna(0.0)
targets["new_entrant_mw"] = targets.mw - targets.project_mw
if targets.new_entrant_mw.min() < -TOL:
    raise AssertionError("Named project subtraction exceeds Core built MW")
targets.loc[targets.new_entrant_mw.abs() <= TOL, "new_entrant_mw"] = 0.0
project_starts = (
    projects_df[projects_df.project_mw > 0]
    .groupby(["scenario", "project", "subregion"], as_index=False)
    .agg(
        first_core_fy=("financial_year", lambda x: min(x, key=lambda fy: int(fy[:4]))),
        named_mw=("project_mw", "max"),
    )
)
for row in project_starts.itertuples(index=False):
    core_built_mw = built.loc[
        (built.scenario == row.scenario)
        & (built.subregion == row.subregion)
        & (built.core_technology == "Flexible gas")
        & (built.financial_year == row.first_core_fy),
        "mw",
    ].iloc[0]
    assert math.isclose(core_built_mw, row.named_mw, abs_tol=TOL)
print("Named project MW and first Core Built FY:")
display(project_starts)

# %% [markdown]
# ## 3. Candidate sizes, active options and limits
#
# Evaluate each PLEXOS limit at the matching Core FY end date. Max Units Built is an
# upper limit, not an actual build. IASR standard sizes and PLEXOS Max Capacity must
# agree. Only GG should have both OCGT sizes active.


# %%
def read_iasr_sizes() -> dict[str, float]:
    wb = load_workbook(IASR, read_only=True, data_only=True)
    try:
        rows0 = list(wb["Maximum capacity"].iter_rows(values_only=True))
    finally:
        wb.close()
    wanted = {
        "OCGT (small GT)",
        "OCGT (large GT)",
        "CCGT",
        "CCGT with CCS",
        "Biomass",
        "Hydrogen reciprocating engines",
    }
    result = {}
    for r in rows0:
        if (
            len(r) < 33
            or not isinstance(r[29], str)
            or not isinstance(r[30], (int, float))
        ):
            continue
        name = re.sub(r"\s+\d+$", "", r[29].strip())
        if name in wanted:
            result[name] = float(r[30])
    return result


sizes = read_iasr_sizes()
expected_sizes = {
    "OCGT (small GT)": 49.0,
    "OCGT (large GT)": 265.0,
    "CCGT": 409.0,
    "CCGT with CCS": 409.0,
    "Biomass": 30.0,
    "Hydrogen reciprocating engines": 17.6,
}
for name, expected in expected_sizes.items():
    assert math.isclose(sizes[name], expected, abs_tol=1e-9)

candidate_iasr = {
    "OCGT Large": "OCGT (large GT)",
    "OCGT Small": "OCGT (small GT)",
    "Biomass": "Biomass",
    "CCGT": "CCGT",
    "CCGT with CCS": "CCGT with CCS",
    "H2 Reciprocating Engine": "Hydrogen reciprocating engines",
}
options["iasr_unit_size_mw"] = options.candidate.map(
    lambda name: sizes[candidate_iasr[name]]
)
assert (options.unit_size_mw - options.iasr_unit_size_mw).abs().max() < 1e-9
options["active"] = options.max_units_built > 0
active_options = (
    options[options.active]
    .groupby(["scenario", "candidate", "subregion"], as_index=False)
    .agg(
        unit_size_mw=("unit_size_mw", "first"),
        first_available_fy=(
            "financial_year",
            lambda x: min(x, key=lambda fy: int(fy[:4])),
        ),
        last_available_fy=(
            "financial_year",
            lambda x: max(x, key=lambda fy: int(fy[:4])),
        ),
        maximum_units_allowed=("max_units_built", "max"),
    )
)
flex = active_options[active_options.candidate.isin(["OCGT Large", "OCGT Small"])]
both = flex.groupby(["scenario", "subregion"]).candidate.nunique()
both = both[both > 1]
assert set(both.index.get_level_values("subregion")) == {"GG"}
inactive_limits = options.groupby("candidate").max_units_built.max()
for candidate in ("CCGT", "CCGT with CCS", "H2 Reciprocating Engine"):
    assert inactive_limits[candidate] == 0
active_summary = active_options.groupby(["scenario", "candidate"], as_index=False).agg(
    unit_size_mw=("unit_size_mw", "first"),
    active_subregions=("subregion", lambda values: ", ".join(sorted(values))),
    first_available_fy=(
        "first_available_fy",
        lambda values: min(values, key=lambda fy: int(fy[:4])),
    ),
    maximum_units_allowed=("maximum_units_allowed", "max"),
)
print(
    "Active candidate sizes and zones; CCGT, CCGT-with-CCS and H2 reciprocating limits are zero:"
)
display(active_summary.sort_values(["scenario", "candidate"]))

# %% [markdown]
# ## 4. Source-backed OCGT cost order
#
# Compare build cost multiplied by the technology-specific locational factor, plus
# regional connection cost. The workbook has 3 scenarios, 32 years and 15 cost
# zones. Connection costs are equal for the two OCGT sizes in each region.


# %%
def check_cost_order() -> tuple[pd.DataFrame, pd.DataFrame]:
    wb = load_workbook(IASR, read_only=True, data_only=True)
    try:
        build_rows = list(wb["Build costs"].iter_rows(values_only=True))
        loc_rows = list(wb["Locational Cost Factors"].iter_rows(values_only=True))
        conn_rows = list(wb["Connection cost"].iter_rows(values_only=True))
    finally:
        wb.close()
    years = [x for x in build_rows[80][3:] if isinstance(x, str) and FY_RE.fullmatch(x)]
    build_cost = {}
    for r in build_rows:
        if (
            len(r) > 3
            and r[1] in {"OCGT (small GT)", "OCGT (large GT)"}
            and r[2] in SCENARIOS
        ):
            build_cost[(r[2], r[1])] = dict(
                zip(years, [float(x) for x in r[3 : 3 + len(years)]], strict=True)
            )
    factors = {
        r[1]: (float(r[2]), float(r[3]))
        for r in loc_rows[55:70]
        if isinstance(r[1], str)
        and isinstance(r[2], (int, float))
        and isinstance(r[3], (int, float))
    }
    connection = {
        r[1]: (float(r[4]), float(r[5]))
        for r in conn_rows[59:64]
        if isinstance(r[1], str)
        and isinstance(r[4], (int, float))
        and isinstance(r[5], (int, float))
    }
    records = []
    for scenario in SCENARIOS:
        for zone, (small_factor, large_factor) in factors.items():
            region = zone.split()[0]
            small_connection, large_connection = connection[region]
            if not math.isclose(small_connection, large_connection, abs_tol=1e-9):
                raise AssertionError(f"Unequal OCGT connection costs in {region}")
            for year in years:
                small = (
                    build_cost[(scenario, "OCGT (small GT)")][year] * small_factor
                    + small_connection
                )
                large = (
                    build_cost[(scenario, "OCGT (large GT)")][year] * large_factor
                    + large_connection
                )
                records.append(
                    {
                        "scenario": scenario,
                        "zone": zone,
                        "year": year,
                        "small_cost": small,
                        "large_cost": large,
                        "large_small_ratio": large / small,
                    }
                )
    compared = pd.DataFrame(records)
    cheaper = compared.large_cost < compared.small_cost
    if not cheaper.all():
        raise AssertionError(
            "Large OCGT is not cheaper in every source-cost comparison"
        )
    summary = pd.DataFrame(
        [
            {
                "comparisons": len(compared),
                "large_cheaper": int(cheaper.sum()),
                "minimum_large_small_ratio": compared.large_small_ratio.min(),
                "maximum_large_small_ratio": compared.large_small_ratio.max(),
            }
        ]
    )
    return summary, compared


cost_summary, cost_rows = check_cost_order()
assert len(cost_rows) == 3 * 32 * 15
display(cost_summary)

# %% [markdown]
# ## 5. Reconstruct unit counts
#
# Single-size OCGT zones round the still-unrepresented MW to 265 MW using the
# methodology's 50% threshold. GG assigns complete 265 MW units first and then
# half-up rounds the 49 MW remainder. Biomass is checked as exact 30 MW units; the
# fossil rule is not applied to it.


# %%
def half_up(value: float) -> int:
    return math.floor(value + 0.5 + 1e-10)


def active_option(scenario: str, subregion: str, candidate: str, fy: str):
    rows0 = options[
        (options.scenario == scenario)
        & (options.subregion == subregion)
        & (options.candidate == candidate)
        & (options.financial_year == fy)
    ]
    if rows0.empty or float(rows0.iloc[0].max_units_built) <= 0:
        return None
    row = rows0.iloc[0]
    return float(row.unit_size_mw), float(row.max_units_built)


unit_rows = []
flex_targets = targets[targets.core_technology == "Flexible gas"]
for (scenario, subregion), group in flex_targets.groupby(
    ["scenario", "subregion"], sort=True
):
    group = group.sort_values(
        "financial_year", key=lambda x: x.map(lambda fy: int(fy[:4]))
    )
    n_large = n_small = 0
    represented = previous_target = 0.0
    for r in group.itertuples(index=False):
        target = float(r.new_entrant_mw)
        if target < previous_target - TOL:
            raise AssertionError(
                f"Cumulative Flexible gas target decreases: {scenario}/{subregion}"
            )
        large = active_option(scenario, subregion, "OCGT Large", r.financial_year)
        small = active_option(scenario, subregion, "OCGT Small", r.financial_year)
        required = max(target - represented, 0.0)
        add_large = add_small = 0
        if required > TOL:
            if large and small:
                add_large = math.floor((required + 1e-10) / large[0])
                add_small = half_up((required - add_large * large[0]) / small[0])
            elif large:
                add_large = half_up(required / large[0])
            elif small:
                add_small = half_up(required / small[0])
            else:
                raise AssertionError(
                    f"No active OCGT option for positive Core target: {scenario}/{subregion}"
                )
        n_large += add_large
        n_small += add_small
        if (n_large and not large) or (n_small and not small):
            raise AssertionError("Reconstructed OCGT count has no active candidate")
        if (large and n_large > large[1]) or (small and n_small > small[1]):
            raise AssertionError("Reconstructed OCGT count exceeds Max Units Built")
        represented = (
            n_large * sizes["OCGT (large GT)"] + n_small * sizes["OCGT (small GT)"]
        )
        unit_rows.append(
            {
                "scenario": scenario,
                "subregion": subregion,
                "financial_year": r.financial_year,
                "target_mw": target,
                "large_units": n_large,
                "small_units": n_small,
                "represented_mw": represented,
                "rounding_error_mw": represented - target,
            }
        )
        previous_target = target
unitisation = pd.DataFrame(unit_rows)

biomass_rows = []
bio_targets = targets[targets.core_technology == "Other renewable fuels"]
for (scenario, subregion), group in bio_targets.groupby(
    ["scenario", "subregion"], sort=True
):
    group = group.sort_values(
        "financial_year", key=lambda x: x.map(lambda fy: int(fy[:4]))
    )
    for r in group.itertuples(index=False):
        target = float(r.new_entrant_mw)
        option = active_option(scenario, subregion, "Biomass", r.financial_year)
        count = half_up(target / sizes["Biomass"])
        if abs(count * sizes["Biomass"] - target) > TOL:
            raise AssertionError("Core biomass build is not an exact 30 MW multiple")
        if count and (not option or count > option[1]):
            raise AssertionError(
                "Biomass build exceeds or lacks its active PLEXOS limit"
            )
        biomass_rows.append(
            {
                "scenario": scenario,
                "subregion": subregion,
                "financial_year": r.financial_year,
                "target_mw": target,
                "biomass_units": count,
                "represented_mw": count * sizes["Biomass"],
                "rounding_error_mw": count * sizes["Biomass"] - target,
            }
        )
biomass = pd.DataFrame(biomass_rows)

# A positive target in these Core groups would indicate a missing candidate or named
# addition. The released PLEXOS models have no active New Entrant build limit for them.
no_candidate = targets[
    targets.core_technology.isin(
        {"Black coal", "Brown coal", "Mid-merit gas", "Flexible gas with CCS"}
    )
]
if (no_candidate.new_entrant_mw.abs() > TOL).any():
    raise AssertionError(
        "Positive build remains in a thermal Core group without an active candidate"
    )
if (unitisation.small_units > 0).any():
    assert set(unitisation.loc[unitisation.small_units > 0, "subregion"]) == {"GG"}
assert (biomass.rounding_error_mw.abs() <= TOL).all()

final_rows = []
for table, count_cols in (
    (unitisation, ("large_units", "small_units")),
    (biomass, ("biomass_units",)),
):
    for (scenario, subregion), group in table.groupby(
        ["scenario", "subregion"], sort=True
    ):
        final = group.sort_values(
            "financial_year", key=lambda x: x.map(lambda fy: int(fy[:4]))
        ).iloc[-1]
        final_rows.append(
            {
                "scenario": scenario,
                "subregion": subregion,
                "candidate_group": "Flexible gas / OCGT"
                if "large_units" in group
                else "Biomass",
                "final_fy": final.financial_year,
                "final_target_mw": final.target_mw,
                "represented_mw": final.represented_mw,
                "rounding_error_mw": final.rounding_error_mw,
                "large_units": final.get("large_units", 0),
                "small_units": final.get("small_units", 0),
                "biomass_units": final.get("biomass_units", 0),
            }
        )
final_reconstruction = pd.DataFrame(final_rows)
display(final_reconstruction[final_reconstruction.final_target_mw > TOL])

rounding_summary = []
for scenario in SCENARIOS:
    f = unitisation[unitisation.scenario == scenario]
    b = biomass[biomass.scenario == scenario]
    rounding_summary.append(
        {
            "scenario": scenario,
            "positive_ocgt_fy_rows": int((f.target_mw > TOL).sum()),
            "max_abs_ocgt_rounding_error_mw": float(f.rounding_error_mw.abs().max()),
            "positive_biomass_fy_rows": int((b.biomass_units > 0).sum()),
            "max_abs_biomass_error_mw": float(b.rounding_error_mw.abs().max()),
        }
    )
display(pd.DataFrame(rounding_summary))
assert unitisation.rounding_error_mw.abs().max() <= sizes["OCGT (large GT)"] / 2 + TOL

# %% [markdown]
# ## Conclusion
#
# A two-size 2024 thermal reconstruction is feasible: Core cumulative Built MW,
# less the two named hydrogen-gas additions, supplies the New Entrant total. Active
# PLEXOS options are OCGT-large alone outside GG, both OCGT sizes in GG, and one
# 30 MW Biomass size in five subregions. Core biomass MW matches integer units and
# all reconstructed counts fit the PLEXOS limits.
#
# Core does not publish the solved OCGT-large/small count in GG. The reported count
# is a deterministic reconstruction using 2024 source costs and the 50% method, not
# an observed optimizer choice.

# %%
print(
    "Conclusion: 2024 thermal New Entrant MW can be reconstructed with a simple, source-backed two-size rule."
)
print(
    "Only GG has both OCGT sizes active; its exact solved unit split is not in the released Core/XML inputs."
)
print(
    "GG reconstruction: 265 MW large first, then 49 MW small remainder; fossil threshold: 50% (2023 ISP Methodology, p. 50)."
)
print("Biomass: exact 30 MW units, checked against Max Units Built.")
