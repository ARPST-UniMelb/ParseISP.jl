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
# # ISP 2026 ODP gas buildout — FY-boundary proof
#
# This is a focused companion to `proof_isp2026_odp_gas_residual.py`.
#
# ## Problem being proved
#
# A naive residual calculation treats a Core financial-year label such as `2027-28` as the
# named fleet active **exactly at 1 July 2027**:
#
# $$
# R_{2027-28}^{\mathrm{naive}}
# = C_{2027-28}^{\mathrm{Core}}
# - C_{1\,Jul\,2027}^{\mathrm{named,PLEXOS}}.
# $$
#
# For **SA / CSA / Mid-merit gas**, this produces a negative residual. The published Core
# capacity is 529 MW in FY 2027-28, while the exact PLEXOS lifecycle dates leave 1,309 MW
# active at 1 July 2027.
#
# The reason is that Core's annual `Dispatchable Retired` trajectory assigns retirements that
# occur **inside FY 2027-28** to the published `2027-28` annual bucket. Osborne retires on
# 31 Dec 2027 and Torrens Island B2-B4 on 30 Jun 2028; together they remove 780 MW during
# that FY.
#
# Therefore:
#
# - **Core annual outlook** is the authority for annual aggregate capacity/build/retirement
#   accounting by published FY label;
# - **exact PLEXOS dates** remain the authority for individual unit lifecycle events;
# - do **not** reinterpret every Core FY value as the fleet active at the FY-start timestamp;
# - do **not** shift every retirement date by one year.
#
# The solution is to keep the two representations separate.

# %%
from __future__ import annotations

import csv
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd
from openpyxl import load_workbook

try:
    from IPython.display import display
except ImportError:
    display = print

pd.set_option("display.max_columns", 50)
pd.set_option("display.width", 180)
pd.set_option("display.float_format", lambda x: f"{x:,.6f}")

# %% [markdown]
# ## 1. Configuration
#
# This case was chosen because the mismatch is clean and fully explained by retirements
# occurring inside one financial year.

# %%
CDP = "CDP4 (ODP)"
SCENARIO = "Step Change"
REGION = "SA"
SUBREGION = "CSA"
CORE_TECHNOLOGY = "Mid-merit gas"
TOL_MW = 1e-5

CORE_TO_NAMED_TECHNOLOGIES = {
    "Mid-merit gas": {"CCGT", "CCGT - Gas Turbine", "CCGT - Steam Turbine"},
}
NAMED_STATUSES = {
    "Existing",
    "Committed",
    "Anticipated",
    "Additional policy-supported project",
}

# %% [markdown]
# ## 2. Locate sources
#
# Required inputs:
#
# 1. 2026 Inputs and Assumptions workbook;
# 2. Step Change Core workbook;
# 3. `Auxiliary/Retirements2026.csv`, generated from the released PLEXOS/XML retirement
#    events by ParseISP's current exact-retirement reader.

# %%
pisp_downloads_dir = Path("../../../data/ISP26/pisp-downloads")


def first_existing(*paths: Path) -> Path:
    for path in paths:
        if path.exists():
            return path
    raise FileNotFoundError(
        "Could not find any of:\n" + "\n".join(str(p) for p in paths)
    )


INPUTS_PATH = first_existing(
    pisp_downloads_dir / "2026-isp-inputs-and-assumptions-workbook.xlsm",
    Path("/mnt/data/2026-isp-inputs-and-assumptions-workbook.xlsm"),
)
CORE_PATH = first_existing(
    pisp_downloads_dir / "Core Scenarios" / "2026 ISP - Step Change - Core.xlsx",
    pisp_downloads_dir / "Core scenarios" / "2026 ISP - Step Change - Core.xlsx",
    Path("/mnt/data/2026 ISP - Step Change - Core.xlsx"),
)
RETIREMENTS_PATH = first_existing(
    pisp_downloads_dir / "Auxiliary" / "Retirements2026.csv",
    Path("/mnt/data/Retirements2026.csv"),
)

print("Inputs:     ", INPUTS_PATH)
print("Core:       ", CORE_PATH)
print("Retirements:", RETIREMENTS_PATH)

