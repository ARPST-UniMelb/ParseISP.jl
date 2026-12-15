# ---
# jupyter:
#   jupytext:
#     cell_metadata_filter: -all
#     formats: scripts/python/scratch//ipynb,scripts/python/scratch//py:percent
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
# # ISP 2026 ESS — New Entrant installed-stock reconstruction proof
#
# The Core-minus-named matrix reports residual utility-scale ESS capacity.
# Released AEMO PLEXOS data constrain ODP candidate availability and duration.
# This analysis identifies New Entrant installed stock per FY; it does not write
# ParseISP output tables.
#
# `ESS.csv` and `ESS_*_sched` represent installed capability stock. For each FY
# independently,
#
# \[
# P^*_t=P^{Core}_t-P^{named}_t,\qquad E^*_t=E^{Core}_t-E^{named}_t,
# \]
#
# and the non-negative installed MW `x_{g,t}` of each physical output group `g`
# is identified from `P^*_t`, `E^*_t`, and the candidates buildable in FY `t`.
# FY `t` is not rolled forward from FY `t−1`. The stock identity
#
# \[
# x_{g,t}=x_{g,t-1}+b_{g,t}-r_{g,t}
# \]
#
# is a validation check, not the schedule generator. Gross build `b` and gross
# retirement `r` are event data, not capability. Candidate identity is retained
# only where source constraints require it and is not fabricated merely to
# construct ESS capability schedules.
#
# Negative values are permitted only in **changes** such as `Δpmax`, `Δlmax`,
# and `Δemax`. The annual installed schedules are non-negative.
#
# Evidence covers two scopes:
#
# **Level A — ODP / released PLEXOS model**
#
# 1. Which IASR storage classes are actually buildable in the published ODP XML,
#    and in particular are 1 h BESS or generic 10 h PHES enabled?
# 2. After named storage is removed, can ODP New Entrant BESS be split exactly
#    into 2 h / 4 h / 8 h physical rows with separate `pmax/lmax/emax`?
# 3. Which positive ODP deep residuals remain, and can source-backed candidate durations represent them?
# 4. Do the identified physical groups satisfy the annual stock identity and
#    source availability without cross-depth rebooking?
#
# **Level B — all published Core CDPs**
#
# 5. Do the 35 published development paths force any generic 10 h PHES or deep
#    New Entrant storage after the same named-side accounting is applied?
# 6. Which conclusions are ODP-exact and which remain only cross-CDP diagnostics
#    because AEMO publishes the PLEXOS XML for the optimal development path?
#
# Core publishes gross build and retirement at depth resolution only. Within a
# duration group, `b = max(Δx, 0)` and `r = max(−Δx, 0)` are the positive and
# negative net stock changes, a minimum-turnover witness. They are not AEMO
# gross flows or a build chronology, and they are not used to claim
# candidate-level identification.

# %% [markdown]
# ## ODP candidate groups
#
# An ODP New Entrant representation should preserve physical family and duration:
#
# ```text
#                      IASR New Entrant catalogue
#                                │
#                 published ODP PLEXOS eligibility
#                                │
#        ┌───────────────────────┴───────────────────────┐
#        │                                               │
#       BESS                                            PHES
#        │                                               │
#   1 h  2 h  4 h  8 h                         10 h  Cethana  24 h  48 h
#    │    │    │    │                            │      │       │     │
# ODP max│    │    │                         ODP max   separate PHES pool
# units=0│    │    │                         units=0       │
#        ▼    ▼    ▼                                      │
#   STORAGE_BESS_2H_<subregion>                            │
#   STORAGE_BESS_4H_<subregion>                            │
#   STORAGE_BESS_8H_<subregion>                            │
#                                                         │
#                                      positive deep residuals retained
# ```
#
# Therefore the ODP proof attempts an exact 2 h / 4 h / 8 h BESS split. PHES is
# kept as a separate physical family; it is never used merely as a degree of
# freedom to explain BESS residuals. Cethana remains a specific New Entrant
# candidate, not a generic 20 h class. CST/solar thermal remains outside ESS.
#
# The second level scans **all Core CDPs**. It is diagnostic only: the AEMO 2026
# ISP Market Model Instructions state that the published XMLs contain data
# corresponding to the optimal development path. Therefore ODP XML buildability
# (for example generic 10 h PHES `Max Units Built = 0`) must not silently be
# generalized to every alternative CDP.

# %%
from __future__ import annotations

import re
import warnings
import zipfile
from collections import defaultdict
from pathlib import Path

import numpy as np
import pandas as pd
from IPython.display import display
from lxml import etree
from openpyxl import load_workbook

pd.set_option("display.width", 180)
pd.set_option("display.max_columns", 30)
pd.set_option("display.float_format", lambda x: f"{x:.12g}")

warnings.filterwarnings(
    "ignore",
    message="Data Validation extension is not supported and will be removed",
    category=UserWarning,
    module=r"openpyxl\.",
)

STRICT = 1e-6
# Installed-schedule sign tolerance; section 7 justifies it from the magnitude gap.
SIGN_TOLERANCE_MW = 1e-9
DEPTHS = ("shallow", "medium", "deep")
CDP = "CDP4 (ODP)"

# Scenario IDs match ParseISP's `isp2026_scenario_label` mapping.
SCENARIOS = {
    1: "Slower Growth",
    2: "Step Change",
    3: "Accelerated Transition",
}
MODEL_MEMBERS = {
    "Step Change": "2026 ISP Model/2026 ISP Step Change/2026 ISP Step Change Model.xml",
    "Slower Growth": "2026 ISP Model/2026 ISP Slower Growth/2026 ISP Slower Growth Model.xml",
    "Accelerated Transition": "2026 ISP Model/2026 ISP Accelerated Transition/2026 ISP Accelerated Transition Model.xml",
}
CORE_NAMES = {
    1: "2026 ISP - Slower Growth - Core.xlsx",
    2: "2026 ISP - Step Change - Core.xlsx",
    3: "2026 ISP - Accelerated Transition - Core.xlsx",
}
DEPTH_LABEL = {
    "Shallow utility-scale storage": "shallow",
    "Medium utility-scale storage": "medium",
    "Deep utility-scale storage": "deep",
}


def find_project_root() -> Path:
    """Find the repository containing the local ISP source cache."""
    starts = [Path.cwd().resolve()]
    if "__file__" in globals():
        starts.insert(0, Path(__file__).resolve().parent)
    for start in starts:
        for candidate in (start, *start.parents):
            if (candidate / "Project.toml").is_file() and (
                candidate / "data" / "ISP26" / "pisp-downloads"
            ).is_dir():
                return candidate
    raise FileNotFoundError(
        "Could not locate the repository and local ISP source cache"
    )


ROOTS = [find_project_root()]


def locate_file(name: str, *relative_candidates: str) -> Path:
    for root in ROOTS:
        for rel in relative_candidates:
            p = root / rel
            if p.is_file():
                return p.resolve()
        p = root / name
        if p.is_file():
            return p.resolve()
    raise FileNotFoundError(name)


def locate_model_source() -> Path:
    for root in ROOTS:
        for rel in (
            "data/ISP26/pisp-downloads/2026 ISP Model",
            "data/ISP26/pisp-downloads/2026 ISP Model.zip",
            "2026 ISP Model",
            "2026 ISP Model.zip",
        ):
            path = root / rel
            if path.is_dir() or path.is_file():
                return path.resolve()
    raise FileNotFoundError("2026 ISP Model directory or archive")


HERE = Path(__file__).resolve().parent if "__file__" in globals() else Path.cwd()
RESIDUAL_PATH = HERE / "residuals_matrix.csv"
NAMED_PATH = HERE / "named_utility_storage.csv"
if not RESIDUAL_PATH.is_file() or not NAMED_PATH.is_file():
    raise FileNotFoundError(
        "Place this proof beside residuals_matrix.csv and named_utility_storage.csv."
    )

IASR_PATH = locate_file(
    "2026-isp-inputs-and-assumptions-workbook.xlsm",
    "data/ISP26/pisp-downloads/2026-isp-inputs-and-assumptions-workbook.xlsm",
)
MODEL_SOURCE = locate_model_source()
CORE_PATHS = {
    sid: locate_file(
        name,
        f"data/ISP26/pisp-downloads/Core scenarios/{name}",
        f"data/ISP26/pisp-downloads/{name}",
    )
    for sid, name in CORE_NAMES.items()
}

print("Residual matrix:", RESIDUAL_PATH.name)
print("Named storage:", NAMED_PATH.name)
print("IASR:", IASR_PATH.name)
print("PLEXOS:", MODEL_SOURCE.name)
print("Scenario IDs:", SCENARIOS)

# Cache the four IASR sheets and six Core sheets used by this proof. Reopening
# these large workbooks repeatedly dominates runtime in notebook execution.
_wb = load_workbook(IASR_PATH, read_only=True, data_only=True)
try:
    IASR_ROWS = {
        sheet: list(_wb[sheet].iter_rows(values_only=True))
        for sheet in (
            "Storage properties",
            "Existing Gen Data Summary",
            "Seasonal ratings",
            "Summary Mapping",
        )
    }
finally:
    _wb.close()

CORE_ROWS = {}
for _sid, _path in CORE_PATHS.items():
    _wb = load_workbook(_path, read_only=True, data_only=True)
    try:
        CORE_ROWS[_sid] = {
            sheet: list(_wb[sheet].iter_rows(values_only=True))
            for sheet in (
                "Storage Capacity",
                "Storage Energy",
                "Available CDPs",
                "REZ Generation Capacity",
                "Dispatchable Built",
                "Dispatchable Retired",
            )
        }
    finally:
        _wb.close()

# %% [markdown]
# ## 1. Load the latest residual state
#
# The annual residuals are kept at their recorded magnitudes. AEMO's
# capacity-outlook models use linear programming for investment decisions.
# New VRE, battery storage, and pumped hydro builds remain continuous, with no
# rounding. Every positive residual therefore remains in the accounting; the
# magnitude sweep below is descriptive and never changes a target.
#
# Continuous builds make a small positive residual admissible, but do not prove
# that every small residual is an actual candidate build. Values near machine
# precision can also arise in Core-minus-named floating-point subtraction.
# Sources: [AEMO 2025 ISP Methodology, section 2.4.6](https://www.aemo.com.au/-/media/files/stakeholder_consultation/consultations/nem-consultations/2024/2026-isp-methodology/isp-methodology-june-2025.pdf)
# and [2026 ISP PLEXOS Model Instructions, section 1](https://www.aemo.com.au/-/media/files/major-publications/isp/2026/isp-model/2026-isp-plexos-model-instructions.pdf)

# %%
raw_target = pd.read_csv(RESIDUAL_PATH)
named = pd.read_csv(NAMED_PATH)

required = {
    "scenario",
    "financial_year",
    "subregion",
    "depth",
    "source_power",
    "source_energy",
    "named_power",
    "named_energy",
    "power_residual",
    "energy_residual",
}
missing = required - set(raw_target.columns)
assert not missing, missing
assert len(raw_target) == 3240
assert not raw_target.duplicated(
    ["scenario", "financial_year", "subregion", "depth"]
).any()
assert set(raw_target.scenario) == set(SCENARIOS)
assert set(raw_target.depth) == set(DEPTHS)

