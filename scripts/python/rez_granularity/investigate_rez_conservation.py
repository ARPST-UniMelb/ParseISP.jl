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
# # Where do the remaining MW belong?
#
# The adopted ODP ledger fixes MW and dates. The question is how to add finer REZ/bus locations while preserving capacity totals and the summed availability profile.
# The production readers supply source corrections, dated station stock, REZ residuals, and bus reconciliation.
#
# Run `julia --project=. scripts/python/rez_granularity/export_rez_reconciliation.jl` first. It probes the existing scheduler with independent unit profiles and three bounded weather samples, without a dataset build. Missing CSV exports fail explicitly.

# %%
import re
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd
from IPython.display import Markdown, display

ROOT = next(
    path
    for path in (Path.cwd(), *Path.cwd().parents)
    if (path / "Project.toml").is_file() and (path / "scripts/python").is_dir()
)
OUTPUT = ROOT / "scripts/python/rez_granularity/outputs"


def read(name):
    return pd.read_csv(OUTPUT / f"{name}.csv", float_precision="round_trip")


def save(name, frame):
    frame.to_csv(OUTPUT / f"{name}.csv", index=False)


KEYS = ["edition", "scenario", "financial_year_start", "subregion", "technology"]
bus = pd.concat(
    [read(f"normalised_bus_ledger_{edition}") for edition in (2024, 2026)],
    ignore_index=True,
)
bus = bus.loc[bus.financial_year_start.ge(bus.edition)].copy()
rez = pd.concat(
    [read(f"normalised_rez_targets_{edition}") for edition in (2024, 2026)],
    ignore_index=True,
)
rez = rez.loc[rez.financial_year_start.ge(rez.edition)].copy()
assets = pd.concat(
    [read(f"existing_assets_{edition}") for edition in (2024, 2026)], ignore_index=True
)
stock = pd.concat(
    [read(f"existing_stock_{edition}") for edition in (2024, 2026)], ignore_index=True
)
assert not bus.duplicated(KEYS).any()
assert rez.loc[rez.source_target_mw.gt(0), "profile_available"].all()
plt.rcParams.update({"figure.figsize": (10, 4), "font.size": 11})
display(
    bus.groupby(["edition", "technology", "branch"]).agg(
        cells=("target_mw", "size"),
        minimum_remainder_mw=("remaining_mw", "min"),
        maximum_remainder_mw=("remaining_mw", "max"),
    )
)

# %% [markdown]
# ## How do existing stations expand, reduce capacity, or retire?
#
# The existing contribution is `P_existing(t,y) = Σ_i CF_i(t) × E_i(y)`, with yearly weights from `existing_capacity_by_fy[(scenario, asset, y)]`.
# `ParseISP-plexos-model.jl` sums effective-dated `Units × Max Capacity` over each station's units immediately before the closing 1 July of the labelled FY. The 2024 component includes existing and committed stations; 2026 uses the Existing status class.
#
# Supported increases or reductions change the weight of the same station trace; zero stock removes its contribution. Retirements on or before the opening 1 July are excluded.
# This annual stock representation does not reconstruct every within-year commissioning or retirement event.
#
# Expansion in REZ `z` uses `A_z(y) = max(R_z(y) − Σ_i∈z E_i(y), 0)`. Subtract the existing MW represented in `E_i(y)` once from the REZ target `R_z`.
# Aggregate growth without project-specific evidence remains REZ expansion or an explicit non-REZ contribution; it does not identify a station upgrade.
#
# Bus reconciliation then uses the eligible average profile for a positive remainder. Core below existing stock scales the existing profile by `Core_bus_MW / Σ_i E_i(y)`; otherwise, overallocated fallback-eligible REZ expansion is clipped while explicit targets remain whole.
# Preserve these adjustments in a station-level output. They are aggregate accounting, not observed station-specific derating or retirement.

# %%
stock_changes = stock.sort_values(
    ["edition", "scenario", "asset", "financial_year_start"]
).copy()
stock_changes["previous_mw"] = stock_changes.groupby(
    ["edition", "scenario", "asset"]
).installed_mw.shift()
stock_changes["change_mw"] = stock_changes.installed_mw - stock_changes.previous_mw
stock_changes = stock_changes.loc[
    stock_changes.financial_year_start.ge(stock_changes.edition)
    & stock_changes.change_mw.notna()
]
save("existing_stock_changes", stock_changes)
display(
    stock_changes.groupby("edition").agg(
        station_fy_comparisons=("change_mw", "size"),
        increases=("change_mw", lambda values: values.gt(0).sum()),
        decreases=("change_mw", lambda values: values.lt(0).sum()),
    )
)
stock_examples = pd.concat(
    [
        stock_changes.loc[stock_changes.change_mw.gt(0)].head(2),
        stock_changes.loc[
            stock_changes.change_mw.lt(0) & stock_changes.installed_mw.gt(0)
        ].head(2),
        stock_changes.loc[
            stock_changes.change_mw.lt(0) & stock_changes.installed_mw.eq(0)
        ].head(2),
    ]
)
display(
    stock_examples[
        [
            "edition",
            "scenario",
            "asset",
            "financial_year_start",
            "previous_mw",
            "installed_mw",
            "change_mw",
        ]
    ]
)

