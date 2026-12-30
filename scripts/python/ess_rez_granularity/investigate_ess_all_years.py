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
# # Split the adopted ESS stock by location across the full horizon
#
# ODP already fixes build quantities, dates, families, durations, and energy conventions. Only the REZ/bus shares remain to be assigned.
# Coverage is all three scenarios over FY2024-25–2051-52 and FY2026-27–2049-50.
# `export_ess_fixed_odp.jl` supplies production-normalised trajectories through in-memory ID registries and writes investigation CSVs only.
# Published REZ totals constrain the location shares. Conflicting geographical controls are tested at their smallest achievable mismatch, with each parent's MW and MWh fixed.

# %%
import hashlib
import re
import subprocess
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from IPython.display import display
from lxml import etree
from scipy.optimize import linprog

ROOT = next(
    p
    for p in (Path.cwd(), *Path.cwd().parents)
    if (p / "Project.toml").is_file() and (p / "scripts/python").is_dir()
)
OUT = ROOT / "scripts/python/ess_rez_granularity/outputs"
PROD = OUT / "production"
INVENTORY = pd.read_csv(OUT / "source_storage_inventory.csv", keep_default_na=False)
MODEL = pd.read_csv(OUT / "source_model_comparison.csv", keep_default_na=False)
LABELS = {
    2024: {1: "Progressive Change", 2: "Step Change", 3: "Green Energy Exports"},
    2026: {1: "Slower Growth", 2: "Step Change", 3: "Accelerated Transition"},
}
NUMERICAL_SCALE = float(
    re.search(
        r"const _MW_MWH_TOLERANCE\s*=\s*([\deE.+-]+)",
        (ROOT / "src/utils/general/ParseISPutils-general.jl").read_text(),
    )[1]
)
hashes = {
    p.name: hashlib.sha256(p.read_bytes()).hexdigest() for p in PROD.glob("*.csv")
}


def read(name, edition):
    return pd.read_csv(
        PROD / f"production_{name}_{edition}.csv",
        keep_default_na=False,
        float_precision="round_trip",
    )


def save(name, frame):
    frame.to_csv(OUT / f"all_years_{name}.csv", index=False)


def published_location(edition, key, name="", model_override=False):
    source = INVENTORY.loc[INVENTORY.edition.eq(edition) & INVENTORY.asset.eq(key)]
    linked = MODEL.loc[MODEL.edition.eq(edition) & MODEL.model_object.eq(key)]
    if source.empty and not linked.empty:
        source = INVENTORY.loc[
            INVENTORY.edition.eq(edition) & INVENTORY.asset.isin(linked.asset)
        ]
    if source.empty and name:
        source = INVENTORY.loc[
            INVENTORY.edition.eq(edition) & INVENTORY.station.eq(name.strip())
        ]
    zones = set(source.rez) - {""}
    if len(zones) == 1:
        return "REZ:" + next(iter(zones))
    if model_override or source.empty:
        zones = set(linked.limit_rez) - {""}
        if len(zones) == 1 and " | " not in next(iter(zones)):
            return "REZ:" + next(iter(zones))
    return ""


