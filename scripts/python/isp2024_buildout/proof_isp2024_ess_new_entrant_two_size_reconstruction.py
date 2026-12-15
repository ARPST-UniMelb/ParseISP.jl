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
# # ISP 2024 ESS New Entrant candidate-size proof
#
# This proof checks the 2024 New Entrant storage reconstruction against the
# three CDP14 Core workbooks, released PLEXOS scenario models, and ParseISP's
# named ESS inventory. PLEXOS Max Units Built records define candidate limits;
# they do not report realised New Entrant construction.
#
# ## Finding
#
# The Core Storage Capacity and Storage Energy sheets report shallow, medium,
# and deep totals, not candidate-family stock. At each tested scenario,
# subregion, and financial-year start, the released PLEXOS limits enable no
# more than two distinct durations in any depth; shallow has at most one. This
# passes a two-duration count check. It does not pass a two-family-option
# count in every state: 44 Progressive Change states permit 4-hour BESS,
# 8-hour BESS, and 8-hour PHES together. Both editions have family/duration
# option data. The 2026 Step Change option list has no 8-hour PHES in NNSW/CQ
# medium; its PHES options there are 24 hours and deep. The 2024 overlap makes
# family-specific 8-hour stock unidentifiable from Core totals. This proof
# calculates the residuals after same-date named-stock subtraction.
#
# For generic AEMO 2024 BESS candidates, the effective energy capacity is
# 0.84 times nominal MWh, with maximum power unchanged. That is a fixed
# energy-only adjustment, not an annual schedule. The generic factor must not
# be assigned to named BESS, PHES, or CER/VPP storage.
#
# AEMO defines shallow storage as less than 4 hours, medium as 4 to 12 hours,
# and deep as more than 12 hours in the 2024 ISP, pp. 66–67. The workbook and
# model inputs used below are local copies under data/ISP24.
#
# %% [markdown]
# ## 1. Source selection and grain
#
# The Core workbooks expose CDP, region, subregion, storage category or
# technology, and financial year. Capacity is reported in MW on 1 July; energy
# is reported in GWh on 1 July. The Core depth rows combine named and New
# Entrant stock. Snowy 2.0 and Borumba have separate rows, while Cethana does
# not have a separate Storage Capacity or Storage Energy row.
#
# The released PLEXOS model's dated Max Units Built value is treated as a
# candidate limit at each Core financial-year start. A positive value means
# the candidate has a positive build limit at that date; it does not establish
# that the candidate was actually built.
#
# Source files:
# - 2024-isp-inputs-and-assumptions-workbook.xlsx, Storage properties and Build limits - PHES.
# - Core/2024 ISP - {scenario} - Core.xlsx, Storage Capacity and Storage Energy.
# - 2024 ISP Model/{scenario}/2024 ISP {scenario} Model.xml.
# - 2024-integrated-system-plan.pdf, storage-depth definitions, pp. 66–67.
# - 2023-inputs-assumptions-and-scenarios-report.pdf, battery degradation discussion, p. 113.
# - pisp-datasets/ESS.csv and Bus.csv, the current parser's named ESS inventory.
# - 2024 Inputs and Assumptions workbook, Maximum capacity, Summary Mapping and Retirement.
#
# Set PISP_ISP24_DATA_ROOT when the local data/ISP24 directory is not beneath
# this repository. The variable is read at runtime and is not stored in this file.
#
# %%
from __future__ import annotations

import math
import os
import re
import xml.etree.ElementTree as etree
from collections import defaultdict
from pathlib import Path

import pandas as pd
from IPython.display import display
from openpyxl import load_workbook

pd.set_option("display.max_columns", 30)
pd.set_option("display.width", 180)
pd.set_option("display.float_format", lambda value: f"{value:.8g}")

SCENARIOS = {
    "Progressive Change": {
        "core": "2024 ISP - Progressive Change - Core.xlsx",
        "model": "2024 ISP Model/2024 ISP Progressive Change/2024 ISP Progressive Change Model.xml",
    },
    "Step Change": {
        "core": "2024 ISP - Step Change - Core.xlsx",
        "model": "2024 ISP Model/2024 ISP Step Change/2024 ISP Step Change Model.xml",
    },
    "Green Energy Exports": {
        "core": "2024 ISP - Green Energy Exports - Core.xlsx",
        "model": "2024 ISP Model/2024 ISP Green Energy Exports/2024 ISP Green Energy Exports Model.xml",
    },
}
ODP_CDP = "CDP14"
DEPTH_CATEGORIES = {
    "Shallow storage": "shallow",
    "Medium storage": "medium",
    "Deep storage": "deep",
}
DEPTH_ORDER = ["shallow", "medium", "deep"]
XML_NS = {"x": "http://tempuri.org/MasterDataSet.xsd"}
STRICT = 1e-9


def find_repository_root() -> Path:
    starts = [Path.cwd().resolve()]
    if "__file__" in globals():
        starts.insert(0, Path(__file__).resolve().parent)
    for start in starts:
        for candidate in (start, *start.parents):
            if (candidate / "Project.toml").is_file():
                return candidate
    raise FileNotFoundError("Could not locate the ParseISP repository root")


REPO_ROOT = find_repository_root()
DATA_ROOT = Path(
    os.environ.get("PISP_ISP24_DATA_ROOT", REPO_ROOT / "data" / "ISP24")
).expanduser()
if not (DATA_ROOT / "pisp-downloads").is_dir():
    raise FileNotFoundError(
        "The 2024 input cache is missing. Set PISP_ISP24_DATA_ROOT to its data/ISP24 directory."
    )
DOWNLOAD_ROOT = DATA_ROOT / "pisp-downloads"
IASR_PATH = DOWNLOAD_ROOT / "2024-isp-inputs-and-assumptions-workbook.xlsx"
CORE_ROOT = DOWNLOAD_ROOT / "Core"

assert IASR_PATH.is_file(), IASR_PATH.name
print("Edition: 2024 ISP")
print("Core selector:", ODP_CDP)
print("Inputs: local 2024 workbook, three Core workbooks, three released PLEXOS models")

# %% [markdown]
# ## 2. Core storage rows
#
# The paired Core tables have separate MW and GWh values for each 2024
# financial-year label. Their shared keys are checked before the tables are
# joined. These values remain raw Core totals in this proof; no New Entrant
# residual is inferred from them.


# %%
def read_core_storage(
    scenario: str,
    workbook_path: Path,
    sheet_name: str,
    value_name: str,
    scale: float,
) -> pd.DataFrame:
    workbook = load_workbook(workbook_path, read_only=True, data_only=True)
    try:
        rows = list(workbook[sheet_name].iter_rows(values_only=True))
    finally:
        workbook.close()

    header = rows[2]
    if header[0] != "CDP":
        raise AssertionError((scenario, sheet_name, header[:4]))
    year_columns = [
        (index, value)
        for index, value in enumerate(header[4:], start=4)
        if isinstance(value, str) and re.fullmatch(r"\d{4}-\d{2}", value)
    ]
    records = []
    for row in rows[3:]:
        if row[0] != ODP_CDP:
            continue
        category = row[3]
        for index, financial_year in year_columns:
            value = row[index]
            if value is None:
                continue
            records.append(
                {
                    "scenario": scenario,
                    "cdp": ODP_CDP,
                    "region": row[1],
                    "subregion": row[2],
                    "storage_category": category,
                    "financial_year": financial_year,
                    value_name: float(value) * scale,
                }
            )
    if not records:
        raise AssertionError(f"No {ODP_CDP} rows in {workbook_path.name}!{sheet_name}")
    result = pd.DataFrame.from_records(records)
    key = [
        "scenario",
        "cdp",
        "region",
        "subregion",
        "storage_category",
        "financial_year",
    ]
    if result.duplicated(key).any():
        raise AssertionError(f"Duplicate Core keys in {scenario} {sheet_name}")
    return result