# %% [markdown]
# ## Source geography is more specific than a matching name
#
# AEMO's [2026 REZ appendix, page 38](https://www.aemo.com.au/-/media/files/major-publications/isp/2026/appendices/a3-renewable-energy-zones.pdf#page=38) confirms the N9a/CNSW and N9b/SNW split. Its [pages 66–67](https://www.aemo.com.au/-/media/files/major-publications/isp/2026/appendices/a3-renewable-energy-zones.pdf#page=66) also confirm the Q8 split, but the child-name ordering differs from the workbook inventory. The source IDs and bus memberships remain explicit; exchanging IDs to make the names agree would be unsupported.
#
# Guthries Gap is a different case. [Edify locates the project in Central Queensland](https://edifyenergy.com/project/smoky-creek-guthries-gap/). The released model connects it to SQ while placing it in Q6 constraints; the canonical Q6 bus is CQ. The current normaliser transfers its dated MW from SQ to CQ. Therefore preserving the current bus output and preserving every **raw** Core bus cell are different requirements. The tables below retain both values.

# %%
canonical = read("canonical_inventory_2026")
inventory_raw = read("inventory_coverage")
inventory_raw = inventory_raw.loc[
    inventory_raw.edition.eq(2026) & inventory_raw.rule.eq("source split geography")
]
source_comparison = inventory_raw.merge(
    canonical,
    left_on="asset",
    right_on="asset_key",
    suffixes=("_inventory", "_normalised"),
    validate="one_to_one",
)
display(
    source_comparison.loc[
        source_comparison.subregion_inventory.ne(
            source_comparison.subregion_normalised
        ),
        [
            "asset",
            "subregion_inventory",
            "subregion_normalised",
            "source_row_inventory",
            "source_row_normalised",
        ],
    ]
)
corrections = read("geography_corrections_2026")
members26 = read("model_memberships_2026")
display(corrections)
display(
    read("label_mismatches_2026")[
        ["asset_key", "rez_id", "source_location", "canonical_location", "source_row"]
    ].head(8)
)
display(
    members26.loc[
        members26.generator.isin(corrections.asset_key),
        ["scenario", "generator", "counterpart", "counterpart_class"],
    ]
)
raw = read("raw_bus_targets_2026")
normalised = read("normalised_bus_targets_2026")
join_keys = KEYS[1:]
target_comparison = raw.merge(
    normalised, on=join_keys, suffixes=("_raw", "_normalised"), validate="one_to_one"
)
target_comparison["difference_mw"] = (
    target_comparison.capacity_mw_normalised - target_comparison.capacity_mw_raw
)
changed = target_comparison.loc[target_comparison.difference_mw.ne(0)]
save("raw_core_vs_normalised_bus", target_comparison)
display(
    changed[
        join_keys + ["capacity_mw_raw", "capacity_mw_normalised", "difference_mw"]
    ].head(12)
)
display(
    target_comparison.groupby(["scenario", "financial_year_start", "technology"])
    .difference_mw.sum()
    .abs()
    .agg(["max"])
)
display(
    Markdown(
        f"The current correction changes **{len(changed)} bus/FY cells**, with a maximum absolute change of **{changed.difference_mw.abs().max():g} MW**. A literal raw-Core bus equality gate would reject this existing correction."
    )
)

# %% [markdown]
# ## 2026: distinguish named non-REZ projects from distributed solar
#
# The [2025 IASR, physical page 131](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=131) distinguishes mid-scale distributed candidates from forecast consumer resources. The production census derives distributed solar after subtracting REZ capacity and dated named non-REZ projects. A raw bus-minus-REZ gap therefore includes legitimate capacity outside REZs.
#
# Exact IASR ID or station-name joins separate future non-REZ projects from the existing stock already in the bus profile. A capacity match does not establish that substituting a project's own trace would preserve that profile.

# %%
model = read("model_capacity_2026")
names = set(model.generator)
matches = []
for row in canonical.loc[canonical.rez.isna()].itertuples():
    hit = names.intersection({row.asset_key, row.station})
    assert len(hit) == 1, (row.asset_key, hit)
    matches.append(
        {
            "asset": row.asset_key,
            "generator": next(iter(hit)),
            "subregion": row.subregion,
            "technology": row.technology,
            "status": row.status,
        }
    )
