# ---
# jupyter:
#   jupytext:
#     formats: ipynb,py:percent
#     text_representation:
#       extension: .py
#       format_name: percent
#       format_version: '1.3'
#   kernelspec:
#     display_name: Python 3
#     language: python
#     name: python3
# ---

# %% [markdown]
# # Locate the already solved ODP storage
#
# The ODP work is the starting point, not a problem to solve again.
# The 2026 ESS sequential proof resolves installed family/duration capability; the REZ proof defines its proposed rows as spatial slices of those solved parents.
# The 2024 ESS/thermal and 2026 thermal unitisation investigations underpin the other adopted ODP paths.
# Current `ParseISP-2024core.jl`, `ParseISP-2026core-static.jl`, and `ParseISP-2026core.jl` materialise those results, including the adopted conventions, through the shared storage trajectory writer.
#
# This continuation reads existing `ESS.csv`, `Bus.csv`, and dated ESS schedules as fixed inputs.
# It asks which realised output rows already identify a REZ, which identify only a bus, and which spatial splits remain to be determined.
# It never recalculates build sizes, timing, duration mixtures, or energy factors.
# Local materialised datasets are fingerprinted snapshots; this notebook does not rebuild them or assert an unrecorded generating commit.

# %% [markdown]
# ## Bind the fixed output rows to location evidence
#
# Run `investigate_ess_rez_locations.py` first.
# Its model/canonical crosswalk supplies geographical evidence.
# For 2026 candidate availability, reuse the adopted `ISP26_NEW_ENTRANT_STORAGE_OPTIONS` registry, including its undated options; do not replace that production contract with a stricter exploratory gate.
# For 2024, the adopted reader obtains availability from the released scenario XML's positive dated `Max Units Built` records.
# These gates constrain location options only; the fixed schedules remain the sole source of capability quantities here.

# %%
import hashlib
import os
import re
from pathlib import Path

import pandas as pd
from IPython.display import display
from lxml import etree
from scipy.optimize import linprog

ROOT = next(
    p
    for p in (Path.cwd(), *Path.cwd().parents)
    if (p / "Project.toml").is_file() and (p / "scripts/python").is_dir()
)
DATA = Path(os.environ.get("PARSEISP_ESS_DATA_ROOT", ROOT / "data"))
OUTPUT = ROOT / "scripts/python/ess_rez_granularity/outputs"
MODEL = pd.read_csv(OUTPUT / "source_model_comparison.csv", keep_default_na=False)
INVENTORY = pd.read_csv(OUTPUT / "source_storage_inventory.csv", keep_default_na=False)
SCENARIOS = {
    2024: {1: "Progressive Change", 2: "Step Change", 3: "Green Energy Exports"},
    2026: {1: "Slower Growth", 2: "Step Change", 3: "Accelerated Transition"},
}
fingerprints = {}


def fingerprint(path):
    with path.open("rb") as stream:
        digest = hashlib.file_digest(stream, "sha256").hexdigest()
    fingerprints[path] = digest


def save(name, frame):
    frame.to_csv(OUTPUT / f"{name}.csv", index=False)


def duration(name):
    match = re.search(r"_(\d+)H_| - (\d+)h$", name)
    return int(next(value for value in match.groups() if value)) if match else None


registry = (ROOT / "src/parameters/ess2026ISP.jl").read_text()
pattern = r'asset_key\s*=\s*"([^"]+)".*?subregion\s*=\s*"([^"]+)".*?family\s*=\s*"([^"]+)".*?duration_hours\s*=\s*([\d.]+).*?available_from\s*=\s*(Date\([^)]*\)|nothing).*?scenarios\s*=\s*\(([^)]*)\)'
options_2026 = []
for key, bus, family, hours, available, scenarios in re.findall(pattern, registry):
    start = (
        pd.Timestamp(*map(int, re.findall(r"\d+", available)))
        if available != "nothing"
        else pd.Timestamp.min
    )
    for scenario in map(int, re.findall(r"\d+", scenarios)):
        options_2026.append(
            {
                "model_object": key,
                "bus": bus,
                "family": family,
                "hours": float(hours),
                "scenario": scenario,
                "available": start,
            }
        )
assert options_2026, "The adopted 2026 location-option registry was not read"
options_2026 = pd.DataFrame(options_2026)


