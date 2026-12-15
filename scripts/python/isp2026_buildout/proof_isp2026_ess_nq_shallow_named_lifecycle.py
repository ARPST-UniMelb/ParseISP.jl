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
# # ISP 2026 ESS residual accounting — NQ shallow named-lifecycle proof
#
# The published NQ shallow Core stock in FY2027-28 and FY2028-29 is fully
# explained by named 2 h batteries commissioned before the next 1 July. The
# Core lifecycle gate is:
#
# ```text
# commission < next 1 July
# ```
#
# not `commission <= FY start`. Sampling named stock at FY opening creates a
# false New Entrant residual; PLEXOS candidate eligibility remains unchanged.
#
# **Regenerate first:** run `build_isp2026_ess_residuals_matrix.py` so sibling
# `residuals_matrix.csv` exists.

# %%
from __future__ import annotations

from dataclasses import dataclass
from datetime import date, datetime
from pathlib import Path

import pandas as pd
from openpyxl import load_workbook

pd.set_option("display.width", 160)
pd.set_option("display.float_format", lambda x: f"{x:,.3f}")

CDP = "CDP4 (ODP)"
REGION = "QLD"
SUBREGION = "NQ"
DEPTH_LABEL = "Shallow utility-scale storage"
FYS = ("2026-27", "2027-28", "2028-29")
SCENARIOS = {
    1: "Slower Growth",
    2: "Step Change",
    3: "Accelerated Transition",
}
CORE_NAMES = {
    1: "2026 ISP - Slower Growth - Core.xlsx",
    2: "2026 ISP - Step Change - Core.xlsx",
    3: "2026 ISP - Accelerated Transition - Core.xlsx",
}
EXPECTED_ASSETS = {
    "Yabulu BESS": {
        "station": "Yabulu BESS",
        "commission": date(2027, 11, 1),
        "pmax": 200.0,
        "emax": 400.0,
        "subregion": "NQ",
        "technology": "Battery storage (2hrs storage)",
    },
    "GBBATT1": {
        "station": "Gawara Baya Wind Farm BESS",
        "commission": date(2029, 1, 1),
        "pmax": 104.0,
        "emax": 208.0,
        "subregion": "NQ",
        "technology": "Battery storage (2hrs storage)",
    },
    "Mt Fox BESS": {
        "station": "Mt Fox BESS",
        "commission": date(2029, 4, 1),
        "pmax": 300.0,
        "emax": 600.0,
        "subregion": "NQ",
        "technology": "Battery storage (2hrs storage)",
    },
}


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
IASR_PATH = CACHE / "2026-isp-inputs-and-assumptions-workbook.xlsm"
CORE_PATHS = {sid: CACHE / "Core scenarios" / name for sid, name in CORE_NAMES.items()}
HERE = Path(__file__).resolve().parent if "__file__" in globals() else Path.cwd()
MATRIX_PATH = HERE / "residuals_matrix.csv"

for path in (IASR_PATH, *CORE_PATHS.values(), MATRIX_PATH):
    if not path.is_file():
        raise FileNotFoundError(path)

print("IASR:", IASR_PATH.name)
print("Core:", {sid: path.name for sid, path in CORE_PATHS.items()})
print("Matrix:", MATRIX_PATH.name)


# %% [markdown]
# ## 1. Read the exact named NQ shallow batteries from IASR
#
# `Maximum capacity` owns commissioning dates and MWh. `Summary Mapping` owns
# canonical NQ subregion identity. `Seasonal ratings` supplies the FY-end Winter
# MW used by Core accounting.


# %%
@dataclass(frozen=True)
class NamedBattery:
    asset_key: str
    station: str
    technology: str
    subregion: str
    commission: date
    pmax_nameplate: float
    emax: float
    winter: dict[int, float]


def as_date(value) -> date:
    if isinstance(value, datetime):
        return value.date()
    if isinstance(value, date):
        return value
    raise TypeError(value)


wb = load_workbook(IASR_PATH, read_only=True, data_only=True)
try:
    maximum = wb["Maximum capacity"]
    maximum_rows = {
        str(row[1]).strip(): row
        for row in maximum.iter_rows(min_row=2, values_only=True)
        if row[1] in EXPECTED_ASSETS
    }

    summary = wb["Summary Mapping"]
    summary_rows = {
        str(row[2]).strip(): row
        for row in summary.iter_rows(values_only=True)
        if len(row) > 9 and row[2] in EXPECTED_ASSETS
    }

    seasonal = list(wb["Seasonal ratings"].iter_rows(values_only=True))