raw_target["fy_start_year"] = raw_target.financial_year.str[:4].astype(int)
raw_target = raw_target.sort_values(
    ["scenario", "subregion", "depth", "fy_start_year"]
).reset_index(drop=True)

print("depth rows:", len(raw_target))
print(
    "power residual signs:",
    {
        "negative": int((raw_target.power_residual < 0.0).sum()),
        "zero": int((raw_target.power_residual == 0.0).sum()),
        "positive": int((raw_target.power_residual > 0.0).sum()),
    },
)
print(
    "energy residual signs:",
    {
        "negative": int((raw_target.energy_residual < 0.0).sum()),
        "zero": int((raw_target.energy_residual == 0.0).sum()),
        "positive": int((raw_target.energy_residual > 0.0).sum()),
    },
)
positive_power = raw_target[raw_target.power_residual > 0.0].copy()
positive_power["mw_band"] = pd.cut(
    positive_power.power_residual,
    bins=[0.0, 1e-6, 1e-4, 1e-3, 1e-2, 1e-1, 1.0, np.inf],
    right=True,
)
positive_power["power_and_energy_positive"] = positive_power.energy_residual > 0.0
positive_sweep = (
    positive_power.groupby(["depth", "mw_band"], observed=True)
    .agg(
        states=("power_residual", "size"),
        power_and_energy_positive=("power_and_energy_positive", "sum"),
        total_mw=("power_residual", "sum"),
        total_mwh=("energy_residual", "sum"),
        smallest_mw=("power_residual", "min"),
        largest_mw=("power_residual", "max"),
    )
    .reset_index()
)
display(positive_sweep)

# %% [markdown]
# ## 2. Parse the released PLEXOS New Entrant storage catalogue and ODP gate
#
# The IASR catalogue and the released PLEXOS model are deliberately kept
# separate. A technology can exist in the IASR and as a PLEXOS object while being
# disabled in the published ODP model.
#
# For this proof an object is ODP-buildable only when it has static
# `Max Power = 1 MW` and at least one **positive** dated `Max Units Built` record.
# The parser also retains disabled objects so the 1 h BESS / 10 h PHES distinction
# can be proved rather than inferred from absence.

# %%
NS = {"x": "http://tempuri.org/MasterDataSet.xsd"}
CANDIDATE_PATTERN = re.compile(r"(?:Battery|Pumped Hydro) - (\d+)h$")


def nominal_depth(hours: float) -> str:
    if hours < 4:
        return "shallow"
    if hours <= 12:
        return "medium"
    return "deep"


def parse_plexos_candidates(
    model_source: Path,
    scenario_label: str,
    *,
    include_disabled: bool,
) -> pd.DataFrame:
    member = MODEL_MEMBERS[scenario_label]
    if model_source.is_dir():
        xml_path = model_source.joinpath(*Path(member).parts[1:])
        root = etree.parse(xml_path).getroot()
    else:
        with zipfile.ZipFile(model_source) as zf, zf.open(member) as handle:
            root = etree.parse(handle).getroot()

    objects = {
        int(e.findtext("x:object_id", namespaces=NS)): {
            "class_id": int(e.findtext("x:class_id", namespaces=NS)),
            "name": e.findtext("x:name", namespaces=NS),
        }
        for e in root.findall("x:t_object", NS)
    }
    properties = {
        int(e.findtext("x:property_id", namespaces=NS)): e.findtext(
            "x:name", namespaces=NS
        )
        for e in root.findall("x:t_property", NS)
    }
    memberships = {
        int(e.findtext("x:membership_id", namespaces=NS)): {
            "parent": int(e.findtext("x:parent_object_id", namespaces=NS)),
            "collection": int(e.findtext("x:collection_id", namespaces=NS)),
            "child": int(e.findtext("x:child_object_id", namespaces=NS)),
        }
        for e in root.findall("x:t_membership", NS)
    }
    date_from = {
        int(e.findtext("x:data_id", namespaces=NS)): pd.Timestamp(
            e.findtext("x:date", namespaces=NS)
        )
        for e in root.findall("x:t_date_from", NS)
    }

    system_battery_memberships = {
        mid: m
        for mid, m in memberships.items()
        if m["parent"] == 1
        and m["collection"] == 81
        and objects.get(m["child"], {}).get("class_id") == 7
    }
    wanted = {
        "Max Power",
        "Max Load",
        "Capacity",
        "Max Units Built",
        "Min Units Built",
        "Max Units Built in Year",
        "Min Units Built in Year",
        "Technical Life",
    }
    data_by_object: dict[int, list[tuple[str, float, pd.Timestamp | None]]] = (
        defaultdict(list)
    )
    for e in root.findall("x:t_data", NS):
        mid = int(e.findtext("x:membership_id", namespaces=NS))
        membership = system_battery_memberships.get(mid)
        if membership is None:
            continue
        property_name = properties.get(int(e.findtext("x:property_id", namespaces=NS)))
        if property_name not in wanted:
            continue
        data_id = int(e.findtext("x:data_id", namespaces=NS))
        data_by_object[membership["child"]].append(
            (
                property_name,
                float(e.findtext("x:value", namespaces=NS)),
                date_from.get(data_id),
            )
        )

    records: list[dict] = []
    for object_id, meta in objects.items():
        if meta["class_id"] != 7:
            continue
        name = meta["name"] or ""
        match = CANDIDATE_PATTERN.search(name)
        if not match and name != "BOTN - Cethana - 20h":
            continue
        rows = data_by_object.get(object_id, [])

        def static_values(prop: str, rows=rows) -> list[float]:
            return [value for pname, value, dt in rows if pname == prop and dt is None]

        max_power = static_values("Max Power")
        if len(max_power) != 1 or abs(max_power[0] - 1.0) > STRICT:
            continue
        capacity = static_values("Capacity")
        max_load = static_values("Max Load")
        technical_life = static_values("Technical Life")
        max_units_all = sorted(
            (dt, value)
            for pname, value, dt in rows
            if pname == "Max Units Built" and dt is not None
        )
        max_units_positive = tuple(
            (dt, value) for dt, value in max_units_all if value > 0
        )
        buildable = bool(max_units_positive)
        if not include_disabled and not buildable:
            continue
        min_units = tuple(
            sorted(
                (dt, value)
                for pname, value, dt in rows
                if pname == "Min Units Built" and dt is not None
            )
        )
        max_units_year = tuple(
            sorted(
                (dt, value)
                for pname, value, dt in rows
                if pname == "Max Units Built in Year" and dt is not None
            )
        )
        min_units_year = tuple(
            sorted(
                (dt, value)
                for pname, value, dt in rows
                if pname == "Min Units Built in Year" and dt is not None
            )
        )

        nodes = [
            objects[m["child"]]["name"]
            for m in memberships.values()
            if m["parent"] == object_id
            and m["collection"] == 85
            and objects.get(m["child"], {}).get("class_id") == 24
        ]
        if len(nodes) != 1:
            raise RuntimeError(f"{scenario_label}: {name} has node memberships {nodes}")

        hours = 20.0 if name == "BOTN - Cethana - 20h" else float(match.group(1))
        family = "PHES" if "Pumped Hydro" in name or "Cethana" in name else "BESS"
        records.append(
            {
                "scenario": scenario_label,
                "candidate_id": name,
                "subregion": nodes[0],
                "family": family,
                "hours_nominal": hours,
                "nominal_depth": nominal_depth(hours),
                "max_power_per_unit_mw": max_power[0],
                "plexos_capacity_per_unit_mwh": capacity[0]
                if len(capacity) == 1
                else np.nan,
                "explicit_max_load_per_unit_mw": max_load[0]
                if len(max_load) == 1
                else np.nan,
                "technical_life_years": round(technical_life[0])
                if len(technical_life) == 1
                else np.nan,
                "odp_buildable": buildable,
                "max_units_published_max": max(
                    (value for _, value in max_units_all), default=0.0
                ),
                "first_buildable": min(
                    (dt for dt, _ in max_units_positive), default=pd.NaT
                ),
                "max_units_records": max_units_positive,
                "min_units_records": min_units,
                "max_units_year_records": max_units_year,
                "min_units_year_records": min_units_year,
            }
        )
    return pd.DataFrame(records)


catalogue_tables = {
    sid: parse_plexos_candidates(MODEL_SOURCE, label, include_disabled=True)
    for sid, label in SCENARIOS.items()
}
candidate_tables = {
    sid: table[table.odp_buildable].copy().reset_index(drop=True)
    for sid, table in catalogue_tables.items()
}

catalogue_gate = pd.concat(
    [
        table.groupby(["family", "hours_nominal"], as_index=False)
        .agg(
            objects=("candidate_id", "size"),
            buildable_objects=("odp_buildable", "sum"),
            max_units_max=("max_units_published_max", "max"),
        )
        .assign(scenario=SCENARIOS[sid])
        for sid, table in catalogue_tables.items()
    ],
    ignore_index=True,
)
display(
    catalogue_gate[
        [
            "scenario",
            "family",
            "hours_nominal",
            "objects",
            "buildable_objects",
            "max_units_max",
        ]
    ]
)

# ODP source gate: the objects exist, but every generic 1 h BESS / 10 h PHES
# object is disabled by Max Units Built = 0 in all three released ODP XMLs.
assert not catalogue_gate.query(
    "family == 'BESS' and hours_nominal == 1"
).buildable_objects.any()
assert not catalogue_gate.query(
    "family == 'PHES' and hours_nominal == 10"
).buildable_objects.any()

candidate_counts = pd.concat(
    [
        table.groupby(["family", "hours_nominal"])
        .size()
        .rename("candidates")
        .reset_index()
        .assign(scenario=SCENARIOS[sid])
        for sid, table in candidate_tables.items()
    ],
    ignore_index=True,
)
display(candidate_counts[["scenario", "family", "hours_nominal", "candidates"]])
assert all(
    (table.max_power_per_unit_mw == 1.0).all() for table in candidate_tables.values()
)
assert all(table.subregion.notna().all() for table in candidate_tables.values())
print(
    "ODP-disabled IASR classes confirmed from XML Max Units Built:",
    {"BESS_1H": 0, "PHES_10H": 0},
)
print(
    "Explicit Max Load records on ODP-buildable candidates:",
    sum(
        int(table.explicit_max_load_per_unit_mw.notna().sum())
        for table in candidate_tables.values()
    ),
)
print(
    "Technical lives by family:",
    pd.concat(candidate_tables.values())
    .groupby("family")
    .technical_life_years.unique()
    .to_dict(),
)


def output_group(row) -> str:
    family = str(row.family)
    hours = round(float(row.hours_nominal))
    candidate_id = str(row.candidate_id)
    if candidate_id == "BOTN - Cethana - 20h":
        return "BOTN_CETHANA"
    if family == "BESS":
        return f"STORAGE_BESS_{hours}H"
    if family == "PHES":
        return f"STORAGE_PHES_{hours}H"
    raise AssertionError((candidate_id, family, hours))


for _sid, _table in candidate_tables.items():
    _table["output_group"] = _table.apply(output_group, axis=1)