def read_2024_location_gates(scenario):
    label = SCENARIOS[2024][scenario]
    path = (
        DATA
        / "ISP24/pisp-downloads/2024 ISP Model"
        / f"2024 ISP {label}"
        / f"2024 ISP {label} Model.xml"
    )
    fingerprint(path)
    root = etree.parse(str(path)).getroot()
    ns = {"x": root.nsmap[None]}

    def rows(tag):
        return [
            {etree.QName(c).localname: c.text for c in e}
            for e in root.findall("x:" + tag, ns)
        ]

    classes = {r["class_id"]: r["name"] for r in rows("t_class")}
    objects = {r["object_id"]: r for r in rows("t_object")}
    memberships = {r["membership_id"]: r for r in rows("t_membership")}
    properties = {r["property_id"]: r["name"] for r in rows("t_property")}
    dates = {r["data_id"]: pd.Timestamp(r["date"]) for r in rows("t_date_from")}
    starts = {}
    for row in rows("t_data"):
        member = memberships[row["membership_id"]]
        obj = objects[member["child_object_id"]]
        if (
            classes[obj["class_id"]] != "Battery"
            or properties[row["property_id"]] != "Max Units Built"
            or float(row["value"]) <= 0
        ):
            continue
        start = dates.get(row["data_id"], pd.Timestamp.min)
        starts[obj["name"]] = min(starts.get(obj["name"], start), start)
    return starts


gates_2024 = {
    scenario: read_2024_location_gates(scenario) for scenario in SCENARIOS[2024]
}
fixed_tables, static_locations = {}, []
for edition in SCENARIOS:
    dataset = DATA / f"ISP{str(edition)[-2:]}" / "pisp-datasets"
    for name in ("ESS.csv", "Bus.csv"):
        fingerprint(dataset / name)
    ess, buses = pd.read_csv(dataset / "ESS.csv"), pd.read_csv(dataset / "Bus.csv")
    bus_names = buses.set_index("id_bus").name.to_dict()
    fixed_tables[edition] = ess
    local = INVENTORY.loc[INVENTORY.edition.eq(edition)]
    for row in ess.itertuples(index=False):
        source = local.loc[local.asset.eq(row.alias)]
        if source.empty:
            source = local.loc[local.station.eq(row.name.strip())]
        rezs = sorted(set(source.rez) - {""})
        status = (
            "REZ from source" if len(rezs) == 1 else "Bus retained; REZ not specified"
        )
        if row.investment and row.alias.startswith("STORAGE_"):
            status = "Solved parent needs spatial split"
        static_locations.append(
            {
                "edition": edition,
                "id_ess": row.id_ess,
                "asset": row.alias,
                "name": row.name,
                "new_entrant": row.investment,
                "family": "PHES" if row.tech == "PS" else "BESS",
                "hours": duration(row.alias),
                "id_bus": row.id_bus,
                "bus": bus_names[row.id_bus],
                "source_rez": " | ".join(rezs),
                "location_status": status,
            }
        )
locations = pd.DataFrame(static_locations)
save("fixed_ess_output_locations", locations)
display(
    locations.groupby(["edition", "new_entrant", "location_status"])
    .size()
    .rename("fixed_output_rows")
    .to_frame()
)

# %% [markdown]
# ## Which locations can hold each fixed New Entrant schedule?
#
# Exact output identities retain their direct geography.
# A grouped parent uses the adopted candidate family, duration, bus, scenario, and availability date to enumerate possible locations.
# A unique REZ across all eligible options identifies the whole parent's location at that date.
# A mixture of REZ and bus-level options leaves a spatial split to resolve; its parent capacity and date are still known.
# `BUS:<name>` below means that the source/model option identifies only that bus. It is not a fabricated physical non-REZ site.


# %%
def location_options(edition, row, scenario, when):
    model = MODEL.loc[
        MODEL.edition.eq(edition) & MODEL.scenario.eq(SCENARIOS[edition][scenario])
    ]
    if not row.asset.startswith("STORAGE_"):
        selected = model.loc[model.model_object.eq(row.asset)]
    else:
        selected = model.loc[
            model.role.eq("New Entrant option")
            & model.family.eq(row.family)
            & model.model_object.map(duration).eq(row.hours)
            & model.nodes.eq(row.bus)
        ]
    if edition == 2026:
        allowed = options_2026.loc[
            options_2026.scenario.eq(scenario) & options_2026.available.le(when)
        ]
        selected = selected.loc[selected.model_object.isin(allowed.model_object)]
    else:
        allowed = {key for key, start in gates_2024[scenario].items() if start <= when}
        selected = selected.loc[selected.model_object.isin(allowed)]
    labels = set()
    for candidate in selected.itertuples(index=False):
        if candidate.source_rez:
            labels.add("REZ:" + candidate.source_rez)
        elif candidate.limit_rez and " | " not in candidate.limit_rez:
            labels.add("REZ:" + candidate.limit_rez)
        else:
            labels.add("BUS:" + candidate.nodes)
    return sorted(labels), sorted(set(selected.model_object))