core_power_frames = []
core_energy_frames = []
for scenario, files in SCENARIOS.items():
    core_path = CORE_ROOT / files["core"]
    if not core_path.is_file():
        raise FileNotFoundError(core_path.name)
    core_power_frames.append(
        read_core_storage(
            scenario,
            core_path,
            "Storage Capacity",
            "core_power_mw",
            1.0,
        )
    )
    core_energy_frames.append(
        read_core_storage(
            scenario,
            core_path,
            "Storage Energy",
            "core_energy_mwh",
            1000.0,
        )
    )

CORE_KEYS = [
    "scenario",
    "cdp",
    "region",
    "subregion",
    "storage_category",
    "financial_year",
]
core_power = pd.concat(core_power_frames, ignore_index=True)
core_energy = pd.concat(core_energy_frames, ignore_index=True)
core_stock = core_power.merge(
    core_energy,
    on=CORE_KEYS,
    how="outer",
    validate="one_to_one",
    indicator=True,
)
if not (core_stock["_merge"] == "both").all():
    raise AssertionError("Core Storage Capacity and Storage Energy keys do not match")
core_stock = core_stock.drop(columns="_merge")
assert core_stock["cdp"].eq(ODP_CDP).all()

core_categories = sorted(core_stock["storage_category"].dropna().unique())
core_depth_categories = set(DEPTH_CATEGORIES)
if not core_depth_categories <= set(core_categories):
    raise AssertionError((core_depth_categories, core_categories))
print("Core categories:", core_categories)
print(
    "Cethana has a separate Core storage row:",
    any("Cethana" in name for name in core_categories),
)

core_depth_stock = core_stock[
    core_stock["storage_category"].isin(core_depth_categories)
].copy()
core_coverage = core_depth_stock.groupby(
    ["scenario", "storage_category"],
    as_index=False,
    sort=True,
).agg(
    subregions=("subregion", "nunique"),
    financial_years=("financial_year", "nunique"),
    keyed_rows=("financial_year", "size"),
)
display(core_coverage)

# %% [markdown]
# ## 3. PLEXOS candidate catalogue and dated limits
#
# Candidate labels identify family and duration; the PLEXOS node membership
# supplies the canonical subregion because some model labels use aliases.
# Cethana is retained as its own 20-hour candidate. Family remains distinct
# because an 8-hour BESS and an 8-hour PHES candidate have different energy
# properties despite sharing the same nominal duration.

# %%
BESS_NAME = re.compile(r"(?P<subregion>.+) Battery - (?P<hours>\d+)h$")
PHES_NAME = re.compile(r"(?P<subregion>.+) Pumped Hydro - (?P<hours>\d+)h$")


def depth_for_hours(hours: float) -> str:
    if hours < 4.0:
        return "shallow"
    if hours <= 12.0:
        return "medium"
    return "deep"


def one_static_value(
    records: list[dict], property_name: str, candidate_name: str
) -> float:
    values = [
        record["value"]
        for record in records
        if record["property"] == property_name and record["date"] is None
    ]
    if len(values) != 1:
        raise AssertionError((candidate_name, property_name, values))
    return values[0]


def read_scenario_candidates(scenario: str, model_path: Path) -> list[dict]:
    tree = etree.parse(str(model_path))
    root = tree.getroot()

    class_names = {
        int(element.findtext("x:class_id", namespaces=XML_NS)): element.findtext(
            "x:name", namespaces=XML_NS
        )
        for element in root.findall("x:t_class", XML_NS)
    }
    collection_names = {
        int(element.findtext("x:collection_id", namespaces=XML_NS)): element.findtext(
            "x:name", namespaces=XML_NS
        )
        for element in root.findall("x:t_collection", XML_NS)
    }
    objects = {
        int(element.findtext("x:object_id", namespaces=XML_NS)): {
            "class": class_names[
                int(element.findtext("x:class_id", namespaces=XML_NS))
            ],
            "name": element.findtext("x:name", namespaces=XML_NS),
        }
        for element in root.findall("x:t_object", XML_NS)
    }
    properties = {
        int(element.findtext("x:property_id", namespaces=XML_NS)): element.findtext(
            "x:name", namespaces=XML_NS
        )
        for element in root.findall("x:t_property", XML_NS)
    }
    dates = {
        int(element.findtext("x:data_id", namespaces=XML_NS)): element.findtext(
            "x:date", namespaces=XML_NS
        )
        for element in root.findall("x:t_date_from", XML_NS)
    }
    memberships = {
        int(element.findtext("x:membership_id", namespaces=XML_NS)): {
            "parent": int(element.findtext("x:parent_object_id", namespaces=XML_NS)),
            "collection": int(element.findtext("x:collection_id", namespaces=XML_NS)),
            "child": int(element.findtext("x:child_object_id", namespaces=XML_NS)),
        }
        for element in root.findall("x:t_membership", XML_NS)
    }
    system_ids = [
        object_id
        for object_id, meta in objects.items()
        if meta["class"] == "System" and meta["name"] == "NEM"
    ]
    if len(system_ids) != 1:
        raise AssertionError((scenario, "NEM object", system_ids))
    system_id = system_ids[0]

    candidate_memberships = {}
    candidate_meta = {}
    for membership_id, membership in memberships.items():
        if (
            membership["parent"] != system_id
            or collection_names[membership["collection"]] != "Batteries"
        ):
            continue
        object_id = membership["child"]
        meta = objects[object_id]
        if meta["class"] != "Battery":
            continue
        name = meta["name"] or ""
        bess_match = BESS_NAME.fullmatch(name)
        phes_match = PHES_NAME.fullmatch(name)
        is_cethana = name == "BOTN - Cethana - 20h"
        if not (bess_match or phes_match or is_cethana):
            continue

        if bess_match:
            family = "BESS"
            model_region_label = bess_match.group("subregion")
            hours = float(bess_match.group("hours"))
        elif phes_match:
            family = "PHES"
            model_region_label = phes_match.group("subregion")
            hours = float(phes_match.group("hours"))
        else:
            family = "PHES"
            model_region_label = "BOTN"
            hours = 20.0

        node_names = [
            objects[child_membership["child"]]["name"]
            for child_membership in memberships.values()
            if child_membership["parent"] == object_id
            and collection_names[child_membership["collection"]] == "Nodes"
            and objects[child_membership["child"]]["class"] == "Node"
        ]
        if len(node_names) != 1:
            raise AssertionError((scenario, name, node_names))
        subregion = node_names[0]

        candidate_memberships[membership_id] = object_id
        candidate_meta[membership_id] = {
            "scenario": scenario,
            "candidate": name,
            "model_region_label": model_region_label,
            "subregion": subregion,
            "family": family,
            "duration_h": hours,
            "depth": depth_for_hours(hours),
            "is_special_candidate": is_cethana,
        }

    if not candidate_meta:
        raise AssertionError(f"No storage candidates found in {model_path.name}")

    data_by_membership = defaultdict(list)
    for element in root.findall("x:t_data", XML_NS):
        membership_id = int(element.findtext("x:membership_id", namespaces=XML_NS))
        if membership_id not in candidate_memberships:
            continue
        property_id = int(element.findtext("x:property_id", namespaces=XML_NS))
        data_id = int(element.findtext("x:data_id", namespaces=XML_NS))
        data_by_membership[membership_id].append(
            {
                "property": properties[property_id],
                "value": float(element.findtext("x:value", namespaces=XML_NS)),
                "date": dates.get(data_id),
            }
        )

    records = []
    for membership_id, meta in candidate_meta.items():
        candidate_data = data_by_membership[membership_id]
        max_units = sorted(
            (
                (record["date"], record["value"])
                for record in candidate_data
                if record["property"] == "Max Units Built"
                and record["date"] is not None
            ),
            key=lambda pair: pair[0],
        )
        if len({date for date, _ in max_units}) != len(max_units):
            raise AssertionError(
                (scenario, meta["candidate"], "duplicate Max Units Built dates")
            )
        positive = [(date, value) for date, value in max_units if value > 0.0]
        records.append(
            {
                **meta,
                "capacity_mwh": one_static_value(
                    candidate_data, "Capacity", meta["candidate"]
                ),
                "max_power_mw": one_static_value(
                    candidate_data, "Max Power", meta["candidate"]
                ),
                "capacity_is_undated": all(
                    record["date"] is None
                    for record in candidate_data
                    if record["property"] == "Capacity"
                ),
                "max_units_records": tuple(max_units),
                "max_units_built_max": max(
                    (value for _, value in max_units),
                    default=0.0,
                ),
                "first_positive_limit_date": min(
                    (date for date, _ in positive),
                    default=None,
                ),
            }
        )

    candidate_keys = [(row["scenario"], row["candidate"]) for row in records]
    if len(candidate_keys) != len(set(candidate_keys)):
        raise AssertionError((scenario, "duplicate candidate keys"))
    return records


