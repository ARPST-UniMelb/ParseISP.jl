# ---
# jupyter:
#   jupytext:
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
# # ISP 2026 ESS — PLEXOS New Entrant buildability gate proof
#
# Released ODP PLEXOS XML separates candidate existence from buildability. It
# does not determine the Core residual. The XML shows that:
#
# 1. candidate existence is distinct from ODP buildability;
# 2. missing `Max Units Built` is distinct from an explicit zero record;
# 3. generic 1 h BESS and generic 10 h PHES are explicitly disabled in all
#    three ODP scenarios;
# 4. every NQ 2 h BESS candidate is explicitly disabled in all three ODP
#    scenarios; and
# 5. 2 h BESS is **not** globally disabled — other subregions contain enabled
#    2 h candidates, so the gate must remain scenario/candidate scoped.
#
# The NQ shallow Core residual is zero after batteries commissioned within the
# financial year are included in named stock. The explicit PLEXOS zero is
# therefore consistent with Core without changing candidate eligibility.

# %%
from __future__ import annotations

import re
import zipfile
from collections import defaultdict
from pathlib import Path

import pandas as pd
from lxml import etree

pd.set_option("display.width", 180)
pd.set_option("display.max_columns", 20)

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
NS = {"x": "http://tempuri.org/MasterDataSet.xsd"}
CANDIDATE_PATTERN = re.compile(r"(?:Battery|Pumped Hydro) - (\d+)h$")
STRICT = 1e-9


def find_project_root() -> Path:
    starts = [Path.cwd().resolve()]
    if "__file__" in globals():
        starts.insert(0, Path(__file__).resolve().parent)
    for start in starts:
        for candidate in (start, *start.parents):
            if (candidate / "Project.toml").is_file() and (
                candidate / "data" / "ISP26" / "pisp-downloads"
            ).is_dir():
                return candidate
    raise FileNotFoundError("Could not locate repository and local ISP source cache")


ROOT = find_project_root()
CACHE = ROOT / "data" / "ISP26" / "pisp-downloads"
MODEL_DIRECTORY = CACHE / "2026 ISP Model"
MODEL_ARCHIVE = CACHE / "2026 ISP Model.zip"
if MODEL_DIRECTORY.is_dir():
    MODEL_SOURCE = MODEL_DIRECTORY
elif MODEL_ARCHIVE.is_file():
    MODEL_SOURCE = MODEL_ARCHIVE
else:
    raise FileNotFoundError("2026 ISP Model directory or archive")
print("PLEXOS:", MODEL_SOURCE.name)


# %% [markdown]
# ## 1. Parse exact class-7 storage candidates and cumulative build bounds
#
# `Max Units Built` and `Max Units Built in Year` are read as separate named
# properties. Only the cumulative `Max Units Built` record controls the gate in
# this proof.


# %%
def parse_scenario(scenario: int, label: str) -> pd.DataFrame:
    member = MODEL_MEMBERS[label]
    if MODEL_SOURCE.is_dir():
        xml_path = MODEL_SOURCE.joinpath(*Path(member).parts[1:])
        root = etree.parse(xml_path).getroot()
    else:
        with zipfile.ZipFile(MODEL_SOURCE) as zf, zf.open(member) as handle:
            root = etree.parse(handle).getroot()

    objects = {
        int(e.findtext("x:object_id", namespaces=NS)): {
            "class_id": int(e.findtext("x:class_id", namespaces=NS)),
            "name": e.findtext("x:name", namespaces=NS) or "",
        }
        for e in root.findall("x:t_object", NS)
    }
    properties = {
        int(e.findtext("x:property_id", namespaces=NS)): e.findtext(
            "x:name", namespaces=NS
        )
        for e in root.findall("x:t_property", NS)
    }
    property_ids = {name: pid for pid, name in properties.items() if name is not None}
    assert "Max Units Built" in property_ids
    assert "Max Units Built in Year" in property_ids
    assert property_ids["Max Units Built"] != property_ids["Max Units Built in Year"]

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

    system_storage = {
        mid: membership
        for mid, membership in memberships.items()
        if membership["parent"] == 1
        and membership["collection"] == 81
        and objects.get(membership["child"], {}).get("class_id") == 7
    }

    data_by_object: dict[int, list[tuple[str, float, pd.Timestamp | None]]] = (
        defaultdict(list)
    )
    wanted = {"Max Power", "Max Units Built", "Max Units Built in Year"}
    for e in root.findall("x:t_data", NS):
        membership_id = int(e.findtext("x:membership_id", namespaces=NS))
        membership = system_storage.get(membership_id)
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

    rows = []
    for object_id, meta in objects.items():
        if meta["class_id"] != 7:
            continue
        name = meta["name"]
        match = CANDIDATE_PATTERN.search(name)
        if match is None:
            continue
        records = data_by_object.get(object_id, [])
        max_power = [
            value
            for property_name, value, effective in records
            if property_name == "Max Power" and effective is None
        ]
        if len(max_power) != 1 or abs(max_power[0] - 1.0) > STRICT:
            continue

        cumulative = tuple(
            sorted(
                (effective, value)
                for property_name, value, effective in records
                if property_name == "Max Units Built" and effective is not None
            )
        )
        annual = tuple(
            sorted(
                (effective, value)
                for property_name, value, effective in records
                if property_name == "Max Units Built in Year" and effective is not None
            )
        )
        if any(value < 0 for _, value in cumulative):
            raise AssertionError(
                (scenario, name, "negative Max Units Built", cumulative)
            )
        if not cumulative:
            gate_status = "missing"
        elif any(value > 0 for _, value in cumulative):
            gate_status = "enabled"
        else:
            gate_status = "disabled_explicit_zero"

        nodes = [
            objects[membership["child"]]["name"]
            for membership in memberships.values()
            if membership["parent"] == object_id
            and membership["collection"] == 85
            and objects.get(membership["child"], {}).get("class_id") == 24
        ]
        if len(nodes) != 1:
            raise AssertionError((scenario, name, "node memberships", nodes))

        hours = float(match.group(1))
        family = "PHES" if "Pumped Hydro" in name else "BESS"
        rows.append(
            {
                "scenario": scenario,
                "scenario_label": label,
                "candidate_id": name,
                "subregion": nodes[0],
                "family": family,
                "hours": hours,
                "gate_status": gate_status,
                "cumulative_records": cumulative,
                "annual_records": annual,
                "first_positive": min(
                    (effective for effective, value in cumulative if value > 0),
                    default=pd.NaT,
                ),
            }
        )
    return pd.DataFrame(rows)