def current_value(frame, asset, scenario, when, static):
    selected = frame.loc[
        frame.id_ess.eq(asset) & frame.scenario.eq(scenario) & frame.date.le(when)
    ]
    return (
        float(selected.sort_values("date").iloc[-1].value)
        if not selected.empty
        else float(static)
    )


snapshots = []
for edition, ess in fixed_tables.items():
    dataset = DATA / f"ISP{str(edition)[-2:]}" / "pisp-datasets"
    references = sorted((dataset / "ODP").glob("ref*"))
    assert references, f"No fixed schedules for {edition}"
    for folder in sorted(references[0].glob("schedule-*")):
        schedules = {}
        for prop in ("pmax", "lmax", "emax", "capacity", "n"):
            path = folder / f"ESS_{prop}_sched.csv"
            fingerprint(path)
            frame = pd.read_csv(path)
            frame["date"] = pd.to_datetime(frame.date, format="ISO8601")
            schedules[prop] = frame
        for row in locations.loc[
            locations.edition.eq(edition) & locations.new_entrant
        ].itertuples(index=False):
            static = ess.loc[ess.id_ess.eq(row.id_ess)].iloc[0]
            points = (
                schedules["pmax"]
                .loc[schedules["pmax"].id_ess.eq(row.id_ess), ["scenario", "date"]]
                .drop_duplicates()
            )
            for point in points.itertuples(index=False):
                values = {
                    prop: current_value(
                        frame, row.id_ess, point.scenario, point.date, static[prop]
                    )
                    for prop, frame in schedules.items()
                }
                labels, candidates = location_options(
                    edition, row, point.scenario, point.date
                )
                status = (
                    "Unique REZ"
                    if len(labels) == 1 and labels[0].startswith("REZ:")
                    else "Bus-level location"
                    if labels and all(label.startswith("BUS:") for label in labels)
                    else "Spatial split pending"
                )
                if values["pmax"] == 0:
                    status = "Zero fixed stock"
                snapshots.append(
                    {
                        "edition": edition,
                        "slice": folder.name,
                        "id_ess": row.id_ess,
                        "asset": row.asset,
                        "scenario": point.scenario,
                        "date": point.date,
                        "bus": row.bus,
                        "family": row.family,
                        "hours": row.hours,
                        **values,
                        "location_options": " | ".join(labels),
                        "eligible_candidates": " | ".join(candidates),
                        "location_status": status,
                    }
                )
fixed = pd.DataFrame(snapshots)
save("fixed_odp_spatial_options", fixed)
display(
    fixed.groupby(["edition", "location_status"]).agg(
        schedule_states=("asset", "size"), output_rows=("asset", "nunique")
    )
)
display(
    fixed.loc[
        fixed.pmax.gt(0),
        [
            "edition",
            "asset",
            "scenario",
            "date",
            "pmax",
            "bus",
            "location_options",
            "location_status",
        ],
    ].head(20)
)

# %% [markdown]
# ## Test geographical shares against the fixed parent stock
#
# Core `REZ Generation Capacity` supplies a storage MW total for each REZ.
# Subtract the fixed named contribution, then allocate only the location of the already solved New Entrant stock.
# Each parent retains its original bus, family, duration, and capability coefficients.
# A parent with only one published REZ location is fixed there; a parent with REZ and bus options may retain an unallocated bus share.
# An option with only a bus does not acquire an invented REZ.
#
# This first spatial-equation test uses FY2040-41 and FY2041-42, because the local snapshot also contains the following years' named-storage schedules.
# The adopted 2026 storage Core accounting uses FY-end Winter capability, so named MW is read at the following 1 July; the solved New Entrant parent is read at the opening 1 July.
# The calculation compares raw IASR named geography with a second case using Bowmans Creek's unanimous model REZ membership.
# It does not change either source or any fixed schedule value.
#
# A linear feasibility check enforces each REZ total and each fixed parent's capacity bound jointly.
# Minimum and maximum feasible geographical shares expose whether a location is determined.
# Negative named-subtracted REZ cells and infeasible spatial systems remain diagnostics; neither is repaired by changing the build quantities.

