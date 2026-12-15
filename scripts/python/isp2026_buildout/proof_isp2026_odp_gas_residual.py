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
# # ISP 2026 ODP gas buildout reconstruction — proof notebook
#
# This notebook proves the decomposition for one **ODP subregion + Core technology**:
#
# $$
# \text{Core installed capacity}
# = \text{named active capacity}
# + \text{New Entrant capacity}.
# $$
#
# The named fleet is reconstructed independently from the 2026 Inputs and Assumptions workbook:
#
# $$
# \text{named active}
# = \text{opening named fleet}
# + \text{cumulative named commissions}
# - \text{cumulative named retirements}.
# $$
#
# Therefore:
#
# $$
# \boxed{
# \text{New Entrant residual}
# = \text{Core Capacity}
# - \text{named active capacity}
# }
# $$
#
# The default example is **Step Change / CDP4 (ODP) / QLD / SQ / Flexible gas** because it
# contains all three behaviours in the study horizon:
#
# - named future gas commissioning (Brigalow GT and Lockyer Valley GT),
# - named gas retirement,
# - a clean residual that is exactly representable by the published 265 MW OCGT-large size.
#
# This is an investigation notebook, not production parser code. It intentionally keeps the
# source mapping explicit and visible.

# %%
from __future__ import annotations

from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from openpyxl import load_workbook

try:
    from IPython.display import display
except ImportError:  # allows `python proof_isp2026_odp_gas_residual.py`
    display = print

pd.set_option("display.max_columns", 50)
pd.set_option("display.width", 180)
pd.set_option("display.float_format", lambda x: f"{x:,.6f}")

# %% [markdown]
# ## 1. Configuration
#
# Change only these parameters to investigate another Core gas bucket.
#
# Important: AEMO's Core `Capacity` table is **subregion-level**, so the proof is also
# performed at subregion level.

# %%
CDP = "CDP4 (ODP)"
REGION = "QLD"
SUBREGION = "SQ"
CORE_TECHNOLOGY = "Flexible gas"

# Explicit mapping from the Core technology bucket to named-asset technologies.
# For the default proof, Flexible gas is represented by OCGT and reciprocating-engine assets.
CORE_TO_NAMED_TECHNOLOGIES = {
    "Flexible gas": {
        "OCGT (small GT)",
        "OCGT (large GT)",
        "Reciprocating engine",
    },
    "Mid-merit gas": {
        "CCGT",
        "CCGT - Gas Turbine",
        "CCGT - Steam Turbine",
    },
    "Flexible gas with CCS": {"CCGT with CCS"},
}

TOL_MW = 1e-5
MIN_REQUESTED_YEAR = 2026
ISP2026_MODEL_START = pd.Timestamp("2026-07-01")
OPENING_CORE_FINANCIAL_YEAR = f"{MIN_REQUESTED_YEAR - 1}-{str(MIN_REQUESTED_YEAR)[-2:]}"


def effective_commissioning_date(value) -> pd.Timestamp:
    """Apply the ISP 2026 model boundary to a source commissioning date."""
    if pd.isna(value):
        return pd.NaT
    return max(pd.Timestamp(value), ISP2026_MODEL_START)


def static_capacity_mw(installed_mw, seasonal_values) -> float:
    """Derive static capability from installed MW and available seasonal ratings."""
    values = [] if pd.isna(installed_mw) else [float(installed_mw)]
    values.extend(float(value) for value in seasonal_values if pd.notna(value))
    if not values:
        raise ValueError("No installed or seasonal capacity is available")
    return max(values)


def core_accounting_capacity_mw(status, installed_mw, static_mw) -> float:
    """Keep existing/additional Core accounting at source MW; use static MW for future named assets."""
    if status in {"Existing", "Additional policy-supported project"}:
        return float(installed_mw)
    if status in {"Committed", "Anticipated"}:
        return float(static_mw)
    raise ValueError(f"Unsupported named-asset status for Core accounting: {status!r}")