parents, named, controls, coverage = [], [], [], []
for edition, scenarios in LABELS.items():
    stock, options, reconstruction, residuals = (
        read(name, edition)
        for name in ("stock", "options", "reconstruction", "residuals")
    )
    ess = read("ess", edition).set_index("asset_key")
    stock["date"] = pd.to_datetime(stock.date, format="ISO8601")
    years = sorted(residuals.financial_year.unique())
    options["available_from"] = pd.to_datetime(
        options.available_from.replace("", pd.NA)
    )
    for key, series in stock.groupby("asset_key", sort=False):
        specification = series.iloc[0]
        for scenario in scenarios:
            events = series.loc[series.scenario.eq(scenario)].sort_values("date")
            for fy in years:
                when = pd.Timestamp(int(fy[:4]), 7, 1)
                effective = events.loc[events.date.le(when)]
                values = effective.iloc[-1] if not effective.empty else None
                allowed = reconstruction.loc[
                    reconstruction.scenario.eq(scenario)
                    & reconstruction.financial_year.eq(fy)
                    & reconstruction.subregion.eq(specification.subregion)
                    & reconstruction.family.eq(specification.family)
                    & pd.to_numeric(reconstruction.duration_hours, errors="coerce").eq(
                        specification.duration_hours
                    )
                ]
                candidate_keys = set(
                    ";".join(allowed.candidate_asset_keys).split(";")
                ) - {""}
                gates = options.loc[
                    options.scenario.eq(scenario)
                    & options.candidate_asset_key.isin(candidate_keys)
                    & (options.available_from.isna() | options.available_from.le(when))
                ]
                if "financial_year" in gates:
                    gates = gates.loc[gates.financial_year.eq(fy) & gates.cap_mw.gt(0)]
                if not key.startswith("STORAGE_"):
                    gates = gates.loc[gates.candidate_asset_key.eq(key)]
                location_caps = {}
                for option in gates.itertuples(index=False):
                    location = (
                        published_location(
                            edition, option.candidate_asset_key, model_override=True
                        )
                        or "BUS:" + option.subregion
                    )
                    cap = float(option.cap_mw) if hasattr(option, "cap_mw") else np.inf
                    location_caps[location] = location_caps.get(location, 0.0) + cap
                q = float(values.pmax) if values is not None else 0.0
                if q > 0 and not location_caps:
                    raise ValueError(
                        f"No adopted location option for positive fixed stock: {edition}/{scenario}/{fy}/{key}"
                    )
                parents.append(
                    {
                        "edition": edition,
                        "scenario": scenario,
                        "financial_year": fy,
                        "asset": key,
                        "bus": specification.subregion,
                        "depth": specification.depth,
                        "family": specification.family,
                        "hours": specification.duration_hours,
                        "pmax": q,
                        "lmax": float(values.lmax) if values is not None else 0.0,
                        "emax": float(values.emax) if values is not None else 0.0,
                        "nominal_mwh": q * specification.duration_hours,
                        "source_event_date": values.date
                        if values is not None
                        else pd.NaT,
                        "locations": location_caps,
                    }
                )
    named_source = read("named_core", edition)
    for row in named_source.itertuples(index=False):
        name = ess.loc[row.asset_key, "name"] if row.asset_key in ess.index else ""
        named.append(
            {
                **row._asdict(),
                "edition": edition,
                "source_location": published_location(edition, row.asset_key, name),
                "model_location": published_location(
                    edition, row.asset_key, name, model_override=True
                ),
            }
        )
    raw = read("rez_core", edition)
    raw = raw.loc[raw.Technology.eq("Large-scale storage")]
    fy_columns = [col for col in raw if re.fullmatch(r"\d{4}-\d{2}", col)]
    if not raw.empty:
        long = raw.melt(
            id_vars=["scenario_id", "REZ"],
            value_vars=fy_columns,
            var_name="financial_year",
            value_name="target_mw",
        )
        long["edition"] = edition
        controls.extend(
            long.rename(columns={"scenario_id": "scenario", "REZ": "rez"}).to_dict(
                "records"
            )
        )
    coverage.append(
        {
            "edition": edition,
            "first_fy": years[0],
            "last_fy": years[-1],
            "financial_years": len(years),
            "scenarios": len(scenarios),
            "fixed_parent_rows": stock.asset_key.nunique(),
            "storage_rez_controls_published": not raw.empty,
        }
    )
fixed = pd.DataFrame(parents)
named = pd.DataFrame(named)
control = pd.DataFrame(controls)
save("coverage", pd.DataFrame(coverage))
display(pd.DataFrame(coverage))

