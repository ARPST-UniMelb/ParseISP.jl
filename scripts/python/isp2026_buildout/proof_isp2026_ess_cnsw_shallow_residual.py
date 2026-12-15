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
# # ISP 2026 ESS residual accounting — CNSW shallow proof
#
# Residual identity:
#
# $$
# \mathrm{residual} = \mathrm{Core} - \mathrm{named}.
# $$
#
# Scope: ISP 2026 · CNSW · shallow utility-scale storage · Step Change Core.
# Core composition matches named under **FY-end Winter** (FY2026-27 → Winter
# 2027). Winter 2026 is 0 for the first-year assets and is not the join.
#
# Related Core-accounting exceptions: Phoenix (`technology_depth` medium,
# `core_accounting_depth` deep); **Liddell** is the mirror case
# (`technology_depth` shallow / 2 h, `core_accounting_depth` **medium**).
#
# Sources: Core `Storage Capacity` / `Storage Energy` / `Dispatchable Built` /
# `Dispatchable Retired`; IASR `Maximum capacity`, `Seasonal ratings`,
# `Retirement`; Summary Mapping subregion.
#
# **Regenerate first:** `build_isp2026_ess_residuals_matrix.py` so sibling
# `residuals_matrix.csv` exists. Section 3 is Core composition. Section 3b is
# the live Winter-join matrix.

# %%
from __future__ import annotations

import warnings
from pathlib import Path

import pandas as pd
from openpyxl import load_workbook

pd.set_option("display.width", 160)
pd.set_option("display.float_format", lambda x: f"{x:,.3f}")

# %% [markdown]
# ## 1. Source of the apparent gap
#
# The FY2027-28 gap came from four named-side errors:
#
# | Mistake | Effect |
# |---|---|
# | Booked **Liddell** (2 h) as shallow | +500 MW / +1000 MWh in the wrong Core depth |
# | Dropped **QPBESS** (`pmax <= 30` filter) | Missing 20 MW / 42.9 MWh |
# | Used Bellambi **Maximum capacity** 204 MW | Core uses seasonal/model **408 MW** |
# | `commission <= FY_start` gate | Excludes within-FY commissions Core already books |
#
# That produced the false gap **named 1236 / 2698.1 vs Core 960 / 1741**
# (residual **−276 MW / −957.1 MWh**). It was a named-side construction error,
# not evidence that Core omitted committed batteries.

# %% [markdown]
# ## 2. Load inputs

# %%
CDP = "CDP1"
REGION = "NSW"
SUBREGION = "CNSW"
DEPTH_SHALLOW = "Shallow utility-scale storage"
DEPTH_MEDIUM = "Medium utility-scale storage"
FY26 = "2026-27"
FY27 = "2027-28"
FY_QPBESS_RETIRE = "2045-46"
FY_LIDDELL_RETIRE = "2046-47"
FY_BELLAMBI_RETIRE = "2047-48"


def find_project_root() -> Path:
    starts = [Path.cwd().resolve()]
    if "__file__" in globals():
        starts.insert(0, Path(__file__).resolve().parent)
    seen: set[Path] = set()
    for start in starts:
        for candidate in (start, *start.parents):
            if candidate in seen:
                continue
            seen.add(candidate)
            if (candidate / "data" / "ISP26" / "pisp-downloads").is_dir():
                return candidate
    raise FileNotFoundError(
        "Could not locate project root containing data/ISP26/pisp-downloads"
    )


def display_path(path: Path, root: Path | None = None) -> str:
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
    raise FileNotFoundError(f"Could not find {display_path(path)}")


INPUTS_PATH = locate(
    pisp_downloads_dir / "2026-isp-inputs-and-assumptions-workbook.xlsm"
)
CORE_PATH = locate(
    pisp_downloads_dir / "Core scenarios" / "2026 ISP - Step Change - Core.xlsx"
)
_here = Path(__file__).resolve().parent if "__file__" in globals() else Path.cwd()
MATRIX_PATH = locate(_here / "residuals_matrix.csv")
print("Inputs:", display_path(INPUTS_PATH))
print("Core:  ", display_path(CORE_PATH))
print("Matrix:", display_path(MATRIX_PATH))