released_group_catalogue = pd.concat(
    [
        table.groupby(["output_group", "family", "hours_nominal"])
        .size()
        .rename("candidates")
        .reset_index()
        .assign(scenario=SCENARIOS[sid])
        for sid, table in candidate_tables.items()
    ],
    ignore_index=True,
)
display(
    released_group_catalogue[
        ["scenario", "output_group", "family", "hours_nominal", "candidates"]
    ]
)

# %% [markdown]
# ## 3. `pmax`, `lmax`, nominal MWh, and AEMO degradation
#
# The PLEXOS New Entrant object uses `Max Power = 1 MW`, so a continuous build
# quantity `x` in PLEXOS units is numerically MW:
#
# \[
# \boxed{pmax=x}.
# \]
#
# The released buildable objects contain **no explicit `Max Load` records** and
# the IASR New Entrant storage-property tables publish one maximum-power / installed-
# capacity quantity rather than a separate charge-power rating. For ParseISP's
# reduced New Entrant representation this proof therefore uses the non-fabricated
# symmetric convention
#
# \[
# \boxed{lmax=pmax=x}.
# \]
#
# This is an output convention under a missing independent charge-power source;
# it is **not** a claim that existing named pumped hydro always has symmetric
# pump/turbine ratings.
#
# Core `Storage Energy` is reconciled using nominal duration:
#
# \[
# E^{Core}=h\,x.
# \]
#
# Operational BESS `emax` uses AEMO's lifetime-average degradation coefficient.
# For a linear annual degradation rate `g` and technical life `L=20 y`:
#
# \[
# \alpha = 1-\frac{gL}{2},\qquad
# \boxed{emax=\alpha h x}.
# \]
#
# The XML's `Capacity` coefficient is checked against that equation directly.


# %%
def read_bess_degradation(path: Path) -> pd.DataFrame:
    rows = IASR_ROWS["Storage properties"]
    records = []
    for rn in range(6, 10):
        row = rows[rn - 1]
        technology = row[1]
        if not isinstance(technology, str) or not technology.startswith("Battery"):
            continue
        records.append(
            {
                "technology": technology,
                "hours_nominal": float(row[3]),
                "annual_degradation": float(row[9]) / 100.0,
            }
        )
    return pd.DataFrame(records)


degradation = read_bess_degradation(IASR_PATH)
degradation["technical_life_years"] = 20.0
degradation["alpha_formula"] = 1.0 - (
    degradation.annual_degradation * degradation.technical_life_years / 2.0
)

observed_coeff = (
    pd.concat(candidate_tables.values(), ignore_index=True)
    .query("family == 'BESS'")
    .groupby("hours_nominal", as_index=False)
    .plexos_capacity_per_unit_mwh.first()
)
degradation = degradation.merge(observed_coeff, on="hours_nominal", how="left")
degradation["alpha_plexos"] = (
    degradation.plexos_capacity_per_unit_mwh / degradation.hours_nominal
)
degradation["difference"] = degradation.alpha_formula - degradation.alpha_plexos

assert degradation.difference.abs().max() < 1e-9
display(degradation)

for sid, table in candidate_tables.items():
    table["effective_energy_factor"] = np.where(
        table.family == "BESS",
        table.plexos_capacity_per_unit_mwh / table.hours_nominal,
        1.0,
    )
    table["lmax_per_mw"] = 1.0

# %% [markdown]
# ## 4. Preflight: shared named-side accounting and physical duration bounds
#
# Before solving New Entrant capacity, each positive residual state must be
# representable by the scenario's available storage durations in that subregion.
# If `P>0`, its average nominal duration is `E/P`; it cannot be below the
# shortest buildable duration or above the longest.
#
# The check runs before any New Entrant split. A named-side accounting omission then appears as a duration outside the candidate range instead of being absorbed by an invented sub-2-hour New Entrant technology.


# %%
def duration_feasibility(target: pd.DataFrame) -> pd.DataFrame:
    issues = []
    for row in target.itertuples():
        p = float(row.power_residual)
        e = float(row.energy_residual)
        if p == 0.0 and e == 0.0:
            continue

        table = candidate_tables[int(row.scenario)]
        available_at = pd.Timestamp(int(row.financial_year[:4]), 7, 1)
        available = table[
            (table.subregion == row.subregion) & (table.first_buildable <= available_at)
        ]
        hours = sorted(available.hours_nominal.unique())

        if p <= 0.0 or e <= 0.0:
            issues.append(
                {
                    "scenario": SCENARIOS[int(row.scenario)],
                    "financial_year": row.financial_year,
                    "subregion": row.subregion,
                    "depth": row.depth,
                    "power_residual": p,
                    "energy_residual": e,
                    "average_hours": np.nan if p == 0 else e / p,
                    "candidate_hours": tuple(hours),
                    "reason": "one_sided_or_negative",
                }
            )
            continue
        if not hours:
            issues.append(
                {
                    "scenario": SCENARIOS[int(row.scenario)],
                    "financial_year": row.financial_year,
                    "subregion": row.subregion,
                    "depth": row.depth,
                    "power_residual": p,
                    "energy_residual": e,
                    "average_hours": e / p,
                    "candidate_hours": (),
                    "reason": "no_buildable_candidate",
                }
            )
            continue

        avg = e / p
        if avg < min(hours) - STRICT or avg > max(hours) + STRICT:
            issues.append(
                {
                    "scenario": SCENARIOS[int(row.scenario)],
                    "financial_year": row.financial_year,
                    "subregion": row.subregion,
                    "depth": row.depth,
                    "power_residual": p,
                    "energy_residual": e,
                    "average_hours": avg,
                    "candidate_hours": tuple(hours),
                    "reason": "outside_duration_hull",
                }
            )
    return pd.DataFrame(issues)


raw_duration_issues = duration_feasibility(raw_target)
print("Raw duration-feasibility issues:", len(raw_duration_issues))
if len(raw_duration_issues):
    display(raw_duration_issues.head(20))

# %% [markdown]
# ### Waratah fingerprint
#
# The shared residual builder retains `WTAHB1 / Waratah Super Battery` and
# applies a zero Core contribution in FY2026-27 only. From FY2027-28 its
# contribution is FY-end Winter MW plus 1,679 MWh. Winter MW rises from 150
# to 850.2 in FY2029-30.
#
# The assertions below verify that accounting in the supplied CSV. This proof
# does not subtract Waratah again or repair a stale residual matrix locally.


# %%
def read_waratah_source(path: Path):
    existing = IASR_ROWS["Existing Gen Data Summary"]
    waratah = next(row for row in existing if row[1] == "WTAHB1")
    energy_mwh = float(waratah[12])

    seasonal = IASR_ROWS["Seasonal ratings"]
    header_i = next(
        i
        for i, row in enumerate(seasonal)
        if row[1] == "IASR ID" and row[15] == "2025-26" and row[25] == 2025
    )
    header = seasonal[header_i]
    row = next(row for row in seasonal[header_i + 1 :] if row[1] == "WTAHB1")
    winter_by_fy = {}
    for j in range(10):
        fy = str(header[15 + j])
        end_year = int(fy[:4]) + 1
        col = next(
            (
                25 + k
                for k in range(10)
                if isinstance(header[25 + k], (int, float))
                and int(header[25 + k]) == end_year
            ),
            None,
        )
        if col is not None and isinstance(row[col], (int, float)):
            winter_by_fy[fy] = float(row[col])
    return energy_mwh, winter_by_fy


WARATAH_EMAX, WARATAH_WINTER = read_waratah_source(IASR_PATH)


def winter_value(series: dict[str, float], fy: str) -> float:
    if fy in series:
        return float(series[fy])
    last = max(series, key=lambda label: int(label[:4]))
    if int(fy[:4]) > int(last[:4]):
        return float(series[last])
    raise KeyError(fy)


waratah_named = named[named.asset_key == "WTAHB1"]
assert len(waratah_named) == 1
assert waratah_named.iloc[0].depth == "shallow"
assert abs(float(waratah_named.iloc[0].emax) - WARATAH_EMAX) < STRICT
assert abs(WARATAH_EMAX - 1679.0) < STRICT
assert abs(winter_value(WARATAH_WINTER, "2027-28") - 150.0) < STRICT
assert abs(winter_value(WARATAH_WINTER, "2029-30") - 850.2) < STRICT

waratah_witness = raw_target[
    (raw_target.subregion == "SNW")
    & (raw_target.depth == "shallow")
    & raw_target.financial_year.isin(["2026-27", "2027-28", "2028-29", "2029-30"])
].copy()
assert len(waratah_witness) == 12
for row in waratah_witness.itertuples():
    included = row.financial_year != "2026-27"
    expected_p = 815.0 + (
        winter_value(WARATAH_WINTER, row.financial_year) if included else 0.0
    )
    expected_e = 5950.0 + (WARATAH_EMAX if included else 0.0)
    assert abs(row.named_power - expected_p) < STRICT, row
    assert abs(row.named_energy - expected_e) < STRICT, row
for capability in ("power", "energy"):
    assert np.allclose(
        raw_target[f"source_{capability}"] - raw_target[f"named_{capability}"],
        raw_target[f"{capability}_residual"],
        atol=STRICT,
        rtol=0.0,
    )
issue_counts = (
    raw_duration_issues.groupby(["reason", "depth"])
    .size()
    .rename("states")
    .reset_index()
    if len(raw_duration_issues)
    else pd.DataFrame(columns=["reason", "depth", "states"])
)
print("Raw nonpositive or duration-hull diagnostics:", len(raw_duration_issues))
display(issue_counts)
deep_positive_targets = raw_target[
    (raw_target.depth == "deep")
    & (raw_target.power_residual > 0.0)
    & (raw_target.energy_residual > 0.0)
].copy()
deep_positive_issue_keys = raw_duration_issues[
    (raw_duration_issues.depth == "deep")
    & (raw_duration_issues.power_residual > 0.0)
    & (raw_duration_issues.energy_residual > 0.0)
]
print("Strictly positive deep states:", len(deep_positive_targets))
print(
    "Positive deep states outside available-candidate duration hull:",
    len(deep_positive_issue_keys),
)
deep_positive_summary = (
    deep_positive_targets.groupby("scenario")
    .agg(
        states=("power_residual", "size"),
        total_mw=("power_residual", "sum"),
        total_mwh=("energy_residual", "sum"),
        minimum_mw=("power_residual", "min"),
        maximum_mw=("power_residual", "max"),
    )
    .reset_index()
)
display(deep_positive_summary)
print("Shared Waratah accounting: FY2026-27 zero; FY2027-28 onward included")
display(
    waratah_witness[
        [
            "scenario",
            "financial_year",
            "source_power",
            "source_energy",
            "named_power",
            "named_energy",
            "power_residual",
            "energy_residual",
        ]
    ]
)

positive_target = raw_target[
    (raw_target.power_residual > 0.0) & (raw_target.energy_residual > 0.0)
].copy()
positive_target["average_hours"] = (
    positive_target.energy_residual / positive_target.power_residual
)
print(
    "Positive residual average-hours range by Core pool:",
    positive_target.groupby("depth").average_hours.agg(["min", "max"]).to_dict("index"),
)