# %% [markdown]
# ## Fixed-parent geographical bounds
#
# The 2024 REZ sheet publishes no storage technology rows. That is absent spatial evidence, not a zero storage target.
# For that edition, source candidate caps give analytical lower and upper bounds for each parent/location share.
# A unique location can be emitted directly; multiple locations retain an explicit unresolved bus remainder.
#
# For 2026, connected parent/REZ systems enforce the published REZ totals jointly.
# Exact systems are solved first. If they conflict, a second solve minimises the absolute REZ-control deviations while retaining all parent equalities and location bounds.
# Bounds are then measured over that minimum-deviation solution set; an arbitrary optimiser point is never presented as an identified geographical split.
# The production numerical scale is used only to classify narrow numerical intervals, never to discard or round fixed stock.


# %%
def connected_components(local, targets):
    adjacency = {}
    for index, parent in local.iterrows():
        p = ("parent", index)
        adjacency.setdefault(p, set())
        for location in parent.locations:
            if not location.startswith("REZ:"):
                continue
            z = ("rez", location[4:])
            adjacency.setdefault(z, set()).add(p)
            adjacency[p].add(z)
    for zone in targets:
        adjacency.setdefault(("rez", zone), set())
    while adjacency:
        root = next(iter(adjacency))
        stack, component = [root], set()
        while stack:
            node = stack.pop()
            if node in component:
                continue
            component.add(node)
            stack.extend(adjacency[node] - component)
        yield (
            sorted(node[1] for node in component if node[0] == "parent"),
            sorted(node[1] for node in component if node[0] == "rez"),
        )
        for node in component:
            del adjacency[node]


def solve_locations(local, zones, targets):
    variables = [
        (index, location)
        for index, parent in local.iterrows()
        for location in parent.locations
    ]
    n = len(variables)
    parent_matrix = [
        [float(index == parent_index) for index, _ in variables]
        for parent_index in local.index
    ]
    parent_rhs = local.pmax.to_list()
    controlled = [zone for zone in zones if zone in targets]
    rez_matrix = [
        [float(location == "REZ:" + zone) for _, location in variables]
        for zone in controlled
    ]
    rhs = parent_rhs + [targets[zone] for zone in controlled]
    matrix = parent_matrix + rez_matrix
    bounds = [
        (0.0, min(float(local.loc[index].pmax), local.loc[index].locations[location]))
        for index, location in variables
    ]
    if n == 0:
        mismatch = sum(abs(targets[zone]) for zone in controlled)
        return (
            [],
            [],
            [],
            mismatch,
            "unmatched control" if mismatch else "zero control",
            0.0,
        )
    result = linprog(np.zeros(n), A_eq=matrix, b_eq=rhs, bounds=bounds, method="highs")
    mode, mismatch = "exact controls", 0.0
    if not result.success:
        m = len(controlled)
        extended = np.zeros((len(matrix), n + 2 * m))
        extended[:, :n] = matrix
        for j in range(m):
            extended[len(parent_matrix) + j, n + j] = -1.0
            extended[len(parent_matrix) + j, n + m + j] = 1.0
        objective = np.r_[np.zeros(n), np.ones(2 * m)]
        bounds += [(0.0, None)] * (2 * m)
        result = linprog(
            objective, A_eq=extended, b_eq=rhs, bounds=bounds, method="highs"
        )
        if not result.success:
            raise ValueError(
                "Location bounds conflict with an adopted fixed parent: "
                + result.message
            )
        mismatch, mode = float(result.fun), "minimum control deviation"
        matrix = np.vstack([extended, objective])
        rhs = rhs + [mismatch]
    intervals = []
    for j in range(n):
        objective = np.zeros(len(bounds))
        objective[j] = 1.0
        low = linprog(objective, A_eq=matrix, b_eq=rhs, bounds=bounds, method="highs")
        high = linprog(-objective, A_eq=matrix, b_eq=rhs, bounds=bounds, method="highs")
        if not low.success or not high.success:
            raise ValueError("Could not bound the fixed-stock spatial solution")
        intervals.append((float(low.x[j]), float(high.x[j])))
    parent_error = np.max(
        np.abs(np.asarray(parent_matrix) @ result.x[:n] - parent_rhs), initial=0.0
    )
    return variables, intervals, result.x[:n], mismatch, mode, parent_error