# %% [markdown]
# ## 2. Locate the two source workbooks
#
# The notebook first looks in the current directory, then `/mnt/data`. Override the paths here
# if the files live elsewhere.


# %%
pisp_downloads_dir = "../../../data/ISP26/pisp-downloads"


def locate(path: Path) -> Path:
    if path.exists():
        return path
    raise FileNotFoundError(f"Could not find {path}")


INPUTS_PATH = locate(
    Path(pisp_downloads_dir) / "2026-isp-inputs-and-assumptions-workbook.xlsm"
)
CORE_PATH = locate(
    Path(pisp_downloads_dir) / "Core Scenarios" / "2026 ISP - Step Change - Core.xlsx"
)


print("Inputs:", INPUTS_PATH)
print("Core:  ", CORE_PATH)

# %% [markdown]
# ## 3. Read the published Core outlook
#
# We read three independent Core tables for the same `CDP × region × subregion × technology`:
#
# 1. `Capacity` — installed MW;
# 2. `Dispatchable Built` — cumulative dispatchable MW built;
# 3. `Dispatchable Retired` — cumulative dispatchable MW retired (published as negative MW).
#
# The main inference below uses `Capacity`. `Dispatchable Built` and `Dispatchable Retired`
# are retained as independent controls.
# Keep FY2025-26 as the opening Core control; the public builder's 2026 minimum does not
# remove source rows needed to reconcile schedules beginning on 1 July 2026.
#
# NOTE: This proof keeps physical static capacity separate from Core residual accounting. Existing
# and Additional policy-supported assets use IASR installed MW; Committed and Anticipated assets
# use the maximum of installed MW and seasonal ratings. It does not use a seasonal rating by FY.


# %%
def _is_financial_year(value) -> bool:
    return (
        isinstance(value, str)
        and len(value) == 7
        and value[4] == "-"
        and value[:4].isdigit()
        and value[5:].isdigit()
    )


def read_core_series(wb, sheet_name: str) -> pd.Series:
    ws = wb[sheet_name]
    header = [cell.value for cell in ws[3]]

    match = None
    for row in ws.iter_rows(min_row=4, values_only=True):
        if (
            row[0] == CDP
            and row[1] == REGION
            and row[2] == SUBREGION
            and row[3] == CORE_TECHNOLOGY
        ):
            if match is not None:
                raise ValueError(
                    f"Duplicate Core row in {sheet_name}: "
                    f"{CDP} / {REGION} / {SUBREGION} / {CORE_TECHNOLOGY}"
                )
            match = row

    if match is None:
        raise KeyError(
            f"No Core row in {sheet_name}: "
            f"{CDP} / {REGION} / {SUBREGION} / {CORE_TECHNOLOGY}"
        )

    values = {
        fy: float(value or 0.0)
        for fy, value in zip(header[4:], match[4:])
        if _is_financial_year(fy)
    }
    return pd.Series(values, name=sheet_name, dtype=float)


core_wb = load_workbook(CORE_PATH, read_only=True, data_only=True)
core_capacity = read_core_series(core_wb, "Capacity")
core_built = read_core_series(core_wb, "Dispatchable Built").reindex(
    core_capacity.index, fill_value=0.0
)
core_retired = read_core_series(core_wb, "Dispatchable Retired").reindex(
    core_capacity.index, fill_value=0.0
)
core_wb.close()

core_table = pd.DataFrame(
    {
        "Core Capacity (MW)": core_capacity,
        "Core Dispatchable Built, cumulative (MW)": core_built,
        "Core Dispatchable Retired, cumulative (MW)": core_retired,
    }
)

display(core_table)

if OPENING_CORE_FINANCIAL_YEAR not in core_table.index:
    raise ValueError(
        "Core source is missing the opening accounting year "
        f"{OPENING_CORE_FINANCIAL_YEAR}"
    )

