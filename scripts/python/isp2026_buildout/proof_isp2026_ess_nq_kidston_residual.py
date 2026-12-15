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
# # ISP 2026 ESS residual accounting — NQ medium Kidston proof
#
# NQ medium Core power matches named Kidston, while Core energy exceeds the
# IASR unit sum by **200 MWh**.
#
# Residual identity:
#
# $$
# \mathrm{residual} = \mathrm{Core} - \mathrm{named}.
# $$
#
# Scope: ISP 2026 · NQ · medium · Kidston Pumped Storage Hydro 1 & 2.
# Core-reconciled scheme energy: 2000 MWh.
#
# Sources: Core `Storage Capacity` / `Storage Energy`; IASR `Maximum capacity`
# and `Storage properties`; `residuals_matrix.csv`.
# **Regenerate first:** run `build_isp2026_ess_residuals_matrix.py` (or its notebook) so sibling `residuals_matrix.csv` exists before this proof.

# %%
from __future__ import annotations

import warnings
from pathlib import Path

import pandas as pd
from openpyxl import load_workbook

pd.set_option("display.width", 160)
pd.set_option("display.float_format", lambda x: f"{x:,.3f}")

# %% [markdown]
# ## 1. Problem
#
# For NQ medium, once Kidston is active, **power residual is 0** but **energy
# residual is stuck at +200 MWh** (Core energy ahead of named). That is the
# `one_sided_mw_mwh` class (this is the cleanest energy-only case).
#
# | FY | Core P | Named P | Res P | Core E | Named E | Res E | Named |
# |---|---:|---:|---:|---:|---:|---:|---|
# | 2027-28 | 250 | 250 | **0** | 2000 | 1800 | **+200** | Kidston 1+2 |
# | 2029-30+ | 550 | 550 | **0** | 3200 | 3000 | **+200** | Kidston + 2× BESS |
#
# Extra BESS add the same MW/MWh to both sides; the **+200 MWh gap travels with Kidston**.

# %% [markdown]
# ## 2. Load inputs

# %%
CDP = "CDP4 (ODP)"
REGION = "QLD"
SUBREGION = "NQ"
DEPTH = "Medium utility-scale storage"
FY_KIDSTON = "2027-28"  # first FY with Kidston only in named medium
FY_WITH_BESS = "2029-30"
SCENARIO = 2
KIDSTON_UNITS = (
    "Kidston Pumped Storage Hydro 1",
    "Kidston Pumped Storage Hydro 2",
)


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
    raise FileNotFoundError(
        "Could not locate project root containing data/ISP26/pisp-downloads"
    )


def display_path(path: Path, root: Path | None = None) -> str:
    """Repo-relative path for prints/notebooks (never a host absolute path)."""
    root = (root or PROJECT_ROOT).resolve()
    try:
        return path.resolve().relative_to(root).as_posix()
    except ValueError:
        return path.name


PROJECT_ROOT = find_project_root()
pisp_downloads_dir = PROJECT_ROOT / "data" / "ISP26" / "pisp-downloads"


def locate(path: Path) -> Path:
    if path.exists():
        return path
    raise FileNotFoundError(f"Could not find {path}")


def require_sibling_matrix(path: Path) -> Path:
    if path.exists():
        return path
    raise FileNotFoundError(
        f"Missing {path.name}. Regenerate first with "
        "build_isp2026_ess_residuals_matrix.py (sibling CSV is gitignored)."
    )


def first_existing(*paths: Path) -> Path:
    for path in paths:
        if path.exists():
            return path
    raise FileNotFoundError("Could not find any of:\n" + "\n".join(map(str, paths)))


INPUTS_PATH = locate(
    pisp_downloads_dir / "2026-isp-inputs-and-assumptions-workbook.xlsm"
)
CORE_PATH = locate(
    pisp_downloads_dir / "Core scenarios" / "2026 ISP - Step Change - Core.xlsx"
)
_here = Path(__file__).resolve().parent if "__file__" in globals() else Path.cwd()
MATRIX_PATH = require_sibling_matrix(_here / "residuals_matrix.csv")
print("Inputs:", display_path(INPUTS_PATH))
print("Core:  ", display_path(CORE_PATH))
print("Matrix:", display_path(MATRIX_PATH))

warnings.filterwarnings(
    "ignore",
    message=r"Data Validation extension is not supported.*",
    category=UserWarning,
    module=r"openpyxl\.worksheet\._reader",
)


