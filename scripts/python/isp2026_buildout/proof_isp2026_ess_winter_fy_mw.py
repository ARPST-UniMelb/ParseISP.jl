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
# ---

# %% [markdown]
# # ISP 2026 ESS residual — named storage MW → Winter of the FY end year
#
# Residual: $\mathrm{residual} = \mathrm{Core} - \mathrm{named}$.
#
# ```text
# Core FY2026-27 named storage MW → Winter 2027
# Core FY2027-28 named storage MW → Winter 2028
# ```
#
# Storage-specific capability year (PLEXOS Max Power on 1 July of the FY end
# year). Generator/REZ Core FY stays 1 July of the start year. Same-index
# Typical/Winter columns are start-year aligned (`2026-27` beside `2026`).
# Same-year Winter created the 15 one-sided rows. Waratah is zero only in FY2026-27.
# BB2 stays a shallow Core-depth exception; Winter 2027 already has 240 MW.
# Published Winter `0` stays `0`.
#
# **Regenerate first:** `build_isp2026_ess_residuals_matrix.py`.

# %%
from __future__ import annotations

import os
import subprocess
import warnings
from pathlib import Path

import pandas as pd
from openpyxl import load_workbook

pd.set_option("display.width", 160)
pd.set_option("display.float_format", lambda x: f"{x:,.3f}")
warnings.filterwarnings(
    "ignore",
    message=r"Data Validation extension is not supported.*",
    category=UserWarning,
    module=r"openpyxl\.worksheet\._reader",
)

FY26 = "2026-27"
FY27 = "2027-28"


def find_project_root() -> Path:
    starts = [Path.cwd().resolve()]
    if "__file__" in globals():
        starts.insert(0, Path(__file__).resolve().parent)
    seen: set[Path] = set()
    for start in starts:
        for cand in (start, *start.parents):
            if cand in seen:
                continue
            seen.add(cand)
            if (cand / "data" / "ISP26" / "pisp-downloads").is_dir():
                return cand
    raise FileNotFoundError("Could not locate project root")


def locate(path: Path) -> Path:
    if path.exists():
        return path
    raise FileNotFoundError(path)


PROJECT_ROOT = find_project_root()
julia_project_path = Path(
    os.environ.get("PARSEISP_2026_JULIA_PROJECT", str(PROJECT_ROOT))
)
if not julia_project_path.is_absolute():
    julia_project_path = PROJECT_ROOT / julia_project_path
JULIA_PROJECT_ROOT = julia_project_path.resolve()
if not (JULIA_PROJECT_ROOT / "Project.toml").is_file():
    raise FileNotFoundError("Configured Julia project must contain Project.toml")
pisp = PROJECT_ROOT / "data" / "ISP26" / "pisp-downloads"
INPUTS_PATH = locate(pisp / "2026-isp-inputs-and-assumptions-workbook.xlsm")
TIMESLICE_PATH = locate(
    pisp
    / "Traces"
    / "2026 ISP Timeslice traces"
    / "timeslice"
    / "timeslice_RefYear5000.parquet"
)
_here = Path(__file__).resolve().parent if "__file__" in globals() else Path.cwd()
AGG_PATH = locate(_here / "ess_aggregate_residuals.csv")
MATRIX_PATH = locate(_here / "residuals_matrix.csv")
NAMED_PATH = locate(_here / "named_utility_storage.csv")
print("Inputs:   ", INPUTS_PATH.relative_to(PROJECT_ROOT).as_posix())
print("Timeslice:", TIMESLICE_PATH.relative_to(PROJECT_ROOT).as_posix())

# %% [markdown]
# ## 1. Timeslice — 1 July is Winter

# %%
script = f"""
using Parquet2, DataFrames, Dates
df = DataFrame(Parquet2.Dataset("{TIMESLICE_PATH.as_posix()}"))
df.date = Date.(df.DATETIME, dateformat"d/m/y")
function flag(d)
    sub = df[(df.NAME .== "NSW Winter") .& (df.date .<= d), :]
    return nrow(sub) == 0 ? missing : last(sub.TIMESLICE)
end
for y in 2026:2028
    d = Date(y, 7, 1)
    w = flag(d)
    println(d, " NSW Winter=", w)
    w == -1 || error("expected Winter on")
end
"""
out = subprocess.check_output(
    ["julia", f"--project={JULIA_PROJECT_ROOT}", "-e", script],
    text=True,
)
print(out)
assert "2026-07-01 NSW Winter=-1" in out