candidate_records = []
for scenario, files in SCENARIOS.items():
    model_path = DOWNLOAD_ROOT / files["model"]
    if not model_path.is_file():
        raise FileNotFoundError(model_path.name)
    candidate_records.extend(read_scenario_candidates(scenario, model_path))

candidates = pd.DataFrame.from_records(candidate_records)
assert candidates["candidate"].notna().all()
assert candidates["subregion"].notna().all()
assert candidates["depth"].isin(DEPTH_ORDER).all()
assert not candidates.duplicated(["scenario", "candidate"]).any()

candidate_summary = (
    candidates.assign(
        has_positive_limit=candidates["max_units_built_max"] > 0.0,
        positive_subregion=candidates["subregion"].where(
            candidates["max_units_built_max"] > 0.0
        ),
    )
    .groupby(
        ["scenario", "depth", "family", "duration_h"],
        as_index=False,
        sort=True,
    )
    .agg(
        candidate_objects=("candidate", "size"),
        objects_with_positive_limit=("has_positive_limit", "sum"),
        candidate_subregions=("subregion", "nunique"),
        subregions_with_positive_limit=("positive_subregion", "nunique"),
    )
)
display(candidate_summary)

# %% [markdown]
# ## 4. Candidate sizes by Core subregion and financial year
#
# The candidate-state table applies the latest dated Max Units Built value at
# each Core financial-year start. A candidate with a later positive limit is
# not counted as available in an earlier year. Durations are counted
# separately from families.

# %%
candidate_lookup = defaultdict(list)
for record in candidate_records:
    key = (record["scenario"], record["subregion"], record["depth"])
    candidate_lookup[key].append(record)


def latest_limit_at(
    records: tuple[tuple[str, float], ...], date: pd.Timestamp
) -> float:
    prior = [
        (pd.Timestamp(record_date), value)
        for record_date, value in records
        if pd.Timestamp(record_date) <= date
    ]
    if not prior:
        return 0.0
    return max(prior, key=lambda pair: pair[0])[1]


state_records = []
for row in core_depth_stock.itertuples(index=False):
    year = int(row.financial_year[:4])
    fy_start = pd.Timestamp(year=year, month=7, day=1)
    key = (row.scenario, row.subregion, DEPTH_CATEGORIES[row.storage_category])
    eligible = [
        candidate
        for candidate in candidate_lookup.get(key, [])
        if latest_limit_at(candidate["max_units_records"], fy_start) > 0.0
    ]
    hours = tuple(sorted({candidate["duration_h"] for candidate in eligible}))
    family_by_duration = tuple(
        (
            duration,
            tuple(
                sorted(
                    {
                        candidate["family"]
                        for candidate in eligible
                        if candidate["duration_h"] == duration
                    }
                )
            ),
        )
        for duration in hours
    )
    family_duration_options = tuple(
        sorted(
            {(candidate["family"], candidate["duration_h"]) for candidate in eligible}
        )
    )
    state_records.append(
        {
            "scenario": row.scenario,
            "subregion": row.subregion,
            "depth": key[2],
            "financial_year": row.financial_year,
            "fy_start": fy_start,
            "core_power_mw": row.core_power_mw,
            "core_energy_mwh": row.core_energy_mwh,
            "gross_core_nonzero": (
                row.core_power_mw > 0.0 or row.core_energy_mwh > 0.0
            ),
            "enabled_sizes_h": hours,
            "enabled_size_count": len(hours),
            "family_by_size": family_by_duration,
            "family_duration_options": family_duration_options,
            "family_duration_option_count": len(family_duration_options),
            "eligible_candidate_objects": len(eligible),
        }
    )

candidate_states = pd.DataFrame.from_records(state_records)
assert not candidate_states.duplicated(
    ["scenario", "subregion", "depth", "financial_year"]
).any()

size_counts = (
    candidate_states.assign(
        zero_size=candidate_states["enabled_size_count"] == 0,
        one_size=candidate_states["enabled_size_count"] == 1,
        two_sizes=candidate_states["enabled_size_count"] == 2,
        more_than_two_sizes=candidate_states["enabled_size_count"] > 2,
        more_than_two_family_duration_options=(
            candidate_states["family_duration_option_count"] > 2
        ),
    )
    .groupby(["scenario", "depth"], as_index=False, sort=True)
    .agg(
        subregion_fy_states=("financial_year", "size"),
        zero_size_states=("zero_size", "sum"),
        one_size_states=("one_size", "sum"),
        two_size_states=("two_sizes", "sum"),
        more_than_two_size_states=("more_than_two_sizes", "sum"),
        more_than_two_family_duration_states=(
            "more_than_two_family_duration_options",
            "sum",
        ),
        enabled_sizes_h=(
            "enabled_sizes_h",
            lambda values: tuple(sorted({h for row in values for h in row})),
        ),
        max_sizes_in_one_state=("enabled_size_count", "max"),
        max_family_duration_options=("family_duration_option_count", "max"),
    )
)
display(size_counts)

overlap_rows = []
for row in candidate_states.itertuples(index=False):
    for duration, families in row.family_by_size:
        if len(families) > 1:
            overlap_rows.append(
                {
                    "scenario": row.scenario,
                    "subregion": row.subregion,
                    "depth": row.depth,
                    "financial_year": row.financial_year,
                    "duration_h": duration,
                    "families": families,
                    "gross_core_nonzero": row.gross_core_nonzero,
                }
            )