# %% [markdown]
# ## 4. Read the named gas fleet from source-native tables
#
# Identity/location/technology/status come from `Summary Mapping`.
#
# Raw installed MW and commissioning date come from `Maximum capacity`; seasonal ratings supply
# the physical static envelope. Core residual accounting is status-aware and retains raw IASR MW
# for Existing and Additional policy-supported assets.
#
# Expected closure year comes from `Retirement`.
#
# For this proof we convert each source calendar year to the financial-year label beginning
# with that year. This matches the published Core gas events in the default SQ example:
#
# - Brigalow GT commissioning year 2028 -> `2028-29`;
# - Lockyer Valley GT commissioning year 2030 -> `2030-31`;
# - Roma closure year 2034 -> retired from `2034-35`.
#
# We verify that convention against the Core control tables below rather than assuming it is
# correct silently.


# %%
def read_named_assets() -> pd.DataFrame:
    wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)

    maximum_capacity = {}
    ws = wb["Maximum capacity"]
    for row in ws.iter_rows(min_row=11, max_row=736, values_only=True):
        if row[1] is None:
            continue
        key = str(row[1]).strip()
        maximum_capacity[key] = {
            "installed_mw": float(row[6]) if row[6] is not None else np.nan,
            "commissioning_date": row[8],
            "policy": row[9],
        }

    seasonal_maximum = {}
    ws = wb["Seasonal ratings"]
    for row in ws.iter_rows(min_row=45, max_row=770, values_only=True):
        if row[1] is None:
            continue
        values = [value for value in row[5:35] if isinstance(value, (int, float))]
        if values:
            seasonal_maximum[str(row[1]).strip()] = max(
                float(value) for value in values
            )

    retirement = {}
    ws = wb["Retirement"]
    for row in ws.iter_rows(min_row=13, max_row=738, values_only=True):
        if row[1] is None:
            continue
        retirement[str(row[1]).strip()] = row[5]

    allowed_technologies = CORE_TO_NAMED_TECHNOLOGIES[CORE_TECHNOLOGY]
    records = []
    ws = wb["Summary Mapping"]
    for row in ws.iter_rows(min_row=7, max_row=732, values_only=True):
        asset_key = row[2]
        if asset_key is None:
            continue
        asset_key = str(asset_key).strip()

        technology = row[4]
        region = row[5]
        subregion = row[6]
        status = row[9]
        fuel = row[12]

        if fuel != "Gas":
            continue
        if region != REGION or subregion != SUBREGION:
            continue
        if technology not in allowed_technologies:
            continue

        if asset_key not in maximum_capacity:
            raise KeyError(f"Named asset {asset_key!r} has no Maximum capacity row")

        mc = maximum_capacity[asset_key]
        commission = mc["commissioning_date"]
        raw_installed_mw = mc["installed_mw"]
        seasonal_max_mw = seasonal_maximum.get(asset_key, np.nan)
        static_mw = static_capacity_mw(
            raw_installed_mw,
            [] if pd.isna(seasonal_max_mw) else [seasonal_max_mw],
        )
        effective_commission = effective_commissioning_date(commission)
        closure = retirement.get(asset_key)

        records.append(
            {
                "asset_key": asset_key,
                "station": row[3],
                "technology": technology,
                "status": status,
                "raw_installed_mw": raw_installed_mw,
                "seasonal_max_mw": seasonal_max_mw,
                "installed_mw": raw_installed_mw,
                "static_capacity_mw": static_mw,
                "core_accounting_mw": core_accounting_capacity_mw(
                    status, raw_installed_mw, static_mw
                ),
                "raw_commissioning_date": commission,
                "commissioning_date": effective_commission,
                "commission_year": (
                    None
                    if pd.isna(effective_commission)
                    else int(effective_commission.year)
                ),
                "retirement_year": None if closure is None else int(closure),
                "policy": mc["policy"],
            }
        )

    wb.close()
    return pd.DataFrame(records).sort_values(
        ["commission_year", "retirement_year", "asset_key"], na_position="first"
    )