# %% [markdown]
# ## 5. REZ storage MW constraints
#
# Core `REZ Generation Capacity` publishes Large-scale storage MW by REZ but not
# storage MWh. Named storage MW is removed using the same FY-end-Winter rule as
# the residual builder. Waratah is non-REZ, so its Core accounting does not
# alter REZ residuals.
#
# Every positive REZ residual remains visible as a possible installed-stock
# equation. A zero aggregate residual does not establish candidate absence:
#
# \[
# \sum_{c\in z,d}x_{c,d,t}=P^{REZ,*}_{z,t}.
# \]


# %%
def read_summary_mapping(path: Path):
    rows = IASR_ROWS["Summary Mapping"]
    mapping = {}
    for rn, row in enumerate(rows, 1):
        if len(row) < 10 or not isinstance(row[2], str):
            continue
        key = row[2].strip()
        mapping[key] = {
            "station": row[3],
            "subregion": row[6],
            "rez_id": "NON_REZ" if row[8] in (None, "Not Applicable") else str(row[8]),
            "status": row[9],
            "source_row": rn,
        }
    return mapping


SUMMARY_MAPPING = read_summary_mapping(IASR_PATH)
for sid, table in candidate_tables.items():
    table["rez_id"] = table.candidate_id.map(
        lambda key: SUMMARY_MAPPING.get(key, {}).get("rez_id", "NON_REZ")
    )


def read_seasonal_winter(path: Path) -> dict[str, dict[str, float]]:
    rows = IASR_ROWS["Seasonal ratings"]
    header_i = next(
        i
        for i, row in enumerate(rows)
        if row[1] == "IASR ID" and row[15] == "2025-26" and row[25] == 2025
    )
    header = rows[header_i]
    col_by_fy = {}
    for j in range(10):
        fy = str(header[15 + j])
        end_year = int(fy[:4]) + 1
        col = next(
            (
                25 + k
                for k in range(10)
                if isinstance(header[25 + k], (int, float))
                and int(header[25 + k]) == end_year
            ),
            None,
        )
        if col is not None:
            col_by_fy[fy] = col
    out: dict[str, dict[str, float]] = {}
    for row in rows[header_i + 1 :]:
        key = row[1]
        if not isinstance(key, str):
            continue
        series = {
            fy: float(row[col])
            for fy, col in col_by_fy.items()
            if isinstance(row[col], (int, float))
        }
        if not series:
            continue
        out[key.strip()] = series
        if isinstance(row[2], str) and row[2].strip():
            out[row[2].strip()] = series
    return out


SEASONAL_WINTER = read_seasonal_winter(IASR_PATH)


def named_active(row: pd.Series, fy: str) -> bool:
    y = int(fy[:4])
    end = pd.Timestamp(y + 1, 7, 1)
    commission = pd.to_datetime(row.commission, errors="coerce")
    if pd.notna(commission) and commission >= end:
        return False
    return not (pd.notna(row.retirement_year) and y >= int(row.retirement_year))


def named_core_mw(row: pd.Series, fy: str) -> float:
    if not named_active(row, fy):
        return 0.0
    if row.station == "Eraring Big Battery 2" and fy == "2026-27":
        return 240.0
    series = SEASONAL_WINTER.get(
        str(row.asset_key), SEASONAL_WINTER.get(str(row.station), {})
    )
    if fy in series:
        return float(series[fy])
    if series:
        last = max(series, key=lambda label: int(label[:4]))
        if int(fy[:4]) > int(last[:4]):
            return float(series[last])
    return float(row.pmax)


def named_rez_totals() -> pd.DataFrame:
    records = []
    fys = sorted(raw_target.financial_year.unique(), key=lambda label: int(label[:4]))
    for fy in fys:
        for _, row in named.iterrows():
            info = SUMMARY_MAPPING.get(str(row.asset_key))
            if info is None or info["rez_id"] == "NON_REZ":
                continue
            records.append(
                {
                    "financial_year": fy,
                    "rez_id": info["rez_id"],
                    "named_mw": named_core_mw(row, fy),
                }
            )
    if not records:
        return pd.DataFrame(columns=["financial_year", "rez_id", "named_mw"])
    return (
        pd.DataFrame(records)
        .groupby(["financial_year", "rez_id"], as_index=False)
        .named_mw.sum()
    )


def read_core_rez() -> pd.DataFrame:
    named_rez = named_rez_totals()
    records = []
    for sid in CORE_PATHS:
        rows = CORE_ROWS[sid]["REZ Generation Capacity"]
        header = rows[2]
        fy_cols = [
            (j, value)
            for j, value in enumerate(header)
            if isinstance(value, str)
            and len(value) == 7
            and value[4] == "-"
            and value[:4].isdigit()
        ]
        for row in rows[3:]:
            if row[0] != CDP or row[4] != "Large-scale storage":
                continue
            rez_id = str(row[2])
            for j, fy in fy_cols:
                core_mw = float(row[j] or 0.0)
                fixed = float(
                    named_rez.loc[
                        (named_rez.financial_year == fy) & (named_rez.rez_id == rez_id),
                        "named_mw",
                    ].sum()
                )
                records.append(
                    {
                        "scenario": sid,
                        "financial_year": fy,
                        "rez_id": rez_id,
                        "core_mw": core_mw,
                        "named_mw": fixed,
                        "residual_mw": core_mw - fixed,
                    }
                )
    return pd.DataFrame(records)


rez_target = read_core_rez()
assert not rez_target.duplicated(["scenario", "financial_year", "rez_id"]).any()
negative_rez_residuals = rez_target[rez_target.residual_mw < 0.0]
print(
    "REZ rows:",
    len(rez_target),
    "positive:",
    int((rez_target.residual_mw > 0.0).sum()),
    "negative:",
    int((rez_target.residual_mw < 0.0).sum()),
)

# %% [markdown]
# ## 6. ODP exact physical stock — no merged medium row is required
#
# The ODP source gate removes the two catalogue classes that would otherwise leave the split under-determined. Generic 1 h BESS and generic 10 h PHES objects exist in every released ODP model, but each such object has `Max Units Built = 0`.
#
# The positive shallow and medium residuals can be tested against:
#
# - shallow = 2 h BESS;
# - medium = 4 h + 8 h BESS.
#
# Positive deep residuals remain separate PHES evidence. The subsection on deep duration identifiability below splits them, and proof_isp2026_ess_tas_deep_continuous_build.py reconstructs the TAS FY2049-50 Slower Growth case from source cells. No positive residual is dropped because of its magnitude.
#
# The medium split is exact from published MW and MWh:
#
# \[
# x_4=(8P-E)/4,\qquad x_8=(E-4P)/4.
# \]
#
# This identifies the **physical output groups**, not individual AEMO candidate
# names. DREZ and generic candidates of the same duration can remain distinct
# internally for spatial/source constraints and merge into the same ESS row.

# %%
odp_split = raw_target[
    [
        "scenario",
        "financial_year",
        "subregion",
        "depth",
        "power_residual",
        "energy_residual",
    ]
].copy()
odp_split["target_p"] = odp_split.power_residual
odp_split["target_e"] = odp_split.energy_residual

shallow_mask = odp_split.depth == "shallow"
medium_mask = odp_split.depth == "medium"
deep_mask = odp_split.depth == "deep"
zero_stock = (odp_split.target_p == 0.0) & (odp_split.target_e == 0.0)
positive_stock = (odp_split.target_p > 0.0) & (odp_split.target_e > 0.0)
nonpositive_stock = ~(zero_stock | positive_stock)

for column in ("bess_2h_mw", "bess_4h_mw", "bess_8h_mw"):
    odp_split[column] = np.nan
    odp_split.loc[zero_stock, column] = 0.0

shallow_positive = shallow_mask & positive_stock
odp_split.loc[shallow_positive, "bess_2h_mw"] = odp_split.loc[
    shallow_positive, "target_p"
]
assert (
    odp_split.loc[shallow_positive, "target_e"]
    - 2.0 * odp_split.loc[shallow_positive, "bess_2h_mw"]
).abs().max() < 1e-5

medium_positive = medium_mask & positive_stock
P = odp_split.loc[medium_positive, "target_p"]
E = odp_split.loc[medium_positive, "target_e"]
odp_split.loc[medium_positive, "bess_4h_mw"] = (8.0 * P - E) / 4.0
odp_split.loc[medium_positive, "bess_8h_mw"] = (E - 4.0 * P) / 4.0

medium_negative_allocations = odp_split.loc[
    medium_positive & ((odp_split.bess_4h_mw < 0.0) | (odp_split.bess_8h_mw < 0.0)),
    [
        "scenario",
        "financial_year",
        "subregion",
        "target_p",
        "target_e",
        "bess_4h_mw",
        "bess_8h_mw",
    ],
]
print(
    "Medium positive targets with a negative exact split:",
    len(medium_negative_allocations),
)
if len(medium_negative_allocations):
    negative_split_summary = (
        medium_negative_allocations.groupby("scenario")
        .agg(
            states=("bess_4h_mw", "size"),
            minimum_4h_mw=("bess_4h_mw", "min"),
            minimum_8h_mw=("bess_8h_mw", "min"),
        )
        .reset_index()
    )
    display(negative_split_summary)
    display(medium_negative_allocations.head(20))

assert (
    odp_split.loc[medium_positive, "bess_4h_mw"]
    + odp_split.loc[medium_positive, "bess_8h_mw"]
    - P
).abs().max() < 1e-5
assert (
    4.0 * odp_split.loc[medium_positive, "bess_4h_mw"]
    + 8.0 * odp_split.loc[medium_positive, "bess_8h_mw"]
    - E
).abs().max() < 1e-5

deep_positive = odp_split[deep_mask & positive_stock].copy()
print(
    "Positive ODP deep residual states retained for PHES investigation:",
    len(deep_positive),
)
if len(deep_positive):
    display(
        deep_positive[
            ["scenario", "financial_year", "subregion", "target_p", "target_e"]
        ]
    )
print("Exact-zero states:", int(zero_stock.sum()))
print(
    "Nonpositive or one-sided states retained outside the BESS split:",
    int(nonpositive_stock.sum()),
)

# Check that every positive duration/subregion state has at least one released
# ODP-buildable candidate of that physical duration available by the FY start.
positive_group_eligibility = []
for row in odp_split.itertuples():
    at = pd.Timestamp(int(row.financial_year[:4]), 7, 1)
    for hours, mw in (
        (2.0, row.bess_2h_mw),
        (4.0, row.bess_4h_mw),
        (8.0, row.bess_8h_mw),
    ):
        if not np.isfinite(mw) or mw <= 0.0:
            continue
        table = candidate_tables[int(row.scenario)]
        eligible = table[
            (table.family == "BESS")
            & (table.hours_nominal == hours)
            & (table.subregion == row.subregion)
            & (table.first_buildable <= at)
        ]
        positive_group_eligibility.append(
            {
                "scenario": int(row.scenario),
                "financial_year": row.financial_year,
                "subregion": row.subregion,
                "hours": hours,
                "mw": float(mw),
                "eligible_candidates": len(eligible),
            }
        )

positive_group_eligibility = pd.DataFrame(positive_group_eligibility)
assert not positive_group_eligibility.empty
unavailable_positive_groups = positive_group_eligibility[
    positive_group_eligibility.eligible_candidates == 0
]
print(
    "Positive BESS groups without an available ODP candidate:",
    len(unavailable_positive_groups),
)
if len(unavailable_positive_groups):
    unavailable_summary = (
        unavailable_positive_groups.groupby(["scenario", "hours"])
        .agg(
            states=("mw", "size"),
            total_mw=("mw", "sum"),
            minimum_mw=("mw", "min"),
            maximum_mw=("mw", "max"),
        )
        .reset_index()
    )
    display(unavailable_summary)
    display(unavailable_positive_groups.head(20))