family_overlap = pd.DataFrame.from_records(overlap_rows)
print(
    "Scenario/subregion/FY states with multiple enabled families at one duration:",
    len(family_overlap),
)
if not family_overlap.empty:
    family_overlap_summary = family_overlap.groupby(
        ["scenario", "subregion", "depth", "duration_h"],
        as_index=False,
        sort=True,
    ).agg(
        financial_year_states=("financial_year", "nunique"),
        first_financial_year=("financial_year", "min"),
        last_financial_year=("financial_year", "max"),
        gross_core_nonzero_states=("gross_core_nonzero", "sum"),
    )
    display(family_overlap_summary)

multi_group_states = candidate_states[
    candidate_states["family_duration_option_count"] > 2
]
print(
    "Scenario/subregion/FY states with more than two enabled family-duration options:",
    len(multi_group_states),
)
if not multi_group_states.empty:
    display(
        multi_group_states[
            [
                "scenario",
                "subregion",
                "depth",
                "financial_year",
                "family_duration_options",
                "gross_core_nonzero",
            ]
        ]
        .groupby(
            ["scenario", "subregion", "depth", "family_duration_options"],
            as_index=False,
            sort=True,
        )
        .agg(
            financial_year_states=("financial_year", "nunique"),
            first_financial_year=("financial_year", "min"),
            last_financial_year=("financial_year", "max"),
        )
    )

many_size_states = candidate_states[candidate_states["enabled_size_count"] > 2]
print(
    "Scenario/subregion/FY states with more than two enabled durations:",
    len(many_size_states),
)
if not many_size_states.empty:
    display(
        many_size_states[
            [
                "scenario",
                "subregion",
                "depth",
                "financial_year",
                "enabled_sizes_h",
                "family_by_size",
            ]
        ].drop_duplicates(["scenario", "subregion", "depth", "enabled_sizes_h"])
    )


# %% [markdown]
# ## 5. Generic BESS effective energy
#
# The 2024 Inputs and Assumptions workbook records 1/2/4/8 MWh nominal BESS
# energy, 1 MW maximum power, and 1.8% annual degradation. It labels the
# large-scale battery capacities as before degradation. The 2023 report
# supporting the 2024 ISP describes a 16% lifetime-average storage-capacity
# reduction after degradation and estimated operating levels.
#
# The released PLEXOS model stores the generic candidate's fixed effective
# energy in Battery Capacity. This property check, rather than multiplying
# 1.8% by years, establishes the 0.84 factor. The factor changes MWh only.
#
# %%
def read_bess_assumptions(path: Path) -> pd.DataFrame:
    workbook = load_workbook(path, read_only=True, data_only=True)
    try:
        rows = list(workbook["Storage properties"].iter_rows(values_only=True))
    finally:
        workbook.close()
    header = rows[3]
    max_power = rows[4]
    nominal_energy = rows[5]
    annual_degradation = rows[10]
    records = []
    for column_index, technology in enumerate(header[2:6], start=2):
        match = re.search(r"(\d+)h", str(technology))
        if match is None:
            raise AssertionError(technology)
        records.append(
            {
                "duration_h": float(match.group(1)),
                "technology": technology,
                "maximum_power_mw": float(max_power[column_index]),
                "nominal_energy_mwh": float(nominal_energy[column_index]),
                "annual_degradation_percent": float(annual_degradation[column_index]),
            }
        )
    result = pd.DataFrame.from_records(records)
    if result["duration_h"].duplicated().any():
        raise AssertionError("Duplicate workbook BESS durations")
    return result


bess_assumptions = read_bess_assumptions(IASR_PATH)
bess_candidates = candidates[candidates["family"] == "BESS"].merge(
    bess_assumptions,
    on="duration_h",
    how="left",
    validate="many_to_one",
)
if bess_candidates["nominal_energy_mwh"].isna().any():
    raise AssertionError("PLEXOS BESS duration is missing from the 2024 workbook")

bess_candidates["effective_energy_factor"] = (
    bess_candidates["capacity_mwh"] / bess_candidates["nominal_energy_mwh"]
)
bess_candidates["power_ratio"] = (
    bess_candidates["max_power_mw"] / bess_candidates["maximum_power_mw"]
)
assert bess_candidates["capacity_is_undated"].all()
assert all(
    math.isclose(value, 0.84, rel_tol=0.0, abs_tol=STRICT)
    for value in bess_candidates["effective_energy_factor"]
)
assert all(
    math.isclose(value, 1.0, rel_tol=0.0, abs_tol=STRICT)
    for value in bess_candidates["power_ratio"]
)

emax_summary = bess_candidates.groupby("duration_h", as_index=False, sort=True).agg(
    workbook_nominal_mwh=("nominal_energy_mwh", "first"),
    workbook_annual_degradation_percent=("annual_degradation_percent", "first"),
    plexos_capacity_mwh=("capacity_mwh", "first"),
    plexos_max_power_mw=("max_power_mw", "first"),
    effective_energy_factor_min=("effective_energy_factor", "min"),
    effective_energy_factor_max=("effective_energy_factor", "max"),
    candidate_objects=("candidate", "size"),
)
display(emax_summary)

phes_candidates = candidates[candidates["family"] == "PHES"].copy()
phes_candidates["capacity_per_nominal_mwh"] = (
    phes_candidates["capacity_mwh"] / phes_candidates["duration_h"]
)
assert all(
    math.isclose(value, 1.0, rel_tol=0.0, abs_tol=STRICT)
    for value in phes_candidates["capacity_per_nominal_mwh"]
)
phes_energy_summary = phes_candidates.groupby(
    ["duration_h", "is_special_candidate"],
    as_index=False,
    sort=True,
).agg(
    plexos_capacity_mwh=("capacity_mwh", "first"),
    plexos_max_power_mw=("max_power_mw", "first"),
    capacity_per_nominal_mwh=("capacity_per_nominal_mwh", "first"),
    candidate_objects=("candidate", "size"),
)
display(phes_energy_summary)

# %% [markdown]
# ## 6. Named stock and the 44 medium states
#
# For these specific Progressive Change groups, the current parser's named ESS
# inventory contains one Core-accounted medium BESS in NNSW: Richmond Valley
# BESS, 275 MW / 2,200 MWh. The workbook maps it to NNSW, commissions it in
# October 2026, and gives an expected closure year of 2046. It is therefore
# subtracted through the 2045-46 Core snapshot and absent from the 2046-47
# snapshot. CQ has no named medium ESS in the parser inventory. VPP/CER rows
# are excluded because Core reports them in a separate category.
#
# Core reports nominal duration energy. The 2026 parser's reconstruction uses
# duration hours in the Core MW/MWh equations and applies the BESS effective
# energy factor only when it emits the ESS emax schedule. Use that same Core
# basis here: q = 4 MWh/MW for 4-hour BESS and q = 8 MWh/MW for both 8-hour
# families. The 2024 generic BESS emax output is still 0.84 × nominal; that
# factor does not distinguish BESS8 from PHES8 in the Core totals.
#
# %%
ESS_STATIC_PATH = DATA_ROOT / "pisp-datasets" / "ESS.csv"
BUS_STATIC_PATH = DATA_ROOT / "pisp-datasets" / "Bus.csv"
if not ESS_STATIC_PATH.is_file() or not BUS_STATIC_PATH.is_file():
    raise FileNotFoundError(
        "The targeted named-stock subtraction needs the 2024 parser's "
        "pisp-datasets/ESS.csv and Bus.csv."
    )