finally:
    wb.close()

seasonal_header = next(
    row for row in seasonal if len(row) > 34 and row[1] == "IASR ID" and row[25] == 2025
)
winter_years = [int(seasonal_header[index]) for index in range(25, 35)]
seasonal_rows = {
    str(row[1]).strip(): row
    for row in seasonal
    if len(row) > 34 and row[1] in EXPECTED_ASSETS
}

assert set(maximum_rows) == set(EXPECTED_ASSETS)
assert set(summary_rows) == set(EXPECTED_ASSETS)
assert set(seasonal_rows) == set(EXPECTED_ASSETS)

assets: dict[str, NamedBattery] = {}
for asset_key, expected in EXPECTED_ASSETS.items():
    max_row = maximum_rows[asset_key]
    map_row = summary_rows[asset_key]
    seasonal_row = seasonal_rows[asset_key]

    observed = NamedBattery(
        asset_key=asset_key,
        station=str(max_row[2]).strip(),
        technology=str(max_row[4]).strip(),
        subregion=str(map_row[6]).strip(),
        commission=as_date(max_row[8]),
        pmax_nameplate=float(max_row[6]),
        emax=float(max_row[7]),
        winter={
            winter_years[offset]: float(seasonal_row[25 + offset])
            for offset in range(len(winter_years))
        },
    )
    assert observed.station == expected["station"]
    assert observed.technology == expected["technology"]
    assert observed.subregion == expected["subregion"]
    assert observed.commission == expected["commission"]
    assert abs(observed.pmax_nameplate - expected["pmax"]) < 1e-9
    assert abs(observed.emax - expected["emax"]) < 1e-9
    assets[asset_key] = observed

source_table = pd.DataFrame(
    [
        {
            "asset_key": asset.asset_key,
            "commission": asset.commission,
            "pmax": asset.pmax_nameplate,
            "emax": asset.emax,
            "Winter 2028": asset.winter[2028],
            "Winter 2029": asset.winter[2029],
        }
        for asset in assets.values()
    ]
)
print(source_table.to_string(index=False))

assert assets["Yabulu BESS"].winter[2028] == 200.0
assert assets["GBBATT1"].winter[2029] == 104.0
assert assets["Mt Fox BESS"].winter[2029] == 300.0


# %% [markdown]
# ## 2. Prove the financial-year lifecycle boundary
#
# Core includes a named asset in financial year `YYYY-YY` when it commissions
# before the **next 1 July**. Power is then the Winter rating of the FY end year.
#
# This directly tests the failure mode in production: sampling at the FY opening
# would incorrectly omit Yabulu from FY2027-28 and Gawara Baya / Mt Fox from
# FY2028-29.


# %%
def fy_bounds(fy: str) -> tuple[date, date]:
    start_year = int(fy[:4])
    return date(start_year, 7, 1), date(start_year + 1, 7, 1)


def named_state(fy: str, *, at_fy_start: bool = False):
    start, end = fy_bounds(fy)
    boundary = start if at_fy_start else end
    selected = [asset for asset in assets.values() if asset.commission < boundary]
    winter_year = end.year
    return (
        sorted(asset.asset_key for asset in selected),
        sum(asset.winter[winter_year] for asset in selected),
        sum(asset.emax for asset in selected),
    )


expected_by_fy = {
    "2026-27": ([], 0.0, 0.0),
    "2027-28": (["Yabulu BESS"], 200.0, 400.0),
    "2028-29": (["GBBATT1", "Mt Fox BESS", "Yabulu BESS"], 604.0, 1208.0),
}

for fy, expected in expected_by_fy.items():
    observed = named_state(fy)
    print(
        f"{fy} FY-end lifecycle: assets={observed[0]}, named={observed[1]} MW / {observed[2]} MWh"
    )
    assert observed == expected

# Explicit boundary witnesses.
assert assets["Yabulu BESS"].commission >= fy_bounds("2027-28")[0]
assert assets["Yabulu BESS"].commission < fy_bounds("2027-28")[1]
assert assets["GBBATT1"].commission >= fy_bounds("2028-29")[0]
assert assets["GBBATT1"].commission < fy_bounds("2028-29")[1]
assert assets["Mt Fox BESS"].commission >= fy_bounds("2028-29")[0]
assert assets["Mt Fox BESS"].commission < fy_bounds("2028-29")[1]