odp_split["bess_2h_emax"] = 1.64 * odp_split.bess_2h_mw
odp_split["bess_4h_emax"] = 3.44 * odp_split.bess_4h_mw
odp_split["bess_8h_emax"] = 7.04 * odp_split.bess_8h_mw

odp_split_summary = pd.DataFrame(
    [
        {
            "group": "STORAGE_BESS_2H",
            "positive_cells": int((odp_split.bess_2h_mw > 0.0).sum()),
            "min_mw": float(odp_split.bess_2h_mw.min()),
            "max_mw": float(odp_split.bess_2h_mw.max()),
            "nominal_hours": 2.0,
            "operational_emax_per_mw": 1.64,
        },
        {
            "group": "STORAGE_BESS_4H",
            "positive_cells": int((odp_split.bess_4h_mw > 0.0).sum()),
            "min_mw": float(odp_split.bess_4h_mw.min()),
            "max_mw": float(odp_split.bess_4h_mw.max()),
            "nominal_hours": 4.0,
            "operational_emax_per_mw": 3.44,
        },
        {
            "group": "STORAGE_BESS_8H",
            "positive_cells": int((odp_split.bess_8h_mw > 0.0).sum()),
            "min_mw": float(odp_split.bess_8h_mw.min()),
            "max_mw": float(odp_split.bess_8h_mw.max()),
            "nominal_hours": 8.0,
            "operational_emax_per_mw": 7.04,
        },
    ]
)
display(odp_split_summary)
print(
    "ODP deep residual totals retained:",
    float(deep_positive.target_p.sum()),
    "MW /",
    float(deep_positive.target_e.sum()),
    "MWh",
)
print(
    "Positive duration/subregion states lacking an available ODP candidate:",
    int((positive_group_eligibility.eligible_candidates == 0).sum()),
)

# %% [markdown]
# ### Deep duration identifiability
#
# A positive deep state gives two equations, `Σ x_h = P` and `Σ h x_h = E`, over the deep durations available in that subregion and FY. One available duration identifies the state when `E/P` equals it. Two durations identify it through the closed form
#
# \[
# x_{hi}=\frac{E-h_{lo}P}{h_{hi}-h_{lo}},\qquad x_{lo}=P-x_{hi}.
# \]
#
# Three or more durations leave a feasible polytope. Its vertices use at most two durations, one on each side of `E/P`, so each duration's feasible interval is the range of its value over those vertices. The table reports that interval for every state with three durations.


# %%
def deep_vertices(p: float, e: float, hours: list[float]) -> list[dict[float, float]]:
    average = e / p
    vertices = [{h: p} for h in hours if abs(average - h) <= STRICT]
    for i, low in enumerate(hours):
        for high in hours[i + 1 :]:
            if low - STRICT <= average <= high + STRICT:
                x_high = (e - low * p) / (high - low)
                vertices.append({low: p - x_high, high: x_high})
    return vertices


deep_records = []
for row in odp_split[deep_mask & positive_stock].itertuples():
    at = pd.Timestamp(int(row.financial_year[:4]), 7, 1)
    table = candidate_tables[int(row.scenario)]
    hours = sorted(
        table[
            (table.subregion == row.subregion)
            & (table.nominal_depth == "deep")
            & (table.first_buildable <= at)
        ].hours_nominal.unique()
    )
    vertices = deep_vertices(row.target_p, row.target_e, hours)
    record = {
        "scenario": SCENARIOS[int(row.scenario)],
        "financial_year": row.financial_year,
        "subregion": row.subregion,
        "target_p": row.target_p,
        "average_hours": row.target_e / row.target_p,
        "durations": tuple(hours),
        "vertices": len(vertices),
        "min_vertex_value_mw": min((min(v.values()) for v in vertices), default=np.nan),
    }
    for h in (20.0, 24.0, 48.0):
        values = [vertex.get(h, 0.0) for vertex in vertices]
        record[f"x{int(h)}_min"] = min(values) if values else np.nan
        record[f"x{int(h)}_max"] = max(values) if values else np.nan
    deep_records.append(record)
deep_identity = pd.DataFrame(deep_records)
deep_identity["status"] = np.select(
    [
        deep_identity.vertices == 0,
        deep_identity.durations.map(len) <= 2,
    ],
    ["infeasible", "identified"],
    default="interval",
)
assert (deep_identity.status != "infeasible").all()
display(
    deep_identity.groupby(["scenario", "subregion", "durations", "status"])
    .agg(
        states=("target_p", "size"),
        total_mw=("target_p", "sum"),
        min_hours=("average_hours", "min"),
        max_hours=("average_hours", "max"),
    )
    .reset_index()
)
identified_deep = deep_identity[deep_identity.status == "identified"]
print(
    "Smallest identified deep split value (MW):",
    float(identified_deep.min_vertex_value_mw.min()),
)
interval_deep = deep_identity[deep_identity.status == "interval"]
print("Deep states with a feasible interval:", len(interval_deep))
print(
    "Of those, states whose 48 h lower bound is positive:",
    int((interval_deep.x48_min > 0.0).sum()),
)
display(
    interval_deep[
        [
            "scenario",
            "financial_year",
            "subregion",
            "target_p",
            "average_hours",
            "x20_min",
            "x20_max",
            "x24_min",
            "x24_max",
            "x48_min",
            "x48_max",
        ]
    ].reset_index(drop=True)
)

# %% [markdown]
# #### Joint bounds across years for TAS in Accelerated Transition
#
# The intervals above treat each FY on its own. Consecutive FYs are linked, because Core `Dispatchable Built` and `Dispatchable Retired` publish the deep gross build `B_t` and gross retirement `R_t` for TAS. TAS has no named deep storage, so both flows belong to New Entrant stock. The joint system over all FYs is
#
# \[
# x_{h,t}=x_{h,t-1}+b_{h,t}-r_{h,t},\qquad \sum_h b_{h,t}=B_t,\qquad \sum_h r_{h,t}=R_t,
# \]
#
# together with the two moment equations in every FY and `x, b, r ≥ 0`. A linear programme minimises and maximises each `x_{h,t}` under that system. Values are scaled to µW-equivalent units (MW × 10⁶) so that the solver tolerance sits far below the stock magnitudes.

# %%
from scipy.optimize import linprog


def core_deep_flow(sid: int, sheet: str, subregion: str) -> np.ndarray:
    rows = CORE_ROWS[sid][sheet]
    header = rows[2]
    fys = [value for value in header[4:] if isinstance(value, str)]
    matches = [
        row
        for row in rows[3:]
        if row[0] == CDP
        and row[2] == subregion
        and row[3] == "Deep utility-scale storage"
    ]
    assert len(matches) == 1, (sheet, subregion)
    return fys, np.array(
        [float(value or 0.0) for value in matches[0][4 : 4 + len(fys)]]
    )


JOINT_SID = 3
JOINT_SUBREGION = "TAS"
JOINT_HOURS = (20.0, 24.0, 48.0)
SCALE = 1e6
fys_b, built_levels = core_deep_flow(JOINT_SID, "Dispatchable Built", JOINT_SUBREGION)
fys_r, retired_levels = core_deep_flow(
    JOINT_SID, "Dispatchable Retired", JOINT_SUBREGION
)
assert fys_b == fys_r
joint_fys = fys_b
tas_series = (
    raw_target[
        (raw_target.scenario == JOINT_SID)
        & (raw_target.subregion == JOINT_SUBREGION)
        & (raw_target.depth == "deep")
    ]
    .set_index("financial_year")
    .reindex(joint_fys)
)
assert tas_series.named_power.abs().max() == 0.0
P_t = tas_series.power_residual.to_numpy() * SCALE
E_t = tas_series.energy_residual.to_numpy() * SCALE
B_t = np.diff(built_levels) * SCALE
R_t = -np.diff(retired_levels) * SCALE
assert np.allclose(np.diff(P_t), B_t - R_t, atol=1e-3)
assert all(
    set(JOINT_HOURS) >= set(durations)
    for durations in deep_identity[
        (deep_identity.scenario == SCENARIOS[JOINT_SID])
        & (deep_identity.subregion == JOINT_SUBREGION)
    ].durations
)

T = len(joint_fys)
H = len(JOINT_HOURS)


def var(kind: str, h: int, t: int) -> int:
    # x has T periods; b and r have T-1 annual flows.
    if kind == "x":
        return h * T + t
    offset = H * T if kind == "b" else H * T + H * (T - 1)
    return offset + h * (T - 1) + (t - 1)


n_vars = H * T + 2 * H * (T - 1)
A_eq, b_eq = [], []
for t in range(T):
    power_row = np.zeros(n_vars)
    energy_row = np.zeros(n_vars)
    for h, hours in enumerate(JOINT_HOURS):
        power_row[var("x", h, t)] = 1.0
        energy_row[var("x", h, t)] = hours
    A_eq += [power_row, energy_row]
    b_eq += [max(P_t[t], 0.0), max(E_t[t], 0.0)]
for t in range(1, T):
    build_row = np.zeros(n_vars)
    retire_row = np.zeros(n_vars)
    for h in range(H):
        stock_row = np.zeros(n_vars)
        stock_row[var("x", h, t)] = 1.0
        stock_row[var("x", h, t - 1)] = -1.0
        stock_row[var("b", h, t)] = -1.0
        stock_row[var("r", h, t)] = 1.0
        A_eq.append(stock_row)
        b_eq.append(0.0)
        build_row[var("b", h, t)] = 1.0
        retire_row[var("r", h, t)] = 1.0
    A_eq += [build_row, retire_row]
    b_eq += [max(B_t[t - 1], 0.0), max(R_t[t - 1], 0.0)]
A_eq = np.array(A_eq)
b_eq = np.array(b_eq)

# The moment equations and published flows come from different sheets, so
# allow each equation the 1e-9 MW sign tolerance instead of exact equality.
slack = SIGN_TOLERANCE_MW * SCALE
A_ub = np.vstack([A_eq, -A_eq])
b_ub = np.concatenate([b_eq + slack, -(b_eq - slack)])

joint_rows = []
for t, fy in enumerate(joint_fys):
    if P_t[t] <= 0.0:
        continue
    record = {"financial_year": fy, "target_p": P_t[t] / SCALE}
    for h, hours in enumerate(JOINT_HOURS):
        c = np.zeros(n_vars)
        c[var("x", h, t)] = 1.0
        low = linprog(c, A_ub=A_ub, b_ub=b_ub, bounds=(0, None), method="highs")
        high = linprog(-c, A_ub=A_ub, b_ub=b_ub, bounds=(0, None), method="highs")
        assert low.status == 0 and high.status == 0, (
            fy,
            hours,
            low.message,
            high.message,
        )
        record[f"x{int(hours)}_joint_min"] = low.fun / SCALE
        record[f"x{int(hours)}_joint_max"] = -high.fun / SCALE
    joint_rows.append(record)