warnings.filterwarnings(
    "ignore",
    message=r"Data Validation extension is not supported.*",
    category=UserWarning,
    module=r"openpyxl\.worksheet\._reader",
)


def read_core_series(sheet: str, depth: str) -> dict[str, float]:
    wb = load_workbook(CORE_PATH, read_only=True, data_only=True)
    ws = wb[sheet]
    header = list(next(ws.iter_rows(min_row=3, max_row=3, values_only=True)))
    fys = [h for h in header[4:] if h]
    match = None
    for row in ws.iter_rows(min_row=4, values_only=True):
        if (
            row[0] == CDP
            and row[1] == REGION
            and row[2] == SUBREGION
            and row[3] == depth
        ):
            if match is not None:
                raise ValueError(f"Duplicate Core row in {sheet}: {depth}")
            match = row
    wb.close()
    if match is None:
        raise KeyError(f"{sheet} / {depth}")
    return {fy: float(match[4 + i] or 0.0) for i, fy in enumerate(fys)}


cap_shallow = read_core_series("Storage Capacity", DEPTH_SHALLOW)
ene_shallow = read_core_series("Storage Energy", DEPTH_SHALLOW)
built_shallow = read_core_series("Dispatchable Built", DEPTH_SHALLOW)
retired_shallow = read_core_series("Dispatchable Retired", DEPTH_SHALLOW)
cap_medium = read_core_series("Storage Capacity", DEPTH_MEDIUM)
ene_medium = read_core_series("Storage Energy", DEPTH_MEDIUM)
retired_medium = read_core_series("Dispatchable Retired", DEPTH_MEDIUM)

# Energy sheet is GWh → MWh for residual arithmetic
for d in (ene_shallow, ene_medium):
    for k in list(d):
        d[k] *= 1000.0

print(
    f"Core shallow {FY26}: {cap_shallow[FY26]} MW / {ene_shallow[FY26]} MWh; "
    f"Built={built_shallow[FY26]}"
)
print(
    f"Core shallow {FY27}: {cap_shallow[FY27]} MW / {ene_shallow[FY27]} MWh; "
    f"Built={built_shallow[FY27]}"
)

# %% [markdown]
# ## 3. Core shallow composition (exact)
#
# Use **Seasonal ratings** MW (Core/model dispatch basis) and **Maximum capacity**
# MWh. Do **not** use Maximum-capacity MW when Seasonal ratings differ.
#
# ### FY2026-27
#
# | Asset | Seasonal MW | MWh | IASR status | Commission |
# |---|---:|---:|---|---|
# | QPBESS (Quorn Park BESS) | **20** | 42.9 | Committed | 2026-12-01 |
# | Maryvale Solar Farm BESS | **172** | 408.1 | Anticipated | 2027-02-01 |
# | Bulabul BESS 1 | **300** | 600 | Committed | 2027-03-01 |
# | **Sum** | **492** | **1051.0** | | |
# | **Core CNSW shallow** | **492** | **1051.0** | | **exact** |
#
# Note: Maximum capacity lists QPBESS as **27.6 MW**; Core uses seasonal **20 MW**.
#
# ### FY2027-28 additions
#
# | Asset | Seasonal MW | MWh | IASR status | Commission |
# |---|---:|---:|---|---|
# | Glanmire Solar Farm BESS | 60 | 120 | Anticipated | 2027-07-01 |
# | Bellambi Heights BESS | **408** | 570 | Committed | 2027-07-01 |
# | **Increment** | **468** | **690** | | |
#
# $$
# 492 + 468 = 960,\quad 1051 + 690 = 1741.
# $$
#
# Maximum capacity lists Bellambi as **204 MW**; Seasonal ratings and Core use
# **408 MW**.
#
# **Liddell is not in this bucket** (see §5).