# The rejected FY-start convention manufactures exactly the named omissions.
start_27 = named_state("2027-28", at_fy_start=True)
start_28 = named_state("2028-29", at_fy_start=True)
assert start_27 == ([], 0.0, 0.0)
assert start_28 == (["Yabulu BESS"], 200.0, 400.0)
print("FY-start false omission FY2027-28: 200 MW / 400 MWh")
print("FY-start false omission FY2028-29: 404 MW / 808 MWh")


# %% [markdown]
# ## 3. Core ODP is exactly the named lifecycle in all three scenarios
#
# `Storage Energy` is published in GWh, so it is converted to MWh below.


# %%
def read_core_row(path: Path, sheet: str) -> dict[str, float]:
    wb = load_workbook(path, read_only=True, data_only=True)
    try:
        ws = wb[sheet]
        header = [cell.value for cell in next(ws.iter_rows(min_row=3, max_row=3))]
        matches = [
            row
            for row in ws.iter_rows(min_row=4, values_only=True)
            if row[0] == CDP
            and row[1] == REGION
            and row[2] == SUBREGION
            and row[3] == DEPTH_LABEL
        ]
        if len(matches) != 1:
            raise AssertionError(
                f"{path.name}/{sheet}: expected one NQ shallow row, got {len(matches)}"
            )
        row = matches[0]
        multiplier = 1000.0 if sheet == "Storage Energy" else 1.0
        return {fy: float(row[header.index(fy)] or 0.0) * multiplier for fy in FYS}
    finally:
        wb.close()


core_records = []
for scenario, path in CORE_PATHS.items():
    capacity = read_core_row(path, "Storage Capacity")
    energy = read_core_row(path, "Storage Energy")
    for fy in FYS:
        _, named_mw, named_mwh = named_state(fy)
        core_records.append(
            {
                "scenario": scenario,
                "label": SCENARIOS[scenario],
                "financial_year": fy,
                "core_mw": capacity[fy],
                "named_mw": named_mw,
                "residual_mw": capacity[fy] - named_mw,
                "core_mwh": energy[fy],
                "named_mwh": named_mwh,
                "residual_mwh": energy[fy] - named_mwh,
            }
        )

core_check = pd.DataFrame(core_records)
print(core_check.to_string(index=False))
assert core_check.residual_mw.abs().max() < 1e-9
assert core_check.residual_mwh.abs().max() < 1e-9

# %% [markdown]
# ## 4. Shared residual matrix must preserve the same zero New Entrant result
#
# This cross-check ensures the common investigation builder already applies the
# same named lifecycle rule, rather than the result existing only in this
# dedicated proof.

# %%
matrix = pd.read_csv(MATRIX_PATH)
q = matrix[
    (matrix.subregion.astype(str) == SUBREGION)
    & (matrix.depth.astype(str) == "shallow")
    & (matrix.financial_year.astype(str).isin(FYS))
].copy()
q = q.sort_values(["scenario", "financial_year"])
print(
    q[
        [
            "scenario",
            "financial_year",
            "named_power",
            "named_energy",
            "power_residual",
            "energy_residual",
            "named_assets",
        ]
    ].to_string(index=False)
)

assert len(q) == len(SCENARIOS) * len(FYS)
assert q.power_residual.abs().max() < 1e-9
assert q.energy_residual.abs().max() < 1e-9
for row in q.itertuples():
    expected_assets = set(expected_by_fy[str(row.financial_year)][0])
    observed_assets = (
        set() if pd.isna(row.named_assets) else set(str(row.named_assets).split(";"))
    )
    assert observed_assets == expected_assets

# %% [markdown]
# ## 5. Conclusion
#
# | Finding | Evidence |
# |---|---|
# | FY2027-28 NQ shallow is named, not New Entrant | Yabulu BESS = **200 MW / 400 MWh**, commission 2027-11-01 |
# | FY2028-29 NQ shallow is named, not New Entrant | Yabulu + GBBATT1 + Mt Fox = **604 MW / 1,208 MWh** |
# | Core lifecycle convention | include named assets when `commission < next 1 July` |
# | Rejected convention | FY-start sampling manufactures **200/400** then **404/808** false residuals |
# | All three ODP scenarios | Core-minus-named residual = **0 MW / 0 MWh** in all tested FYs |
#
# Product implication: keep the strict PLEXOS New Entrant buildability gate. A
# positive NQ shallow residual created by FY-start named-state sampling is an
# upstream named-accounting error, not evidence that the PLEXOS gate should be
# weakened.

# %%
print("NQ shallow named-lifecycle proof: CLOSED.")