named_assets = read_named_assets()
display(named_assets)

# %% [markdown]
# ## 5. Compare derived static capacity for every IASR capacity row
#
# The selected SQ proof above checks one Core bucket. This census compares every named IASR
# `Maximum capacity` row with the maximum seasonal rating available for the same IASR ID. It
# reports capacity changes without changing any source value or production output.


# %%
def read_all_static_capacity_comparison() -> pd.DataFrame:
    wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)

    identity = {}
    ws = wb["Summary Mapping"]
    for row in ws.iter_rows(min_row=7, max_row=732, values_only=True):
        if row[2] is not None:
            identity[str(row[2]).strip()] = {
                "technology": row[4],
                "fuel": row[12],
                "status": row[9],
            }

    maximum_rows = []
    ws = wb["Maximum capacity"]
    for source_row, row in enumerate(
        ws.iter_rows(min_row=11, max_row=736, values_only=True), start=11
    ):
        if row[1] is None or not isinstance(row[6], (int, float)):
            continue
        maximum_rows.append(
            {
                "asset_key": str(row[1]).strip(),
                "maximum_capacity_source_row": source_row,
                "raw_installed_mw": float(row[6]),
                **identity.get(str(row[1]).strip(), {}),
            }
        )

    seasonal_rows = []
    ws = wb["Seasonal ratings"]
    for source_row, row in enumerate(
        ws.iter_rows(min_row=45, max_row=770, values_only=True), start=45
    ):
        if row[1] is None:
            continue
        values = [value for value in row[5:35] if isinstance(value, (int, float))]
        if values:
            seasonal_rows.append(
                {
                    "asset_key": str(row[1]).strip(),
                    "seasonal_source_row": source_row,
                    "seasonal_max_mw": max(float(value) for value in values),
                }
            )
    wb.close()

    seasonal = (
        pd.DataFrame(seasonal_rows)
        .groupby("asset_key", as_index=False)
        .agg(
            seasonal_source_row=("seasonal_source_row", "first"),
            seasonal_max_mw=("seasonal_max_mw", "max"),
        )
    )
    comparison = pd.DataFrame(maximum_rows).merge(seasonal, on="asset_key", how="left")
    comparison["derived_static_mw"] = comparison["raw_installed_mw"]
    has_seasonal = comparison["seasonal_max_mw"].notna()
    comparison.loc[has_seasonal, "derived_static_mw"] = np.maximum(
        comparison.loc[has_seasonal, "raw_installed_mw"],
        comparison.loc[has_seasonal, "seasonal_max_mw"],
    )
    comparison["capacity_delta_mw"] = (
        comparison["derived_static_mw"] - comparison["raw_installed_mw"]
    )
    comparison["changed"] = comparison["capacity_delta_mw"].abs() > TOL_MW
    return comparison.sort_values(
        ["changed", "capacity_delta_mw", "asset_key"], ascending=[False, False, True]
    )


static_capacity_comparison = read_all_static_capacity_comparison()
changed_static_capacity = static_capacity_comparison[
    static_capacity_comparison["changed"]
]
print(
    f"IASR capacity rows compared: {len(static_capacity_comparison)}; "
    f"seasonal-derived increases: {len(changed_static_capacity)}"
)
changed_by_technology = (
    changed_static_capacity.groupby("technology", dropna=False)
    .agg(
        changed_assets=("asset_key", "count"),
        total_delta_mw=("capacity_delta_mw", "sum"),
        max_delta_mw=("capacity_delta_mw", "max"),
    )
    .sort_values(["changed_assets", "total_delta_mw"], ascending=False)
)
display(changed_by_technology)
# `changed_static_capacity` retains the full row-level census for follow-up; the displayed table
# stays grouped by technology so the general proof remains readable.
assert (static_capacity_comparison["capacity_delta_mw"] >= -TOL_MW).all()