parsed_named_ess = pd.read_csv(ESS_STATIC_PATH)
parsed_buses = pd.read_csv(BUS_STATIC_PATH)
parsed_named_ess = parsed_named_ess.merge(
    parsed_buses[["id_bus", "name"]].rename(columns={"name": "subregion"}),
    on="id_bus",
    how="left",
    validate="many_to_one",
)
parsed_named_ess["duration_h"] = parsed_named_ess["emax"] / parsed_named_ess[
    "pmax"
].replace(0.0, float("nan"))
target_subregions = {"NNSW", "CQ"}
named_ps_in_target = parsed_named_ess[
    parsed_named_ess["tech"].eq("PS")
    & parsed_named_ess["subregion"].isin(target_subregions)
]
if not named_ps_in_target.empty:
    raise AssertionError(
        "Unexpected named PHES rows need Core-accounting classification: "
        f"{named_ps_in_target[['name', 'subregion', 'emax', 'pmax']].to_dict('records')}"
    )

named_medium_bess = parsed_named_ess[
    parsed_named_ess["tech"].eq("BESS")
    & parsed_named_ess["subregion"].isin(target_subregions)
    & ~parsed_named_ess["name"].astype(str).str.startswith("VPP_CER_")
    & parsed_named_ess["duration_h"].between(4.0, 12.0)
].copy()
if named_medium_bess["name"].tolist() != ["Richmond Valley BESS"]:
    raise AssertionError(
        "Expected only Richmond Valley BESS as named medium storage in NNSW/CQ: "
        f"{named_medium_bess[['name', 'subregion', 'pmax', 'emax']].to_dict('records')}"
    )

iasr = load_workbook(IASR_PATH, read_only=True, data_only=True)
try:
    maximum_capacity_rows = list(iasr["Maximum capacity"].iter_rows(values_only=True))
    summary_mapping_rows = list(iasr["Summary Mapping"].iter_rows(values_only=True))
    retirement_rows = list(iasr["Retirement"].iter_rows(values_only=True))
finally:
    iasr.close()

richmond_maximum_capacity = [
    row
    for row in maximum_capacity_rows
    if len(row) > 20 and row[15] == "Richmond Valley BESS"
]
richmond_summary_mapping = [
    row
    for row in summary_mapping_rows
    if len(row) > 4 and row[1] == "Richmond Valley BESS"
]
richmond_retirement = [
    row for row in retirement_rows if len(row) > 3 and row[1] == "Richmond Valley BESS"
]
if not (
    len(richmond_maximum_capacity)
    == len(richmond_summary_mapping)
    == len(richmond_retirement)
    == 1
):
    raise AssertionError("Richmond Valley BESS source rows are missing or duplicated")

richmond_maximum_capacity = richmond_maximum_capacity[0]
richmond_summary_mapping = richmond_summary_mapping[0]
richmond_retirement = richmond_retirement[0]
richmond_subregion = str(richmond_summary_mapping[4])
richmond_power_mw = float(richmond_maximum_capacity[17])
richmond_energy_mwh = float(richmond_maximum_capacity[18])
richmond_commissioning_date = pd.Timestamp(richmond_maximum_capacity[19])
richmond_project_status = str(richmond_maximum_capacity[20])
richmond_retirement_year = int(richmond_retirement[3])
richmond_retirement_boundary = pd.Timestamp(richmond_retirement_year, 7, 1)
if not (
    richmond_subregion == "NNSW"
    and richmond_power_mw == 275.0
    and richmond_energy_mwh == 2200.0
    and richmond_commissioning_date == pd.Timestamp(2026, 10, 1)
    and richmond_project_status == "Anticipated"
    and richmond_retirement_year == 2046
):
    raise AssertionError("Richmond Valley BESS source properties changed")

parsed_richmond = named_medium_bess.iloc[0]
assert float(parsed_richmond["pmax"]) == richmond_power_mw
assert float(parsed_richmond["emax"]) == richmond_energy_mwh
assert float(parsed_richmond["duration_h"]) == 8.0

# %% [markdown]
# ## 7. Solve duration totals, then bound the family split
#
# For each of the 44 rows, subtract Richmond Valley only when it is present at
# that 1 July snapshot. Solve the two distinct Core duration coefficients:
#
#     x4 = (8P - E) / 4
#     x8 = (E - 4P) / 4
#
# These equations identify the 4-hour stock and the combined 8-hour stock.
# Because both 8-hour families have the same Core coefficient, Core identifies
# no BESS8/PHES8 split. The PLEXOS Max Units Built values are upper bounds only;
# the code below calculates the full feasible family-split interval.
#
# %%
family_overlap_rows = candidate_states[
    candidate_states["scenario"].eq("Progressive Change")
    & candidate_states["subregion"].isin(target_subregions)
    & candidate_states["depth"].eq("medium")
    & candidate_states["family_duration_option_count"].eq(3)
].copy()
if len(family_overlap_rows) != 44:
    raise AssertionError(
        f"Expected 44 Progressive Change NNSW/CQ medium rows, found {len(family_overlap_rows)}"
    )

family_stock_records = []
for state in family_overlap_rows.itertuples(index=False):
    fy_start = pd.Timestamp(state.fy_start)
    family_candidates = candidates[
        candidates["scenario"].eq(state.scenario)
        & candidates["subregion"].eq(state.subregion)
        & candidates["depth"].eq("medium")
    ]
    family_candidates = family_candidates[
        family_candidates["max_units_records"].map(
            lambda records, fy_start=fy_start: latest_limit_at(records, fy_start) > 0.0
        )
    ]
    family_duration_options = tuple(
        sorted(
            {
                (str(row.family), float(row.duration_h))
                for row in family_candidates.itertuples(index=False)
            }
        )
    )
    if family_duration_options != state.family_duration_options:
        raise AssertionError(
            f"PLEXOS options changed for {state.subregion} {state.financial_year}"
        )
    if family_duration_options != (
        ("BESS", 4.0),
        ("BESS", 8.0),
        ("PHES", 8.0),
    ):
        raise AssertionError(
            f"Unexpected 3-option medium pool: {family_duration_options}"
        )

    caps_mw = {}
    for candidate in family_candidates.itertuples(index=False):
        key = (str(candidate.family), float(candidate.duration_h))
        limit_units = latest_limit_at(candidate.max_units_records, fy_start)
        caps_mw[key] = caps_mw.get(key, 0.0) + (
            float(limit_units) * float(candidate.max_power_mw)
        )

    named_present = (
        state.subregion == richmond_subregion
        and richmond_commissioning_date <= fy_start < richmond_retirement_boundary
    )
    named_power_mw = richmond_power_mw if named_present else 0.0
    named_energy_mwh = richmond_energy_mwh if named_present else 0.0
    residual_power_mw = float(state.core_power_mw) - named_power_mw
    residual_energy_mwh = float(state.core_energy_mwh) - named_energy_mwh
    x4_mw = (8.0 * residual_power_mw - residual_energy_mwh) / 4.0
    x8_mw = (residual_energy_mwh - 4.0 * residual_power_mw) / 4.0
    cap4_mw = caps_mw.get(("BESS", 4.0), 0.0)
    cap8_bess_mw = caps_mw.get(("BESS", 8.0), 0.0)
    cap8_phes_mw = caps_mw.get(("PHES", 8.0), 0.0)
    if min(residual_power_mw, residual_energy_mwh, x4_mw, x8_mw) < -1e-6:
        raise AssertionError(
            f"Negative Core residual or stock at {state.subregion} {state.financial_year}"
        )
    if (
        x4_mw > cap4_mw + 1e-6
        or x8_mw > cap8_bess_mw + cap8_phes_mw + 1e-6
        or cap8_bess_mw <= 0.0
        or cap8_phes_mw <= 0.0
    ):
        raise AssertionError(
            f"Core duration stocks violate PLEXOS limits at "
            f"{state.subregion} {state.financial_year}"
        )
    if not math.isclose(
        4.0 * x4_mw + 8.0 * x8_mw,
        residual_energy_mwh,
        rel_tol=0.0,
        abs_tol=1e-7,
    ):
        raise AssertionError(
            "The reconstructed duration stocks do not match Core energy"
        )

    phes8_min_mw = max(0.0, x8_mw - cap8_bess_mw)
    phes8_max_mw = min(x8_mw, cap8_phes_mw)
    if phes8_min_mw > phes8_max_mw + 1e-7:
        raise AssertionError(
            f"No feasible BESS8/PHES8 split at {state.subregion} {state.financial_year}"
        )
    bess8_min_mw = x8_mw - phes8_max_mw
    bess8_max_mw = x8_mw - phes8_min_mw
    family_stock_records.append(
        {
            "subregion": state.subregion,
            "financial_year": state.financial_year,
            "core_power_mw": float(state.core_power_mw),
            "core_energy_mwh": float(state.core_energy_mwh),
            "named_power_mw": named_power_mw,
            "named_energy_mwh": named_energy_mwh,
            "residual_power_mw": residual_power_mw,
            "residual_energy_mwh": residual_energy_mwh,
            "bess4_stock_mw": x4_mw,
            "total_8h_stock_mw": x8_mw,
            "bess8_cap_mw": cap8_bess_mw,
            "phes8_cap_mw": cap8_phes_mw,
            "bess8_min_mw": bess8_min_mw,
            "bess8_max_mw": bess8_max_mw,
            "phes8_min_mw": phes8_min_mw,
            "phes8_max_mw": phes8_max_mw,
            "phes8_split_width_mw": phes8_max_mw - phes8_min_mw,
            "emax_8h_min_mwh": 6.72 * x8_mw + 1.28 * phes8_min_mw,
            "emax_8h_max_mwh": 6.72 * x8_mw + 1.28 * phes8_max_mw,
        }
    )