def read_core(sheet: str, fy: str) -> float:
    wb = load_workbook(CORE_PATH, read_only=True, data_only=True)
    ws = wb[sheet]
    header = [c.value for c in next(ws.iter_rows(min_row=3, max_row=3))]
    fy_idx = header.index(fy)
    match = None
    for row in ws.iter_rows(min_row=4, values_only=True):
        if (
            row[0] == CDP
            and row[1] == REGION
            and row[2] == SUBREGION
            and row[3] == DEPTH
        ):
            if match is not None:
                raise ValueError(f"duplicate Core row in {sheet}")
            match = row
    wb.close()
    if match is None:
        raise KeyError(f"no Core row {CDP}/{REGION}/{SUBREGION}/{DEPTH}")
    return float(match[fy_idx])


def read_kidston_iasr() -> pd.DataFrame:
    wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)
    ws = wb["Maximum capacity"]
    rows = []
    for row in ws.iter_rows(min_row=2, values_only=True):
        name = row[1]
        if name in KIDSTON_UNITS:
            rows.append(
                {
                    "unit": name,
                    "tech": row[4],
                    "mw": float(row[6]),
                    "mwh_maxcap": float(row[7]),
                    "commission": row[8],
                }
            )
    # station-level Storage properties
    ws = wb["Storage properties"]
    station_mw = station_h = None
    for row in ws.iter_rows(min_row=6, values_only=True):
        if row[1] == "Kidston":
            station_mw = float(row[2])
            station_h = float(row[3])
            break
    wb.close()
    df = pd.DataFrame(rows).sort_values("unit").reset_index(drop=True)
    df.attrs["station_mw"] = station_mw
    df.attrs["station_h"] = station_h
    return df


def read_matrix(fy: str) -> pd.Series:
    df = pd.read_csv(MATRIX_PATH)
    q = df[
        (df.scenario == SCENARIO)
        & (df.subregion.astype(str) == SUBREGION)
        & (df.depth.astype(str) == "medium")
        & (df.financial_year.astype(str) == fy)
    ]
    if q.empty:
        raise KeyError(fy)
    return q.iloc[0]


units = read_kidston_iasr()
STATION_MW = units.attrs["station_mw"]
STATION_H = units.attrs["station_h"]
UNIT_P = float(units["mw"].sum())
UNIT_E = float(units["mwh_maxcap"].sum())
STATION_E = STATION_MW * STATION_H

CORE_P = read_core("Storage Capacity", FY_KIDSTON)
CORE_E = read_core("Storage Energy", FY_KIDSTON) * 1000.0  # GWh -> MWh
m = read_matrix(FY_KIDSTON)

print("Kidston Maximum capacity units:")
print(units.to_string(index=False))
print(f"Unit sum: {UNIT_P} MW / {UNIT_E} MWh")
print(
    f"Storage properties station: {STATION_MW} MW × {STATION_H:g} h = {STATION_E} MWh"
)
print(f"Core NQ medium {FY_KIDSTON}: {CORE_P} MW / {CORE_E} MWh")
print(
    f"Matrix named {FY_KIDSTON}: {m.named_power} MW / {m.named_energy} MWh; "
    f"residual {m.power_residual} / {m.energy_residual}"
)

assert abs(UNIT_P - 250.0) < 1e-6 and abs(UNIT_E - 1800.0) < 1e-6
assert abs(STATION_MW - 250.0) < 1e-6 and abs(STATION_H - 6.0) < 1e-6
assert abs(CORE_P - 250.0) < 1e-6 and abs(CORE_E - 2000.0) < 1e-6
assert abs(float(m.named_power) - UNIT_P) < 1e-6
# Matrix AFTER fold: scheme Core-accounting energy 2000 MWh (not unit-sum 1800).
assert abs(float(m.named_energy) - 2000.0) < 1e-6
assert abs(float(m.power_residual)) < 1e-6
assert abs(float(m.energy_residual)) < 1e-6
print("Matrix AFTER: named Kidston energy 2000 MWh; NQ medium residual cleared.")

FY26 = "2026-27"
m26 = read_matrix(FY26)
core_p26 = read_core("Storage Capacity", FY26)
core_e26 = read_core("Storage Energy", FY26) * 1000.0
print(
    f"Matrix named {FY26}: {m26.named_power} MW / {m26.named_energy} MWh; "
    f"Core {core_p26} / {core_e26}"
)
assert abs(float(m26.named_power) - 250.0) < 1e-6
assert abs(float(m26.named_energy) - 2000.0) < 1e-6
assert abs(core_p26 - 250.0) < 1e-6 and abs(core_e26 - 2000.0) < 1e-6
print("FY2026-27: FY-end Winter 2027 named 250 / 2000 matches Core.")

# %% [markdown]
# ## 3. Collapsed Kidston Seasonal-ratings membership is exact
#
# Production collapses the two physical Kidston unit identities into one Core
# accounting scheme. Summing Seasonal-ratings rows is source-safe only if the
# rows matched by station are exactly the validated physical member IASR IDs.
# This section proves that condition directly from the released workbook.