joint_bounds = pd.DataFrame(joint_rows).merge(
    interval_deep[["financial_year", "x48_min", "x48_max"]], on="financial_year"
)
joint_bounds["x48_narrowed"] = (
    joint_bounds.x48_joint_min > joint_bounds.x48_min + SIGN_TOLERANCE_MW
) | (joint_bounds.x48_joint_max < joint_bounds.x48_max - SIGN_TOLERANCE_MW)
print(
    "TAS Accelerated Transition FYs with published deep retirement:",
    [joint_fys[t + 1] for t in np.flatnonzero(R_t > slack)],
)
print(
    "FYs whose joint 48 h interval is narrower than the per-FY interval:",
    int(joint_bounds.x48_narrowed.sum()),
    "of",
    len(joint_bounds),
)
print(
    "Joint 48 h lower bounds range (MW):",
    float(joint_bounds.x48_joint_min.min()),
    "to",
    float(joint_bounds.x48_joint_min.max()),
)
print(
    "FYs where every duration's joint interval is a point (width ≤ 1e-9 MW):",
    int(
        sum(
            all(
                row[f"x{int(h)}_joint_max"] - row[f"x{int(h)}_joint_min"]
                <= SIGN_TOLERANCE_MW
                for h in JOINT_HOURS
            )
            for _, row in joint_bounds.iterrows()
        )
    ),
)
display(joint_bounds)

# %% [markdown]
# ### Installed stock against PLEXOS build limits
#
# `Max Units Built` bounds the units a candidate can build in aggregate over the planning horizon, and one unit is 1 MW. Cumulative gross build is at least the largest installed stock, so for each scenario, subregion, and duration the largest stock must not exceed the sum of `Max Units Built` over the buildable candidates of that duration. Each candidate contributes its largest positive record. Deep states with three durations contribute their lower bound, which is a necessary check only.

# %%
limit_records = []
for sid, table in candidate_tables.items():
    for row in table.itertuples():
        limit_records.append(
            {
                "scenario": SCENARIOS[sid],
                "subregion": row.subregion,
                "hours": float(row.hours_nominal),
                "max_units_built": max(value for _, value in row.max_units_records),
            }
        )
limits = (
    pd.DataFrame(limit_records)
    .groupby(["scenario", "subregion", "hours"], as_index=False)
    .max_units_built.sum()
)

stock_records = []
for column, hours in (("bess_2h_mw", 2.0), ("bess_4h_mw", 4.0), ("bess_8h_mw", 8.0)):
    values = odp_split[["scenario", "subregion", column]].dropna()
    for (sid, subregion), group in values.groupby(["scenario", "subregion"]):
        stock_records.append(
            {
                "scenario": SCENARIOS[int(sid)],
                "subregion": subregion,
                "hours": hours,
                "largest_stock_mw": float(group[column].max()),
            }
        )
for h in (20.0, 24.0, 48.0):
    for (scenario, subregion), group in deep_identity.groupby(
        ["scenario", "subregion"]
    ):
        if h in {d for durations in group.durations for d in durations}:
            stock_records.append(
                {
                    "scenario": scenario,
                    "subregion": subregion,
                    "hours": h,
                    "largest_stock_mw": float(group[f"x{int(h)}_min"].max()),
                }
            )
stock_vs_limit = pd.DataFrame(stock_records).merge(
    limits, on=["scenario", "subregion", "hours"], how="left"
)
stock_vs_limit = stock_vs_limit[stock_vs_limit.largest_stock_mw > SIGN_TOLERANCE_MW]
assert stock_vs_limit.max_units_built.notna().all()
stock_vs_limit["limit_share"] = (
    stock_vs_limit.largest_stock_mw / stock_vs_limit.max_units_built
)
print("Positive stock groups checked:", len(stock_vs_limit))
print(
    "Groups whose largest stock exceeds the summed limit:",
    int((stock_vs_limit.limit_share > 1.0).sum()),
)
print(
    "Largest stock share of the summed limit:", float(stock_vs_limit.limit_share.max())
)
display(
    stock_vs_limit.sort_values("limit_share", ascending=False)
    .head(10)
    .reset_index(drop=True)
)
assert (stock_vs_limit.limit_share <= 1.0).all()

# %% [markdown]
# ## 7. Capability schedules from installed stock
#
# The schedules come directly from the per-FY installed stock identified above.
# No arbitrary candidate allocation and no build/retirement reconstruction is
# needed to construct `ESS_pmax_sched`, `ESS_lmax_sched`, or `ESS_emax_sched`.
#
# The table below checks, for each group `g`, the stock identity
#
# \[
# x_{g,t}=x_{g,t-1}+b_{g,t}-r_{g,t}
# \]
#
# with the minimum-turnover witness `b=max(Δx,0)`, `r=max(−Δx,0)`. That witness is net stock change, not gross flow. Core `Dispatchable Built` and `Dispatchable Retired` publish gross build and retirement MW at depth resolution only, with no 2 h / 4 h / 8 h split, and `proof_isp2026_ess_dispatchable_built_retired.py` derives the New Entrant gross flows at that resolution. The overlapping part `min(b, r)` of a simultaneous build and retirement leaves the installed stock unchanged, so it is event data, not ESS capability, and it is not an ESS output.
#
# Capability coefficients are source-backed:
#
# ```text
# group                pmax/MW   lmax/MW   nominal MWh/MW   operational MWh/MW
# STORAGE_BESS_2H        1          1             2                 1.64
# STORAGE_BESS_4H        1          1             4                 3.44
# STORAGE_BESS_8H        1          1             8                 7.04
# ```

# %%
group_specs = {
    "STORAGE_BESS_2H": ("bess_2h_mw", 2.0, 1.64),
    "STORAGE_BESS_4H": ("bess_4h_mw", 4.0, 3.44),
    "STORAGE_BESS_8H": ("bess_8h_mw", 8.0, 7.04),
}

state_records = []
base_keys = odp_split[["scenario", "financial_year", "subregion"]].drop_duplicates()
for base in base_keys.itertuples(index=False):
    rows = odp_split[
        (odp_split.scenario == base.scenario)
        & (odp_split.financial_year == base.financial_year)
        & (odp_split.subregion == base.subregion)
    ]
    for group, (column, hours, effective) in group_specs.items():
        mw = float(rows[column].sum())
        state_records.append(
            {
                "scenario": int(base.scenario),
                "financial_year": base.financial_year,
                "subregion": base.subregion,
                "output_group": group,
                "hours_nominal": hours,
                "pmax": mw,
                "lmax": mw,
                "emax_nominal": hours * mw,
                "emax": effective * mw,
            }
        )

group_states = pd.DataFrame(state_records)
group_states["fy_start_year"] = group_states.financial_year.str[:4].astype(int)
group_states = group_states.sort_values(
    ["scenario", "subregion", "output_group", "fy_start_year"]
).reset_index(drop=True)

for capability in ("pmax", "lmax", "emax_nominal", "emax"):
    group_states[f"delta_{capability}"] = (
        group_states.groupby(["scenario", "subregion", "output_group"])[capability]
        .diff()
        .fillna(group_states[capability])
    )

group_states["build_mw_witness"] = group_states.delta_pmax.clip(lower=0.0)
group_states["retire_mw_witness"] = (-group_states.delta_pmax).clip(lower=0.0)
group_states["prior_pmax"] = (
    group_states.groupby(["scenario", "subregion", "output_group"])
    .pmax.shift(1)
    .fillna(0.0)
)
group_states["state_identity_error"] = (
    group_states.prior_pmax
    + group_states.build_mw_witness
    - group_states.retire_mw_witness
    - group_states.pmax
)

negative_schedule_states = group_states[
    (group_states[["pmax", "lmax", "emax_nominal", "emax"]] < 0.0).any(axis=1)
]
print(
    "Strictly negative reconstructed BESS schedule states:",
    len(negative_schedule_states),
)
if len(negative_schedule_states):
    negative_schedule_summary = (
        negative_schedule_states.groupby("output_group")
        .agg(
            states=("pmax", "size"),
            minimum_mw=("pmax", "min"),
            maximum_mw=("pmax", "max"),
        )
        .reset_index()
    )
    display(negative_schedule_summary)
    negative_values = negative_schedule_states[
        ["pmax", "lmax", "emax_nominal", "emax"]
    ].to_numpy()
    print(
        "Largest absolute negative schedule value:",
        float(np.abs(negative_values).max()),
    )
assert group_states.state_identity_error.abs().max() < 1e-8
assert np.allclose(group_states.pmax, group_states.lmax, atol=STRICT)

# Reconcile the grouped physical output back to every ODP Core residual pool.
reconcile_records = []
for row in odp_split.itertuples():
    exact_zero = row.target_p == 0.0 and row.target_e == 0.0
    positive = row.target_p > 0.0 and row.target_e > 0.0
    if exact_zero:
        p = 0.0
        e = 0.0
    elif positive and row.depth == "shallow":
        p = row.bess_2h_mw
        e = 2.0 * row.bess_2h_mw
    elif positive and row.depth == "medium":
        p = row.bess_4h_mw + row.bess_8h_mw
        e = 4.0 * row.bess_4h_mw + 8.0 * row.bess_8h_mw
    else:
        continue
    reconcile_records.append(
        {
            "scenario": int(row.scenario),
            "financial_year": row.financial_year,
            "subregion": row.subregion,
            "depth": row.depth,
            "p_error": float(p - row.target_p),
            "e_error": float(e - row.target_e),
        }
    )
reconcile = pd.DataFrame(reconcile_records)
assert reconcile.p_error.abs().max() < 1e-5
assert reconcile.e_error.abs().max() < 1e-5

# Preserve the exact sign of every source REZ residual. The REZ granularity
# proof performs the detailed attribution of strictly positive rows; negative
# rows remain diagnostics and are not converted to zero.
positive_rez = rez_target[rez_target.residual_mw > 0.0].copy()
negative_rez = rez_target[rez_target.residual_mw < 0.0].copy()
print("Strictly positive REZ rows:", len(positive_rez))
print("Strictly negative REZ rows:", len(negative_rez))

# Target-stock evidence for why retirement/replacement cannot be triggered only
# from negative MW at the aggregate Core-pool level.
target_diff = raw_target.copy()
target_diff["delta_power"] = target_diff.groupby(
    ["scenario", "subregion", "depth"]
).power_residual.diff()
target_diff["delta_energy"] = target_diff.groupby(
    ["scenario", "subregion", "depth"]
).energy_residual.diff()
mw_up_energy_down = target_diff[
    (target_diff.delta_power > 0.0) & (target_diff.delta_energy < 0.0)
][
    ["scenario", "financial_year", "subregion", "depth", "delta_power", "delta_energy"]
].copy()
mw_up_energy_down["scenario_label"] = mw_up_energy_down.scenario.map(SCENARIOS)

print(
    "Negative annual physical-group pmax deltas:",
    int((group_states.delta_pmax < 0.0).sum()),
)
print(
    "Strictly negative final schedule values:",
    int((group_states[["pmax", "lmax", "emax_nominal", "emax"]] < 0.0).sum().sum()),
)
print("Rows with aggregate DeltaMW > 0 but DeltaMWh < 0:", len(mw_up_energy_down))
if len(mw_up_energy_down):
    display(mw_up_energy_down)