# %% [markdown]
# ## 2. Seasonal ratings — named storage MW uses Winter of the FY end year
#
# Typical/Peak headers are FY. Winter headers are `2025, 2026, 2027, …`.
# Core FY2026-27 uses Winter **2027**. Same-year Winter 2026 is the wrong join.

# %%
wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)
ws = wb["Seasonal ratings"]
rows = list(ws.iter_rows(min_row=40, values_only=True))
wb.close()
header = next(r for r in rows if r[1] == "IASR ID" and r[15] == "2025-26")
typical_fys = [str(header[15 + j]) for j in range(10)]
winter_years = [int(header[25 + j]) for j in range(10)]
assert typical_fys[1] == FY26
assert winter_years == list(range(2025, 2035))
assert winter_years[1] == 2026
print("Typical FY:", typical_fys)
print("Winter yr: ", winter_years)


def winter_row(station: str) -> dict[int, float]:
    for r in rows:
        if r[2] == station or r[1] == station:
            return {
                winter_years[j]: float(r[25 + j])
                for j in range(10)
                if isinstance(r[25 + j], (int, float))
            }
    raise KeyError(station)


bb2 = winter_row("Eraring Big Battery 2")
brendale = winter_row("Brendale BESS")
vbb = winter_row("Victorian Big Battery")
boulder = winter_row("Bouldercombe Battery project")
waratah = winter_row("Waratah Super Battery")
mortlake = winter_row("Mortlake Battery")
print("BB2      W2026", bb2[2026], "W2027", bb2[2027])
print("Mortlake W2026", mortlake[2026], "W2027", mortlake[2027])
print("Waratah  W2026", waratah[2026], "W2027", waratah[2027])
assert bb2[2026] == 0.0
assert bb2[2027] == 240.0
assert mortlake[2026] == 250.0
assert mortlake[2027] == 300.0
assert waratah[2026] == 0.0
assert waratah[2027] == 150.0

# %% [markdown]
# ## 3. Matrix — end-year Winter; WNV FY2026-27 exact; hard aggregate 0
#
# WNV Core 910.2 = Winter 2027 named sum. Winter 2026 was 860.2 (Mortlake 250).
# SNW FY2026-27 stays 815 / 5950 with Waratah's zero override and BB2 shallow.

# %%
n = pd.read_csv(NAMED_PATH)
m = pd.read_csv(MATRIX_PATH)
agg = pd.read_csv(AGG_PATH)
waratah_n = n[n.asset_key == "WTAHB1"]
assert len(waratah_n) == 1
assert waratah_n.iloc[0].depth == "shallow"
assert abs(float(waratah_n.iloc[0].emax) - 1679.0) < 1e-9
assert abs(waratah[2028] - 150.0) < 1e-9
assert abs(waratah[2030] - 850.2) < 1e-9
bb2_n = n[n.asset_key == "Eraring Big Battery 2"].iloc[0]
assert bb2_n.depth == "shallow"
assert abs(float(bb2_n.pmax) - 240.0) < 1e-9