# %%
# Core-accounting named shallow set (seasonal MW + Maximum-capacity MWh)
SHALLOW_FY26 = [
    ("QPBESS", 20.0, 42.9),
    ("Maryvale Solar Farm BESS", 172.0, 408.1),
    ("Bulabul BESS 1", 300.0, 600.0),
]
SHALLOW_FY27_ADD = [
    ("Glanmire Solar Farm BESS", 60.0, 120.0),
    ("Bellambi Heights BESS", 408.0, 570.0),
]

fy26_mw = sum(x[1] for x in SHALLOW_FY26)
fy26_mwh = sum(x[2] for x in SHALLOW_FY26)
fy27_add_mw = sum(x[1] for x in SHALLOW_FY27_ADD)
fy27_add_mwh = sum(x[2] for x in SHALLOW_FY27_ADD)
fy27_mw = fy26_mw + fy27_add_mw
fy27_mwh = fy26_mwh + fy27_add_mwh

comp = pd.DataFrame(
    [
        {
            "fy": FY26,
            "named_mw": fy26_mw,
            "named_mwh": fy26_mwh,
            "core_mw": cap_shallow[FY26],
            "core_mwh": ene_shallow[FY26],
        },
        {
            "fy": FY27,
            "named_mw": fy27_mw,
            "named_mwh": fy27_mwh,
            "core_mw": cap_shallow[FY27],
            "core_mwh": ene_shallow[FY27],
        },
    ]
)
comp["residual_mw"] = comp["core_mw"] - comp["named_mw"]
comp["residual_mwh"] = comp["core_mwh"] - comp["named_mwh"]
print(comp.to_string(index=False))

assert abs(fy26_mw - 492.0) < 1e-9 and abs(fy26_mwh - 1051.0) < 1e-9
assert abs(fy27_mw - 960.0) < 1e-9 and abs(fy27_mwh - 1741.0) < 1e-9
assert abs(cap_shallow[FY26] - 492.0) < 1e-6
assert abs(ene_shallow[FY26] - 1051.0) < 1e-6
assert abs(cap_shallow[FY27] - 960.0) < 1e-6
assert abs(ene_shallow[FY27] - 1741.0) < 1e-6
assert abs(built_shallow[FY26] - cap_shallow[FY26]) < 1e-6
assert abs(built_shallow[FY27] - cap_shallow[FY27]) < 1e-6
assert (comp["residual_mw"].abs() < 1e-6).all()
assert (comp["residual_mwh"].abs() < 1e-6).all()
print("\nGATES: Core FY26/FY27 equal the Typical/model MW reconstruction.")

# %% [markdown]
# ## 4. Retirement signatures (independent check)
#
# | FY | Core shallow MW | Core shallow MWh | Shallow retired | Explanation |
# |---|---:|---:|---:|---|
# | 2044-45 | ~960 | ~1741 | 0 | full five-asset set |
# | **2045-46** | **~940** | **~1698.1** | **−20** | QPBESS retires (−20 / −42.9) |
# | **2047-48** | **~532** | **~1128.1** | cumulative **−428** | Bellambi also retires (−408 / −570) |
#
# Remaining after both retirements:
#
# ```text
# Maryvale  172 / 408.1
# Bulabul 1 300 / 600
# Glanmire   60 / 120
# ---------------------
#           532 / 1128.1
# ```

# %%
print(
    f"Retired shallow {FY_QPBESS_RETIRE}: {retired_shallow[FY_QPBESS_RETIRE]} "
    f"(expect -20); capacity {cap_shallow[FY_QPBESS_RETIRE]}"
)
print(
    f"Retired shallow {FY_BELLAMBI_RETIRE}: {retired_shallow[FY_BELLAMBI_RETIRE]} "
    f"(expect -428); capacity {cap_shallow[FY_BELLAMBI_RETIRE]}"
)