systems, intervals, children, residuals = [], [], [], []
for (edition, scenario, fy), group in fixed.groupby(
    ["edition", "scenario", "financial_year"], sort=True
):
    local = group.loc[group.pmax.gt(0)].copy()
    named_group = named.loc[
        named.edition.eq(edition)
        & named.scenario.eq(scenario)
        & named.financial_year.eq(fy)
    ]
    for geography in ("source", "model"):
        context = {
            "edition": edition,
            "scenario": scenario,
            "financial_year": fy,
            "geography": geography,
        }
        selected = (
            control.loc[
                control.edition.eq(edition)
                & control.scenario.eq(scenario)
                & control.financial_year.eq(fy)
            ]
            if not control.empty
            else control
        )
        named_by_rez = (
            named_group.groupby(geography + "_location").power_mw.sum().to_dict()
        )
        targets = {
            row.rez: float(row.target_mw) - named_by_rez.get("REZ:" + row.rez, 0.0)
            for row in selected.itertuples(index=False)
        }
        assigned = {}
        if edition == 2024:
            for index, parent in local.iterrows():
                caps = parent.locations
                for location, cap in caps.items():
                    other = sum(value for key, value in caps.items() if key != location)
                    low, high = max(0.0, parent.pmax - other), min(parent.pmax, cap)
                    intervals.append(
                        {
                            **context,
                            "asset": parent.asset,
                            "bus": parent.bus,
                            "location": location,
                            "lower_mw": low,
                            "upper_mw": high,
                            "mode": "no published storage REZ control",
                        }
                    )
                    if high - low <= NUMERICAL_SCALE:
                        assigned[(index, location)] = low
            systems.append(
                {
                    **context,
                    "mode": "no published storage REZ control",
                    "minimum_rez_deviation_mw": None,
                    "fixed_parent_error_mw": 0.0,
                }
            )
        else:
            for indices, zones in connected_components(local, targets):
                part = local.loc[indices]
                variables, bounds, point, mismatch, mode, parent_error = (
                    solve_locations(part, zones, targets)
                )
                systems.append(
                    {
                        **context,
                        "component": " | ".join(zones),
                        "mode": mode,
                        "minimum_rez_deviation_mw": mismatch,
                        "fixed_parent_error_mw": parent_error,
                    }
                )
                for j, (index, location) in enumerate(variables):
                    low, high = bounds[j]
                    intervals.append(
                        {
                            **context,
                            "asset": local.loc[index].asset,
                            "bus": local.loc[index].bus,
                            "location": location,
                            "lower_mw": low,
                            "upper_mw": high,
                            "mode": mode,
                        }
                    )
                    if high - low <= NUMERICAL_SCALE:
                        assigned[(index, location)] = float(point[j])
                for zone in zones:
                    represented = sum(
                        point[j]
                        for j, (_, location) in enumerate(variables)
                        if location == "REZ:" + zone
                    )
                    residuals.append(
                        {
                            **context,
                            "rez": zone,
                            "remaining_control_mw": targets.get(zone, np.nan),
                            "represented_mw": represented,
                            "control_error_mw": represented - targets[zone]
                            if zone in targets
                            else np.nan,
                            "mode": mode,
                        }
                    )
        for index, parent in group.iterrows():
            resolved = [
                (location, value)
                for (i, location), value in assigned.items()
                if i == index
            ]
            remainder = parent.pmax - sum(value for _, value in resolved)
            adjustment = 0.0
            adjusted_location = ""
            if resolved and len(resolved) == len(parent.locations):
                largest = max(range(len(resolved)), key=lambda j: resolved[j][1])
                location, original = resolved[largest]
                balanced = parent.pmax - sum(
                    value for j, (_, value) in enumerate(resolved) if j != largest
                )
                adjustment = balanced - original
                if abs(adjustment) > NUMERICAL_SCALE:
                    raise ValueError(
                        "A resolved geographical partition does not conserve its fixed parent"
                    )
                resolved[largest] = (location, balanced)
                adjusted_location, remainder = location, 0.0
            resolved.append(("UNALLOCATED_BUS:" + parent.bus, remainder))
            for location, power in resolved:
                fraction = power / parent.pmax if parent.pmax else 0.0
                children.append(
                    {
                        **context,
                        "asset": parent.asset,
                        "bus": parent.bus,
                        "family": parent.family,
                        "hours": parent.hours,
                        "location": location,
                        "pmax": power,
                        "lmax": parent.lmax * fraction,
                        "emax": parent.emax * fraction,
                        "nominal_mwh": parent.nominal_mwh * fraction,
                        "source_event_date": parent.source_event_date,
                        "numerical_balance_mw": adjustment
                        if location == adjusted_location
                        else 0.0,
                    }
                )
    if int(fy[:4]) % 5 == 0:
        print(f"{edition} scenario {scenario}: spatial bounds through {fy}")