projects = model.merge(pd.DataFrame(matches), on="generator", validate="many_to_one")
project_totals = (
    projects.groupby(["scenario", "financial_year_start", "subregion", "technology"])
    .installed_capacity_mw.sum()
    .rename("named_non_rez_mw")
    .reset_index()
)
closure = bus.loc[bus.edition.eq(2026)].merge(
    project_totals, on=KEYS[1:], how="left", validate="one_to_one"
)
closure["named_non_rez_mw"] = closure.named_non_rez_mw.fillna(0)
closure["future_non_rez_mw"] = closure.named_non_rez_mw - closure.existing_non_rez_mw
closure["after_named_projects_mw"] = closure.remaining_mw - closure.future_non_rez_mw
save("named_non_rez_project_stock_2026", projects)
save("named_project_closure_2026", closure)
display(
    closure.groupby("technology").agg(
        cells=("target_mw", "size"),
        minimum_after_named_mw=("after_named_projects_mw", "min"),
        maximum_after_named_mw=("after_named_projects_mw", "max"),
    )
)
census = read("distributed_solar_census_2026")
census["after_distributed_and_projects_mw"] = (
    census.total_capacity_mw
    - census.rez_capacity_mw
    - census.project_capacity_mw
    - census.derived_capacity_mw
)
save("distributed_solar_closure_2026", census)
display(census.after_distributed_and_projects_mw.agg(["min", "max"]))
display(
    closure.loc[
        closure.after_named_projects_mw.abs().nlargest(8).index,
        KEYS + ["remaining_mw", "future_non_rez_mw", "after_named_projects_mw"],
    ]
)

# %% [markdown]
# **Bus-level wind attribution.** SEV's fixed Accelerated Transition component is consistent with V0 medium-quality non-REZ wind; the high-quality option has zero build limit.
# The inference concerns resource attribution and profile choice, with MW and dates fixed. V0 is not a physical REZ, and a trace substitution needs a separate bus-profile comparison.

# %%
limits = read("non_rez_candidate_limits_2026")
wind_inference = closure.loc[
    closure.subregion.eq("SEV") & closure.technology.eq("wind")
].merge(
    limits.loc[
        limits.generator.eq("V0_WM_VIC"),
        ["scenario", "financial_year_start", "max_units_built_mw"],
    ],
    on=["scenario", "financial_year_start"],
    validate="one_to_one",
)
wind_inference["within_candidate_limit"] = wind_inference.after_named_projects_mw.le(
    wind_inference.max_units_built_mw
)
assert wind_inference.within_candidate_limit.all()
save("v0_wind_inference_2026", wind_inference)
display(
    wind_inference.loc[
        wind_inference.after_named_projects_mw.gt(0),
        [
            "scenario",
            "financial_year_start",
            "after_named_projects_mw",
            "max_units_built_mw",
        ],
    ].head(6)
)
display(
    limits.groupby(["generator", "scenario"])
    .max_units_built_mw.max()
    .unstack("scenario")
)
display(
    members26.loc[
        members26.generator.str.match(r"^(N0|V0)_")
        & members26.counterpart_class.eq("Node"),
        ["scenario", "generator", "counterpart"],
    ].drop_duplicates()
)
closure.groupby("technology")[["remaining_mw", "after_named_projects_mw"]].max().rename(
    columns={
        "remaining_mw": "Before named projects",
        "after_named_projects_mw": "After named projects",
    }
).plot.bar(
    rot=0,
    xlabel="Technology",
    ylabel="Largest positive remainder (MW)",
    title="2026: named non-REZ projects explain most of the bus remainder",
)
plt.tight_layout()
plt.show()

# %% [markdown]
# ## 2024: which non-REZ labels conflict with model membership?
#
# A model's REZ constraint membership can identify an accounting destination even when the inventory says non-REZ. The candidate rule below requires a unique REZ constraint across all three scenarios and a bus consistent with the canonical REZ. It reports candidates and provenance; it does not change production membership.
#
# Four SNSW solar stations contribute the N5 capacity missing from the inventory join. Their presence in `REZLimit_N5` independently supports the numerical match. Moving them into N5 would change the residual terms used by the current processor, so a capacity match alone does not authorise that change.