assert abs(retired_shallow[FY_QPBESS_RETIRE] - (-20.0)) < 1e-3
assert abs(cap_shallow[FY_QPBESS_RETIRE] - 940.0) < 0.05
assert abs(ene_shallow[FY_QPBESS_RETIRE] - 1698.1) < 0.05
assert abs(retired_shallow[FY_BELLAMBI_RETIRE] - (-428.0)) < 1e-3
assert abs(cap_shallow[FY_BELLAMBI_RETIRE] - 532.0) < 0.05
assert abs(ene_shallow[FY_BELLAMBI_RETIRE] - 1128.1) < 0.05

remaining_mw = 172.0 + 300.0 + 60.0
remaining_mwh = 408.1 + 600.0 + 120.0
assert abs(remaining_mw - 532.0) < 1e-9
assert abs(remaining_mwh - 1128.1) < 1e-9
print("GATES: retirement path matches QPBESS then Bellambi; remainder exact.")

# %% [markdown]
# ## 5. Liddell → medium (Core-accounting exception)
#
# IASR technology is **Battery storage (2hrs storage)** → generic duration
# depth **shallow**. Core books Liddell in **medium**.
#
# CNSW medium FY2026-27:
#
# | Asset | Core/model MW | MWh |
# |---|---:|---:|
# | Liddell BESS | **500** | **1000** |
# | Orana BESS | **414.8** | 1662.1 |
# | Goulburn River Solar Farm BESS | **49.8** | 560 |
# | **Sum** | **964.6** | **3222.1** |
# | **Core CNSW medium** | **964.6** | **3222.1** |
#
# Retirement check: medium `Dispatchable Retired` is **−500 MW** in FY2046-47,
# with capacity/energy dropping **−500 MW / −1000 MWh** — Liddell.
#
# Liddell's Core-accounting depth:
#
# ```text
# technology_depth      = shallow   # generic 2 h rule unchanged
# core_accounting_depth = medium    # ISP 2026 Core residual exception
# ```

# %%
medium_fy26_mw = 500.0 + 414.8 + 49.8
medium_fy26_mwh = 1000.0 + 1662.1 + 560.0
print(
    f"Medium FY26 named-accounting {medium_fy26_mw} MW / {medium_fy26_mwh} MWh; "
    f"Core {cap_medium[FY26]} / {ene_medium[FY26]}"
)
assert abs(medium_fy26_mw - cap_medium[FY26]) < 1e-6
assert abs(medium_fy26_mwh - ene_medium[FY26]) < 1e-6
assert abs(retired_medium[FY_LIDDELL_RETIRE] - (-500.0)) < 1e-3
print(
    f"Medium retired {FY_LIDDELL_RETIRE}: {retired_medium[FY_LIDDELL_RETIRE]} (Liddell)"
)
print("GATES: Liddell sits in Core medium; −500 MW retirement signature matches.")

# %% [markdown]
# ## 3b. Live matrix uses Winter of the FY end year
#
# Winter 2026 is 0 for QPBESS, Maryvale, Bulabul 1, Goulburn. Core FY2026-27
# uses Winter **2027**. Bellambi Winter 2028 is 408 (FY2027-28).

# %%
wb_s = load_workbook(INPUTS_PATH, read_only=True, data_only=True)
ws_s = wb_s["Seasonal ratings"]
srows = list(ws_s.iter_rows(min_row=40, values_only=True))
wb_s.close()
sheader = next(r for r in srows if r[1] == "IASR ID" and r[15] == "2025-26")
winter_years = [int(sheader[25 + j]) for j in range(10)]
assert winter_years[1] == 2026


def winter_at(station: str, year: int) -> float:
    j = winter_years.index(year)
    for r in srows:
        if r[1] == station or r[2] == station:
            return float(r[25 + j])
    raise KeyError(station)