systems, intervals, children, residuals = (
    pd.DataFrame(rows) for rows in (systems, intervals, children, residuals)
)
child_keys = [
    "edition",
    "scenario",
    "financial_year",
    "asset",
    "bus",
    "geography",
    "location",
]
quantities = ["pmax", "lmax", "emax", "nominal_mwh", "numerical_balance_mw"]
location_universe = children[
    ["edition", "asset", "geography", "location"]
].drop_duplicates()
metadata = [
    "edition",
    "scenario",
    "financial_year",
    "asset",
    "bus",
    "family",
    "hours",
    "source_event_date",
]
scope = pd.concat(
    [fixed[metadata].assign(geography=geography) for geography in ("source", "model")],
    ignore_index=True,
)
complete = scope.merge(
    location_universe, on=["edition", "asset", "geography"], validate="many_to_many"
)
children = complete.merge(
    children[child_keys + quantities], on=child_keys, how="left", validate="one_to_one"
)
children[quantities] = children[quantities].fillna(0.0)
intervals["width_mw"] = intervals.upper_mw - intervals.lower_mw
save("systems", systems)
save("location_bounds", intervals)
save("children", children)
save("rez_control_residuals", residuals)
display(
    systems.groupby(["edition", "geography", "mode"])
    .size()
    .rename("systems")
    .to_frame()
)
display(
    intervals.groupby(["edition", "geography"]).width_mw.agg(
        cells="size",
        maximum="max",
        point_intervals=lambda values: int(values.le(NUMERICAL_SCALE).sum()),
    )
)

# %% [markdown]
# ## Check whether 2024 model lower bounds identify the remaining location
#
# The remaining 2024 ambiguity is the NNSW 8-hour split between N2 and the bus-level option.
# Explicit minimum-build records and XML defaults determine whether either location has a lower bound.
# The endpoint witnesses preserve the parent stock and energy coefficients. They test the published stock/location/candidate bounds, not the full PLEXOS dispatch optimisation.

# %%
bound_records = []
for scenario, label in LABELS[2024].items():
    path = (
        ROOT
        / "data/ISP24/pisp-downloads/2024 ISP Model"
        / f"2024 ISP {label}"
        / f"2024 ISP {label} Model.xml"
    )
    xml = etree.parse(str(path)).getroot()
    ns = {"x": xml.nsmap[None]}

    def xml_rows(tag, root=xml, namespace=ns):
        return [
            {etree.QName(c).localname: c.text for c in e}
            for e in root.findall("x:" + tag, namespace)
        ]

    objects = {row["object_id"]: row for row in xml_rows("t_object")}
    classes = {row["class_id"]: row["name"] for row in xml_rows("t_class")}
    properties, memberships, data = (
        xml_rows(tag) for tag in ("t_property", "t_membership", "t_data")
    )
    for candidate in ("N2 Battery - 8h", "NNSW Battery - 8h"):
        object_id = next(
            key
            for key, value in objects.items()
            if value["name"] == candidate and classes[value["class_id"]] == "Battery"
        )
        membership = next(
            row
            for row in memberships
            if row["child_object_id"] == object_id
            and classes[objects[row["parent_object_id"]]["class_id"]] == "System"
        )
        for name in ("Min Units Built", "Min Units Built in Year", "Max Units Built"):
            definition = [
                row
                for row in properties
                if row["collection_id"] == membership["collection_id"]
                and row["name"] == name
            ]
            if not definition:
                bound_records.append(
                    {
                        "scenario": scenario,
                        "candidate": candidate,
                        "property": name,
                        "default": None,
                        "explicit_values": "property not defined",
                    }
                )
                continue
            definition = definition[0]
            explicit = [
                row["value"]
                for row in data
                if row["membership_id"] == membership["membership_id"]
                and row["property_id"] == definition["property_id"]
            ]
            bound_records.append(
                {
                    "scenario": scenario,
                    "candidate": candidate,
                    "property": name,
                    "default": definition.get("default_value"),
                    "explicit_values": " | ".join(explicit),
                }
            )