# %% [markdown]
# ### Sign tolerance for installed schedules
#
# The negative split values are at the scale of double-precision rounding of Core and named totals, which is about 1e−13 MW for totals near 1,000 MW. A tolerance can set them to zero only if it separates them from every value that carries information. The table counts all nonzero split values `x2`, `x4`, `x8`, and positive deep `P` by decade of magnitude and by sign. A decade with no values between the two clusters is the gap the tolerance must sit in.
#
# The rule applied below is `|x| ≤ 1e−9 MW → 0`. A negative value below `−1e−9 MW` would fail rather than be set to zero. This threshold is the zero cleanup for installed stock and duration splits only. The proof's other checks keep their own tolerances.

# %%
split_values = pd.concat(
    [
        odp_split.loc[shallow_positive, "bess_2h_mw"],
        odp_split.loc[medium_positive, "bess_4h_mw"],
        odp_split.loc[medium_positive, "bess_8h_mw"],
        odp_split.loc[deep_mask & positive_stock, "target_p"],
    ],
    ignore_index=True,
)
split_values = split_values[split_values != 0.0]
magnitude_table = pd.crosstab(
    np.floor(np.log10(split_values.abs())).astype(int).rename("decade"),
    np.where(split_values > 0.0, "positive", "negative"),
)
display(magnitude_table)

below = split_values[split_values.abs() <= SIGN_TOLERANCE_MW]
above = split_values[split_values.abs() > SIGN_TOLERANCE_MW]
print(
    "Values at or below the tolerance:",
    len(below),
    "largest magnitude:",
    float(below.abs().max()),
)
print(
    "Values above the tolerance:",
    len(above),
    "smallest magnitude:",
    float(above.abs().min()),
)
print("Negative values above the tolerance:", int((above < 0.0).sum()))
assert (above > 0.0).all()
assert below.abs().max() < 1e-11 and above.abs().min() > 1e-6

schedule_columns = ["pmax", "lmax", "emax_nominal", "emax"]
schedule_values = group_states[schedule_columns].to_numpy()
cleaned = np.where(np.abs(schedule_values) <= SIGN_TOLERANCE_MW, 0.0, schedule_values)
print(
    "Schedule values changed by the tolerance:", int((cleaned != schedule_values).sum())
)
print(
    "Largest schedule magnitude changed (MW or MWh):",
    float(np.abs(schedule_values[cleaned != schedule_values]).max()),
)
print("Negative schedule values after the tolerance:", int((cleaned < 0.0).sum()))
assert (cleaned >= 0.0).all()

cleaned_unavailable = unavailable_positive_groups[
    unavailable_positive_groups.mw > SIGN_TOLERANCE_MW
]
print(
    "Positive values without an available candidate after the tolerance:",
    len(cleaned_unavailable),
)
assert cleaned_unavailable.empty

# %% [markdown]
# ### Strict-sign REZ evidence and named Core-depth exceptions
#
# Positive and negative REZ residuals retain their source signs at every
# magnitude. Exact-zero REZ residuals do not establish absence of a candidate
# mapped to that REZ. Positive rows are classified against the released
# candidate geography, and unresolved rows remain visible in the output.
#
# Named-storage Core-depth exceptions remain valid named-side corrections; they
# are not evidence for generic New Entrant cross-depth rebooking.

# %% [markdown]
# ## 8. Two-level family/duration investigation
#
# ### Level A — ODP result
#
# The ODP BESS state is tested at 2 h / 4 h / 8 h. Generic 1 h BESS and
# 10 h PHES are disabled by ODP Max Units Built = 0. Positive deep residuals
# remain separate PHES evidence and are split by available deep duration in
# section 6. A small positive value is not zeroed or treated as proof of a
# particular candidate build.
#
# Level B extends the evidence to every published Core CDP without applying the ODP-only XML gate.

# %% [markdown]
# ### Level B — exact-sign Core-only diagnostic
#
# Each scenario's 35 published Core paths are joined to the named-stock values
# from the shared residual matrix. The alternate-CDP scan retains every exact
# sign and does not apply ODP PLEXOS buildability to the other CDPs.
#
# The 4 h / 8 h / 10 h moment hull is checked before calculating 10 h bounds.
# Positive rows outside that hull are characterised separately.


# %%
def _core_storage_table(
    rows: list[tuple],
) -> tuple[dict[tuple[str, str, str], dict[str, float]], list[str]]:
    header = list(rows[2])
    fys = [
        value
        for value in header
        if isinstance(value, str)
        and len(value) == 7
        and value[4] == "-"
        and value[:4].isdigit()
    ]
    result: dict[tuple[str, str, str], dict[str, float]] = {}
    for row in rows[3:]:
        if len(row) < 4 or row[3] not in DEPTH_LABEL:
            continue
        key = (str(row[0]), str(row[2]), DEPTH_LABEL[row[3]])
        result[key] = {fy: float(row[header.index(fy)] or 0.0) for fy in fys}
    return result, fys


def cdp_labels(rows: list[tuple]) -> set[str]:
    labels = set()
    for row in rows:
        for value in row:
            if isinstance(value, str):
                match = re.fullmatch(
                    r"(Counterfactual|CDP\d+)(?:\s*\(ODP\))?",
                    value.strip(),
                )
                if match:
                    labels.add(match.group(1))
    return labels


core_tables = {}
available_cdps = {}
all_fys: set[str] = set()
all_subregion_depth: set[tuple[str, str]] = set()
for sid, scenario_label in SCENARIOS.items():
    capacity, fys = _core_storage_table(CORE_ROWS[sid]["Storage Capacity"])
    energy, _ = _core_storage_table(CORE_ROWS[sid]["Storage Energy"])
    available = cdp_labels(CORE_ROWS[sid]["Available CDPs"])
    assert len(available) == 35, (scenario_label, available)
    assert cdp_labels([(key[0],) for key in capacity]) == available, scenario_label
    assert cdp_labels([(key[0],) for key in energy]) == available, scenario_label
    available_cdps[sid] = available
    core_tables[sid] = (capacity, energy, fys)
    all_fys.update(fys)
    all_subregion_depth.update((subregion, depth) for _, subregion, depth in capacity)

named_columns = [
    "subregion",
    "depth",
    "financial_year",
    "named_power",
    "named_energy",
]
shared_named = raw_target[named_columns].drop_duplicates()
assert not shared_named.duplicated(named_columns[:3]).any(), (
    "Named totals differ across scenarios"
)
named_depth_lookup = {
    (row.subregion, row.depth, row.financial_year): (
        row.named_power,
        row.named_energy,
    )
    for row in shared_named.itertuples()
}
assert all(
    (subregion, depth, fy) in named_depth_lookup
    for subregion, depth in all_subregion_depth
    for fy in all_fys
)

cross_cdp_records = []
missing_energy_keys = []
for sid, scenario_label in SCENARIOS.items():
    capacity, energy, fys = core_tables[sid]
    for key, capacity_series in capacity.items():
        cdp, subregion, depth = key
        energy_series = energy.get(key)
        if energy_series is None:
            source_values = list(capacity_series.values())
            if any(value != 0.0 for value in source_values):
                finite_values = [
                    abs(value) for value in source_values if np.isfinite(value)
                ]
                missing_energy_keys.append(
                    {
                        "scenario": sid,
                        "scenario_label": scenario_label,
                        "cdp": cdp,
                        "subregion": subregion,
                        "depth": depth,
                        "max_abs_capacity_mw": max(finite_values, default=np.nan),
                    }
                )
            continue

        for fy in fys:
            named_power, named_energy = named_depth_lookup[(subregion, depth, fy)]
            source_power = capacity_series[fy]
            source_energy = 1000.0 * energy_series[fy]
            cross_cdp_records.append(
                {
                    "scenario": sid,
                    "scenario_label": scenario_label,
                    "cdp": cdp,
                    "financial_year": fy,
                    "subregion": subregion,
                    "depth": depth,
                    "residual_mw": source_power - named_power,
                    "residual_mwh": source_energy - named_energy,
                }
            )

cross_cdp = pd.DataFrame(cross_cdp_records)
missing_energy = pd.DataFrame(missing_energy_keys)
for sid, scenario_label in SCENARIOS.items():
    matched_cdps = cdp_labels(
        [
            (label,)
            for label in cross_cdp.loc[
                cross_cdp.scenario == sid,
                "cdp",
            ]
        ]
    )
    assert matched_cdps == available_cdps[sid], scenario_label
    print(scenario_label, "Core CDPs matched:", len(matched_cdps))
assert cross_cdp[["scenario", "cdp"]].drop_duplicates().shape[0] == 105
assert not cross_cdp.duplicated(
    ["scenario", "cdp", "financial_year", "subregion", "depth"]
).any()
print("Matched Core storage MW/MWh cells:", len(cross_cdp))
print("Nonzero capacity keys without Storage Energy:", len(missing_energy))
if not missing_energy.empty:
    display(missing_energy)

power = cross_cdp.residual_mw
energy = cross_cdp.residual_mwh
finite = np.isfinite(power) & np.isfinite(energy)
negative_component = (power < 0.0) | (energy < 0.0)
exact_zero = (power == 0.0) & (energy == 0.0)
positive_both = (power > 0.0) & (energy > 0.0)
cross_cdp["sign_class"] = np.select(
    [
        ~finite,
        negative_component,
        exact_zero,
        positive_both,
    ],
    [
        "non_finite",
        "negative_component",
        "exact_zero",
        "positive_both",
    ],
    default="one_sided_positive",
)

sign_summary = (
    cross_cdp.groupby(["scenario_label", "sign_class"])
    .size()
    .rename("cells")
    .reset_index()
)
display(sign_summary)
for column in ("residual_mw", "residual_mwh"):
    print(
        column,
        "strictly positive / exact zero / strictly negative:",
        int((cross_cdp[column] > 0.0).sum()),
        int((cross_cdp[column] == 0.0).sum()),
        int((cross_cdp[column] < 0.0).sum()),
    )

deep_positive = cross_cdp[
    (cross_cdp.depth == "deep")
    & (cross_cdp.residual_mw > 0.0)
    & (cross_cdp.residual_mwh > 0.0)
]
deep_summary = (
    deep_positive.groupby("scenario_label")
    .agg(
        positive_cells=("scenario", "size"),
        residual_mw=("residual_mw", "sum"),
        residual_mwh=("residual_mwh", "sum"),
    )
    .reindex(SCENARIOS.values(), fill_value=0)
)
display(deep_summary)

medium_positive = cross_cdp[
    (cross_cdp.depth == "medium")
    & (cross_cdp.residual_mw > 0.0)
    & (cross_cdp.residual_mwh > 0.0)
].copy()
assert np.isfinite(medium_positive[["residual_mw", "residual_mwh"]].to_numpy()).all()
medium_positive["average_hours"] = (
    medium_positive.residual_mwh / medium_positive.residual_mw
)
medium_positive["duration_hull_feasible"] = (
    medium_positive.residual_mwh >= 4.0 * medium_positive.residual_mw
) & (medium_positive.residual_mwh <= 10.0 * medium_positive.residual_mw)