# %% [markdown]
# ## 3. Read the Core annual accounting series
#
# We read three independent annual series for the same Core bucket:
#
# - `Capacity`;
# - cumulative `Dispatchable Built`;
# - cumulative `Dispatchable Retired` (negative MW).
#
# The Core accounting identity is:
#
# $$
# C_t = C_0 + B_t + R_t,
# $$
#
# before any later decomposition of `Built` into named/fixed versus New Entrant build.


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
                raise ValueError(f"Duplicate Core row in {sheet_name}")
            match = row
    if match is None:
        raise KeyError(
            f"No Core row in {sheet_name}: {REGION}/{SUBREGION}/{CORE_TECHNOLOGY}"
        )
    return pd.Series(
        {
            fy: float(value or 0.0)
            for fy, value in zip(header[4:], match[4:])
            if _is_financial_year(fy)
        },
        name=sheet_name,
        dtype=float,
    )


core_wb = load_workbook(CORE_PATH, read_only=True, data_only=True)
core_capacity = read_core_series(core_wb, "Capacity")
core_built = read_core_series(core_wb, "Dispatchable Built").reindex(
    core_capacity.index, fill_value=0.0
)
core_retired = read_core_series(core_wb, "Dispatchable Retired").reindex(
    core_capacity.index, fill_value=0.0
)
core_wb.close()

core = pd.DataFrame(
    {
        "Core Capacity (MW)": core_capacity,
        "Core Built cumulative (MW)": core_built,
        "Core Retired cumulative (MW)": core_retired,
    }
)
display(core.loc["2025-26":"2028-29"])

# %% [markdown]
# ## 4. Read the named gaseous Mid-merit fleet
#
# Identity, fuel, technology, location and status come from `Summary Mapping`.
# Named capacity and commissioning date come from `Maximum capacity`.
#
# The `fuel == "Gas"` filter is deliberate: non-gas OCGT/CCGT-like assets must not be
# subtracted from a gas Core bucket.


# %%
def read_named_assets() -> pd.DataFrame:
    wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)

    maximum = {}
    ws = wb["Maximum capacity"]
    for source_row, row in enumerate(
        ws.iter_rows(min_row=11, max_row=736, values_only=True), start=11
    ):
        if row[1] is None:
            continue
        maximum[str(row[1]).strip()] = {
            "installed_mw": float(row[6]),
            "commissioning_date": None if row[8] is None else pd.Timestamp(row[8]),
            "maximum_capacity_row": source_row,
        }

    records = []
    allowed = CORE_TO_NAMED_TECHNOLOGIES[CORE_TECHNOLOGY]
    ws = wb["Summary Mapping"]
    for source_row, row in enumerate(
        ws.iter_rows(min_row=7, max_row=732, values_only=True), start=7
    ):
        asset_key = row[2]
        if asset_key is None:
            continue
        asset_key = str(asset_key).strip()
        technology = row[4]
        fuel = row[12]
        if fuel != "Gas" or technology not in allowed:
            continue
        if row[5] != REGION or row[6] != SUBREGION or row[9] not in NAMED_STATUSES:
            continue
        if asset_key not in maximum:
            raise KeyError(f"No Maximum capacity row for {asset_key!r}")
        m = maximum[asset_key]
        records.append(
            {
                "asset_key": asset_key,
                "station": row[3],
                "technology": technology,
                "fuel": fuel,
                "status": row[9],
                "installed_mw": m["installed_mw"],
                "commissioning_date": m["commissioning_date"],
                "summary_mapping_row": source_row,
                "maximum_capacity_row": m["maximum_capacity_row"],
            }
        )
    wb.close()
    return pd.DataFrame(records).sort_values("asset_key")


named_assets = read_named_assets()
display(named_assets)
print("Named total before retirements:", named_assets["installed_mw"].sum(), "MW")

# %% [markdown]
# ## 5. Read exact unit retirement dates from the released PLEXOS/XML-derived source
#
# `Retirements2026.csv` is the exact unit-event representation. It is intentionally kept
# separate from the annual Core retirement bucket.