family_split_evidence = pd.DataFrame.from_records(family_stock_records)
if family_split_evidence["phes8_split_width_mw"].le(1e-6).any():
    raise AssertionError("Unexpectedly identified 8-hour family stock")

material_split_rows = family_split_evidence[
    family_split_evidence["phes8_split_width_mw"] > 1.0
]
small_split_rows = family_split_evidence[
    family_split_evidence["phes8_split_width_mw"] <= 1.0
]
if (
    len(material_split_rows) != 23
    or material_split_rows["subregion"].value_counts().to_dict()
    != {"NNSW": 22, "CQ": 1}
    or len(small_split_rows) != 21
    or small_split_rows["phes8_split_width_mw"].max() > 0.0031
):
    raise AssertionError("The 44-row family-split bounds changed")

family_split_summary = family_split_evidence.groupby(
    "subregion", as_index=False, sort=True
).agg(
    states=("financial_year", "size"),
    material_split_states=(
        "phes8_split_width_mw",
        lambda values: int((values > 1.0).sum()),
    ),
    minimum_8h_stock_mw=("total_8h_stock_mw", "min"),
    maximum_8h_stock_mw=("total_8h_stock_mw", "max"),
    maximum_split_width_mw=("phes8_split_width_mw", "max"),
)
display(family_split_summary)
display(
    family_split_evidence[
        [
            "subregion",
            "financial_year",
            "residual_power_mw",
            "residual_energy_mwh",
            "bess4_stock_mw",
            "total_8h_stock_mw",
            "bess8_cap_mw",
            "phes8_cap_mw",
            "bess8_min_mw",
            "bess8_max_mw",
            "phes8_min_mw",
            "phes8_max_mw",
            "emax_8h_min_mwh",
            "emax_8h_max_mwh",
        ]
    ]
)

# The large NNSW residual at 8 MWh/MW cannot be explained by 0.84-derated
# BESS alone. In 2047-48, the PHES8 cap is below the residual MW. This checks
# that the 0.84 factor belongs to emitted BESS emax, not the Core stock equation.
nnsw_2047 = family_split_evidence[
    family_split_evidence["subregion"].eq("NNSW")
    & family_split_evidence["financial_year"].eq("2047-48")
].iloc[0]
assert math.isclose(
    nnsw_2047["residual_energy_mwh"] / nnsw_2047["residual_power_mw"],
    8.0,
    rel_tol=0.0,
    abs_tol=1e-6,
)
assert nnsw_2047["residual_power_mw"] > nnsw_2047["phes8_cap_mw"]

# %% [markdown]
# ## 8. Exact 2026 option comparison
#
# Both editions have family and duration option data. The difference is the
# actual option list in the relevant medium groups. In 2024 Progressive Change,
# the NNSW and CQ PLEXOS models enable 8-hour BESS and 8-hour PHES together.
# In the 2026 parser's Step Change option list, those subregions have 8-hour
# BESS and 24-hour PHES; PHES24 is deep storage. There is no 8-hour PHES option
# anywhere in the 2026 New Entrant option table.
#
# The 2026 labels are Step Change, not Progressive Change. This comparison
# checks the 2026 parser's checked-in, PLEXOS-derived option table; it does not
# claim those options are realised build quantities.
#
# %%
comparison_date_2024 = pd.Timestamp(2030, 7, 1)
comparison_2024_rows = []
for subregion in ("NNSW", "CQ"):
    pool = candidates[
        candidates["scenario"].eq("Progressive Change")
        & candidates["subregion"].eq(subregion)
        & candidates["depth"].eq("medium")
    ]
    for candidate in pool.itertuples(index=False):
        max_units = latest_limit_at(candidate.max_units_records, comparison_date_2024)
        if max_units <= 0.0:
            continue
        comparison_2024_rows.append(
            {
                "subregion": subregion,
                "candidate": candidate.candidate,
                "family": candidate.family,
                "duration_h": float(candidate.duration_h),
                "max_units_built": float(max_units),
                "max_power_mw": float(candidate.max_power_mw),
            }
        )
comparison_2024 = pd.DataFrame.from_records(comparison_2024_rows)

scenario_source = (REPO_ROOT / "src" / "parameters" / "scenarios2026ISP.jl").read_text()
scenario_ids_2026 = {
    int(scenario_id): label
    for scenario_id, label in re.findall(
        r'\(id\s*=\s*(\d+),\s*label\s*=\s*"([^"]+)"\)',
        scenario_source,
    )
}
if scenario_ids_2026.get(2) != "Step Change":
    raise AssertionError("2026 scenario 2 is no longer Step Change")

options_source = (REPO_ROOT / "src" / "parameters" / "ess2026ISP.jl").read_text()
option_pattern = re.compile(
    r'\(asset_key\s*=\s*"([^"]+)",\s*subregion\s*=\s*"([^"]+)",'
    r'\s*family\s*=\s*"([^"]+)",\s*duration_hours\s*=\s*([0-9.]+),'
    r"\s*available_from\s*=\s*(Date\([^)]*\)|nothing),"
    r"\s*scenarios\s*=\s*\(([^)]*)\)\)"
)
options_2026_rows = []
saw_8h_phes_2026 = False
for (
    candidate,
    subregion,
    family,
    duration,
    available_from,
    scenario_ids,
) in option_pattern.findall(options_source):
    if family == "PHES" and float(duration) == 8.0:
        saw_8h_phes_2026 = True
    ids = tuple(
        int(value.strip()) for value in scenario_ids.split(",") if value.strip()
    )
    if subregion not in target_subregions or 2 not in ids:
        continue
    duration_h = float(duration)
    depth = (
        "shallow" if duration_h < 4.0 else "medium" if duration_h <= 12.0 else "deep"
    )
    options_2026_rows.append(
        {
            "subregion": subregion,
            "candidate": candidate,
            "family": family,
            "duration_h": duration_h,
            "depth": depth,
            "available_from": available_from,
            "scenario": scenario_ids_2026[2],
        }
    )
