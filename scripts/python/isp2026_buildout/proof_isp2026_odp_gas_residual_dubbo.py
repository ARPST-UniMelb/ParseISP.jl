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
# # ISP 2026 ODP gas buildout — Dubbo residual attribution and timing proof
#
# This is a focused companion to `proof_isp2026_odp_gas_residual.py`.
#
# ## Evidence question
#
# The published 2026 IASR, the final 2026 Core outlook, and the Dubbo project factsheet do not
# describe one consistent capacity/timing trajectory. This proof separates asset-level evidence
# from the aggregate Core capacity control.
#
# IASR source tables identify:
#
# ```text
# IASR ID             Dubbo GT
# station             Dubbo Firming Power Station
# status              Anticipated
# technology          OCGT (small GT)
# fuel                Gas
# subregion           CNSW
# Maximum capacity    57 MW
# commissioning       1 Jul 2025
# ```
#
# The final Core `NSW / CNSW / Flexible gas` aggregate outlook is:
#
# ```text
# FY 2025-26     0 MW
# FY 2026-27   180 MW
# FY 2032-33   180 MW
# ```
#
# `Dispatchable Built` also reports 180 MW from FY 2026-27. The Core rows are keyed by CDP,
# region, subregion, technology, and financial year. They do not identify Dubbo or any other
# project.
#
# The IASR `Seasonal ratings` table carries a third trajectory: 0 -> 60 -> 120 -> 180. Its
# terminal 180 MW value matches the Core aggregate in FY 2032-33, which supports a Dubbo
# attribution. The earlier Core values do not match Dubbo's asset-level timing.
#
# Squadron Energy's factsheet says the approved project was 64 MW and describes a requested
# modification to 180 MW. Its indicative timeline lists commercial operations in 2028/29; it does
# not establish when the modified 180 MW capacity would be available or give an annual Core series.
#
# ## Interpretation boundary
#
# ```text
# terminal attribution           Dubbo is the strongest asset-level explanation for 180 MW
# annual timing                  unresolved between IASR, Core, and project evidence
# aggregate Core gap              not automatically New Entrant residual
# raw IASR fields                preserve for provenance
# ```
#
# Script rules: requested years begin at 2026; dates before 1 July 2026 use the model boundary;
# static capability is the maximum of installed MW and all seasonal ratings. The external
# factsheet places commercial operation later; the proof reproduces the ISP representation.

# %%
from __future__ import annotations

from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd
from openpyxl import load_workbook

try:
    from IPython.display import display
except ImportError:
    display = print

pd.set_option("display.max_columns", 60)
pd.set_option("display.width", 200)
pd.set_option("display.float_format", lambda x: f"{x:,.6f}")

# %% [markdown]
# ## 1. Configuration

# %%
DUBBO_KEY = "Dubbo GT"
REGION = "NSW"
SUBREGION = "CNSW"
CORE_TECHNOLOGY = "Flexible gas"
CDP = "CDP4 (ODP)"
SCENARIOS = ("Slower Growth", "Step Change", "Accelerated Transition")
TOL_MW = 1e-5
MIN_REQUESTED_YEAR = 2026
ISP2026_MODEL_START = pd.Timestamp("2026-07-01")
IASR_WORKBOOK_NAME = "2026-isp-inputs-and-assumptions-workbook.xlsm"
DUBBO_FACTSHEET_URL = (
    "https://squadronenergy.com/wp-content/uploads/2025/11/"
    "DFPS-01-Factsheet-A4-20250812-WEB.pdf"
)


def effective_commissioning_date(value) -> pd.Timestamp:
    """Apply the ISP 2026 model boundary to a source commissioning date."""
    return max(pd.Timestamp(value), ISP2026_MODEL_START)