# %%
def read_exact_retirements() -> dict[str, pd.Timestamp]:
    result = {}
    with RETIREMENTS_PATH.open(newline="") as handle:
        for row in csv.DictReader(handle):
            if row["CDP"] != CDP or row["scenario"] != SCENARIO:
                continue
            key = row["IASR ID"]
            date = pd.Timestamp(row["date"])
            previous = result.get(key)
            if previous is not None and previous != date:
                raise ValueError(f"Contradictory retirement dates for {key!r}")
            result[key] = date
    return result


exact_retirements = read_exact_retirements()

retirement_table = named_assets[["asset_key", "installed_mw"]].copy()
retirement_table["exact_retirement_date"] = retirement_table["asset_key"].map(
    exact_retirements
)
display(retirement_table)

# %% [markdown]
# ## 6. Reproduce the problem: literal FY-start subtraction
#
# Compare two timestamp interpretations for each Core FY label:
#
# - `exact_start`: named fleet active at **1 July at the start** of the labelled FY;
# - `exact_next`: named fleet active at **1 July after that FY has completed**.
#
# This is diagnostic only. We are not choosing `exact_next` as a replacement production rule.


# %%
def commissioned(asset, boundary: pd.Timestamp) -> bool:
    if asset.status == "Existing":
        return True
    date = asset.commissioning_date
    return pd.notna(date) and pd.Timestamp(date) <= boundary


def active_exact(asset, boundary: pd.Timestamp) -> bool:
    if not commissioned(asset, boundary):
        return False
    retirement = exact_retirements.get(asset.asset_key)
    return retirement is None or retirement > boundary


def named_capacity_at(boundary: pd.Timestamp) -> float:
    return float(
        sum(
            asset.installed_mw
            for asset in named_assets.itertuples(index=False)
            if active_exact(asset, boundary)
        )
    )


records = []
for fy, core_mw in core_capacity.items():
    year = int(fy[:4])
    start = pd.Timestamp(year=year, month=7, day=1)
    next_boundary = pd.Timestamp(year=year + 1, month=7, day=1)
    start_mw = named_capacity_at(start)
    next_mw = named_capacity_at(next_boundary)
    inside = []
    inside_mw = 0.0
    for asset in named_assets.itertuples(index=False):
        retirement = exact_retirements.get(asset.asset_key)
        if retirement is not None and start < retirement <= next_boundary:
            inside.append(
                f"{asset.asset_key} ({asset.installed_mw:g} MW @ {retirement.date()})"
            )
            inside_mw += asset.installed_mw
    records.append(
        {
            "financial_year": fy,
            "Core Capacity (MW)": core_mw,
            "Named @ FY start (MW)": start_mw,
            "Residual if FY-start (MW)": core_mw - start_mw,
            "Named @ next FY boundary (MW)": next_mw,
            "Residual if next boundary (MW)": core_mw - next_mw,
            "Exact retirements inside FY (MW)": inside_mw,
            "Exact retirements inside FY": " | ".join(inside),
        }
    )

boundary = pd.DataFrame(records).set_index("financial_year")
display(boundary.loc["2025-26":"2028-29"])

# %% [markdown]
# ## 7. The decisive FY 2027-28 evidence
#
# If `2027-28` meant the fleet active exactly on 1 July 2027, the residual is negative.
#
# The Core retirement bucket, however, changes by exactly the MW of units whose exact PLEXOS
# retirement dates fall inside FY 2027-28.

# %%
fy = "2027-28"
prev_fy = "2026-27"
row = boundary.loc[fy]
core_retired_delta = core_retired.loc[fy] - core_retired.loc[prev_fy]
inside_retired_mw = row["Exact retirements inside FY (MW)"]

print(f"{fy} Core Capacity:                 {row['Core Capacity (MW)']:g} MW")
print(f"Named at 1 Jul 2027:              {row['Named @ FY start (MW)']:g} MW")
print(f"Naive FY-start residual:          {row['Residual if FY-start (MW)']:g} MW")
print(f"Named at 1 Jul 2028:              {row['Named @ next FY boundary (MW)']:g} MW")
print(f"Exact retirements inside FY:      {inside_retired_mw:g} MW")
print(f"Core Retired annual change:       {core_retired_delta:g} MW")
print("Retiring units:")
print(row["Exact retirements inside FY"])

