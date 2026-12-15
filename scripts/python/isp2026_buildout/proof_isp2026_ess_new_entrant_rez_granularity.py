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
# # ISP 2026 ESS — New Entrant REZ granularity proof
#
# Core `REZ Generation Capacity` reports storage MW by REZ. A positive value
# maps to a duration-resolved New Entrant group only when the eligible source
# candidates identify one parent; ambiguous splits remain unresolved.
#
# Published ODP parent names encode duration:
#
# ```text
# STORAGE_BESS_2H_<subregion>
# STORAGE_BESS_4H_<subregion>
# STORAGE_BESS_8H_<subregion>
# ```
#
# Generic 1 h BESS and 10 h PHES exist in the IASR/PLEXOS catalogue but are
# ODP-disabled. Positive deep residuals remain separate PHES evidence and are
# examined in proof_isp2026_ess_tas_deep_continuous_build.py.
#
# AEMO permits continuous, unrounded battery and pumped-hydro builds
# ([2025 ISP Methodology, §2.4.6, pp. 52–53](https://www.aemo.com.au/-/media/files/stakeholder_consultation/consultations/nem-consultations/2024/2026-isp-methodology/isp-methodology-june-2025.pdf)).
# The [2026 ISP PLEXOS Model Instructions, section 1](https://www.aemo.com.au/-/media/files/major-publications/isp/2026/isp-model/2026-isp-plexos-model-instructions.pdf)
# describe the scenario XML as corresponding to the optimal development path.
# Continuous build decisions permit fractional capacity but do not identify a
# selected candidate. Every positive residual is retained at source precision.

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

# openpyxl emits this for IASR validation extensions that are irrelevant to the
# read-only evidence used here. Guard it explicitly so notebook runs stay clean.
warnings.filterwarnings(
    "ignore",
    message="Data Validation extension is not supported and will be removed",
    category=UserWarning,
    module=r"openpyxl\.",
)

STRICT = 1e-6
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
NS = {"x": "http://tempuri.org/MasterDataSet.xsd"}
CANDIDATE_PATTERN = re.compile(r"(?:Battery|Pumped Hydro) - (\d+)h$")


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
HERE = Path(__file__).resolve().parent if "__file__" in globals() else Path.cwd()


def locate_file(name: str, *relative_candidates: str) -> Path:
    """Locate evidence within the discovered repository."""
    for root in ROOTS:
        for rel in relative_candidates:
            path = root / rel
            if path.is_file():
                return path.resolve()
        direct = root / name
        if direct.is_file():
            return direct.resolve()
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