catalogue = pd.concat(
    [parse_scenario(scenario, label) for scenario, label in SCENARIOS.items()],
    ignore_index=True,
)
assert not catalogue.empty
print("parsed class-7 candidates:", len(catalogue))
print(
    catalogue.groupby(["scenario", "family", "hours", "gate_status"]).size().to_string()
)


# %% [markdown]
# ## 2. Missing source is not explicit zero
#
# The classification is intentionally three-way. A row may be `enabled`,
# `disabled_explicit_zero`, or `missing`. Only the second state is source
# evidence for exclusion.


# %%
def assert_explicit_zero(table: pd.DataFrame, label: str) -> None:
    assert not table.empty, f"{label}: no source objects"
    assert (table.gate_status == "disabled_explicit_zero").all(), table[
        ["scenario", "candidate_id", "gate_status", "cumulative_records"]
    ]
    assert all(len(records) > 0 for records in table.cumulative_records)
    assert all(
        all(abs(value) < STRICT for _, value in records)
        for records in table.cumulative_records
    )


one_hour = catalogue[(catalogue.family == "BESS") & (catalogue.hours == 1.0)]
ten_hour = catalogue[(catalogue.family == "PHES") & (catalogue.hours == 10.0)]
assert_explicit_zero(one_hour, "generic 1 h BESS")
assert_explicit_zero(ten_hour, "generic 10 h PHES")

for scenario in SCENARIOS:
    assert not one_hour[one_hour.scenario == scenario].empty
    assert not ten_hour[ten_hour.scenario == scenario].empty

print("1 h BESS: explicit cumulative Max Units Built = 0 in all scenarios")
print("10 h PHES: explicit cumulative Max Units Built = 0 in all scenarios")

# The annual property is separate evidence and never substitutes for the
# cumulative property in the classification above.
assert all(isinstance(records, tuple) for records in catalogue.annual_records)

# %% [markdown]
# ## 3. NQ 2 h candidates are explicitly disabled, not missing
#
# NQ shallow storage has no buildable 2 h candidate in any ODP model. The NQ named-lifecycle proof shows that the Core-minus-named NQ shallow residual is zero once batteries commissioned within the FY are counted as named stock, so no New Entrant NQ shallow stock is needed.

# %%
nq_2h = catalogue[
    (catalogue.subregion == "NQ")
    & (catalogue.family == "BESS")
    & (catalogue.hours == 2.0)
].copy()
assert_explicit_zero(nq_2h, "NQ 2 h BESS")

for scenario in SCENARIOS:
    q = nq_2h[nq_2h.scenario == scenario]
    assert not q.empty
    print(
        f"scenario {scenario} NQ 2 h explicit-zero objects:",
        list(q.candidate_id),
    )

# 2 h is not globally disabled. Each scenario has at least one enabled 2 h
# candidate elsewhere in the model, so buildability cannot be reduced to a
# global duration-level rule.
enabled_2h = catalogue[
    (catalogue.family == "BESS")
    & (catalogue.hours == 2.0)
    & (catalogue.gate_status == "enabled")
]
for scenario in SCENARIOS:
    q = enabled_2h[enabled_2h.scenario == scenario]
    assert not q.empty
    assert (q.subregion != "NQ").all()
print(
    "enabled 2 h objects outside NQ by scenario:",
    enabled_2h.groupby("scenario").size().to_dict(),
)

# %% [markdown]
# ## 4. Scenario scope is source-real
#
# At least one candidate changes gate state across the three ODP XMLs. A buildability gate must therefore be keyed by scenario and candidate identity, not by technology duration alone.

# %%
status_by_candidate = catalogue.pivot_table(
    index="candidate_id",
    columns="scenario",
    values="gate_status",
    aggfunc="first",
).dropna()
varying = status_by_candidate[status_by_candidate.nunique(axis=1) > 1]
assert not varying.empty
print("scenario-varying candidate gates (sample):")
print(varying.head(12).to_string())

# %% [markdown]
# ## 5. Conclusion
#
# | Question | Proof result |
# |---|---|
# | Missing `Max Units Built` equals zero? | **No** — represented as `missing`, never as disabled |
# | Generic 1 h BESS | explicit cumulative `Max Units Built = 0`, all 3 ODP scenarios |
# | Generic 10 h PHES | explicit cumulative `Max Units Built = 0`, all 3 ODP scenarios |
# | NQ 2 h BESS | every released NQ object explicit cumulative `Max Units Built = 0`, all 3 scenarios |
# | Are all 2 h BESS globally disabled? | **No** — enabled 2 h candidates exist outside NQ |
# | Can the gate be scenario-global? | **No** — exact candidate gate states vary across scenarios |
#
# Only an explicit zero `Max Units Built` record is source evidence for exclusion; a `missing` record is not. A positive NQ shallow residual would therefore indicate a named-side accounting gap, not a buildable NQ 2 h candidate.

# %%
print("PLEXOS New Entrant buildability gate proof: CLOSED.")