assert row["Residual if FY-start (MW)"] < -TOL_MW
assert abs(row["Residual if next boundary (MW)"]) <= TOL_MW
assert abs(core_retired_delta + inside_retired_mw) <= TOL_MW

# %% [markdown]
# ## 8. Solution: use Core for annual aggregate accounting
#
# The annual aggregate representation is reconstructed from Core itself:
#
# $$
# C_t^{\mathrm{annual}}
# = C_{2025-26}
# + B_t^{\mathrm{Core}}
# + R_t^{\mathrm{Core}}.
# $$
#
# For this CSA Mid-merit case there is no dispatchable build, so the published annual capacity
# trajectory is exactly the opening 1,509 MW fleet minus Core's annual retirement buckets.
#
# This does **not** discard exact PLEXOS dates. It assigns the sources different jobs:
#
# ```text
# Core Capacity / Built / Retired
#     -> annual aggregate FY accounting
#
# exact PLEXOS retirement dates
#     -> individual unit retirement schedule
# ```

# %%
opening_core_mw = float(core_capacity.iloc[0])
solution = core.copy()
solution["Core annual accounting (MW)"] = (
    opening_core_mw
    + solution["Core Built cumulative (MW)"]
    + solution["Core Retired cumulative (MW)"]
)
solution["Annual accounting error (MW)"] = (
    solution["Core Capacity (MW)"] - solution["Core annual accounting (MW)"]
)

display(solution.loc["2025-26":"2028-29"])
assert solution["Annual accounting error (MW)"].abs().max() <= TOL_MW

# %% [markdown]
# ## 9. Plot the problem
#
# The FY-start named fleet overshoots Core in 2027-28. The next-boundary fleet happens to match,
# but that is evidence of annual bucketing—not permission to shift every exact retirement event.

# %%
plot = boundary.loc["2025-26":"2028-29"]
fig, ax = plt.subplots(figsize=(10, 5))
ax.plot(
    plot.index,
    plot["Named @ FY start (MW)"],
    marker="o",
    label="Named @ FY start",
    linestyle="-",
)
ax.plot(
    plot.index,
    plot["Named @ next FY boundary (MW)"],
    marker="o",
    label="Named @ next FY boundary",
    linestyle="-",
)
ax.plot(
    plot.index,
    plot["Core Capacity (MW)"],
    marker="*",
    label="Published Core Capacity",
    linestyle=":",
    color="black",
)
ax.set_title("SA / CSA / Mid-merit gas — FY-boundary mismatch")
ax.set_ylabel("MW")
ax.set_xlabel("Financial year")
ax.legend()
ax.grid(axis="y", alpha=0.25)
fig.tight_layout()
plt.show()

# %% [markdown]
# ## 10. Plot the solution
#
# Core's own annual accounting reconstructs the published capacity exactly.

# %%
fig, ax = plt.subplots(figsize=(10, 5))
ax.plot(
    solution.index,
    solution["Core Capacity (MW)"],
    marker="o",
    label="Published Core Capacity",
)
ax.plot(
    solution.index,
    solution["Core annual accounting (MW)"],
    linestyle="--",
    label="Opening + Core Built + Core Retired",
)
ax.set_title("SA / CSA / Mid-merit gas — annual aggregate solution")
ax.set_ylabel("MW")
ax.set_xlabel("Financial year")
ax.tick_params(axis="x", rotation=45)
ax.legend()
ax.grid(axis="y", alpha=0.25)
fig.tight_layout()
plt.show()

# %% [markdown]
# ## Conclusion
#
# The negative CSA residual is **not** evidence of negative New Entrant capacity.
#
# It is produced by comparing two different temporal representations:
#
# - Core's annual FY retirement bucket; and
# - the exact unit fleet active at the FY-start timestamp.
#
# For production gas buildout reconstruction:
#
# 1. use Core `Capacity`, `Dispatchable Built`, and `Dispatchable Retired` for annual aggregate
#    FY accounting;
# 2. retain exact PLEXOS dates for individual named-unit lifecycle schedules;
# 3. do not globally shift retirement dates;
# 4. do not weaken the negative-residual guard to hide a temporal mismatch.

# %%