# Match the production thermal mapping: named gas technologies, coal, and biomass, with the
# statuses consumed by the Core thermal reconstruction.
named_gas_technologies = {
    "OCGT (small GT)",
    "OCGT (large GT)",
    "Reciprocating engine",
    "CCGT",
    "CCGT - Gas Turbine",
    "CCGT - Steam Turbine",
    "CCGT with CCS",
}
accounted_statuses = {
    "Existing",
    "Committed",
    "Anticipated",
    "Additional policy-supported project",
}


def is_named_thermal(row) -> bool:
    if row.status not in accounted_statuses:
        return False
    if row.fuel not in {"Gas", "Coal", "Black Coal", "Brown Coal", "Biomass", "Diesel"}:
        return False
    technology = "" if pd.isna(row.technology) else str(row.technology).lower()
    fuel = "" if pd.isna(row.fuel) else str(row.fuel).lower()
    return (
        row.technology in named_gas_technologies
        or "biomass" in technology
        or fuel == "biomass"
        or "brown" in technology
        or "brown" in fuel
        or "coal" in technology
        or "coal" in fuel
    )


named_thermal_capacity = static_capacity_comparison[
    static_capacity_comparison.apply(is_named_thermal, axis=1)
].copy()
future_named_thermal = named_thermal_capacity[
    named_thermal_capacity["status"].isin({"Committed", "Anticipated"})
]
future_named_thermal_changes = future_named_thermal[future_named_thermal["changed"]]
print(
    f"Named thermal rows compared: {len(named_thermal_capacity)}; "
    f"static-capacity increases: {named_thermal_capacity['changed'].sum()}"
)
display(
    named_thermal_capacity.groupby("status", dropna=False)
    .agg(
        named_assets=("asset_key", "count"),
        static_capacity_increases=("changed", "sum"),
    )
    .sort_index()
)
display(
    future_named_thermal_changes[
        [
            "asset_key",
            "status",
            "raw_installed_mw",
            "seasonal_max_mw",
            "derived_static_mw",
        ]
    ]
)
assert len(named_thermal_capacity) == 168
assert len(named_thermal_capacity[named_thermal_capacity["changed"]]) == 31
assert set(future_named_thermal_changes["asset_key"]) == {"Dubbo GT"}
assert len(future_named_thermal) == 6

# %% [markdown]
# ## 6. Build the named-fleet trajectory
#
# Let the first Core year be the opening point.
#
# For each later financial year:
#
# - add named assets whose commissioning calendar year has been reached;
# - subtract named assets whose expected closure calendar year has been reached.
#
# This gives the independently reconstructed named capacity active in every year.

# %%
years = list(core_table.index)
start_year = int(years[0][:4])


def commissioned_by(asset, year: int) -> bool:
    if asset.status == "Existing":
        return True
    if pd.isna(asset.commission_year):
        raise ValueError(
            f"Future named asset {asset.asset_key!r} has no commissioning date"
        )
    return int(asset.commission_year) <= year


def retired_by(asset, year: int) -> bool:
    return not pd.isna(asset.retirement_year) and int(asset.retirement_year) <= year


def active_named_mw(year: int) -> float:
    return float(
        sum(
            asset.core_accounting_mw
            for asset in named_assets.itertuples(index=False)
            if commissioned_by(asset, year) and not retired_by(asset, year)
        )
    )


opening_named_mw = active_named_mw(start_year)

named_build_cumulative = []
named_retired_cumulative = []
named_active = []