comparison_2026 = pd.DataFrame.from_records(options_2026_rows)
if comparison_2026.empty:
    raise AssertionError(
        "No NNSW/CQ Step Change options found in the 2026 parser table"
    )
if saw_8h_phes_2026:
    raise AssertionError(
        "Unexpected 8-hour PHES option in the 2026 candidate catalogue"
    )

medium_2026 = comparison_2026[comparison_2026["depth"].eq("medium")]
deep_phes_2026 = comparison_2026[
    comparison_2026["family"].eq("PHES") & comparison_2026["depth"].eq("deep")
]
expected_2026_medium = {
    "NNSW": {"N2 Battery - 8h", "NNSW Battery - 8h"},
    "CQ": {"CQ Battery - 4h", "CQ Battery - 8h", "Q4 Battery - 8h"},
}
for subregion, expected in expected_2026_medium.items():
    actual = set(medium_2026.loc[medium_2026["subregion"].eq(subregion), "candidate"])
    if actual != expected:
        raise AssertionError(
            f"Unexpected 2026 Step Change medium options for {subregion}: {actual}"
        )
if set(deep_phes_2026["candidate"]) != {
    "NNSW Pumped Hydro - 24h",
    "CQ Pumped Hydro - 24h",
}:
    raise AssertionError("Unexpected NNSW/CQ Step Change PHES options")
if not medium_2026[medium_2026["family"].eq("PHES")].empty:
    raise AssertionError("Step Change medium options unexpectedly contain PHES")

print("2024 Progressive Change NNSW/CQ medium options at 2030-31:")
display(comparison_2024.sort_values(["subregion", "duration_h", "family", "candidate"]))
print("2026 Step Change NNSW/CQ medium options:")
display(medium_2026.sort_values(["subregion", "duration_h", "candidate"]))
print("2026 Step Change NNSW/CQ PHES options (both deep, 24h):")
display(deep_phes_2026.sort_values(["subregion", "candidate"]))

# %% [markdown]
# ## 9. Counterfactual: remove PHES8 from the 2024 option set
#
# Keep the source-backed 4-hour and 8-hour BESS options, remove PHES8, and
# solve the same 44 named-subtracted Core residuals. This checks whether the
# two MW/MWh equations have one feasible BESS4/BESS8 answer under that
# restriction. It does not claim that AEMO's PLEXOS optimiser excluded PHES8:
# the released 2024 option limits are positive in all 44 states.
#
# %%
counterfactual_bess_rows = []
residual_by_key = {
    (str(row.subregion), str(row.financial_year)): row
    for row in family_split_evidence.itertuples(index=False)
}
for state in family_overlap_rows.itertuples(index=False):
    fy_start = pd.Timestamp(state.fy_start)
    residual = residual_by_key[(str(state.subregion), str(state.financial_year))]
    bess_candidates = candidates[
        candidates["scenario"].eq(state.scenario)
        & candidates["subregion"].eq(state.subregion)
        & candidates["depth"].eq("medium")
        & candidates["family"].eq("BESS")
        & candidates["duration_h"].isin([4.0, 8.0])
    ]
    caps_mw = {4.0: 0.0, 8.0: 0.0}
    for candidate in bess_candidates.itertuples(index=False):
        limit_units = latest_limit_at(candidate.max_units_records, fy_start)
        if limit_units > 0.0:
            caps_mw[float(candidate.duration_h)] += float(limit_units) * float(
                candidate.max_power_mw
            )

    residual_power_mw = float(residual.residual_power_mw)
    residual_energy_mwh = float(residual.residual_energy_mwh)
    bess4_mw = (8.0 * residual_power_mw - residual_energy_mwh) / 4.0
    bess8_mw = (residual_energy_mwh - 4.0 * residual_power_mw) / 4.0
    balances_power = math.isclose(
        bess4_mw + bess8_mw,
        residual_power_mw,
        rel_tol=0.0,
        abs_tol=1e-8,
    )
    balances_energy = math.isclose(
        4.0 * bess4_mw + 8.0 * bess8_mw,
        residual_energy_mwh,
        rel_tol=0.0,
        abs_tol=1e-7,
    )
    feasible = (
        bess4_mw >= -1e-6
        and bess8_mw >= -1e-6
        and balances_power
        and balances_energy
        and bess4_mw <= caps_mw[4.0] + 1e-6
        and bess8_mw <= caps_mw[8.0] + 1e-6
    )
    counterfactual_bess_rows.append(
        {
            "subregion": state.subregion,
            "financial_year": state.financial_year,
            "residual_power_mw": residual_power_mw,
            "residual_energy_mwh": residual_energy_mwh,
            "bess4_stock_mw": bess4_mw,
            "bess8_stock_mw": bess8_mw,
            "bess4_cap_mw": caps_mw[4.0],
            "bess8_cap_mw": caps_mw[8.0],
            "feasible": feasible,
            "emax_if_all_bess_mwh": 0.84 * residual_energy_mwh,
        }
    )

counterfactual_bess = pd.DataFrame.from_records(counterfactual_bess_rows)
if len(counterfactual_bess) != 44 or not counterfactual_bess["feasible"].all():
    raise AssertionError(
        "BESS4/BESS8 counterfactual does not fit all 44 Core residuals"
    )
counterfactual_summary = counterfactual_bess.groupby(
    "subregion", as_index=False, sort=True
).agg(
    states=("financial_year", "size"),
    feasible_states=("feasible", "sum"),
    bess4_min_mw=("bess4_stock_mw", "min"),
    bess4_max_mw=("bess4_stock_mw", "max"),
    bess8_min_mw=("bess8_stock_mw", "min"),
    bess8_max_mw=("bess8_stock_mw", "max"),
)
display(counterfactual_summary)
display(
    counterfactual_bess[
        counterfactual_bess[["subregion", "financial_year"]]
        .apply(tuple, axis=1)
        .isin(
            [
                ("NNSW", "2030-31"),
                ("NNSW", "2051-52"),
                ("CQ", "2051-52"),
            ]
        )
    ]
)