for sc in (1, 2, 3):
    snw = agg[
        (agg.scenario == sc) & (agg.subregion == "SNW") & (agg.financial_year == FY26)
    ].iloc[0]
    print(
        f"sc{sc} SNW FY2026-27 named {snw.named_total_mw} / {snw.named_total_mwh} "
        f"class={snw.aggregate_class}"
    )
    assert abs(float(snw.named_total_mw) - 815.0) < 1e-6
    assert abs(float(snw.named_total_mwh) - 5950.0) < 1e-6
    assert abs(float(snw.aggregate_residual_mw)) < 1e-6
    assert abs(float(snw.aggregate_residual_mwh)) < 1e-6

    shallow = m[
        (m.scenario == sc)
        & (m.subregion == "SNW")
        & (m.depth == "shallow")
        & (m.financial_year == FY26)
    ].iloc[0]
    assert "Eraring Big Battery 2" in str(shallow.named_assets)
    for fy in ("2027-28", "2028-29", "2029-30"):
        later = agg[
            (agg.scenario == sc) & (agg.subregion == "SNW") & (agg.financial_year == fy)
        ].iloc[0]
        assert (
            abs(float(later.named_total_mw) - (815.0 + waratah[int(fy[:4]) + 1])) < 1e-6
        )
        assert abs(float(later.named_total_mwh) - (5950.0 + 1679.0)) < 1e-6
        later_shallow = m[
            (m.scenario == sc)
            & (m.subregion == "SNW")
            & (m.depth == "shallow")
            & (m.financial_year == fy)
        ].iloc[0]
        assert (
            abs(
                float(later_shallow.energy_residual)
                - 2.0 * float(later_shallow.power_residual)
            )
            < 1e-6
        )

ones = agg[agg.aggregate_class == "one_sided"]
hard_neg = agg[
    (agg.aggregate_class == "negative")
    & ((agg.aggregate_residual_mw.abs() > 1) | (agg.aggregate_residual_mwh.abs() > 1))
]
print(f"aggregate one-sided={len(ones)} hard-negative={len(hard_neg)}")
print("one-sided by subregion:\n", ones.groupby("subregion").size().to_string())
assert len(ones) == 0
assert len(agg[agg.aggregate_class == "negative"]) == 0
assert (
    abs(
        float(
            agg[
                (agg.scenario == 2)
                & (agg.subregion == "WNV")
                & (agg.financial_year == FY26)
            ]
            .iloc[0]
            .named_total_mw
        )
        - 910.2
    )
    < 1e-6
)


# %% [markdown]
# ## 3b. End-year Winter restores first-year named stock
#
# Same-year Winter zeroed FY2026-27 CNSW/Kidston/Goulburn. End-year Winter
# 2027 matches Core. Named Core-accounting depths are in
# `CORE_ACCOUNTING_DEPTH_BY_STATION`.


# %%
def depth_row(sub, depth, fy, sc=1):
    return m[
        (m.scenario == sc)
        & (m.subregion == sub)
        & (m.depth == depth)
        & (m.financial_year == fy)
    ].iloc[0]


cnsw26 = depth_row("CNSW", "shallow", FY26)
assert abs(float(cnsw26.named_power) - 492.0) < 1e-6
assert abs(float(cnsw26.named_energy) - 1051.0) < 1e-6
kid26 = depth_row("NQ", "medium", FY26)
assert abs(float(kid26.named_power) - 250.0) < 1e-6
assert abs(float(kid26.named_energy) - 2000.0) < 1e-6
med26 = depth_row("CNSW", "medium", FY26)
assert abs(float(med26.named_power) - 964.6) < 1e-6
assert abs(float(med26.named_energy) - 3222.1) < 1e-6
sq27 = depth_row("SQ", "medium", FY27)
assert abs(float(sq27.power_residual)) < 1e-6
assert abs(float(sq27.energy_residual)) < 1e-6
print("GATES: end-year Winter restores first-year named stock.")
print(
    "aggregate classes:",
    agg.aggregate_class.value_counts().to_string(),
)
assert int((agg.aggregate_class == "reconciled").sum()) == 503
assert int((agg.aggregate_class == "positive_depth_unresolved").sum()) == 0
assert int((agg.aggregate_class == "positive_usable").sum()) == 577

# %% [markdown]
# ## 4. Conclusion
#
# | Axis | Value |
# |---|---|
# | Core column | FY |
# | Winter column | FY **end** calendar year (`2027` for FY2026-27) |
# | Winter `0` | keep `0` (MW and MWh) |
# | BB2 | shallow Core-depth exception; Winter 2027 already has 240 MW |
# | Waratah | zero in FY2026-27; FY-end Winter MW + 1679 MWh from FY2027-28 |
# | Aggregate hard failures | 0 negative, 0 one-sided |

# %%
print("Winter FY-end-year named MW proof: gates passed.")