for fy in years:
    year = int(fy[:4])

    built = sum(
        asset.core_accounting_mw
        for asset in named_assets.itertuples(index=False)
        if asset.status != "Existing"
        and not pd.isna(asset.commission_year)
        and start_year < int(asset.commission_year) <= year
    )

    retired = sum(
        asset.core_accounting_mw
        for asset in named_assets.itertuples(index=False)
        if not pd.isna(asset.retirement_year)
        and start_year < int(asset.retirement_year) <= year
        and commissioned_by(asset, int(asset.retirement_year))
    )

    active = opening_named_mw + built - retired

    # Independent direct calculation; this catches event-accounting mistakes.
    direct_active = active_named_mw(year)
    if abs(active - direct_active) > TOL_MW:
        raise AssertionError(
            f"Named fleet reconstruction disagrees in {fy}: "
            f"event accounting={active}, direct={direct_active}"
        )

    named_build_cumulative.append(float(built))
    named_retired_cumulative.append(float(retired))
    named_active.append(float(active))

named = pd.DataFrame(
    {
        "Opening named fleet (MW)": opening_named_mw,
        "Named future build, cumulative (MW)": named_build_cumulative,
        "Named retirement, cumulative (MW)": named_retired_cumulative,
        "Named active (MW)": named_active,
    },
    index=years,
)

display(named)

# %% [markdown]
# ## 7. Infer the New Entrant residual
#
# Now subtract only the source-backed named active fleet from AEMO's published Core capacity.
#
# Nothing about New Entrant unit size is used in this step.
#
# NOTE: This residual proof uses status-aware Core accounting, not the static maximum for every
# existing unit. Whether residual accounting should use each financial year's seasonal rating
# remains a separate question; this proof does not apply a seasonal-by-year adjustment.

# %%
proof = pd.concat([core_table, named], axis=1)
proof["New Entrant residual (MW)"] = (
    proof["Core Capacity (MW)"] - proof["Named active (MW)"]
)

# Clamp only tiny numerical noise around zero.
proof.loc[
    proof["New Entrant residual (MW)"].abs() <= TOL_MW,
    "New Entrant residual (MW)",
] = 0.0

if (proof["New Entrant residual (MW)"] < -TOL_MW).any():
    bad = proof.loc[proof["New Entrant residual (MW)"] < -TOL_MW]
    raise AssertionError(
        "Named capacity exceeds Core capacity; inspect mapping/event timing:\n"
        + bad.to_string()
    )

proof["Δ named build (MW)"] = (
    proof["Named future build, cumulative (MW)"].diff().fillna(0.0)
)
proof["Δ named retirement (MW)"] = (
    proof["Named retirement, cumulative (MW)"].diff().fillna(0.0)
)
proof["Δ New Entrant (MW)"] = (
    proof["New Entrant residual (MW)"]
    .diff()
    .fillna(proof["New Entrant residual (MW)"].iloc[0])
)

# Two independent controls from the Core workbook.
proof["Core identity error (MW)"] = proof["Core Capacity (MW)"] - (
    opening_named_mw
    + proof["Core Dispatchable Built, cumulative (MW)"]
    + proof["Core Dispatchable Retired, cumulative (MW)"]
)
proof["Retirement control error (MW)"] = (
    proof["Core Dispatchable Retired, cumulative (MW)"]
    + proof["Named retirement, cumulative (MW)"]
)
proof["Built decomposition error (MW)"] = proof[
    "Core Dispatchable Built, cumulative (MW)"
] - (proof["Named future build, cumulative (MW)"] + proof["New Entrant residual (MW)"])

columns_to_show = [
    "Core Capacity (MW)",
    "Opening named fleet (MW)",
    "Named future build, cumulative (MW)",
    "Named retirement, cumulative (MW)",
    "Named active (MW)",
    "New Entrant residual (MW)",
    "Δ New Entrant (MW)",
]

display(proof[columns_to_show])

# %% [markdown]
# ## 8. Show only the years where something changes
#
# This is the compact proof table. It makes the sequence visible:
#
# 1. named build enters;
# 2. named retirement exits;
# 3. the remaining Core MW becomes the inferred New Entrant trajectory.