duration_hull_infeasible = medium_positive[
    ~medium_positive.duration_hull_feasible
].copy()
below_4h = duration_hull_infeasible[
    duration_hull_infeasible.residual_mwh < 4.0 * duration_hull_infeasible.residual_mw
].copy()
above_10h = duration_hull_infeasible[
    duration_hull_infeasible.residual_mwh > 10.0 * duration_hull_infeasible.residual_mw
].copy()
assert len(below_4h) + len(above_10h) == len(duration_hull_infeasible)

hull_violation_rows = pd.concat(
    [
        below_4h.assign(
            duration_violation_class="below_4h",
            abs_duration_violation_hours=4.0 - below_4h.average_hours,
        ),
        above_10h.assign(
            duration_violation_class="above_10h",
            abs_duration_violation_hours=above_10h.average_hours - 10.0,
        ),
    ],
    ignore_index=True,
)
hull_violation_index = pd.MultiIndex.from_product(
    [SCENARIOS.values(), ["below_4h", "above_10h"]],
    names=["scenario_label", "duration_violation_class"],
)
hull_violation_summary = (
    hull_violation_rows.groupby(["scenario_label", "duration_violation_class"])
    .agg(
        rows=("scenario", "size"),
        max_abs_duration_violation_hours=("abs_duration_violation_hours", "max"),
        max_residual_mw=("residual_mw", "max"),
        max_residual_mwh=("residual_mwh", "max"),
    )
    .reindex(hull_violation_index)
)
hull_violation_summary["rows"] = hull_violation_summary["rows"].fillna(0).astype(int)
display(hull_violation_summary)

medium_feasible = medium_positive[medium_positive.duration_hull_feasible].copy()
medium_feasible["x10_min_mw"] = np.maximum(
    0.0,
    (medium_feasible.residual_mwh - 8.0 * medium_feasible.residual_mw) / 2.0,
)
medium_feasible["x10_max_mw"] = np.minimum(
    medium_feasible.residual_mw,
    np.maximum(
        0.0,
        (medium_feasible.residual_mwh - 4.0 * medium_feasible.residual_mw) / 6.0,
    ),
)
medium_summary = (
    medium_feasible.groupby("scenario_label")
    .agg(
        duration_hull_feasible_positive_cells=("scenario", "size"),
        feasible_cells_with_positive_x10_lower_bound=(
            "x10_min_mw",
            lambda values: int((values > 0.0).sum()),
        ),
        x10_lower_bound_sum_mw=("x10_min_mw", "sum"),
        x10_lower_bound_max_mw=("x10_min_mw", "max"),
        x10_upper_bound_sum_mw=("x10_max_mw", "sum"),
    )
    .reindex(SCENARIOS.values(), fill_value=0)
)
display(medium_summary)
print("Positive deep Core-only rows:", len(deep_positive))
print("Positive medium Core-only rows:", len(medium_positive))
print(
    "Positive medium rows outside 4–10 h duration hull:", len(duration_hull_infeasible)
)

# %% [markdown]
# ## Finding
#
# ### Production contract
#
# 1. `ESS.csv` and `ESS_*_sched` carry installed capability stock. Each FY is identified independently from `P*_t = Core − named` MW and `E*_t = Core − named` MWh and the candidates buildable in that FY. No FY is rolled forward from the previous one, and no duration-level gross build or retirement is required to produce the outputs.
# 2. Shallow is `x2 = P`. Medium is `x4 = (8P − E)/4` and `x8 = (E − 4P)/4`. Deep with one available duration is `x_h = P`, and with two it is the closed form in section 6. No optimiser is required.
# 3. TAS Accelerated Transition deep has the candidate set {20, 24, 48} h and is not identified in 15 states. When, and only when, the normal solver returns ambiguous for TAS, Accelerated Transition, deep, with that candidate set, set `x20 = 0`, `x48 = (E − 24P)/24`, and `x24 = P − x48`, then apply the normal non-negativity and aggregate-reconstruction checks. This is an explicit approximation of candidate attribution, not AEMO's allocation. It preserves total MW and nominal MWh exactly and gives the minimum 48 h share feasible in each FY. All three candidates are PHES, so no BESS degradation factor applies to operational `emax`. TAS deep in Slower Growth and Step Change ({20, 24} h) remains identified, and Cethana stays available there.
# 4. Installed stock and duration splits use the zero cleanup `|x| ≤ 1e−9 MW → 0`. A value below −1e−9 MW fails. Other numerical checks keep their own tolerances.
# 5. For installed stock `x` of duration `h`: `pmax = x`, `lmax = x`, nominal energy `= h x`, and operational `emax = α h x` (section 3). Nominal and operational energy stay distinct.
# 6. PLEXOS decides candidate buildability (first positive date, `Max Units Built`, `Max Power`) and gives cumulative build limits. It is not a source of installed stock.
# 7. Core Built and Retired, minus named gross changes computed from the same named trajectories as the stock residual, give New Entrant gross flows at depth resolution. They validate the stock trajectory and are not an ESS output. `max(±Δx, 0)` is net stock change, not gross flow. Technical life supports degradation only and does not schedule retirement.
#
# AEMO's 2025 methodology describes capacity-outlook modelling as a linear
# programme with linearised investment decisions. VRE, battery, and pumped
# hydro builds can remain continuous and unrounded
# ([§§2.1 and 2.4.6, pp. 8–9 and 52–53](https://www.aemo.com.au/-/media/files/stakeholder_consultation/consultations/nem-consultations/2024/2026-isp-methodology/isp-methodology-june-2025.pdf)).
# Small positive storage residuals can therefore be consistent with fractional
# builds. This does not identify selected candidates or prove an actual build.
#
# The exact-sign matrix applies no magnitude cutoff and retains the source sign of every residual.
#
# ### Level A — ODP
#
# The released ODP models leave 2 h, 4 h, and 8 h BESS, Cethana 20 h, and 24 h PHES buildable in every scenario, and 48 h PHES buildable only in Accelerated Transition. Generic 1 h BESS and generic 10 h PHES objects exist in every scenario, but each has `Max Units Built = 0`. No buildable object carries an explicit `Max Load` record, so the schedules use the symmetric convention `lmax = pmax` described in section 3. The PLEXOS `Capacity` coefficients match the IASR degradation formula, giving 1.64, 3.44, and 7.04 MWh of operational energy per MW for 2 h, 4 h, and 8 h BESS.
#
# Positive shallow residuals have implied durations from 1.9999999979 h to 2.0000000008 h, so each one is 2 h BESS stock. Positive medium residuals range from 3.99999999999999 h to 8.0000000029 h, so the closed-form 4 h / 8 h split applies to every one of them. The split is negative in 115 states, and the most negative value is −1.36e−12 MW. These states carry into the grouped schedules as 460 negative capability values (115 states × 4 columns), the largest in magnitude −5.46e−12. A further 120 positive split values fall in a subregion and FY with no available candidate of that duration. The largest is 3.64e−12 MW. The grouped schedules satisfy the stock identity `x_t = x_{t−1} + b_t − r_t` and reconcile to every exact-zero and strictly positive shallow and medium Core pool within the asserted 1e-5 tolerance.
#
# Nonzero split values fall in two clusters separated by six empty decades. The 240 values of magnitude at most 3.64e−12 MW include every negative value. The other 1,071 values are all positive, and the smallest is 6.53e−5 MW. The rule `|x| ≤ 1e−9 MW → 0` changes 960 schedule values, none larger in magnitude than 1.46e−11, and leaves no negative schedule value and no positive value without an available candidate. A negative value below −1e−9 MW would fail rather than be set to zero.
#
# The 125 positive deep ODP residuals total 0.046 MW and 1.22 MWh. Their implied durations range from 21.59 h to 34.84 h, and none lies outside the available candidate-duration range. In CNSW, CQ, NNSW, and WNV, the mainland subregions with a positive deep state, 24 h PHES is the only available deep duration, and each of their 103 states sits at 24 h to within 2.4e−8 h. TAS has Cethana 20 h and 24 h PHES in Slower Growth and Step Change, and the closed form identifies its 7 states there. The TAS FY2049-50 Slower Growth source reconstruction is in `proof_isp2026_ess_tas_deep_continuous_build.py`. TAS in Accelerated Transition also has 48 h PHES, so its 15 states have three durations and are not identified. Their average durations of 30.18 h to 34.84 h force a positive 48 h share in every one of them. These per-FY 48 h lower bounds range from 8.0e−5 MW to 7.4e−4 MW, and 20 h and 24 h can each be zero. Linking the FYs through the stock identity and the published TAS deep gross flows, whose only retirement is in FY2044-45, narrows the 48 h interval in 9 of the 15 FYs. For example, the FY2049-50 lower bound rises from 7.408e−4 MW to 7.429e−4 MW. No FY's joint interval shrinks to a point for every duration, so the TAS Accelerated Transition deep split stays ambiguous. The `x20 = 0` approximation of contract item 3 is feasible in every FY on its own. In the same 9 FYs, the joint bounds require a positive 20 h share of 3.74e−6 MW to 1.25e−5 MW, so in those FYs the approximated trajectory is not consistent with the published TAS deep gross flows. The aggregates it preserves are unaffected.
#
# No installed stock exceeds its PLEXOS build limit, so the limits are feasibility guards, not binding reconstruction equations. Across the 79 positive scenario, subregion, and duration groups, the largest stock reaches at most 8.5% of the summed `Max Units Built` of the buildable candidates, in Step Change SNW 4 h BESS (4,250.8 MW against 50,000).
#
# Annual changes are signed. One state has a material MW increase together with an MWh decrease: Step Change CSA medium changes by +31.7 MW and −857.1 MWh in FY2049-50. A negative MW change alone therefore cannot be the only trigger for retirement or replacement. Given the named-asset rules, Core Built and Retired give the New Entrant gross build and retirement at depth resolution, and `proof_isp2026_ess_dispatchable_built_retired.py` shows that the minimum-turnover witness understates them in 10 ODP states. Stock and gross turnover therefore carry different information. The schedules need only the stock, and the unidentified duration-level turnover does not block an identified stock schedule.
#
# ### Level B — all published Core CDPs
#
# All 35 published Core CDP labels are present in each scenario (105 paths). Twelve nonzero CDP3 capacity keys (SEV and NSA, shallow and medium, in all three scenarios) have no matching Storage Energy row. They are excluded from MW/MWh duration inference, so this sweep cannot determine whether those keys require or exclude generic 10 h PHES.
#
# Alternative CDPs have no published PLEXOS eligibility gate, so the ODP candidate gate is not applied to them. The scan finds 4,810 positive deep cells, which total 2.504 MW and 65.13 MWh across the three scenarios.
#
# The 544 positive medium rows outside the 4 h / 8 h / 10 h duration hull are split by the violated bound. The table reports each group's count, largest absolute duration violation, maximum residual MW, and maximum residual MWh. All 544 are below 4 h and none is above 10 h. The largest duration violation is 6.48401909942e-08 h. This small departure is consistent with precision differences, but its source is not established. These rows are excluded from the 10 h interval calculation.
#
# For feasible positive medium rows only, `x10_min_mw` is an algebraic lower bound under the moment equations. The table reports the count, sum, and maximum of these bounds by scenario. Across all scenarios, 3,257 bounds are exactly positive. Their sum is 2.34e−9 MW and the largest is 3.64e−12 MW. A positive bound does not prove that a 10 h candidate was selected.

# %%