# %%
members24 = read("model_memberships_2024")
boundaries = read("model_stock_boundaries_2024")
unit_assets = boundaries[["scenario", "unit", "asset"]].drop_duplicates()
constraint_links = members24.loc[
    members24.counterpart.str.startswith("REZLimit_")
].merge(
    unit_assets,
    left_on=["scenario", "generator"],
    right_on=["scenario", "unit"],
    validate="many_to_one",
)
constraint_links["candidate_rez"] = constraint_links.counterpart.str.extract(
    r"^REZLimit_([^_]+)_"
)
non_rez24 = assets.loc[assets.edition.eq(2024) & assets.rez.isna()]
constraint_links = constraint_links.merge(
    non_rez24[["asset", "subregion", "technology"]], on="asset", validate="many_to_one"
)
geography24 = (
    rez.loc[rez.edition.eq(2024), ["rez", "subregion"]]
    .drop_duplicates()
    .rename(columns={"rez": "candidate_rez", "subregion": "candidate_bus"})
)
constraint_links = constraint_links.merge(
    geography24, on="candidate_rez", how="left", validate="many_to_one"
)
candidate_summary = (
    constraint_links.groupby(["asset", "subregion", "technology"])
    .agg(
        candidate_count=("candidate_rez", "nunique"),
        scenarios=("scenario", "nunique"),
        candidate_rez=("candidate_rez", "first"),
        candidate_bus=("candidate_bus", "first"),
    )
    .reset_index()
)
candidate_summary["consistent_bus"] = candidate_summary.subregion.eq(
    candidate_summary.candidate_bus
)
save("constraint_membership_candidates_2024", candidate_summary)
save("constraint_membership_evidence_2024", constraint_links)
display(candidate_summary)
selected = candidate_summary.loc[
    candidate_summary.candidate_count.eq(1)
    & candidate_summary.scenarios.eq(3)
    & candidate_summary.consistent_bus
]
coverage_gain = (
    non_rez24.merge(
        selected[["asset", "candidate_rez"]],
        on="asset",
        how="inner",
        validate="one_to_one",
    )
    .groupby("technology")
    .size()
)
coverage_2024 = (
    assets.loc[assets.edition.eq(2024)]
    .assign(
        has_rez=lambda frame: frame.rez.isin(set(rez.loc[rez.edition.eq(2024), "rez"]))
    )
    .groupby("technology")
    .agg(assets=("asset", "size"), existing_rez_identities=("has_rez", "sum"))
)
coverage_2024["constraint_supported_additions"] = coverage_gain.reindex(
    coverage_2024.index, fill_value=0
)
display(coverage_2024)
embedded_stock = stock.loc[
    stock.edition.eq(2024) & stock.scenario.eq(1) & stock.financial_year_start.eq(2024)
].merge(selected, on="asset", validate="one_to_one")
display(embedded_stock[["asset", "candidate_rez", "installed_mw"]])
display(embedded_stock.groupby("candidate_rez").installed_mw.sum())
display(
    rez.loc[
        rez.edition.eq(2024)
        & rez.scenario.eq(1)
        & rez.financial_year_start.eq(2024)
        & rez.subregion.eq("SNSW")
        & rez.technology.eq("solar"),
        ["rez", "source_target_mw", "assigned_existing_mw", "signed_residual_mw"],
    ]
)

# %% [markdown]
# The first 2024 FY compares closing-year model stock with Core's 1 July label. The opening and closing PLEXOS values below expose that timing difference.
# It does not support shifting every year to the opening boundary; later-year joins and the 2026 contract need their own evidence.
#
# Tailem Bend stage 2 is on CSA in the inventory and model, while the raw REZ/subregion balance has opposite 87 MW differences in CSA and SESA. Its group constraint spans the areas without identifying one physical REZ. Retain the mismatch; do not apply a global bus correction.

# %%
display(
    bus.loc[
        bus.branch.eq("scale existing"),
        KEYS + ["target_mw", "existing_mw", "remaining_mw"],
    ]
)
display(
    boundaries.loc[
        boundaries.scenario.eq(1) & boundaries.opening_mw.ne(boundaries.closing_mw),
        ["asset", "unit", "opening_mw", "closing_mw"],
    ]
)
display(
    bus.loc[bus.edition.eq(2024)]
    .groupby(["technology", "subregion"])
    .remaining_mw.agg(["min", "max"])
)

# %% [markdown]
# ## Can a decomposition reproduce the current scheduler?
#
# The candidate keeps existing plant contributions, positive REZ expansion, and unresolved bus contributions separate. It applies the current existing-stock scaling and REZ clipping factors. Distributed-solar profile identities remain non-REZ. The bus remainder keeps the current average-profile weights; a profile used to shape that remainder is not evidence of its physical location.
#
# The reference is the unmodified Julia scheduler. Independent unit profiles isolate every input profile's coefficient across all modelled financial years and all scenarios. Weather checks use the published reference-2017 profiles on 1 July of the first modelled year in each edition and a 2024 ISP growth sample in FY2035-36. These checks test this analytical decomposition, not a shipped per-REZ output schema or all weather years. Equality below means exact floating-point equality; numerical differences are reported without rounding them into a pass.