# %%
wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)
try:
    seasonal_rows = list(wb["Seasonal ratings"].iter_rows(values_only=True))
finally:
    wb.close()

seasonal_header = next(
    row
    for row in seasonal_rows
    if len(row) > 34 and row[1] == "IASR ID" and row[25] == 2025
)
winter_years = [int(seasonal_header[index]) for index in range(25, 35)]
station_matches = [
    row for row in seasonal_rows if len(row) > 34 and str(row[2]).strip() == "Kidston"
]
member_matches = [
    row for row in seasonal_rows if len(row) > 34 and row[1] in KIDSTON_UNITS
]

station_ids = {str(row[1]) for row in station_matches}
member_ids = {str(row[1]) for row in member_matches}
assert station_ids == set(KIDSTON_UNITS)
assert member_ids == set(KIDSTON_UNITS)
assert len(station_matches) == len(KIDSTON_UNITS) == 2


def winter_value(row, year: int) -> float:
    index = 25 + winter_years.index(year)
    value = row[index]
    assert isinstance(value, (int, float))
    return float(value)


member_winter_2027 = {str(row[1]): winter_value(row, 2027) for row in member_matches}
member_winter_2028 = {str(row[1]): winter_value(row, 2028) for row in member_matches}
print("Kidston Seasonal-ratings members:", sorted(member_ids))
print("Winter 2027 by member:", member_winter_2027)
print("Winter 2028 by member:", member_winter_2028)
assert member_winter_2027 == {
    "Kidston Pumped Storage Hydro 1": 125.0,
    "Kidston Pumped Storage Hydro 2": 125.0,
}
assert member_winter_2028 == member_winter_2027
assert abs(sum(member_winter_2027.values()) - 250.0) < 1e-9
assert abs(sum(member_winter_2028.values()) - 250.0) < 1e-9
assert abs(sum(member_winter_2027.values()) - float(m26.named_power)) < 1e-9
assert abs(sum(member_winter_2028.values()) - float(m.named_power)) < 1e-9
print(
    "Collapsed Kidston Winter MW is the exact sum of the two validated member IDs; "
    "no unrelated station row is included."
)

# %% [markdown]
# ## 4. Investigation
#
# IASR publishes **three** Kidston energy/duration stories:
#
# | Source | Power | Energy / duration |
# |---|---:|---|
# | Maximum capacity (2 units) | 125+125 = **250 MW** | 900+900 = **1800 MWh** (~7.2 h/unit) |
# | Storage properties (station) | **250 MW** | **6 h** → **1500 MWh** |
# | Technology label | — | “Pumped Hydro (**10hrs** storage)” |
# | Core NQ medium @ FY2027-28 | **250 MW** | **2000 MWh** (8 h at 250 MW) |
#
# Named inventory uses Maximum-capacity MWh (1800). Core energy is 2000.
# Power agrees; energy leaves a **+200 MWh** one-sided residual.

# %% [markdown]
# ## 5. Findings
#
# 1. The +200 MWh energy remainder is not a commissioning lag or depth swap.
# 2. Power identity holds: Core MW = named Kidston MW.
# 3. Energy identity fails by a **constant +200 MWh** while only Kidston (and
#    later when BESS join, the same +200 remains).
# 4. IASR internal fields disagree (Max capacity MWh vs Storage-properties hours
#    vs “10hrs” tech label). Core’s 2000 MWh matches **neither** 1800 nor 1500.
# 5. Same *ownership* idea as Shoalhaven, **opposite direction**: Shoalhaven
#    replaces unit-sum energy with a lower scheme owner; Kidston replaces
#    Max-capacity unit-sum energy with a **higher** Core-reconciled scheme
#    energy (**2000 MWh**), not a residual fudge of `+200`.
# 6. Core accounting uses a Kidston-specific exact-name exception at the
#    named-accounting / Core-reconciliation layer.
#    Do **not** scale Core; do **not** generalise an 8 h rule to other PHES.
#    FY2026-27 uses Winter 2027 (125+125 MW) with scheme energy 2000 MWh.