RESIDUAL_PATH = locate_file(
    "residuals_matrix.csv",
    "scripts/python/scratch/residuals_matrix.csv",
)
NAMED_PATH = locate_file(
    "named_utility_storage.csv",
    "scripts/python/scratch/named_utility_storage.csv",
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

# Cache workbook sheets once; repeated openpyxl workbook loads dominate runtime.
_wb = load_workbook(IASR_PATH, read_only=True, data_only=True)
try:
    IASR_ROWS = {
        sheet: list(_wb[sheet].iter_rows(values_only=True))
        for sheet in ("Summary Mapping", "Seasonal ratings")
    }
finally:
    _wb.close()

CORE_REZ_ROWS: dict[int, list[tuple]] = {}
for _sid, _path in CORE_PATHS.items():
    _wb = load_workbook(_path, read_only=True, data_only=True)
    try:
        CORE_REZ_ROWS[_sid] = list(
            _wb["REZ Generation Capacity"].iter_rows(values_only=True)
        )
    finally:
        _wb.close()

# %% [markdown]
# ## 1. Canonical candidate geography and duration-resolved ODP parent groups
#
# Candidate geography comes from IASR `Summary Mapping`; scenario eligibility
# comes from the released PLEXOS model. The REZ proof never infers geography from
# a candidate name when Summary Mapping provides it.


# %%
def read_summary_mapping() -> dict[str, dict[str, str]]:
    mapping: dict[str, dict[str, str]] = {}
    for source_row, row in enumerate(IASR_ROWS["Summary Mapping"], 1):
        if len(row) < 10 or not isinstance(row[2], str):
            continue
        key = row[2].strip()
        mapping[key] = {
            "station": "" if row[3] is None else str(row[3]),
            "subregion": "" if row[6] is None else str(row[6]),
            "rez_id": "NON_REZ" if row[8] in (None, "Not Applicable") else str(row[8]),
            "status": "" if row[9] is None else str(row[9]),
            "source_row": str(source_row),
        }
    return mapping


SUMMARY_MAPPING = read_summary_mapping()


def output_group(candidate_id: str, family: str, hours: float) -> str:
    h = round(hours)
    if candidate_id == "BOTN - Cethana - 20h":
        return "BOTN_CETHANA"
    if family == "BESS" and h in (1, 2, 4, 8):
        return f"STORAGE_BESS_{h}H"
    if family == "PHES" and h in (10, 24, 48):
        return f"STORAGE_PHES_{h}H"
    raise AssertionError((candidate_id, family, hours))


def parse_plexos_candidates(model_source: Path, scenario_label: str) -> pd.DataFrame:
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
        int(e.findtext("x:property_id", namespaces=NS)): {
            child.tag.split("}")[-1]: child.text for child in e
        }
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
    wanted = {"Max Power", "Capacity", "Max Units Built"}
    data_by_object: dict[int, list[tuple[str, float, pd.Timestamp | None]]] = (
        defaultdict(list)
    )
    for e in root.findall("x:t_data", NS):
        mid = int(e.findtext("x:membership_id", namespaces=NS))
        membership = system_battery_memberships.get(mid)
        if membership is None:
            continue
        property_id = int(e.findtext("x:property_id", namespaces=NS))
        property_name = properties.get(property_id, {}).get("name")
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
        candidate_id = meta["name"] or ""
        match = CANDIDATE_PATTERN.search(candidate_id)
        if not match and candidate_id != "BOTN - Cethana - 20h":
            continue
        rows = data_by_object.get(object_id, [])
        max_power = [v for p, v, dt in rows if p == "Max Power" and dt is None]
        capacity = [v for p, v, dt in rows if p == "Capacity" and dt is None]
        max_units = [
            (dt, v)
            for p, v, dt in rows
            if p == "Max Units Built" and dt is not None and v > 0
        ]
        if len(max_power) != 1 or abs(max_power[0] - 1.0) > STRICT or not max_units:
            continue
        first_buildable = min(dt for dt, _ in max_units)

        nodes = [
            objects[m["child"]]["name"]
            for m in memberships.values()
            if m["parent"] == object_id
            and m["collection"] == 85
            and objects.get(m["child"], {}).get("class_id") == 24
        ]
        if len(nodes) != 1:
            raise RuntimeError(f"{scenario_label}: {candidate_id} has nodes {nodes}")

        hours = (
            20.0 if candidate_id == "BOTN - Cethana - 20h" else float(match.group(1))
        )
        family = (
            "PHES"
            if "Pumped Hydro" in candidate_id or "Cethana" in candidate_id
            else "BESS"
        )
        mapping = SUMMARY_MAPPING.get(candidate_id)
        # Some released PLEXOS internal candidates have no canonical Summary
        # Mapping row. Do not infer a REZ from their name: keep them explicitly
        # unmapped and exclude them from REZ attribution.
        if (
            mapping is not None
            and mapping["subregion"]
            and mapping["subregion"] != nodes[0]
        ):
            raise RuntimeError(
                f"{scenario_label}: Summary Mapping/Plexos node mismatch for {candidate_id}: "
                f"{mapping['subregion']} != {nodes[0]}"
            )
        effective = capacity[0] if len(capacity) == 1 else hours
        records.append(
            {
                "scenario_label": scenario_label,
                "candidate_id": candidate_id,
                "subregion": nodes[0],
                "rez_id": "UNMAPPED" if mapping is None else mapping["rez_id"],
                "mapping_present": mapping is not None,
                "family": family,
                "hours_nominal": hours,
                "effective_mwh_per_mw": float(effective),
                "output_group": output_group(candidate_id, family, hours),
                "first_buildable": first_buildable,
            }
        )
    return pd.DataFrame(records)


candidate_tables = {
    sid: parse_plexos_candidates(MODEL_SOURCE, label)
    for sid, label in SCENARIOS.items()
}

candidate_rez_map = pd.concat(
    [
        table[~table.rez_id.isin(["NON_REZ", "UNMAPPED"])].assign(scenario=sid)
        for sid, table in candidate_tables.items()
    ],
    ignore_index=True,
)

financial_years = sorted(
    pd.read_csv(RESIDUAL_PATH).financial_year.unique(), key=lambda fy: int(fy[:4])
)
eligible_candidate_rows = []
for scenario, table in candidate_rez_map.groupby("scenario"):
    for financial_year in financial_years:
        available_at = pd.Timestamp(f"{int(financial_year[:4])}-07-01")
        available = table[table.first_buildable <= available_at]
        if not available.empty:
            eligible_candidate_rows.append(
                available.assign(financial_year=financial_year)
            )
if not eligible_candidate_rows:
    raise RuntimeError("No REZ-mapped PLEXOS candidates are buildable in any Core FY")
candidate_rez_by_year = pd.concat(eligible_candidate_rows, ignore_index=True)
candidate_rez_by_year["available_at"] = candidate_rez_by_year.financial_year.map(
    lambda fy: pd.Timestamp(f"{int(fy[:4])}-07-01")
)
assert (
    candidate_rez_by_year.first_buildable <= candidate_rez_by_year.available_at
).all()

rez_candidate_groups = candidate_rez_by_year.groupby(
    ["scenario", "scenario_label", "financial_year", "rez_id", "subregion"],
    as_index=False,
).agg(
    candidate_count=("candidate_id", "size"),
    output_groups=("output_group", lambda x: tuple(sorted(set(x)))),
    durations=("hours_nominal", lambda x: tuple(sorted({float(v) for v in x}))),
    effective_coefficients=(
        "effective_mwh_per_mw",
        lambda x: tuple(sorted({float(v) for v in x})),
    ),
    latest_first_buildable=("first_buildable", "max"),
)
rez_candidate_groups["single_parent_group"] = (
    rez_candidate_groups.output_groups.map(len) == 1
)
rez_candidate_groups["single_duration"] = rez_candidate_groups.durations.map(len) == 1
rez_candidate_groups["single_effective_coefficient"] = (
    rez_candidate_groups.effective_coefficients.map(len) == 1
)
unmapped = pd.concat(
    [
        table[table.rez_id == "UNMAPPED"].assign(scenario=sid)
        for sid, table in candidate_tables.items()
    ],
    ignore_index=True,
)
print(
    "Released PLEXOS candidates without canonical Summary Mapping row:", len(unmapped)
)
if len(unmapped):
    display(
        unmapped[
            [
                "scenario",
                "scenario_label",
                "candidate_id",
                "subregion",
                "family",
                "hours_nominal",
            ]
        ]
    )
display(rez_candidate_groups)

# %% [markdown]
# ## 2. Core REZ storage residual
#
# Core publishes `Large-scale storage` MW by REZ. Named storage is removed once
# using canonical Summary Mapping REZ geography and the same FY-end-Winter power
# convention used by the named-storage residual work. Waratah is non-REZ, so its
# delayed Core accounting does not affect this REZ subtraction.

# %%
named = pd.read_csv(NAMED_PATH)


def read_seasonal_winter() -> dict[str, dict[str, float]]:
    rows = IASR_ROWS["Seasonal ratings"]
    header_i = next(
        i
        for i, row in enumerate(rows)
        if row[1] == "IASR ID" and row[15] == "2025-26" and row[25] == 2025
    )
    header = rows[header_i]
    col_by_fy: dict[str, int] = {}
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


SEASONAL_WINTER = read_seasonal_winter()


def named_active(row: pd.Series, fy: str) -> bool:
    start_year = int(fy[:4])
    end = pd.Timestamp(start_year + 1, 7, 1)
    commission = pd.to_datetime(row.commission, errors="coerce")
    if pd.notna(commission) and commission >= end:
        return False
    return not (
        pd.notna(row.retirement_year) and start_year >= int(row.retirement_year)
    )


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
    financial_years = sorted(
        pd.read_csv(RESIDUAL_PATH).financial_year.unique(), key=lambda fy: int(fy[:4])
    )
    records: list[dict] = []
    for fy in financial_years:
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
    records: list[dict] = []
    for sid, rows in CORE_REZ_ROWS.items():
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
                        "scenario_label": SCENARIOS[sid],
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
negative_rez = rez_target[rez_target.residual_mw < 0.0]
print("Core REZ cells:", len(rez_target))
print("Positive New Entrant REZ cells:", int((rez_target.residual_mw > 0.0).sum()))
print("Negative cells:", int((rez_target.residual_mw < 0.0).sum()))

# %% [markdown]
# ## 3. Identifiability rule
#
# A strictly positive REZ residual is identifiable only when its eligible
# candidates map to one physical parent group, one nominal MWh/MW, and one
# operational emax coefficient. Multiple eligible groups leave the split
# ambiguous. Exact-zero REZ rows are diagnostic only; they do not prove that all
# candidates mapped to that REZ are absent. For each FY, a candidate is eligible
# only when its first positive `Max Units Built` date is no later than 1 July at
# the start of that FY. Every positive row remains in the classification,
# including small positive values.

# %%
classified = rez_target.merge(
    rez_candidate_groups,
    on=["scenario", "scenario_label", "financial_year", "rez_id"],
    how="left",
    suffixes=("", "_candidate"),
)
assert not classified.duplicated(["scenario", "financial_year", "rez_id"]).any(), (
    "A Core REZ key maps to candidate groups in multiple subregions"
)
classified["positive"] = classified.residual_mw > 0.0
classified["negative"] = classified.residual_mw < 0.0
classified["classification"] = np.select(
    [
        classified.negative,
        classified.residual_mw == 0.0,
        classified.positive & classified.output_groups.isna(),
        classified.positive
        & classified.single_parent_group.astype("boolean").fillna(False)
        & classified.single_duration.astype("boolean").fillna(False)
        & classified.single_effective_coefficient.astype("boolean").fillna(False),
    ],
    ["negative_residual", "zero", "positive_no_candidate", "positive_identified"],
    default="positive_ambiguous",
)

summary = (
    classified.groupby(["scenario_label", "classification"])
    .size()
    .rename("cells")
    .reset_index()
)
display(summary)

positive = classified[classified.positive].copy()
negative = classified[classified.negative].copy()
positive_no_candidate = positive[
    positive.classification == "positive_no_candidate"
].copy()
positive_identified = positive[positive.classification == "positive_identified"].copy()
positive_ambiguous = positive[positive.classification == "positive_ambiguous"].copy()

print("Strictly positive identified:", len(positive_identified))
print("Strictly positive ambiguous:", len(positive_ambiguous))
print("Strictly positive without a candidate mapping:", len(positive_no_candidate))
print("Strictly negative REZ residuals:", len(negative))
print(
    "Parent groups of ambiguous positive cells:",
    positive_ambiguous.output_groups.value_counts().to_dict(),
)
if len(positive_no_candidate):
    display(
        positive_no_candidate[
            ["scenario_label", "financial_year", "rez_id", "residual_mw"]
        ].head(20)
    )
if len(positive_ambiguous):
    display(
        positive_ambiguous[
            [
                "scenario_label",
                "financial_year",
                "rez_id",
                "residual_mw",
                "output_groups",
                "durations",
                "effective_coefficients",
            ]
        ].head(50)
    )

multi_group_rez = rez_candidate_groups[~rez_candidate_groups.single_parent_group]
if len(multi_group_rez):
    multi_group_cells = classified.merge(
        multi_group_rez[
            ["scenario", "financial_year", "rez_id", "subregion"]
        ].drop_duplicates(),
        on=["scenario", "financial_year", "rez_id", "subregion"],
        how="inner",
    )
    print(
        "Positive residuals in REZs with multiple parent groups:",
        int((multi_group_cells.residual_mw > 0.0).sum()),
    )
    display(multi_group_cells[multi_group_cells.residual_mw > 0.0].head(20))

# %% [markdown]
# ## 4. Source-supported REZ projection
#
# For a fully identified cell, the REZ row is a spatial slice of its existing
# duration-resolved parent group:
#
# \[
# pmax^{REZ}=P^{REZ,*},\qquad lmax^{REZ}=pmax^{REZ}.
# \]
#
# If all eligible candidates in that REZ share nominal duration `h_z` and
# operational coefficient `k_z`, then:
#
# \[
# E^{nom,REZ}=h_z P^{REZ,*},\qquad emax^{REZ}=k_z P^{REZ,*}.
# \]
#
# The parent technology row is already duration-resolved by the sequential proof. This section
# therefore adds only a spatial suffix (for example `STORAGE_BESS_8H_N9a`) and
# never changes the physical duration or energy coefficient.

# %%
projection_records: list[dict] = []
for row in positive_identified.itertuples():
    group = row.output_groups[0]
    hours = float(row.durations[0])
    effective = float(row.effective_coefficients[0])
    mw = float(row.residual_mw)
    projection_records.append(
        {
            "scenario": int(row.scenario),
            "scenario_label": row.scenario_label,
            "financial_year": row.financial_year,
            "subregion": row.subregion,
            "rez_id": row.rez_id,
            "parent_group": group,
            "proof_asset_key": f"{group}_{row.rez_id}",
            "pmax": mw,
            "lmax": mw,
            "emax_nominal": hours * mw,
            "emax": effective * mw,
            "hours_nominal": hours,
            "effective_mwh_per_mw": effective,
        }
    )

rez_projection = pd.DataFrame(projection_records)
assert not rez_projection.empty
assert (rez_projection[["pmax", "lmax", "emax_nominal", "emax"]] >= -STRICT).all().all()
assert np.allclose(rez_projection.pmax, rez_projection.lmax, atol=STRICT)

projection_summary = rez_projection.groupby(
    [
        "scenario_label",
        "rez_id",
        "parent_group",
        "hours_nominal",
        "effective_mwh_per_mw",
    ],
    as_index=False,
).agg(
    positive_years=("financial_year", "size"),
    max_pmax=("pmax", "max"),
)
display(projection_summary)

# Exact REZ-MW conservation for every emitted positive cell.
check = positive_identified[
    ["scenario", "financial_year", "rez_id", "residual_mw"]
].merge(
    rez_projection[["scenario", "financial_year", "rez_id", "pmax"]],
    on=["scenario", "financial_year", "rez_id"],
    how="left",
)
check["error"] = check.pmax - check.residual_mw
assert check.error.abs().max() < STRICT

# Parent-stock check: the REZ slices of one parent group must fit inside that
# group's exact subregion stock, not merely inside the broader Core-pool
# residual. The 2 h parent is the shallow residual MW (`x2 = P`); the 8 h parent
# is the medium split `x8 = (E - 4P) / 4`.
residual = pd.read_csv(RESIDUAL_PATH)
parent_keys = ["scenario", "financial_year", "subregion", "parent_group"]
shallow = residual[residual.depth == "shallow"]
medium = residual[residual.depth == "medium"]
parent_stock = pd.concat(
    [
        shallow.assign(
            parent_group="STORAGE_BESS_2H",
            parent_mw=shallow.power_residual,
        ),
        medium.assign(
            parent_group="STORAGE_BESS_8H",
            parent_mw=(medium.energy_residual - 4.0 * medium.power_residual) / 4.0,
        ),
    ],
    ignore_index=True,
)[parent_keys + ["parent_mw"]]
assert set(rez_projection.parent_group) <= set(parent_stock.parent_group), sorted(
    rez_projection.parent_group.unique()
)

emitted_by_parent = (
    rez_projection.groupby(parent_keys, as_index=False)
    .pmax.sum()
    .rename(columns={"pmax": "emitted_rez_mw"})
)
parent_check = parent_stock.merge(emitted_by_parent, on=parent_keys, how="left")
assert len(parent_check) == len(parent_stock)
assert emitted_by_parent.merge(parent_stock, on=parent_keys).shape[0] == len(
    emitted_by_parent
)
parent_check["emitted_rez_mw"] = parent_check.emitted_rez_mw.fillna(0.0)
parent_check["remaining_mw"] = parent_check.parent_mw - parent_check.emitted_rez_mw

# A negative remainder has two distinct causes: the parent stock itself is
# negative and no REZ slice was emitted, or the emitted REZ slices exceed a
# parent stock.
negative_parent_remainders = parent_check[parent_check.remaining_mw < 0.0].copy()
negative_parent_remainders["cause"] = np.where(
    negative_parent_remainders.emitted_rez_mw > 0.0,
    "rez_slices_exceed_parent",
    "negative_parent_without_rez_slice",
)
remainder_summary = (
    negative_parent_remainders.groupby(["parent_group", "cause"])
    .agg(
        rows=("remaining_mw", "size"),
        minimum_remaining_mw=("remaining_mw", "min"),
        maximum_emitted_rez_mw=("emitted_rez_mw", "max"),
    )
    .reset_index()
)
print("Negative exact parent remainders:", len(negative_parent_remainders))
display(remainder_summary)
if len(negative_parent_remainders):
    display(negative_parent_remainders.sort_values("remaining_mw").head(20))

projection_summary = (
    rez_projection.groupby(["parent_group", "hours_nominal", "effective_mwh_per_mw"])
    .agg(cells=("pmax", "size"), total_mw=("pmax", "sum"))
    .reset_index()
)
display(projection_summary)

print("max REZ MW reconstruction error:", check.error.abs().max())
print(
    "minimum exact parent remainder by group:",
    parent_check.groupby("parent_group").remaining_mw.min().to_dict(),
)
print("parent groups emitted:", sorted(rez_projection.parent_group.unique()))
print("nominal durations emitted:", sorted(rez_projection.hours_nominal.unique()))
print(
    "effective coefficients emitted:",
    sorted(rez_projection.effective_mwh_per_mw.unique()),
)

# %% [markdown]
# ## 5. Evidence tables
#
# The first table lists every REZ whose released candidate set spans more than
# one duration-resolved parent group. The second lists only positive,
# source-supported REZ projections. The proof writes no CSV output.

# %%
display(
    rez_candidate_groups[~rez_candidate_groups.single_parent_group][
        [
            "scenario_label",
            "financial_year",
            "rez_id",
            "subregion",
            "output_groups",
            "durations",
            "candidate_count",
            "latest_first_buildable",
        ]
    ]
)

display(
    rez_projection[
        [
            "scenario_label",
            "financial_year",
            "rez_id",
            "subregion",
            "parent_group",
            "pmax",
            "emax_nominal",
            "emax",
        ]
    ].head(40)
)

# %% [markdown]
# ## Finding
#
# The exact-sign inventory contains 3,600 Core REZ cells. Of these, 289 are strictly positive, 19 are strictly negative, and 3,292 are exactly zero. Of the positive cells, 199 map to one duration-resolved parent group and 90 remain ambiguous between the 2 h and 8 h BESS groups. Every positive cell has at least one eligible candidate. These counts use only candidates whose `first_buildable` date is no later than 1 July at the start of the FY.
#
# The 199 identified cells project to 193 8 h BESS slices and six 2 h BESS slices. Their MW values reconstruct the corresponding positive REZ residuals exactly. The 90 ambiguous cells are not allocated.
#
# Each emitted slice is checked against its own parent stock in the same subregion. A 2 h slice is checked against the shallow 2 h stock, and an 8 h slice against the medium 8 h stock. All 177 negative remainders are precision-level. In 169 of them the parent stock is itself negative, by at most 4.55e-13 MW, and no REZ slice was emitted. In the other eight, the emitted slices exceed the parent by at most 2.73e-12 MW. These are the six Step Change 2 h slices in REZ N3 (CNSW, FY2044-45 to FY2049-50) and the Step Change CNSW 8 h slices of 1,400 MW in FY2042-43 and FY2043-44. The identified REZ projections therefore fit inside their parent stocks to within floating-point precision.
#
# Continuous storage investment makes fractional positive values admissible, but does not identify which candidate produced each value.
#
# Candidate eligibility comes from the published ODP PLEXOS XML. These results do not establish candidate eligibility for alternate Core CDPs.

# %%