# %%
existing = stock.merge(assets, on=["edition", "asset"], validate="many_to_one")
existing = existing.loc[existing.financial_year_start.ge(existing.edition)].copy()
retirements = read("retirements_2024").rename(
    columns={"scenario_id": "scenario", "IASR ID": "asset", "date": "retirement_date"}
)
existing = existing.merge(
    retirements[["scenario", "asset", "retirement_date"]],
    on=["scenario", "asset"],
    how="left",
    validate="many_to_one",
)
existing = existing.loc[
    existing.edition.eq(2026)
    | existing.retirement_date.isna()
    | pd.to_datetime(existing.retirement_date).gt(
        pd.to_datetime(existing.financial_year_start.astype(str) + "-07-01")
    )
]
asset_groups = dict(tuple(existing.groupby(KEYS)))
rez_groups = dict(tuple(rez.groupby(KEYS)))
parts = []
for row in bus.itertuples():
    key = tuple(getattr(row, name) for name in KEYS)
    common = dict(zip(KEYS, key))
    scale = row.target_mw / row.existing_mw if row.branch == "scale existing" else 1.0
    if key in asset_groups:
        for asset in asset_groups[key].itertuples():
            parts.append(
                {
                    **common,
                    "trace_key": asset.trace_key,
                    "location": asset.rez if pd.notna(asset.rez) else "non-REZ",
                    "kind": "existing",
                    "coefficient_mw": asset.installed_mw * scale,
                }
            )
    if row.branch == "scale existing":
        continue
    targets = rez_groups.get(key, rez.iloc[:0])
    clippable = row.positive_rez_residual_mw - row.explicit_residual_mw
    clip = (
        max(clippable + row.remaining_mw, 0) / clippable
        if row.branch == "clip REZ residuals" and clippable > 0
        else 1.0
    )
    for target in targets.itertuples():
        weight = target.used_residual_mw * (
            clip
            if row.branch == "clip REZ residuals" and target.fallback_average
            else 1.0
        )
        distributed = target.rez.startswith("Distributed_Resources_")
        location = "non-REZ" if distributed else re.sub(r"_WF[LX]$", "", target.rez)
        parts.append(
            {
                **common,
                "trace_key": target.rez,
                "location": location,
                "kind": "distributed solar" if distributed else "REZ expansion",
                "coefficient_mw": weight,
            }
        )
    fallback = targets.loc[targets.profile_available & targets.fallback_average]
    if row.remaining_mw > 0:
        assert len(fallback) == row.fallback_profiles and len(fallback) > 0, key
        for target in fallback.itertuples():
            parts.append(
                {
                    **common,
                    "trace_key": target.rez,
                    "location": "unallocated bus",
                    "kind": "bus reconciliation",
                    "coefficient_mw": row.remaining_mw / len(fallback),
                }
            )
parts = pd.DataFrame(parts)
parts = parts.loc[parts.coefficient_mw.ne(0)].copy()
assert parts.coefficient_mw.ge(0).all()
save("candidate_profile_components", parts)
coefficient_keys = [*KEYS, "trace_key"]
coefficients = parts.groupby(coefficient_keys).coefficient_mw.sum().reset_index()
probes = pd.concat(
    [read(f"profile_probe_{edition}") for edition in (2024, 2026)], ignore_index=True
)
comparison = probes.merge(
    coefficients, on=coefficient_keys, how="outer", validate="one_to_one"
)
comparison[["production_coefficient_mw", "coefficient_mw"]] = comparison[
    ["production_coefficient_mw", "coefficient_mw"]
].fillna(0)
comparison["difference_mw"] = (
    comparison.coefficient_mw - comparison.production_coefficient_mw
)
save("profile_coefficient_comparison", comparison)
capacity_check = bus.merge(
    parts.groupby(KEYS).coefficient_mw.sum().reset_index(),
    on=KEYS,
    how="left",
    validate="one_to_one",
).fillna({"coefficient_mw": 0})
capacity_check["difference_mw"] = (
    capacity_check.coefficient_mw - capacity_check.target_mw
)
save("candidate_capacity_comparison", capacity_check)
display(
    comparison.groupby(["edition", "technology"]).difference_mw.agg(
        cells="size",
        nonidentical=lambda values: values.ne(0).sum(),
        maximum_absolute_error_mw=lambda values: values.abs().max(),
    )
)
display(
    capacity_check.groupby(["edition", "technology"]).difference_mw.agg(
        maximum_absolute_error_mw=lambda values: values.abs().max()
    )
)

# %%
weather_checks = []
for edition, fy in [(2024, 2024), (2026, 2026), (2024, 2035)]:
    label = str(edition) if fy == edition else f"{edition}_fy{fy}"
    profiles = read(f"weather_profiles_{label}")
    values = profiles.melt(
        id_vars=["trace_key", "technology", "date"],
        var_name="interval",
        value_name="fraction",
    )
    values["date"] = pd.to_datetime(values.date) + pd.to_timedelta(
        (values.interval.str.removeprefix("interval_").astype(int) - 1) * 30, unit="min"
    )
    components = parts.loc[
        parts.edition.eq(edition) & parts.financial_year_start.eq(fy)
    ]
    shaped = components.merge(
        values, on=["trace_key", "technology"], validate="many_to_many"
    )
    shaped["value"] = shaped.coefficient_mw * shaped.fraction
    scheduled_keys = ["edition", "scenario", "subregion", "technology", "date"]
    candidate = (
        shaped.groupby(scheduled_keys).value.sum().rename("candidate_mw").reset_index()
    )
    baseline = read(f"weather_baseline_{label}").rename(
        columns={"value": "baseline_mw"}
    )
    baseline["date"] = pd.to_datetime(baseline.date)
    check = baseline.merge(
        candidate, on=scheduled_keys, how="outer", validate="one_to_one", indicator=True
    )
    assert not check._merge.eq("right_only").any()
    assert check.loc[check._merge.eq("left_only"), "baseline_mw"].eq(0).all()
    check["candidate_mw"] = check.candidate_mw.fillna(0)
    check["difference_mw"] = check.candidate_mw - check.baseline_mw
    check["financial_year_start"] = fy
    weather_checks.append(check)