def static_capacity_mw(installed_mw, seasonal_values) -> float:
    """Derive static capability from installed MW and available seasonal ratings."""
    values = [] if pd.isna(installed_mw) else [float(installed_mw)]
    values.extend(float(value) for value in seasonal_values if pd.notna(value))
    if not values:
        raise ValueError("No installed or seasonal capacity is available")
    return max(values)


pisp_downloads_dir = Path("../../../data/ISP26/pisp-downloads")


def first_existing(*paths: Path) -> Path:
    for path in paths:
        if path.exists():
            return path
    raise FileNotFoundError(
        "Could not find any of:\n" + "\n".join(str(p) for p in paths)
    )


INPUTS_PATH = first_existing(
    pisp_downloads_dir / IASR_WORKBOOK_NAME,
    Path("/mnt/data") / IASR_WORKBOOK_NAME,
).resolve()


def core_path(scenario: str) -> Path:
    filename = f"2026 ISP - {scenario} - Core.xlsx"
    return first_existing(
        pisp_downloads_dir / "Core Scenarios" / filename,
        pisp_downloads_dir / "Core scenarios" / filename,
        Path("/mnt/data") / filename,
    ).resolve()


print("Inputs:", INPUTS_PATH.name)
print("Dubbo factsheet:", DUBBO_FACTSHEET_URL)
for scenario in SCENARIOS:
    print(f"Core {scenario}:", core_path(scenario).name)

# %% [markdown]
# ## Source files and table contracts
#
# The IASR source is `2026-isp-inputs-and-assumptions-workbook.xlsm`.
#
# The proof uses these IASR tables:
#
# - `Summary Mapping`, rows 7:732, columns C, D, E, F, G, J, and M for IASR ID, station,
#   technology, region, subregion, status, and fuel;
# - `Maximum capacity`, rows 11:736, columns B, G, I, and J for IASR ID, installed capacity,
#   commissioning date, and policy; and
# - `Seasonal ratings`, `B43:AI770`, where row 43 labels the three blocks and row 44 contains
#   state-specific year headers. Column B identifies the IASR asset; F:O, P:Y, and Z:AI contain
#   Summer Peak, Summer Typical, and Winter ratings.
#
# Each Core scenario source is `2026 ISP - <scenario> - Core.xlsx`. The proof reads
# `Capacity!A3:AC7737` and `Dispatchable Built!A3:AB6058`. Both tables use `CDP`, `Region`,
# `Subregion`, and `Technology` as their row keys, followed by financial-year MW columns. They
# contain no project or station identifier.
#
# The [Squadron Energy Dubbo Firming Power Station factsheet](https://squadronenergy.com/wp-content/uploads/2025/11/DFPS-01-Factsheet-A4-20250812-WEB.pdf) says the approved project was 64 MW and describes
# a requested modification to 180 MW. Its indicative timeline lists commercial operations in
# 2028/29. It is project evidence, not a Core row or an IASR annual rating series.

# %% [markdown]
# ## 3. Read Dubbo's raw IASR identity and capacity evidence
#
# `Summary Mapping` owns identity/classification/location/status.
# `Maximum capacity` supplies the published 57 MW nameplate value and 1 Jul 2025 commissioning
# date.
#
# Nothing is overridden yet.


# %%
def read_dubbo_raw() -> dict:
    wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)

    summary = None
    ws = wb["Summary Mapping"]
    for source_row, row in enumerate(
        ws.iter_rows(min_row=7, max_row=732, values_only=True), start=7
    ):
        if row[2] == DUBBO_KEY:
            summary = {
                "summary_mapping_row": source_row,
                "asset_key": row[2],
                "station": row[3],
                "technology": row[4],
                "region": row[5],
                "subregion": row[6],
                "status": row[9],
                "fuel": row[12],
            }
            break
    if summary is None:
        raise KeyError(f"Could not find {DUBBO_KEY!r} in Summary Mapping")

    maximum = None
    ws = wb["Maximum capacity"]
    for source_row, row in enumerate(
        ws.iter_rows(min_row=11, max_row=736, values_only=True), start=11
    ):
        if row[1] == DUBBO_KEY:
            maximum = {
                "maximum_capacity_row": source_row,
                "iasr_capacity_mw": float(row[6]),
                "iasr_commissioning_date": pd.Timestamp(row[8]),
                "policy": row[9],
            }
            break
    if maximum is None:
        raise KeyError(f"Could not find {DUBBO_KEY!r} in Maximum capacity")

    wb.close()
    return {**summary, **maximum}