bound_audit = pd.DataFrame(bound_records)
save("remaining_2024_model_bounds", bound_audit)
display(bound_audit)
witnesses = []
remaining = fixed.loc[
    fixed.edition.eq(2024) & fixed.asset.eq("STORAGE_BESS_8H_NNSW") & fixed.pmax.gt(0)
]
for row in remaining.itertuples(index=False):
    rows = intervals.loc[
        intervals.edition.eq(2024)
        & intervals.geography.eq("source")
        & intervals.scenario.eq(row.scenario)
        & intervals.financial_year.eq(row.financial_year)
        & intervals.asset.eq(row.asset)
    ]
    rez = rows.loc[rows.location.eq("REZ:N2")].iloc[0]
    assert rez.lower_mw == 0 and rez.upper_mw == row.pmax
    for location in ("BUS:NNSW", "REZ:N2"):
        witnesses.append(
            {
                "scenario": row.scenario,
                "financial_year": row.financial_year,
                "asset": row.asset,
                "location": location,
                "pmax": row.pmax,
                "lmax": row.lmax,
                "emax": row.emax,
                "nominal_mwh": row.nominal_mwh,
                "source_event_date": row.source_event_date,
            }
        )
save("remaining_2024_endpoint_witnesses", pd.DataFrame(witnesses))
display(
    remaining.groupby("scenario").agg(
        first_fy=("financial_year", "min"),
        last_fy=("financial_year", "max"),
        states=("asset", "size"),
        maximum_ambiguous_parent_mw=("pmax", "max"),
    )
)
figure, axes = plt.subplots(1, 3, figsize=(12, 3.6), sharey=True)
for scenario, axis in zip(LABELS[2024], axes):
    series = remaining.loc[remaining.scenario.eq(scenario)].sort_values(
        "financial_year"
    )
    years = series.financial_year.str[:4].astype(int)
    axis.fill_between(
        years, 0, series.pmax, alpha=0.25, color="tab:blue", label="Allowed N2 share"
    )
    axis.plot(years, series.pmax, color="black", label="Fixed parent stock")
    axis.set(title=LABELS[2024][scenario], xlabel="Financial-year start")
axes[0].set_ylabel("NNSW 8-hour BESS (MW)")
axes[-1].legend(loc="upper left")
figure.tight_layout()
figure.savefig(OUT / "all_years_remaining_2024_n2_bounds.png", dpi=150)
plt.show()

# %% [markdown]
# [2024 ISP Appendix A6, physical p. 78](https://aemo.com.au/-/media/files/major-publications/isp/2024/appendices/a6-cost-benefit-analysis.pdf#page=78) reports an additional 400 MW of New England utility storage in the Step Change network-project comparison.
# This counterfactual increment supplies neither an annual N2/NNSW 8-hour split nor a duration-specific stock table, leaving 75 scenario/FY shares unidentified.
# N2 remains a possible location; the endpoint witnesses are alternatives under the inspected bounds, not the optimiser's observed choices.