weather = pd.concat(weather_checks, ignore_index=True)
save("weather_profile_comparison", weather)
weather_summary = weather.groupby(
    ["edition", "financial_year_start", "technology"]
).difference_mw.agg(
    intervals="size",
    nonidentical=lambda values: values.ne(0).sum(),
    maximum_absolute_error_mw=lambda values: values.abs().max(),
)
display(weather_summary)
weather_summary.maximum_absolute_error_mw.unstack("technology").plot.bar(
    rot=0,
    xlabel="Edition and financial-year start",
    ylabel="Maximum absolute difference (MW)",
    title="Reference-2017 samples: floating-point regrouping differences",
)
plt.tight_layout()
plt.show()

# %% [markdown]
# ## Would adopting the constraint memberships preserve the bus profile?
#
# The Julia trial changes only the seven candidate memberships in a copied input table and runs the unmodified scheduler. The first-year case can conceal an effect because the existing-stock scaling or zero net expansion already removes the REZ residual. The FY2035-36 sample therefore checks a period with expansion. A changed bus profile is an observable effect of the membership proposal, even if its MW accounting is better supported.

# %%
proposals = read("membership_trial_proposals_2024")
assert set(proposals.asset) == set(selected.asset)
trials = []
for fy in (2024, 2035):
    label = "2024" if fy == 2024 else f"2024_fy{fy}"
    baseline = read(f"weather_baseline_{label}")
    trial = read(f"membership_trial_weather_{label}")
    check = baseline.merge(
        trial,
        on=["scenario", "subregion", "technology", "date"],
        suffixes=("_baseline", "_trial"),
        validate="one_to_one",
    )
    assert len(check) == len(baseline) == len(trial)
    check["difference_mw"] = check.value_trial - check.value_baseline
    check["financial_year_start"] = fy
    trials.append(check)
trials = pd.concat(trials, ignore_index=True)
save("membership_trial_comparison_2024", trials)
display(
    trials.groupby("financial_year_start").difference_mw.agg(
        nonidentical=lambda values: values.ne(0).sum(),
        maximum_absolute_error_mw=lambda values: values.abs().max(),
    )
)
display(
    trials.groupby(["financial_year_start", "subregion", "technology"])
    .difference_mw.agg(
        nonidentical=lambda values: values.ne(0).sum(),
        maximum_absolute_error_mw=lambda values: values.abs().max(),
    )
    .query("nonidentical > 0")
)
display(
    Markdown(
        f"Adopting the seven proposed memberships changes the sampled bus profile by up to **{trials.difference_mw.abs().max():.9g} MW**. This proposal is retained as an investigation result; it is not applied to production."
    )
)

# %% [markdown]
# ## Which output identities follow from this evidence?
#
# Current subregion aggregates combine existing and new utility VRE with `investment=false` and already include ODP growth. The proposed spatial identities below preserve named stations and source-allocated REZ expansion; this aggregate path does not emit separate optimisation-ready VRE New Entrant rows.
#
# | Component | Proposed representation |
# |---|---|
# | Named existing utility solar or wind | Station identity, with dated capacity and its own trace binding; REZ membership remains an attribute where supported |
# | REZ-allocated utility-PV expansion | `LSPV_<rez>` |
# | REZ-allocated wind expansion | `WIND_<rez>`, preserving the supported mix of source profiles |
# | Named utility PV or wind outside a REZ | Named identity or an explicit non-REZ component on its source bus |
# | Generic distributed/mid-scale solar | Explicit subregion component with its distributed-resource profile |
# | Rooftop and other small-scale solar | `RTPV_<subregion>` |
# | Unresolved bus reconciliation | Explicit contribution with its source basis and profile weights; no invented physical REZ |
#
# Aldoga is non-REZ utility solar using `Distributed_Resources_GG`; that trace name does not make it rooftop PV. Core's rooftop labels are `Rooftop and other small-scale solar` in 2026 and `Distributed PV` in 2024.
# Non-REZ output names remain open. Validate row IDs, schedule foreign keys, and capacity/profile sums before enabling the split.

# %% [markdown]
# ## What is resolved, and what remains a modelling decision?
#
# Published split geography, named non-REZ project stock, and distributed solar explain most of the apparent coverage loss. Constraint membership identifies additional 2024 accounting candidates. Neither explicit non-REZ capacity nor a bus balancing contribution should be forced into a physical REZ to increase a coverage percentage.
#
# Keep the adopted source-normalised bus targets and profile accounting to preserve ODP quantities and summed traces. Accepted regrouping noise defines no new global tolerance; exact-equality counts remain diagnostic.
# Raw-Core differences and membership rewrites remain comparisons, not adopted changes. Shipped-schema and weather-file checks remain separate validation.
#
# The CQ solar and CSA/SESA questions concern finer geography, with MW and dates fixed. Their CSVs identify each scenario, year, and bus; candidate limits alone do not select a site. Production source correction and baseline recapture remain outside this EDA.