dubbo = read_dubbo_raw()
display(pd.DataFrame([dubbo]).T.rename(columns={0: "value"}))

# Guard the exact source state used by this proof.
assert dubbo["asset_key"] == "Dubbo GT"
assert dubbo["station"] == "Dubbo Firming Power Station"
assert dubbo["technology"] == "OCGT (small GT)"
assert dubbo["fuel"] == "Gas"
assert dubbo["region"] == "NSW"
assert dubbo["subregion"] == "CNSW"
assert dubbo["status"] == "Anticipated"
assert abs(dubbo["iasr_capacity_mw"] - 57.0) <= TOL_MW
assert dubbo["iasr_commissioning_date"] == pd.Timestamp("2025-07-01")


def read_named_cnsw_gas_assets() -> pd.DataFrame:
    """Return named CNSW gas assets from the IASR Summary Mapping table."""
    wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)
    ws = wb["Summary Mapping"]
    records = []
    for source_row, row in enumerate(
        ws.iter_rows(min_row=7, max_row=732, values_only=True), start=7
    ):
        if row[5] != REGION or row[6] != SUBREGION or row[12] != "Gas":
            continue
        records.append(
            {
                "source_row": source_row,
                "asset_key": row[2],
                "station": row[3],
                "technology": row[4],
                "status": row[9],
            }
        )
    wb.close()
    return pd.DataFrame(
        records,
        columns=["source_row", "asset_key", "station", "technology", "status"],
    )


named_cnsw_gas = read_named_cnsw_gas_assets()
display(named_cnsw_gas)
assert set(named_cnsw_gas["asset_key"]) == {DUBBO_KEY}

# %% [markdown]
# ## 4. Read Dubbo's IASR Seasonal Ratings trajectory
#
# `Maximum capacity` itself warns that dispatch limits are supplied by `Seasonal ratings`.
# The Dubbo row in that table does **not** behave like a 57 MW unit available from 1 Jul 2025.
#
# Row 44 labels Summer Peak/Typical with financial years (`2025-26` to `2034-35`) and Winter
# with calendar years (`2025` to `2034`). `Seasonal ratings!B6` defines Winter as June–August and
# says ratings continue beyond `2034-35` until retirement. The proof preserves the header labels
# in `rating_year` instead of converting Winter years into financial years.


# %%
def read_dubbo_seasonal_ratings() -> pd.DataFrame:
    wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)
    ws = wb["Seasonal ratings"]

    header_years = [cell.value for cell in ws[44]]
    # block_names = [cell.value for cell in ws[43]]

    dubbo_row = None
    source_row = None
    for i, row in enumerate(
        ws.iter_rows(min_row=45, max_row=770, values_only=True), start=45
    ):
        if row[1] == DUBBO_KEY:
            dubbo_row = row
            source_row = i
            break
    if dubbo_row is None:
        raise KeyError(f"Could not find {DUBBO_KEY!r} in Seasonal ratings")

    records = []
    blocks = [
        ("Summer Peak", 5, 15, 6),
        ("Summer Typical", 15, 25, 16),
        ("Winter", 25, 35, 26),
    ]
    for block, start, stop, block_column in blocks:
        observed_block = ws.cell(row=43, column=block_column).value
        if observed_block != block:
            raise ValueError(
                f"Expected {block!r} at Seasonal ratings row 43, column {block_column}; "
                f"observed {observed_block!r}"
            )
        for col in range(start, stop):
            header_year = header_years[col]
            value = dubbo_row[col]
            if header_year is None:
                continue
            records.append(
                {
                    "source_row": source_row,
                    "rating": block,
                    "rating_year": str(header_year),
                    "rating_mw": float(value or 0.0),
                }
            )
    wb.close()
    return pd.DataFrame(records)