# %% [markdown]
# ## 6. Core-accounting rule
#
# Narrow exact-name exception (Phoenix-style spirit; Shoalhaven-style scheme
# energy ownership, opposite direction):
#
# ```text
# generic named energy source → unchanged
#
# exception:
# Kidston Pumped Storage Hydro
#     core_accounting_energy = 2000 MWh
# ```
#
# | Piece | Rule |
# |---|---|
# | Named lifecycle | Kidston on from IASR commission (2027-01-01 → FY2027-28) |
# | Power | keep unit MW sum (125+125) — already matches Core |
# | Energy | **hard-code scheme Core-accounting energy = 2000 MWh** for residual named accounting |
# | Layer | Core-reconciliation / named-accounting only — do **not** rewrite raw IASR provenance / `ESS.csv.emax` unless that field is defined as Core-reconciled |
# | Residual | `Core − named` non-negative on both MW and MWh, or fail closed |
# | Not a fix | Scale Core by −200; add a floating `+200` residual patch; generalise 8 h to other PHES |
#
# IASR `Maximum capacity` and `Storage properties` do not agree with the Core
# scheme value. This comparison does not infer a PLEXOS storage property from
# that difference.

# %% [markdown]
# ## 7. Proof cases
#
# Core accounting assigns `KIDSTON_CORE_ACCOUNTING_EMAX` to the named scheme; it
# is not a residual offset. BEFORE uses raw Max-capacity MWh; AFTER applies the
# Core-reconciled value.

# %%
# Narrow Core-accounting exception for named Kidston scheme energy.
KIDSTON_CORE_ACCOUNTING_EMAX = 2000.0  # MWh; do not generalise to other PHES

rows = [
    {
        "case": "BEFORE",
        "rule": "named energy = Max-capacity unit sum (1800)",
        "core_p": CORE_P,
        "named_p": UNIT_P,
        "core_e": CORE_E,
        "named_e": UNIT_E,
    },
    {
        "case": "ALT_STATION_PROPS",
        "rule": "named energy = Storage properties MW×h (1500) — worse",
        "core_p": CORE_P,
        "named_p": UNIT_P,
        "core_e": CORE_E,
        "named_e": STATION_E,
    },
    {
        "case": "AFTER",
        "rule": "exception: named Kidston scheme energy = 2000 MWh",
        "core_p": CORE_P,
        "named_p": UNIT_P,
        "core_e": CORE_E,
        "named_e": KIDSTON_CORE_ACCOUNTING_EMAX,
    },
]
side = pd.DataFrame(rows)
side["residual_p"] = side["core_p"] - side["named_p"]
side["residual_e"] = side["core_e"] - side["named_e"]
side["ok"] = (side["residual_p"].abs() < 0.05) & (side["residual_e"].abs() < 0.5)
print(side.to_string(index=False))

before = side[side.case == "BEFORE"].iloc[0]
after = side[side.case == "AFTER"].iloc[0]
alt = side[side.case == "ALT_STATION_PROPS"].iloc[0]
assert abs(before.residual_p) < 0.05 and abs(before.residual_e - 200) < 0.5
assert abs(alt.residual_e - 500) < 0.5  # worse if we used 6 h station energy
assert after.ok
print(
    "\nGATES: BEFORE one-sided +200 MWh; station-props energy makes it worse (+500); "
    "AFTER hard-code named Kidston scheme energy = 2000 MWh clears both residuals."
)
assert abs(KIDSTON_CORE_ACCOUNTING_EMAX - CORE_E) < 1e-6

# %% [markdown]
# ## 8. Matrix persistence of +200

# %%
df = pd.read_csv(MATRIX_PATH)
q = df[
    (df.scenario == SCENARIO)
    & (df.subregion.astype(str) == SUBREGION)
    & (df.depth.astype(str) == "medium")
    & (df.financial_year.astype(str) >= "2027-28")
]
# After the scheme-energy fold, NQ medium should clear (not show +200 onesided).
cleared = q[(q.power_residual.abs() < 0.05) & (q.energy_residual.abs() < 0.5)]
stale = q[(q.power_residual.abs() < 0.05) & ((q.energy_residual - 200).abs() < 0.5)]
print(f"NQ medium cleared rows (resP≈0, resE≈0): {len(cleared)}")
print(f"NQ medium stale +200 onesided rows (must be 0): {len(stale)}")
assert len(stale) == 0, "Kidston +200 onesided must not remain after scheme fold"
assert len(cleared) >= 20
print(
    cleared[
        [
            "financial_year",
            "source_power",
            "named_power",
            "source_energy",
            "named_energy",
            "power_residual",
            "energy_residual",
        ]
    ]
    .head(8)
    .to_string(index=False)
)

# %% [markdown]
# ## 9. Core-accounting rule
#
# - Keep Kidston named from commission FY; keep unit power sum.
# - **Hard-code** Kidston scheme Core-accounting energy = **2000 MWh** at the
#   named-accounting / Core-reconciliation layer (Shoalhaven-style ownership,
#   opposite direction vs unit Max-capacity 1800).
# - Do **not** scale Core, do **not** patch residual by `+200`, do **not** apply
#   an 8 h rule to other pumped hydro.
# - Scheme energy 2000 MWh holds from FY2026-27 under FY-end Winter.

# %%