# %%
display(
    Markdown(
        f"The unmodified scheduler was probed across **{len(bus)} bus/FY/technology cells**. The bounded weather comparison contains **{len(weather)} bus/technology/scenario half-hour values** and has a largest absolute difference of **{weather.difference_mw.abs().max():.16g} MW**. Strict floating-point equality holds for **{weather.difference_mw.eq(0).sum()}** values; the measured regrouping differences are accepted as numerical noise for this investigation. These are analytical and sample checks; full-horizon production output comparison remains untested."
    )
)

# %% [markdown]
# ## Every year and scenario: separate physical membership from fixed profile accounting
#
# The seven 2024 proposals can enrich physical-location metadata while retaining every adopted accounting membership and trace coefficient.
# Replacing scheduler membership instead redistributes the same fixed bus capacity across weather profiles. The all-year unit-profile comparison measures that effect without choosing a weather trace.
#
# Within each fixed capacity/scenario/FY branch, the operator is linear in profile values. Preserved coefficients therefore preserve the summed bus profile for any weather values under unchanged bindings.
# This checks the all-year operator, not every weather-file/reference-year dataset.

# %%
profile_keys = [*KEYS, "trace_key"]
membership_probe = read("membership_profile_probe_2024")
membership_operator = probes.loc[probes.edition.eq(2024)].merge(
    membership_probe,
    on=profile_keys,
    how="outer",
    suffixes=("_baseline", "_membership"),
    validate="one_to_one",
)
for column in (
    "production_coefficient_mw_baseline",
    "production_coefficient_mw_membership",
):
    membership_operator[column] = membership_operator[column].fillna(0.0)
membership_operator["difference_mw"] = (
    membership_operator.production_coefficient_mw_membership
    - membership_operator.production_coefficient_mw_baseline
)
save("all_year_membership_operator_2024", membership_operator)
membership_summary = (
    membership_operator.groupby(KEYS)
    .difference_mw.agg(
        changed_profile_coefficients=lambda values: int(values.ne(0).sum()),
        maximum_profile_coefficient_change_mw=lambda values: values.abs().max(),
        installed_capacity_sum_change_mw="sum",
    )
    .reset_index()
)
save("all_year_membership_summary_2024", membership_summary)
display(
    membership_summary.groupby(["scenario", "technology"]).agg(
        changed_bus_fy_cells=(
            "changed_profile_coefficients",
            lambda values: int(values.gt(0).sum()),
        ),
        maximum_profile_coefficient_change_mw=(
            "maximum_profile_coefficient_change_mw",
            "max",
        ),
        maximum_capacity_sum_change_mw=(
            "installed_capacity_sum_change_mw",
            lambda values: values.abs().max(),
        ),
    )
)
figure, axes = plt.subplots(1, 2, figsize=(12, 3.8), sharey=True)
labels = {1: "Progressive Change", 2: "Step Change", 3: "Green Energy Exports"}
for technology, axis in zip(("solar", "wind"), axes):
    for scenario, label in labels.items():
        series = (
            membership_summary.loc[
                membership_summary.technology.eq(technology)
                & membership_summary.scenario.eq(scenario)
            ]
            .groupby("financial_year_start")
            .maximum_profile_coefficient_change_mw.max()
        )
        axis.plot(series.index, series.values, label=label)
    axis.set(title=technology.title(), xlabel="Financial-year start")
axes[0].set_ylabel("Maximum profile coefficient change (MW)")
axes[-1].legend(loc="upper left")
figure.tight_layout()
figure.savefig(OUTPUT / "all_year_membership_profile_effect.png", dpi=150)
plt.show()

asset_by_profile = assets.set_index(["edition", "trace_key"]).asset.to_dict()
proposal_by_asset = candidate_summary.set_index("asset").candidate_rez.to_dict()
spatial = parts.copy()
spatial["asset"] = [
    asset_by_profile[(row.edition, row.trace_key)] if row.kind == "existing" else ""
    for row in spatial.itertuples(index=False)
]
spatial["accounting_location"] = spatial.location
spatial["physical_location"] = [
    proposal_by_asset.get(row.asset, row.location)
    if row.edition == 2024 and row.kind == "existing"
    else row.location
    for row in spatial.itertuples(index=False)
]
spatial["membership_enriched"] = spatial.physical_location.ne(
    spatial.accounting_location
)
save("all_year_spatial_components", spatial)
operator_after_tags = spatial.groupby(profile_keys).coefficient_mw.sum().reset_index()
tag_check = coefficients.merge(
    operator_after_tags,
    on=profile_keys,
    suffixes=("_before", "_after"),
    validate="one_to_one",
)
assert tag_check.coefficient_mw_before.equals(tag_check.coefficient_mw_after)
save("all_year_spatial_operator_check", tag_check)
coverage = (
    bus.groupby(["edition", "scenario"])
    .agg(
        first_fy=("financial_year_start", "min"),
        last_fy=("financial_year_start", "max"),
        financial_years=("financial_year_start", "nunique"),
        bus_technology_fy_cells=("target_mw", "size"),
    )
    .reset_index()
)
save("all_year_coverage", coverage)
display(coverage)
display(
    spatial.loc[spatial.membership_enriched]
    .groupby(["asset", "physical_location"])
    .agg(
        states=("coefficient_mw", "size"),
        first_fy=("financial_year_start", "min"),
        last_fy=("financial_year_start", "max"),
        maximum_fixed_profile_weight_mw=("coefficient_mw", "max"),
    )
)