seasonal = read_dubbo_seasonal_ratings()
seasonal_wide = seasonal.pivot(
    index="rating_year", columns="rating", values="rating_mw"
)
display(seasonal[["rating", "rating_year", "rating_mw"]])

dubbo["effective_commissioning_date"] = effective_commissioning_date(
    dubbo["iasr_commissioning_date"]
)
dubbo["seasonal_max_mw"] = float(seasonal["rating_mw"].max())
dubbo["static_capacity_mw"] = static_capacity_mw(
    dubbo["iasr_capacity_mw"], seasonal["rating_mw"]
)
display(
    pd.DataFrame(
        [
            {
                "raw_installed_capacity_mw": dubbo["iasr_capacity_mw"],
                "seasonal_max_mw": dubbo["seasonal_max_mw"],
                "static_capacity_mw": dubbo["static_capacity_mw"],
                "raw_commissioning_date": dubbo["iasr_commissioning_date"],
                "effective_commissioning_date": dubbo["effective_commissioning_date"],
            }
        ]
    )
)
assert dubbo["effective_commissioning_date"] == ISP2026_MODEL_START
assert abs(dubbo["static_capacity_mw"] - 180.0) <= TOL_MW

# %% [markdown]
# ## 5. Read the final Core CNSW Flexible-gas aggregate across all scenarios
#
# This checks whether the released scenarios share the same aggregate trajectory. Core does not
# assign that capacity to Dubbo by name.
#
# The Core `Capacity` and `Dispatchable Built` sheets expose aggregate rows, not project rows.
# The matching keys are `CDP`, `Region`, `Subregion`, and `Technology`; financial years are the
# remaining MW columns.


# %%
def _is_financial_year(value) -> bool:
    return (
        isinstance(value, str)
        and len(value) == 7
        and value[4] == "-"
        and value[:4].isdigit()
        and value[5:].isdigit()
    )


def read_matching_core_rows(wb, scenario: str, sheet_name: str) -> pd.DataFrame:
    ws = wb[sheet_name]
    header = [cell.value for cell in ws[3]]
    year_cols = {
        i: value for i, value in enumerate(header) if _is_financial_year(value)
    }
    records = []
    for source_row, row in enumerate(
        ws.iter_rows(min_row=4, values_only=True), start=4
    ):
        if row[1] != REGION or row[2] != SUBREGION or row[3] != CORE_TECHNOLOGY:
            continue
        record = {
            "scenario": scenario,
            "source_row": source_row,
            "CDP": row[0],
        }
        for i, fy in year_cols.items():
            record[fy] = float(row[i] or 0.0)
        records.append(record)
    return pd.DataFrame(records)


capacity_rows = []
built_rows = []
for scenario in SCENARIOS:
    wb = load_workbook(core_path(scenario), read_only=True, data_only=True)
    capacity_rows.append(read_matching_core_rows(wb, scenario, "Capacity"))
    built_rows.append(read_matching_core_rows(wb, scenario, "Dispatchable Built"))
    wb.close()

all_capacity = pd.concat(capacity_rows, ignore_index=True)
all_built = pd.concat(built_rows, ignore_index=True)

summary_records = []
for scenario in SCENARIOS:
    c = all_capacity[all_capacity["scenario"] == scenario]
    b = all_built[all_built["scenario"] == scenario]
    summary_records.append(
        {
            "scenario": scenario,
            "capacity_rows": len(c),
            "Capacity 2025-26 distinct": sorted(c["2025-26"].unique().tolist()),
            "Capacity 2026-27 distinct": sorted(c["2026-27"].unique().tolist()),
            "Built 2026-27 distinct": sorted(b["2026-27"].unique().tolist()),
        }
    )