# %%
core_path = DATA / "ISP26/pisp-downloads/Auxiliary/REZCapacityOutlook2026.parquet"
fingerprint(core_path)
core = pd.read_parquet(core_path)
core = core.loc[core.CDP.eq("CDP4 (ODP)") & core.Technology.eq("Large-scale storage")]
canonical = pd.read_csv(OUTPUT / "canonical_rez.csv", keep_default_na=False)
rez_bus = canonical.loc[canonical.edition.eq(2026)].set_index("rez").subregion.to_dict()
for row in INVENTORY.loc[INVENTORY.edition.eq(2026)].itertuples(index=False):
    if row.geography == "IASR split REZ":
        rez_bus[row.rez] = row.subregion


def read_fixed_slice(year):
    folder = DATA / f"ISP26/pisp-datasets/ODP/ref2017/schedule-{year}"
    result = {}
    for prop in ("pmax", "n"):
        path = folder / f"ESS_{prop}_sched.csv"
        fingerprint(path)
        frame = pd.read_csv(path)
        frame["date"] = pd.to_datetime(frame.date, format="ISO8601")
        result[prop] = frame
    return result


spatial_systems, spatial_ranges, named_remainders, spatial_children, parent_checks = (
    [],
    [],
    [],
    [],
    [],
)


def record_spatial_children(context, parents, variables, shares):
    for i, parent in parents.iterrows():
        children = [
            ("REZ:" + zone, float(shares[j]))
            for j, (parent_index, zone) in enumerate(variables)
            if parent_index == i
        ]
        children.append(
            ("BUS:" + parent.bus, float(parent.pmax) - sum(mw for _, mw in children))
        )
        rows = []
        for location, mw in children:
            fraction = mw / parent.pmax
            child = {
                **context,
                "asset": parent.asset,
                "location": location,
                "pmax": mw,
                "lmax": parent.lmax * fraction,
                "emax": parent.emax * fraction,
                "nominal_mwh": parent.hours * mw,
            }
            rows.append(child)
            spatial_children.append(child)
        parent_checks.append(
            {
                **context,
                "asset": parent.asset,
                "pmax_error": sum(row["pmax"] for row in rows) - parent.pmax,
                "lmax_error": sum(row["lmax"] for row in rows) - parent.lmax,
                "emax_error": sum(row["emax"] for row in rows) - parent.emax,
                "nominal_mwh_error": sum(row["nominal_mwh"] for row in rows)
                - parent.hours * parent.pmax,
                "minimum_child_mw": min(row["pmax"] for row in rows),
            }
        )