# %% [markdown]
# Physical tags preserve the operator; replacing accounting membership changes 234 bus/FY/technology cells by up to about 398.659 MW per profile coefficient.
# The tags enrich seven stations in 507 nonzero annual contributions without changing plant size, commissioning date, retirement date, or weather binding.
# The accounting rewrite preserves installed-capacity sums up to floating-point noise but changes profile shape, so it is not adopted.
# An unidentified physical REZ remains a bus component; the trace shaping it is not a siting observation.

# %% [markdown]
# ## Retain the remaining bus components with their actual evidence
#
# Bus remainders have solved amounts but may lack a supported finer location. Retain every positive value; trace provenance does not assign a physical REZ.
# The 2026 named-project census explains most bus terms with source-labelled non-REZ projects. Its signed remainder stays beside the fixed component.
#
# CQ's generic SAT options Q4/Q5/Q6/Q9 connect to CQ, yet its published solar bus total exceeds their summed REZ targets in some 2024 FYs.
# No unique finer assignment preserves all targets, so the component retains CQ and its average-profile coefficients.
#
# Both Tailem Bend stations have non-REZ IASR labels and CSA connections in all three models. `Group_S1-TBMO` is not a single-REZ membership.
# Keep their named identities and CSA bus; the CSA/SESA ledger discrepancy does not justify a transfer.

# %%
bus_components = (
    spatial.loc[spatial.kind.eq("bus reconciliation")]
    .groupby(KEYS)
    .coefficient_mw.sum()
    .rename("fixed_bus_component_mw")
    .reset_index()
)
bus_components = bus_components.merge(
    bus[KEYS + ["remaining_mw", "branch"]], on=KEYS, validate="one_to_one"
)
bus_components["sum_error_mw"] = (
    bus_components.fixed_bus_component_mw - bus_components.remaining_mw
)
bus_components = bus_components.merge(
    closure[KEYS + ["future_non_rez_mw", "after_named_projects_mw"]],
    on=KEYS,
    how="left",
    validate="one_to_one",
)
save("all_year_fixed_bus_components", bus_components)
display(
    bus_components.groupby(["edition", "technology"]).agg(
        states=("fixed_bus_component_mw", "size"),
        maximum_bus_component_mw=("fixed_bus_component_mw", "max"),
        maximum_sum_error_mw=("sum_error_mw", lambda values: values.abs().max()),
    )
)
cq_options = members24.loc[
    members24.counterpart_class.eq("Node")
    & members24.counterpart.eq("CQ")
    & members24.generator.str.contains("_SAT_")
]
save("cq_solar_option_nodes_2024", cq_options)
display(cq_options[["scenario", "generator", "counterpart"]])
tailem = assets.loc[assets.edition.eq(2024) & assets.asset.str.contains("Tailem Bend")]
tailem_units = (
    read("model_stock_boundaries_2024")
    .loc[lambda frame: frame.asset.isin(tailem.asset), ["scenario", "asset", "unit"]]
    .drop_duplicates()
)
tailem_links = members24.merge(
    tailem_units,
    left_on=["scenario", "generator"],
    right_on=["scenario", "unit"],
    validate="many_to_one",
)
save("tailem_connection_evidence_2024", tailem_links)
display(tailem_links[["scenario", "asset", "counterpart", "counterpart_class"]])

# %% [markdown]
# ## From the EDA to `src/`
#
# Start with physical REZ metadata; keep the scheduler's accounting inputs fixed.
#
# 1. Carry separate physical membership through `src/parsers/ParseISP-2024traces.jl` and `src/parsers/ParseISP-2026vre.jl`. Preserve the processor's existing `rez`, `trace_key`, and dated capacity inputs.
# 2. In `src/parsers/ParseISP-output-generator.jl`, retain existing-stock scaling, REZ clipping, and average-profile weights. Keep unsupported finer locations as explicit bus components.
# 3. Define stable station, REZ-expansion, and bus-component keys through the existing Generator schema and `src/parsers/ParseISP-static-id-registry.jl` before enabling finer rows.
# 4. Extend `test/test_native_halfhour_vre.jl` and `test/test_static_id_registry.jl`. Require the all-year coefficient check to remain unchanged, then compare both editions' built outputs for the intended schema differences.
#
# First action: open `_UTILITY_VRE_EXISTING_COLUMNS` in `src/parsers/ParseISP-output-generator.jl` and define the separate physical-metadata contract.