core_cross_path = pd.DataFrame(summary_records)
display(core_cross_path)

# Final-Core guard: every released matching row has the same near-term fixed trajectory.
assert (all_capacity["2025-26"].abs() <= TOL_MW).all()
assert ((all_capacity["2026-27"] - 180.0).abs() <= TOL_MW).all()
assert ((all_built["2026-27"] - 180.0).abs() <= TOL_MW).all()

# %% [markdown]
# ## 6. Show why raw installed capacity alone does not reconcile Core
#
# Treating the 57 MW / 1 Jul 2025 IASR row as the full Core named contribution would give:
#
# ```text
# FY 2025-26: Core 0 - named 57 = -57 MW
# FY 2026-27: Core 180 - named 57 = +123 MW
# ```
#
# The source record therefore needs a separate Core-accounting interpretation. The next section
# checks whether the generic status-aware rule reproduces the released fixed contribution without
# an asset-name capacity or build-year constant.

# %%
step_capacity = all_capacity[
    (all_capacity["scenario"] == "Step Change") & (all_capacity["CDP"] == CDP)
].iloc[0]
step_built = all_built[
    (all_built["scenario"] == "Step Change") & (all_built["CDP"] == CDP)
].iloc[0]

problem = pd.DataFrame(
    {
        "Core Capacity (MW)": [step_capacity["2025-26"], step_capacity["2026-27"]],
        "Raw IASR named Dubbo (MW)": [57.0, 57.0],
    },
    index=["2025-26", "2026-27"],
)
problem["Naive residual (MW)"] = (
    problem["Core Capacity (MW)"] - problem["Raw IASR named Dubbo (MW)"]
)
display(problem)

assert abs(problem.loc["2025-26", "Naive residual (MW)"] + 57.0) <= TOL_MW
assert abs(problem.loc["2026-27", "Naive residual (MW)"] - 123.0) <= TOL_MW

# %% [markdown]
# ## 7. Compare the former Dubbo-specific and generic Core residuals
#
# The previous implementation assigned Dubbo 180 MW and Core build year 2026 with an asset-specific
# rule. The generic path derives 180 MW from `max(installed, seasonal)` and aligns the opening Core
# gap to the first cumulative `Dispatchable Built` bucket that can contain it. Compare their named
# capacity and New Entrant residual trajectories over every Core financial year.


# %%
def unique_core_row(frame: pd.DataFrame, scenario: str) -> pd.Series:
    rows = frame[(frame["scenario"] == scenario) & (frame["CDP"] == CDP)]
    if len(rows) != 1:
        raise ValueError(
            f"Expected one CDP4 (ODP) Core row for {scenario}; found {len(rows)}"
        )
    return rows.iloc[0]