for name, year, expect in (
    ("QPBESS", 2026, 0.0),
    ("Maryvale Solar Farm BESS", 2026, 0.0),
    ("Bulabul BESS 1", 2026, 0.0),
    ("Goulburn River Solar Farm BESS", 2026, 0.0),
    ("QPBESS", 2027, 20.0),
    ("Maryvale Solar Farm BESS", 2027, 172.0),
    ("Bulabul BESS 1", 2027, 300.0),
    ("Glanmire Solar Farm BESS", 2027, 60.0),
    ("Bellambi Heights BESS", 2027, 204.0),
    ("Bellambi Heights BESS", 2028, 408.0),
):
    got = winter_at(name, year)
    print(name, "W" + str(year), got)
    assert abs(got - expect) < 1e-9

mat = pd.read_csv(MATRIX_PATH)
fy26 = mat[
    (mat.scenario == 2)
    & (mat.subregion == "CNSW")
    & (mat.depth == "shallow")
    & (mat.financial_year == FY26)
].iloc[0]
fy27 = mat[
    (mat.scenario == 2)
    & (mat.subregion == "CNSW")
    & (mat.depth == "shallow")
    & (mat.financial_year == FY27)
].iloc[0]
med26 = mat[
    (mat.scenario == 2)
    & (mat.subregion == "CNSW")
    & (mat.depth == "medium")
    & (mat.financial_year == FY26)
].iloc[0]
print(
    f"Matrix shallow FY26 named {fy26.named_power} / {fy26.named_energy} "
    f"vs Core {fy26.source_power} / {fy26.source_energy}"
)
print(
    f"Matrix shallow FY27 named {fy27.named_power} / {fy27.named_energy} "
    f"vs Core {fy27.source_power} / {fy27.source_energy}"
)
print(
    f"Matrix medium FY26 named {med26.named_power} / {med26.named_energy} "
    f"vs Core {med26.source_power} / {med26.source_energy}"
)
assert abs(float(fy26.named_power) - 492.0) < 1e-6
assert abs(float(fy26.named_energy) - 1051.0) < 1e-6
assert abs(float(fy27.named_power) - 960.0) < 1e-6
assert abs(float(fy27.named_energy) - 1741.0) < 1e-6
assert abs(float(med26.named_power) - 964.6) < 1e-6
assert abs(float(med26.named_energy) - 3222.1) < 1e-6
print("GATES: FY-end Winter named matches Core FY26/FY27.")

# %% [markdown]
# ## 6. Findings
#
# 1. **CNSW shallow Core is fully reconstructible** — not an unknown omit-list.
# 2. The old **−276 / −957.1** example was a **named-side artefact** (wrong depth
#    for Liddell, QPBESS filtered out, Bellambi MW basis wrong, lifecycle gate).
# 3. Named power for Core residuals must prefer **Seasonal ratings Winter of
#    the FY start year**, including published 0. Typical/model MW still
#    reconstructs Core, but is not the live named join.
# 4. **Liddell** needs a Core-accounting depth exception (shallow tech → medium
#    Core), mirror image of Phoenix (medium tech → deep Core).
# 5. Do **not** change the generic duration rule; add explicit exceptions.
#
# ## 7. Core-accounting rules
#
# | Piece | Rule |
# |---|---|
# | Residual | keep `Core − named`; fail closed on negatives |
# | CNSW shallow named set | QPBESS + Maryvale + Bulabul 1 (+ Glanmire + Bellambi from FY2027-28) |
# | MW basis | Seasonal ratings / PLEXOS dispatch capability when it differs from Maximum capacity |
# | Liddell | `core_accounting_depth = medium` (technology depth stays shallow) |
# | Core | never scale Capacity/Energy to clear residuals |
#
# ## 8. General named-storage data requirement
#
# A general named ESS reconciliation needs Core/PLEXOS dispatch MW and annual
# lifecycle state across the full 3,240-key matrix. This proof covers CNSW
# shallow storage and the Liddell depth exception.

# %%
print("CNSW shallow and Liddell medium match Core under FY-end Winter.")

# %%