# %% [markdown]
# ## Verify every original parent and source date
#
# Identified shares and the unresolved remainder must sum to each fixed parent in every FY and scenario. The remainder stays on the original bus.
# Parent capability is zero before its first production event and follows the original step history thereafter.
# Every inactive child needs an explicit zero state; otherwise retired or relocated capacity can carry forward despite correct per-FY sums.
# For a fully identified partition, the largest child absorbs the floating-point summation remainder within the production numerical scale, recorded in `numerical_balance_mw`.
# This numerical balance discards no stock and selects no ambiguous location.

# %%
keys = ["edition", "scenario", "financial_year", "asset", "bus"]
totals = (
    children.groupby(keys + ["geography"])[["pmax", "lmax", "emax", "nominal_mwh"]]
    .sum()
    .reset_index()
)
check = totals.merge(
    fixed.drop(columns="locations"),
    on=keys,
    suffixes=("_children", "_parent"),
    validate="many_to_one",
)
for quantity in ("pmax", "lmax", "emax", "nominal_mwh"):
    check[quantity + "_error"] = (
        check[quantity + "_children"] - check[quantity + "_parent"]
    )
save("parent_conservation", check)
fixed_serial = fixed.copy()
fixed_serial["locations"] = fixed_serial.locations.map(
    lambda values: " | ".join(values)
)
save("fixed_parent_grid", fixed_serial)
pool_checks = []
for edition in LABELS:
    baseline = read("residuals", edition)
    totals = (
        fixed.loc[fixed.edition.eq(edition)]
        .groupby(["scenario", "financial_year", "bus", "depth"])[
            ["pmax", "nominal_mwh"]
        ]
        .sum()
        .reset_index()
        .rename(columns={"bus": "subregion"})
    )
    pool = baseline.merge(
        totals,
        on=["scenario", "financial_year", "subregion", "depth"],
        how="left",
        validate="one_to_one",
    )
    pool[["pmax", "nominal_mwh"]] = pool[["pmax", "nominal_mwh"]].fillna(0.0)
    pool["fixed_power_error"] = pool.pmax - pool.residual_power
    pool["fixed_nominal_energy_error"] = pool.nominal_mwh - pool.residual_energy
    pool["edition"] = edition
    pool_checks.append(pool)
save("fixed_core_pool_check", pd.concat(pool_checks, ignore_index=True))
rez_checks = []
for geography in ("source", "model"):
    allocated = children.loc[
        children.geography.eq(geography) & children.location.str.startswith("REZ:")
    ].copy()
    allocated["rez"] = allocated.location.str[4:]
    allocated = (
        allocated.groupby(["edition", "scenario", "financial_year", "rez"])
        .pmax.sum()
        .rename("child_mw")
    )
    named_location = named.copy()
    named_location["rez"] = named_location[geography + "_location"].str.removeprefix(
        "REZ:"
    )
    named_totals = (
        named_location.groupby(["edition", "scenario", "financial_year", "rez"])
        .power_mw.sum()
        .rename("named_mw")
    )
    table = control.join(
        allocated, on=["edition", "scenario", "financial_year", "rez"]
    ).join(named_totals, on=["edition", "scenario", "financial_year", "rez"])
    table[["child_mw", "named_mw"]] = table[["child_mw", "named_mw"]].fillna(0.0)
    table["control_error_mw"] = table.child_mw + table.named_mw - table.target_mw
    table["geography"] = geography
    rez_checks.append(table)
save("final_rez_control_check", pd.concat(rez_checks, ignore_index=True))
assert len(check) == 2 * len(fixed)
assert children.pmax.ge(0).all()
assert (
    check[[quantity + "_error" for quantity in ("pmax", "lmax", "emax", "nominal_mwh")]]
    .abs()
    .to_numpy()
    .max()
    <= NUMERICAL_SCALE
)
assert (
    pd.concat(pool_checks)[["fixed_power_error", "fixed_nominal_energy_error"]]
    .abs()
    .to_numpy()
    .max()
    <= NUMERICAL_SCALE
)
assert (
    pd.concat(rez_checks)
    .loc[lambda frame: frame.geography.eq("source"), "control_error_mw"]
    .abs()
    .max()
    <= NUMERICAL_SCALE
)
assert (
    not children.source_event_date.dropna()
    .isin(fixed.source_event_date.dropna())
    .eq(False)
    .any()
)
for name, digest in hashes.items():
    assert hashlib.sha256((PROD / name).read_bytes()).hexdigest() == digest, (
        f"Fixed production export changed: {name}"
    )