residual_comparisons = []
generic_trajectories = {}
for scenario in SCENARIOS:
    capacity_row = unique_core_row(all_capacity, scenario)
    built_row = unique_core_row(all_built, scenario)
    financial_years = sorted(fy for fy in capacity_row.index if _is_financial_year(fy))
    opening_fy = financial_years[0]
    opening_year = int(opening_fy[:4])
    opening_core_mw = float(capacity_row[opening_fy])
    source_is_opening_active = dubbo["iasr_commissioning_date"] <= pd.Timestamp(
        opening_year, 7, 1
    )
    opening_named_mw = dubbo["static_capacity_mw"] if source_is_opening_active else 0.0
    opening_gap_mw = opening_named_mw - opening_core_mw
    if opening_gap_mw < -TOL_MW:
        raise AssertionError(
            f"Opening named capacity is below Core for {scenario}: "
            f"named={opening_named_mw}, Core={opening_core_mw}"
        )

    alignment_year = None
    if opening_gap_mw > TOL_MW:
        for fy in financial_years[1:]:
            if (
                int(fy[:4]) > opening_year
                and float(built_row[fy]) + TOL_MW >= opening_gap_mw
            ):
                alignment_year = int(fy[:4])
                break
        if alignment_year is None:
            raise AssertionError(
                f"Core Dispatchable Built cannot align the opening gap for {scenario}"
            )

    prior_special_named = pd.Series(
        {fy: 180.0 if int(fy[:4]) >= 2026 else 0.0 for fy in financial_years},
        dtype=float,
    )
    generic_named = pd.Series(
        {
            fy: opening_core_mw
            + (
                opening_gap_mw
                if alignment_year is not None and int(fy[:4]) >= alignment_year
                else 0.0
            )
            for fy in financial_years
        },
        dtype=float,
    )
    core_capacity_series = pd.Series(
        {fy: float(capacity_row[fy]) for fy in financial_years}, dtype=float
    )
    core_built_series = pd.Series(
        {fy: float(built_row.get(fy, 0.0)) for fy in financial_years}, dtype=float
    )
    prior_special_residual = core_capacity_series - prior_special_named
    generic_residual = core_capacity_series - generic_named
    prior_special_new_entrant_built = (
        core_built_series - prior_special_named.diff().fillna(0.0).cumsum()
    )
    generic_new_entrant_built = (
        core_built_series - generic_named.diff().fillna(0.0).cumsum()
    )
    residual_comparisons.append(
        {
            "scenario": scenario,
            "generic_alignment_FY": alignment_year,
            "Core years compared": len(financial_years),
            "maximum named-capacity difference (MW)": float(
                (prior_special_named - generic_named).abs().max()
            ),
            "maximum New Entrant residual difference (MW)": float(
                (prior_special_residual - generic_residual).abs().max()
            ),
            "maximum New Entrant Built difference (MW)": float(
                (prior_special_new_entrant_built - generic_new_entrant_built)
                .abs()
                .max()
            ),
        }
    )
    generic_trajectories[scenario] = generic_residual

residual_comparison = pd.DataFrame(residual_comparisons).set_index("scenario")
display(residual_comparison)
assert (residual_comparison["generic_alignment_FY"] == 2026).all()
assert (
    residual_comparison[
        [
            "maximum named-capacity difference (MW)",
            "maximum New Entrant residual difference (MW)",
            "maximum New Entrant Built difference (MW)",
        ]
    ]
    .abs()
    .to_numpy()
    <= TOL_MW
).all()

# %% [markdown]
# ## 8. Compare Dubbo asset evidence with the Core aggregate
#
# The Core rows remain aggregate. Compare Dubbo's asset-level seasonal series with Core's aggregate
# controls, then keep attribution and annual timing as separate claims.


# %%
years = [
    "2026-27",
    "2027-28",
    "2028-29",
    "2029-30",
    "2030-31",
    "2031-32",
    "2032-33",
]
core_plot = pd.Series({fy: float(step_capacity[fy]) for fy in years})
built_plot = pd.Series({fy: float(step_built.get(fy, float("nan"))) for fy in years})
seasonal_plot = seasonal_wide["Summer Peak"].reindex(years)
raw_maximum = pd.Series(57.0, index=years)
derived_static = pd.Series(dubbo["static_capacity_mw"], index=years)

comparison = pd.DataFrame(
    {
        "Core Capacity aggregate (MW)": core_plot,
        "Core Dispatchable Built aggregate (MW)": built_plot,
        "Dubbo IASR Summer Peak (MW)": seasonal_plot,
        "IASR Maximum capacity metadata (MW)": raw_maximum,
        "Derived static capacity (MW)": derived_static,
    }
)
comparison["Core Capacity minus Dubbo IASR (MW)"] = (
    comparison["Core Capacity aggregate (MW)"]
    - comparison["Dubbo IASR Summer Peak (MW)"]
)
display(comparison)