for year in (2040, 2041):
    named_schedules = read_fixed_slice(year + 1)
    for scenario in SCENARIOS[2026]:
        parents = (
            fixed.loc[
                fixed.edition.eq(2026)
                & fixed.slice.eq(f"schedule-{year}")
                & fixed.scenario.eq(scenario)
                & fixed.date.le(pd.Timestamp(year, 7, 1))
            ]
            .sort_values("date")
            .groupby("id_ess", sort=False)
            .tail(1)
            .copy()
        )
        for geography_case in ("IASR", "Model membership"):
            named = {}
            for row in locations.loc[
                locations.edition.eq(2026) & ~locations.new_entrant
            ].itertuples(index=False):
                zone = row.source_rez
                if (
                    geography_case == "Model membership"
                    and row.name == "Bowmans Creek BESS"
                ):
                    zone = "N9a"
                if not zone or " | " in zone:
                    continue
                static = (
                    fixed_tables[2026]
                    .loc[fixed_tables[2026].id_ess.eq(row.id_ess)]
                    .iloc[0]
                )
                power = current_value(
                    named_schedules["pmax"],
                    row.id_ess,
                    scenario,
                    pd.Timestamp(year + 1, 7, 1),
                    static.pmax,
                )
                units = current_value(
                    named_schedules["n"],
                    row.id_ess,
                    scenario,
                    pd.Timestamp(year + 1, 7, 1),
                    static.n,
                )
                named[zone] = named.get(zone, 0.0) + power * units
            targets = core.loc[
                core.scenario_id.eq(scenario), ["REZ", f"{year}-{str(year + 1)[-2:]}"]
            ].copy()
            targets.columns = ["rez", "core_mw"]
            targets["named_mw"] = targets.rez.map(named).fillna(0.0)
            targets["remaining_rez_mw"] = targets.core_mw - targets.named_mw
            targets["bus"] = targets.rez.map(rez_bus)
            targets["scenario"], targets["year"], targets["geography_case"] = (
                scenario,
                year,
                geography_case,
            )
            named_remainders.extend(targets.to_dict("records"))
            for bus, bus_targets in targets.groupby("bus"):
                local = parents.loc[
                    parents.bus.eq(bus) & parents.pmax.gt(0)
                ].reset_index(drop=True)
                demands = bus_targets
                variables = [
                    (i, zone)
                    for i, parent in local.iterrows()
                    for zone in demands.rez
                    if "REZ:" + zone in parent.location_options.split(" | ")
                ]
                context = {
                    "scenario": scenario,
                    "year": year,
                    "geography_case": geography_case,
                    "bus": bus,
                }
                if not variables:
                    spatial_systems.append(
                        {
                            **context,
                            "status": "Bus-only allocation"
                            if demands.remaining_rez_mw.eq(0).all()
                            else "REZ target without eligible parent",
                            "rez_remaining_mw": demands.remaining_rez_mw.sum(),
                            "parent_mw": local.pmax.sum(),
                            "max_constraint_error_mw": None,
                        }
                    )
                    if demands.remaining_rez_mw.eq(0).all():
                        record_spatial_children(context, local, [], [])
                    continue
                equality = [
                    [float(zone == target.rez) for _, zone in variables]
                    for target in demands.itertuples(index=False)
                ]
                rhs = demands.remaining_rez_mw.to_numpy()
                upper = [
                    [float(parent_index == i) for parent_index, _ in variables]
                    for i in local.index
                ]
                capacities = local.pmax.to_numpy()
                bounds = [(0.0, float(local.iloc[i].pmax)) for i, _ in variables]
                for j, (i, _) in enumerate(variables):
                    labels = local.iloc[i].location_options.split(" | ")
                    if len(labels) == 1 and labels[0].startswith("REZ:"):
                        bounds[j] = (
                            float(local.iloc[i].pmax),
                            float(local.iloc[i].pmax),
                        )
                result = linprog(
                    [0.0] * len(variables),
                    A_ub=upper,
                    b_ub=capacities,
                    A_eq=equality,
                    b_eq=rhs,
                    bounds=bounds,
                    method="highs",
                )
                error = (
                    max(
                        abs(
                            sum(coef * value for coef, value in zip(row, result.x))
                            - value
                        )
                        for row, value in zip(equality, rhs)
                    )
                    if result.success
                    else None
                )
                spatial_systems.append(
                    {
                        **context,
                        "status": "Feasible" if result.success else "Spatial conflict",
                        "rez_remaining_mw": demands.remaining_rez_mw.sum(),
                        "parent_mw": local.pmax.sum(),
                        "max_constraint_error_mw": error,
                    }
                )
                if result.success:
                    unique = True
                    for j, (i, zone) in enumerate(variables):
                        objective = [float(k == j) for k in range(len(variables))]
                        lower = linprog(
                            objective,
                            A_ub=upper,
                            b_ub=capacities,
                            A_eq=equality,
                            b_eq=rhs,
                            bounds=bounds,
                            method="highs",
                        )
                        higher = linprog(
                            [-value for value in objective],
                            A_ub=upper,
                            b_ub=capacities,
                            A_eq=equality,
                            b_eq=rhs,
                            bounds=bounds,
                            method="highs",
                        )
                        assert lower.success and higher.success
                        unique = unique and lower.x[j] == higher.x[j]
                        parent = local.iloc[i]
                        spatial_ranges.append(
                            {
                                **context,
                                "asset": parent.asset,
                                "rez": zone,
                                "parent_pmax": parent.pmax,
                                "lower_mw": lower.x[j],
                                "upper_mw": higher.x[j],
                                "interval_width_mw": higher.x[j] - lower.x[j],
                            }
                        )
                    if unique:
                        record_spatial_children(context, local, variables, result.x)