display(
    check.groupby(["edition", "geography"])[
        [q + "_error" for q in ("pmax", "lmax", "emax", "nominal_mwh")]
    ].agg(lambda values: values.abs().max())
)
display(
    children.loc[children.location.str.startswith("UNALLOCATED_BUS:")]
    .groupby(["edition", "geography"])
    .pmax.agg(maximum_unallocated_parent_mw="max", summed_fy_stock_mw="sum")
)

# %% [markdown]
# ## What the full-period result resolves
#
# All 2026 shares are identified at the production numerical scale; only the 2024 NNSW 8-hour N2/bus share remains open.
# The 2026 source-geography case identifies all 1,437 parent/location shares across 24 FYs and three scenarios, reproducing all 3,600 storage REZ controls to floating-point precision.
# Published REZ options receive REZ labels; regional and model-group options retain their known bus. No parent stock remains spatially unallocated.
# The model-membership override remains a sensitivity case because it conflicts with source controls.
#
# In 2024, only `STORAGE_BESS_8H_NNSW` retains an unidentified N2/bus split: 25 FYs per scenario, from FY2027-28 to FY2051-52.
# Both minimum-build properties default to zero without explicit lower-bound records; under these allocation equations, maximum limits allow any N2 share from zero to the whole fixed parent.
# Preserve the original NNSW parent and its bounds; its quantities and bus are known.
#
# The production event helper below tests seasonal and retirement transitions with the complete child zero histories, beyond the annual sum checks.

# %%
verification = subprocess.run(
    [
        "julia",
        "--project=.",
        "scripts/python/ess_rez_granularity/verify_ess_spatial_events.jl",
    ],
    cwd=ROOT,
    capture_output=True,
    text=True,
    check=True,
)
print(verification.stdout)
if verification.stderr:
    print(verification.stderr)
seasonal_checks = pd.concat(
    [
        pd.read_csv(OUT / f"all_years_seasonal_event_check_{edition}.csv")
        for edition in LABELS
    ],
    ignore_index=True,
)
assert seasonal_checks.difference_mw.abs().max() <= NUMERICAL_SCALE
display(
    seasonal_checks.groupby("edition").difference_mw.agg(
        event_states="size", maximum_absolute_error_mw=lambda values: values.abs().max()
    )
)

# %% [markdown]
# ## From the EDA to `src/`
#
# Start with a 2026-only spatial projection after the fixed stock is built.
#
# 1. Add the projection beside `_new_entrant_storage_trajectories_from_reconstruction` in `src/parsers/ParseISP-new-entrant-storage.jl`. Consume its result without changing the stock solver, parent bus, family, duration, MW, MWh, or dates. Allocate by unique-parent subtraction; retain LP bounds as the investigation oracle, not a runtime dependency.
# 2. Connect it in `src/parsers/ParseISP-2026core-static.jl`, before `build_isp2026_utility_storage_ess_rows`. Retain the unresolved NNSW parent in `src/parsers/ParseISP-2024core.jl`.
# 3. Define the REZ metadata and stable child-key contract in `src/datamodel/ParseISPdata-infrastructure.jl`, `src/parsers/ParseISP-output-storage.jl`, and `src/parsers/ParseISP-static-id-registry.jl`. Carry explicit child zero states and the parent's named technology into seasonal schedules.
# 4. Extend the existing storage and static-ID tests. Require the parent, Core, and seasonal conservation checks above to pass before enabling finer output rows.
#
# First action: open `src/parsers/ParseISP-2026core-static.jl` at the fixed-trajectory → ESS-row boundary.