# The terminal equality supports the asset-level Dubbo attribution. Earlier positive gaps are
# aggregate timing/reconciliation evidence, not automatic New Entrant capacity.
assert abs(comparison.loc["2032-33", "Core Capacity minus Dubbo IASR (MW)"]) <= TOL_MW
assert (
    comparison.loc[
        ["2026-27", "2028-29", "2031-32"], "Core Capacity minus Dubbo IASR (MW)"
    ]
    > TOL_MW
).all()

# %% [markdown]
# ## 9. Show the asset-level and aggregate trajectories
#
# This plot distinguishes static metadata, Dubbo's asset-level seasonal ratings, and aggregate
# Core controls:
#
# - IASR `Maximum capacity`: 57 MW metadata with a 1 Jul 2025 source date;
# - derived static capacity: `max(57 MW, seasonal ratings)` = 180 MW;
# - IASR `Seasonal ratings`: Dubbo-specific 0 -> 60 -> 120 -> 180 MW series;
# - Core `Capacity`: aggregate 0 -> 180 MW from FY 2026-27;
# - Core `Dispatchable Built`: the aggregate built control, not a project assignment.
#
# The factsheet's requested 180 MW modification is not plotted as an annual series because it does
# not publish one.

# %%
fig, ax = plt.subplots(figsize=(11, 5))
ax.plot(
    years, core_plot, marker="o", label="Core Capacity: CNSW Flexible gas aggregate"
)
ax.plot(
    years,
    built_plot,
    linestyle="--",
    label="Core Dispatchable Built: aggregate control",
)
ax.plot(
    years, raw_maximum, linestyle=":", label="IASR Maximum capacity metadata (57 MW)"
)
ax.plot(years, derived_static, linestyle="-.", label="Derived static capacity (180 MW)")
ax.plot(years, seasonal_plot, marker="o", label="IASR Seasonal rating: Summer Peak")
ax.set_title("Dubbo GT — asset-level and aggregate capacity representations")
ax.set_ylabel("MW")
ax.set_xlabel("Financial year")
ax.tick_params(axis="x", rotation=45)
ax.legend()
ax.grid(axis="y", alpha=0.25)
fig.tight_layout()
plt.show()

# %% [markdown]
# ## 10. Production-note template
#
# The production representation separates static physical capability from Core accounting.
# Named static capacity uses the maximum of IASR installed MW and all seasonal ratings. Core
# accounting uses installed MW for Existing and Additional assets, and static MW for Committed and
# Anticipated assets. The external project timeline does not set the ISP model's accounting date.
#
# The external factsheet describes an approved 64 MW project and a requested modification to
# 180 MW, with indicative commercial operation in 2028/29. Core remains an aggregate source and
# does not identify Dubbo by name. Seasonal-by-financial-year residual accounting remains separate.

# %% [markdown]
# ## Conclusion
#
# The generic status-aware rule reproduces the existing CNSW Flexible-gas named-capacity and New
# Entrant residual trajectories across all three Core scenarios. For Dubbo, 57 MW installed and a
# 180 MW seasonal maximum give 180 MW static capacity. The generic opening alignment assigns that
# capacity to the FY 2026-27 Core Built bucket, with zero residual difference from the prior
# asset-specific result across the source financial years in each scenario.
#
# The released 2026 IASR has six named future thermal assets (Committed or Anticipated). Dubbo is
# the only one whose seasonal maximum increases its installed MW. The other 30 of 31 thermal
# capacity increases are Existing assets, so their Core accounting remains at source installed MW.
#
# The Core 180 MW aggregate is consistent with Dubbo's 180 MW terminal seasonal rating, but Core
# itself does not identify the project. The external factsheet distinguishes the approved 64 MW
# project from the requested 180 MW modification and lists commercial operations in 2028/29.
# Neither source establishes that the modified project was operating on 1 July 2026.

# %%