# %% [markdown]
# ## 10. Reverse counterfactual: remove BESS8
#
# Keep BESS4 and PHES8, remove BESS8, and solve the same equations. The
# equations still give one BESS4/PHES8 pair in each state, but the PHES8
# Max Units Built caps can make a solution invalid for the released model.
#
# %%
counterfactual_phes_rows = []
for state in family_overlap_rows.itertuples(index=False):
    fy_start = pd.Timestamp(state.fy_start)
    residual = residual_by_key[(str(state.subregion), str(state.financial_year))]
    bess4_candidates = candidates[
        candidates["scenario"].eq(state.scenario)
        & candidates["subregion"].eq(state.subregion)
        & candidates["depth"].eq("medium")
        & candidates["family"].eq("BESS")
        & candidates["duration_h"].eq(4.0)
    ]
    phes8_candidates = candidates[
        candidates["scenario"].eq(state.scenario)
        & candidates["subregion"].eq(state.subregion)
        & candidates["depth"].eq("medium")
        & candidates["family"].eq("PHES")
        & candidates["duration_h"].eq(8.0)
    ]
    cap4_mw = sum(
        latest_limit_at(candidate.max_units_records, fy_start)
        * float(candidate.max_power_mw)
        for candidate in bess4_candidates.itertuples(index=False)
    )
    cap_phes8_mw = sum(
        latest_limit_at(candidate.max_units_records, fy_start)
        * float(candidate.max_power_mw)
        for candidate in phes8_candidates.itertuples(index=False)
    )

    residual_power_mw = float(residual.residual_power_mw)
    residual_energy_mwh = float(residual.residual_energy_mwh)
    bess4_mw = (8.0 * residual_power_mw - residual_energy_mwh) / 4.0
    phes8_mw = (residual_energy_mwh - 4.0 * residual_power_mw) / 4.0
    balances_power = math.isclose(
        bess4_mw + phes8_mw,
        residual_power_mw,
        rel_tol=0.0,
        abs_tol=1e-8,
    )
    balances_energy = math.isclose(
        4.0 * bess4_mw + 8.0 * phes8_mw,
        residual_energy_mwh,
        rel_tol=0.0,
        abs_tol=1e-7,
    )
    within_limits = (
        bess4_mw >= -1e-6
        and phes8_mw >= -1e-6
        and bess4_mw <= cap4_mw + 1e-6
        and phes8_mw <= cap_phes8_mw + 1e-6
    )
    counterfactual_phes_rows.append(
        {
            "subregion": state.subregion,
            "financial_year": state.financial_year,
            "residual_power_mw": residual_power_mw,
            "residual_energy_mwh": residual_energy_mwh,
            "bess4_stock_mw": bess4_mw,
            "phes8_stock_mw": phes8_mw,
            "bess4_cap_mw": cap4_mw,
            "phes8_cap_mw": cap_phes8_mw,
            "balances_core_mw_mwh": balances_power and balances_energy,
            "within_limits": within_limits,
            "phes8_over_cap_mw": max(phes8_mw - cap_phes8_mw, 0.0),
            "emax_counterfactual_mwh": 3.36 * bess4_mw + 8.0 * phes8_mw,
        }
    )

counterfactual_phes = pd.DataFrame.from_records(counterfactual_phes_rows)
if (
    len(counterfactual_phes) != 44
    or not counterfactual_phes["balances_core_mw_mwh"].all()
    or int(counterfactual_phes["within_limits"].sum()) != 41
):
    raise AssertionError("Expected 41 of 44 BESS4/PHES8 fits to respect PLEXOS caps")
phes_cap_failures = counterfactual_phes[~counterfactual_phes["within_limits"]]
expected_phes_failures = {
    ("NNSW", "2047-48"): 197.97385,
    ("NNSW", "2048-49"): 90.06602,
    ("NNSW", "2051-52"): 353.91811,
}
actual_phes_failures = {
    (row.subregion, row.financial_year): row.phes8_over_cap_mw
    for row in phes_cap_failures.itertuples(index=False)
}
if set(actual_phes_failures) != set(expected_phes_failures) or any(
    not math.isclose(
        actual_phes_failures[key],
        expected,
        rel_tol=0.0,
        abs_tol=1e-4,
    )
    for key, expected in expected_phes_failures.items()
):
    raise AssertionError("Unexpected PHES8 cap failures in the BESS8-removed case")

display(
    counterfactual_phes.groupby("subregion", as_index=False, sort=True).agg(
        states=("financial_year", "size"),
        core_equation_fits=("balances_core_mw_mwh", "sum"),
        within_plexos_limits=("within_limits", "sum"),
        max_phes8_stock_mw=("phes8_stock_mw", "max"),
        phes8_cap_mw=("phes8_cap_mw", "max"),
    )
)
phes_cap_failure_columns = [
    "subregion",
    "financial_year",
    "residual_power_mw",
    "residual_energy_mwh",
    "bess4_stock_mw",
    "phes8_stock_mw",
    "phes8_cap_mw",
    "phes8_over_cap_mw",
]
display(
    counterfactual_phes.loc[
        ~counterfactual_phes["within_limits"],
        phes_cap_failure_columns,
    ]
)

# %% [markdown]
# ## 11. Result and modelling boundary
#
# The 2024 duration totals are recoverable for this pool: Core MW/MWh and the
# PLEXOS limits support a 4-hour total and an 8-hour total. The family-specific
# 8-hour stock is not recoverable from these inputs. Both 8-hour candidates
# contribute the same 8 MWh/MW to Core accounting, and the model's Max Units
# Built limits leave a range of feasible BESS8/PHES8 splits.
#
# The remaining family ambiguity is material in 23 states: all 22 NNSW years
# and CQ 2051-52. In NNSW 2030-31, the residual is 913.912 MW / 7,311.297 MWh;
# the 8-hour stock can be anywhere from all BESS to all PHES. In NNSW 2051-52,
# the residual is 1,628.918 MW and the PLEXOS PHES8 cap is 1,275 MW; BESS8 can
# supply the balance, but the split is still not unique. In CQ 2051-52, the
# residual is 559.978 MW at 4 hours plus 297.983 MW at 8 hours, and the 8-hour
# family split remains 0 to 297.983 MW of PHES. The other 21 rows have at most
# 0.0031 MW of 8-hour stock; they are numerically small but are not silently
# forced to zero here.
#
# The exact option lists explain the parser difference. In 2024, both BESS8
# and PHES8 are enabled in NNSW/CQ medium storage. In 2026 Step Change, NNSW
# medium has N2/NNSW BESS8, while CQ medium has CQ BESS4, CQ BESS8 and Q4 BESS8.
# The NNSW/CQ PHES options are 24h and deep; neither pool has PHES8. Thus an
# 8-hour Core total maps to BESS in those 2026 pools, but does not map to one
# family in the 2024 pools.
#
# The family/duration option mapping exists in both editions. The missing 2024
# datum is the optimiser's realised quantity for BESS8 versus PHES8. The local
# PLEXOS model files provide candidate limits, not solved build quantities.
# Therefore a source-backed 2024 family-specific schedule needs solved PLEXOS
# build results or an explicitly labelled allocation assumption.
#
# If PHES8 is removed from the candidate set, BESS4/BESS8 gives one feasible
# solution in all 44 states and respects the remaining BESS Max Units Built
# limits. That answers the counterfactual equation check. It does not show that
# the released PLEXOS model built no PHES8; its option table allows PHES8.
#
# If BESS8 is removed instead, the BESS4/PHES8 equations still reconstruct Core
# MW/MWh in all 44 states. Only 41 respect the PHES8 limits: NNSW FY2047-48,
# FY2048-49 and FY2051-52 exceed the 1,275 MW cap by 197.974, 90.066 and
# 353.918 MW. Thus BESS8 is required to cover those residuals under the released
# PHES8 cap. This does not identify the actual split where both 8-hour options
# are allowed.
#
# For emitted generic 2024 BESS rows, use emax_nom = MW × duration_h and
# emax = 0.84 × emax_nom. PHES uses its undrated source energy. Do not apply
# 0.84 to Core MWh: that would use the PLEXOS Battery.Capacity property as the
# Core residual coefficient, which does not fit the 2047-48 NNSW residual
# within the PHES8 Max Units Built limit. Named BESS and VPP/CER rows retain
# their own source values.