# %%
changed = (
    (
        proof["Core Capacity (MW)"]
        .diff()
        .fillna(proof["Core Capacity (MW)"].iloc[0])
        .abs()
        > TOL_MW
    )
    | (proof["Δ named build (MW)"].abs() > TOL_MW)
    | (proof["Δ named retirement (MW)"].abs() > TOL_MW)
    | (proof["Δ New Entrant (MW)"].abs() > TOL_MW)
)

change_table = proof.loc[
    changed,
    [
        "Core Capacity (MW)",
        "Δ named build (MW)",
        "Δ named retirement (MW)",
        "Named active (MW)",
        "Δ New Entrant (MW)",
        "New Entrant residual (MW)",
    ],
]

display(change_table)

# %% [markdown]
# ## 9. Plot: Core capacity = named active + inferred New Entrant
#
# The stacked area must land exactly on the published Core Capacity line.

# %%
fig, ax = plt.subplots(figsize=(12, 6))
ax.stackplot(
    proof.index,
    proof["Named active (MW)"],
    proof["New Entrant residual (MW)"],
    labels=["Named active", "Inferred New Entrant"],
)
ax.plot(
    proof.index,
    proof["Core Capacity (MW)"],
    marker="o",
    linewidth=1.5,
    label="Published Core Capacity",
)
ax.set_title(
    f"{CDP} — {REGION}/{SUBREGION} — {CORE_TECHNOLOGY}: capacity decomposition"
)
ax.set_ylabel("MW")
ax.set_xlabel("Financial year")
ax.tick_params(axis="x", rotation=45)
ax.legend()
ax.grid(axis="y", alpha=0.25)
fig.tight_layout()
plt.show()

# %% [markdown]
# ## 10. Independent control: Core Built = named build + New Entrant build
#
# For the default gas example, New Entrant gas has a 40-year technical life, so no New Entrant
# gas retirement occurs before 2049-50. Therefore the same inferred residual should also satisfy:
#
# $$
# \text{Core Dispatchable Built}
# = \text{named future build}
# + \text{cumulative New Entrant build}.
# $$
#
# `Dispatchable Built` is **not** used to create the residual; it is used here only as an
# independent check.

# %%
control_columns = [
    "Core identity error (MW)",
    "Retirement control error (MW)",
    "Built decomposition error (MW)",
]

display(proof[control_columns])

max_control_error = proof[control_columns].abs().to_numpy().max()
print(f"Maximum absolute control error: {max_control_error:.12g} MW")
assert max_control_error <= TOL_MW

# %% [markdown]
# ## 11. Source-native OCGT-large check: sequential DIV/MOD
#
# The `Maximum capacity` sheet publishes **265 MW** as the OCGT-large unit size.
#
# For the default SQ proof, the inferred New Entrant trajectory can be solved sequentially from
# the year-to-year change. We use integer-scaled `divmod`, avoiding floating-point MOD behaviour.
#
# This cell does **not** assume that every `Flexible gas` bucket everywhere is OCGT-large.
# It demonstrates that the default SQ residual is exactly consistent with that source-native size.


# %%
def read_new_entrant_unit_sizes() -> pd.DataFrame:
    wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)
    ws = wb["Maximum capacity"]
    records = []
    for row in ws.iter_rows(min_row=11, max_row=31, values_only=True):
        technology = row[11]
        if technology is None:
            continue
        records.append(
            {
                "technology": str(technology).strip(),
                "unit_size_mw": float(row[12]),
                "source_number_of_units": int(row[13]),
                "total_plant_size_mw": float(row[14]),
            }
        )
    wb.close()
    return pd.DataFrame(records).set_index("technology")


unit_sizes = read_new_entrant_unit_sizes()
display(unit_sizes.loc[["OCGT (small GT)", "OCGT (large GT)", "CCGT", "CCGT with CCS"]])