systems, ranges, remaining = (
    pd.DataFrame(spatial_systems),
    pd.DataFrame(spatial_ranges),
    pd.DataFrame(named_remainders),
)
save("fixed_odp_spatial_systems", systems)
save("fixed_odp_rez_share_ranges", ranges)
save("fixed_odp_named_rez_remainders", remaining)
save("fixed_odp_spatial_children", pd.DataFrame(spatial_children))
save("fixed_odp_parent_conservation", pd.DataFrame(parent_checks))
display(
    systems.groupby(["geography_case", "status"])
    .size()
    .rename("bus_scenario_fy_cases")
    .to_frame()
)
display(ranges.head(15))
display(
    pd.DataFrame(parent_checks)[
        [
            "pmax_error",
            "lmax_error",
            "emax_error",
            "nominal_mwh_error",
            "minimum_child_mw",
        ]
    ].agg(["min", "max"])
)
display(
    remaining.loc[
        remaining.remaining_rez_mw.lt(0),
        [
            "year",
            "scenario",
            "geography_case",
            "rez",
            "core_mw",
            "named_mw",
            "remaining_rez_mw",
        ],
    ].head(12)
)

# %% [markdown]
# ## Preserve the adopted schedules while adding geography
#
# **Observed result.** All 35 materialised 2024 and 38 materialised 2026 New Entrant ESS rows already have buses.
# The six available schedule slices per edition retain those fixed IDs and schedules; five 2026 output identities also have a unique REZ in positive sampled states.
# The two-year spatial test produces 58 geographical share intervals with identical minima and maxima across the two named-geography cases.
# The 194 retained child rows reconcile to 136 fixed-parent checks: discharge MW and nominal MWh sum exactly; the largest charging-MW and operational-MWh regrouping differences are approximately 1.14e-13 MW and 4.55e-13 MWh.
# These are spatial calculations on fixed stock, not another ODP build reconstruction.
#
# **Simplest allocation rule.** After named and already REZ-specific contributions are removed, assign the remaining published REZ MW to its sole eligible solved parent; retain the balance on that parent's bus.
# The joint bounds test verifies whether that rule is unique without changing a parent's amount, date, duration, or energy coefficient.
# A bus remainder is not labelled a physical non-REZ site without source evidence.
#
# **Remaining geographical/source joins.** Raw IASR geography has seven spatial conflicts and two REZ targets without an eligible parent in this two-year sample; the model-membership case has five and six respectively.
# Bowmans Creek's model tag makes the Accelerated Transition CNSW equations feasible, but subtracting it from Slower Growth/Step Change N9a produces negative source remainders.
# A blanket reassignment therefore does not preserve all scenario-specific geographical accounting.
# SNW, TAS, and one CQ case also retain spatial conflicts, and the local materialised snapshot's generating revision is unrecorded.
# These results identify the source/bus/REZ joins to investigate against current production exports; they do not invalidate or reopen the adopted ODP quantities.
# Full-horizon geographical validation and production REZ splitting are not claimed by this two-year test.
#
# The immediate output is a location crosswalk keyed to existing ESS IDs and dates.
# A unique REZ can be attached as metadata without changing a capability value.
# A bus-only location remains on its existing bus.
# For a mixed parent, the next spatial equations are `sum_z pmax_child(z,t) = pmax_parent(t)` and the corresponding equations for `lmax`, nominal MWh, and operational `emax`.
# The original family/duration coefficients and dates remain fixed, so spatial allocation cannot create or remove stock.
# Core REZ storage MW supplies an additional geographical total; candidate gates supply allowed locations.
# Any resulting ambiguity concerns the geographical shares of a solved parent, not whether, when, or how much ESS is built.
#
# This snapshot covers the materialised schedule directories listed below. It makes no claim about unmaterialised years and does not substitute static maximum envelopes for dated stock.

# %%
checks = []
for path, expected in fingerprints.items():
    with path.open("rb") as stream:
        assert hashlib.file_digest(stream, "sha256").hexdigest() == expected, (
            f"Fixed input changed: {path.name}"
        )
assert not fixed.duplicated(["edition", "slice", "id_ess", "scenario", "date"]).any()
assert fixed[["pmax", "lmax", "emax", "capacity", "n"]].notna().all().all()
for edition, group in locations.loc[locations.new_entrant].groupby("edition"):
    checks.append(
        {
            "edition": edition,
            "solved_new_entrant_rows": len(group),
            "rows_with_existing_bus": int(group.bus.notna().sum()),
            "sampled_schedule_slices": fixed.loc[
                fixed.edition.eq(edition), "slice"
            ].nunique(),
            "input_amounts_or_dates_changed": 0,
        }
    )
save("fixed_odp_spatial_checks", pd.DataFrame(checks))
save(
    "fixed_odp_source_manifest",
    pd.DataFrame(
        [
            {"source": path.relative_to(DATA).as_posix(), "sha256": digest}
            for path, digest in fingerprints.items()
        ]
    ),
)
display(pd.DataFrame(checks))