large_ocgt_mw = float(unit_sizes.loc["OCGT (large GT)", "unit_size_mw"])


def divmod_mw(value_mw: float, unit_mw: float, decimals: int = 3) -> tuple[int, float]:
    scale = 10**decimals
    value_i = round(value_mw * scale)
    unit_i = round(unit_mw * scale)
    quotient, remainder_i = divmod(value_i, unit_i)
    return quotient, remainder_i / scale


unit_events = []
for fy, delta_mw in proof["Δ New Entrant (MW)"].items():
    if delta_mw <= TOL_MW:
        continue
    q, remainder = divmod_mw(delta_mw, large_ocgt_mw)
    unit_events.append(
        {
            "financial_year": fy,
            "new_entrant_addition_mw": delta_mw,
            "OCGT_large_unit_mw": large_ocgt_mw,
            "DIV_units": q,
            "MOD_remainder_mw": remainder,
        }
    )

unit_event_table = pd.DataFrame(unit_events)
display(unit_event_table)

# Isolated-year cross-check: cumulative inferred n = residual / 265 MW.
proof["OCGT-large equivalent n"] = proof["New Entrant residual (MW)"] / large_ocgt_mw
proof["OCGT-large nearest integer n"] = np.rint(
    proof["OCGT-large equivalent n"]
).astype(int)
proof["OCGT-large representation error (MW)"] = proof["New Entrant residual (MW)"] - (
    proof["OCGT-large nearest integer n"] * large_ocgt_mw
)

display(
    proof.loc[
        proof["New Entrant residual (MW)"] > TOL_MW,
        [
            "New Entrant residual (MW)",
            "OCGT-large equivalent n",
            "OCGT-large nearest integer n",
            "OCGT-large representation error (MW)",
        ],
    ]
)

assert proof["OCGT-large representation error (MW)"].abs().max() <= TOL_MW

# %% [markdown]
# ## 12. Plot: cumulative Core build decomposition
#
# This plot is deliberately separate from the installed-capacity plot. It shows why the early
# `400 MW` and `117 MW` Core build increments are **named projects**, while the later residual
# is New Entrant build.

# %%
fig, ax = plt.subplots(figsize=(12, 6))
ax.stackplot(
    proof.index,
    proof["Named future build, cumulative (MW)"],
    proof["New Entrant residual (MW)"],
    labels=["Named future build", "Inferred New Entrant build"],
)
ax.plot(
    proof.index,
    proof["Core Dispatchable Built, cumulative (MW)"],
    marker="o",
    linewidth=1.5,
    label="Published Core Dispatchable Built",
)
ax.set_title(
    f"{CDP} — {REGION}/{SUBREGION} — {CORE_TECHNOLOGY}: cumulative build decomposition"
)
ax.set_ylabel("MW")
ax.set_xlabel("Financial year")
ax.tick_params(axis="x", rotation=45)
ax.legend()
ax.grid(axis="y", alpha=0.25)
fig.tight_layout()
plt.show()

# %% [markdown]
# ## Conclusion for the default SQ example
#
# The proof establishes, directly from the two AEMO workbooks:
#
# 1. the opening SQ `Flexible gas` fleet is fully explained by named assets;
# 2. the 400 MW and 117 MW early build additions are named Anticipated projects;
# 3. named retirements explain the published `Dispatchable Retired` trajectory;
# 4. after those named lifecycle events are removed, the ODP New Entrant residual is
#    1,060 MW from 2040-41 and 1,325 MW from 2049-50;
# 5. those values are exactly `4 × 265 MW` and `5 × 265 MW`, respectively.
#
# Therefore, for this source-backed case, one canonical `SQ OCGT Large` New Entrant row can use
# `pmax = 265 MW` and an integer `n` trajectory of 4, then 5, without the 2024 artificial
# 100 MW discretisation.

# %%
