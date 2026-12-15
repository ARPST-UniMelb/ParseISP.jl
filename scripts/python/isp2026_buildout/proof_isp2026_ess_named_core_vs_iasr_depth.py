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
#   kernelspec:
#     display_name: .venv
#     language: python
#     name: python3
# ---

# %% [markdown]
# # ISP 2026 ESS — named IASR depth vs Core booking depth
#
# A station-level `technology_depth → core_accounting_depth` map reconciles
# per-depth named residuals with the utility-scale aggregate.
#
# Residual is `Core − named`. The aggregate is invariant to depth rebooking, so a valid map must:
#
# - preserve the aggregate residual for every `(scenario, FY, subregion)` key;
# - remove all per-depth negative residuals;
# - remove all per-depth one-sided MW/MWh residuals; and
# - make every aggregate-zero key close at each depth.
#
# **Regenerate first:** `build_isp2026_ess_residuals_matrix.py`.
#
# The depth map contains 11 station exceptions. The resulting matrix has no
# per-depth negative or one-sided keys and preserves aggregate residuals.

# %%
from __future__ import annotations

from itertools import combinations
from pathlib import Path
from xml.etree import ElementTree as ET
from zipfile import ZipFile

import pandas as pd

STRICT = 1e-6
SCENARIO_STEP_CHANGE = 2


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
    raise FileNotFoundError("project root with data/ISP26/pisp-downloads not found")


_here = Path(__file__).resolve().parent if "__file__" in globals() else Path.cwd()
PROJECT_ROOT = find_project_root()
MATRIX_PATH = _here / "residuals_matrix.csv"
NAMED_PATH = _here / "named_utility_storage.csv"
IASR_PATH = (
    PROJECT_ROOT
    / "data"
    / "ISP26"
    / "pisp-downloads"
    / "2026-isp-inputs-and-assumptions-workbook.xlsm"
)
if not MATRIX_PATH.exists() or not NAMED_PATH.exists():
    raise FileNotFoundError(
        "regenerate residuals_matrix.csv and named_utility_storage.csv first"
    )

matrix = pd.read_csv(MATRIX_PATH)
named = pd.read_csv(NAMED_PATH)
print("matrix", MATRIX_PATH.name, "rows", len(matrix))
print("named", NAMED_PATH.name, "rows", len(named))


def row(
    sub: str,
    fy: str,
    depth: str,
    scenario: int = SCENARIO_STEP_CHANGE,
) -> pd.Series:
    hit = matrix[
        (matrix.scenario == scenario)
        & (matrix.subregion == sub)
        & (matrix.financial_year == fy)
        & (matrix.depth == depth)
    ]
    assert len(hit) == 1, (sub, fy, depth, len(hit))
    return hit.iloc[0]


# %% [markdown]
# ## 1. Existing depth mappings
#
# Core-accounting exceptions already in the matrix:
#
# - Phoenix Pumped Hydro Project: IASR medium → Core deep
# - Liddell BESS: IASR shallow → Core medium
# - Eraring Big Battery 2: IASR medium → Core shallow
#
# These additional mappings close the per-depth residuals without changing the
# aggregate:
#
# - Stanwell BESS: 300 MW / 1,200 MWh, CQ medium → shallow
# - Summerfield BESS 1+2: 240 MW / 1,065.4 MWh, CSA medium → shallow
# - Baranduda BESS: 400 MW / 1,800.5 MWh, WNV FY2027-28 medium → shallow

# %%
existing = named[named.depth != named.technology_depth][
    ["station", "technology_depth", "depth", "pmax", "emax", "duration_hours"]
].drop_duplicates("station")
print(existing.to_string(index=False))
want = {
    ("Phoenix Pumped Hydro Project", "medium", "deep"),
    ("Liddell BESS", "shallow", "medium"),
    ("Eraring Big Battery 2", "medium", "shallow"),
    ("Stanwell BESS", "medium", "shallow"),
    ("Summerfield BESS 1", "medium", "shallow"),
    ("Summerfield BESS 2", "medium", "shallow"),
    ("Baranduda BESS", "medium", "shallow"),
    ("Kiamal BESS", "medium", "shallow"),
    ("Mortlake Energy Hub BESS", "medium", "shallow"),
    ("Noblevale BESS", "medium", "shallow"),
    ("Punchs Creek Solar Farm BESS", "shallow", "medium"),
}
got = set(zip(named.station, named.technology_depth, named.depth))
assert want <= got, sorted(want - got)

stan_m, stan_s = row("CQ", "2026-27", "medium"), row("CQ", "2026-27", "shallow")
assert abs(stan_m.power_residual) < STRICT
assert abs(stan_m.energy_residual) < STRICT
assert abs(stan_s.power_residual) < STRICT
assert abs(stan_s.energy_residual) < STRICT

csa_m, csa_s = row("CSA", "2026-27", "medium"), row("CSA", "2026-27", "shallow")
assert abs(csa_m.power_residual) < STRICT
assert abs(csa_m.energy_residual) < STRICT
assert abs(csa_s.power_residual) < STRICT
assert abs(csa_s.energy_residual) < STRICT

bar_m, bar_s = row("WNV", "2027-28", "medium"), row("WNV", "2027-28", "shallow")
assert abs(bar_m.power_residual) < STRICT
assert abs(bar_m.energy_residual) < STRICT
assert abs(bar_s.power_residual) < STRICT
assert abs(bar_s.energy_residual) < STRICT
print("builder map: 11 stations. Stanwell / Summerfield / Baranduda depths closed.")

# %% [markdown]
# ## 2. Read exact IASR Winter MW for candidate matching
#
# Core FY `YYYY-(YYYY+1)` uses Seasonal ratings **Winter of calendar year `YYYY+1`**.
# The helper below reads only the `Seasonal ratings` XML from the IASR workbook, avoiding a full
# workbook load. MWh comes from `named_utility_storage.csv`; a published Winter MW of 0 contributes
# 0 MW and 0 MWh, matching the residual builder rule.

# %%
NS_MAIN = "http://schemas.openxmlformats.org/spreadsheetml/2006/main"
NS_REL = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
NS_PKG = "http://schemas.openxmlformats.org/package/2006/relationships"


def _col_idx(ref: str) -> int:
    n = 0
    for ch in ref:
        if not ch.isalpha():
            break
        n = n * 26 + (ord(ch.upper()) - 64)
    return n - 1


def _seasonal_rows(path: Path):
    with ZipFile(path) as z:
        shared_root = ET.fromstring(z.read("xl/sharedStrings.xml"))
        shared = [
            "".join(t.text or "" for t in si.iter(f"{{{NS_MAIN}}}t"))
            for si in shared_root.findall(f"{{{NS_MAIN}}}si")
        ]
        wb = ET.fromstring(z.read("xl/workbook.xml"))
        relroot = ET.fromstring(z.read("xl/_rels/workbook.xml.rels"))
        rel = {
            x.attrib["Id"]: x.attrib["Target"]
            for x in relroot.findall(f"{{{NS_PKG}}}Relationship")
        }
        target = None
        for sh in wb.find(f"{{{NS_MAIN}}}sheets"):
            if sh.attrib["name"] == "Seasonal ratings":
                rid = sh.attrib[f"{{{NS_REL}}}id"]
                target = "xl/" + rel[rid].lstrip("/")
                break
        assert target is not None
        root = ET.fromstring(z.read(target))
        data = root.find(f"{{{NS_MAIN}}}sheetData")
        for r in data.findall(f"{{{NS_MAIN}}}row"):
            rn = int(r.attrib.get("r", "0"))
            if rn < 40:
                continue
            vals: dict[int, object] = {}
            for c in r.findall(f"{{{NS_MAIN}}}c"):
                ci = _col_idx(c.attrib["r"])
                typ = c.attrib.get("t")
                v = c.find(f"{{{NS_MAIN}}}v")
                if v is None:
                    continue
                text = v.text or ""
                if typ == "s":
                    vals[ci] = shared[int(text)]
                else:
                    try:
                        x = float(text)
                        vals[ci] = int(x) if x.is_integer() else x
                    except ValueError:
                        vals[ci] = text
            yield rn, vals


seasonal = list(_seasonal_rows(IASR_PATH))
header_row = next(
    (rn, vals)
    for rn, vals in seasonal
    if vals.get(1) == "IASR ID" and vals.get(15) == "2025-26" and vals.get(25) == 2025
)
header_rn, header = header_row
winter_col_by_fy: dict[str, int] = {}
for j in range(10):
    fy = str(header[15 + j])
    end_year = int(fy[:4]) + 1
    for k in range(10):
        if header.get(25 + k) == end_year:
            winter_col_by_fy[fy] = 25 + k
            break

winter_by_key: dict[str, dict[str, float]] = {}
for rn, vals in seasonal:
    if rn <= header_rn:
        continue
    key = vals.get(1)
    if not isinstance(key, str) or not key.strip():
        continue
    series = {
        fy: float(vals[col])
        for fy, col in winter_col_by_fy.items()
        if isinstance(vals.get(col), (int, float))
    }
    if not series:
        continue
    winter_by_key[key.strip()] = series
    station = vals.get(2)
    if isinstance(station, str) and station.strip():
        winter_by_key[station.strip()] = series


def _active(asset: pd.Series, fy: str) -> bool:
    start_year = int(fy[:4])
    end = pd.Timestamp(start_year + 1, 7, 1)
    commission = pd.to_datetime(asset.commission, errors="coerce")
    if pd.notna(commission) and commission >= end:
        return False
    return not (
        pd.notna(asset.retirement_year) and start_year >= int(asset.retirement_year)
    )


def _asset_contribution(asset: pd.Series, fy: str) -> tuple[float, float]:
    if not _active(asset, fy):
        return 0.0, 0.0
    series = winter_by_key.get(
        str(asset.asset_key), winter_by_key.get(str(asset.station), {})
    )
    mw = None
    if fy in series:
        mw = series[fy]
    elif series:
        last_fy = max(series, key=lambda label: int(label[:4]))
        if int(fy[:4]) > int(last_fy[:4]):
            mw = series[last_fy]
    if mw is None:
        mw = float(asset.pmax)
    if mw == 0.0:
        return 0.0, 0.0
    return float(mw), float(asset.emax)


def station_contribution(station: str, fy: str) -> tuple[float, float]:
    assets = named[named.station == station]
    assert len(assets), station
    vals = [_asset_contribution(a, fy) for _, a in assets.iterrows()]
    return sum(p for p, _ in vals), sum(e for _, e in vals)


# %% [markdown]
# ## 3. WNV FY2028-29: exact shallow-hole subset
#
# Baseline Step Change has:
#
# - medium: −701.26 MW / −2,624.18 MWh
# - shallow: +888.30 MW / +4,120.50 MWh
# - merged: +187.04 MW / +1,496.32 MWh
#
# Search active IASR-medium WNV stations for a subset that exactly fills the shallow hole. The result
# is unique: **Baranduda + Kiamal + Mortlake Energy Hub**. Once those three are booked shallow,
# shallow closes to zero and the remaining medium residual is exactly the aggregate residual.

# %%
wnv_m = row("WNV", "2028-29", "medium")
wnv_s = row("WNV", "2028-29", "shallow")
wnv_target = (888.3, 4120.5)

wnv_candidates = sorted(
    {
        s
        for s in named.loc[
            (named.subregion == "WNV") & (named.technology_depth == "medium"), "station"
        ]
        if any(abs(x) > STRICT for x in station_contribution(s, "2028-29"))
    }
)
wnv_solutions = []
for r in range(1, len(wnv_candidates) + 1):
    for combo in combinations(wnv_candidates, r):
        vals = [station_contribution(s, "2028-29") for s in combo]
        mw = sum(p for p, _ in vals)
        mwh = sum(e for _, e in vals)
        if abs(mw - wnv_target[0]) < STRICT and abs(mwh - wnv_target[1]) < STRICT:
            wnv_solutions.append(combo)

assert wnv_solutions == [("Baranduda BESS", "Kiamal BESS", "Mortlake Energy Hub BESS")]
wnv_combo = wnv_solutions[0]
wnv_mw = sum(station_contribution(s, "2028-29")[0] for s in wnv_combo)
wnv_mwh = sum(station_contribution(s, "2028-29")[1] for s in wnv_combo)
assert abs(wnv_mw - 888.3) < STRICT
assert abs(wnv_mwh - 4120.5) < STRICT
assert abs(float(wnv_s.power_residual)) < STRICT
assert abs(float(wnv_s.energy_residual)) < STRICT
assert abs(float(wnv_m.power_residual) - 187.04) < STRICT
assert abs(float(wnv_m.energy_residual) - 1496.32) < STRICT
print("WNV unique subset:", ", ".join(wnv_combo))
print("named trio:", wnv_mw, "MW /", wnv_mwh, "MWh; live shallow closed")
print("remaining medium = aggregate: 187.04 MW / 1496.32 MWh (Step Change)")

# %% [markdown]
# ## 4. SQ FY2028-29: exact equal-MW cross-depth swap
#
# Baseline has 0 MW / −400 MWh in medium and 0 MW / +400 MWh in shallow. Therefore the correcting
# map must preserve MW while shifting 400 MWh from medium to shallow.
#
# Search all active SQ medium subsets against all active SQ shallow subsets for
# `medium→shallow − shallow→medium = (0 MW, +400 MWh)`. The solution is unique:
#
# - Noblevale BESS: medium → shallow, 200 MW / 600 MWh
# - Punchs Creek Solar Farm BESS: shallow → medium, 200 MW / 200 MWh
#
# Net depth transfer: 0 MW / +400 MWh to shallow. This closes both depth residuals without changing
# the aggregate and does **not** alter Teebar (400 MW / 1,600 MWh, 4 h).

# %%
sq_m = row("SQ", "2028-29", "medium")
sq_s = row("SQ", "2028-29", "shallow")
assert abs(float(sq_m.power_residual)) < STRICT
assert abs(float(sq_m.energy_residual)) < STRICT
assert abs(float(sq_s.power_residual)) < STRICT
assert abs(float(sq_s.energy_residual)) < STRICT

sq_medium = sorted(
    {
        s
        for s in named.loc[
            (named.subregion == "SQ") & (named.technology_depth == "medium"), "station"
        ]
        if any(abs(x) > STRICT for x in station_contribution(s, "2028-29"))
    }
)
sq_shallow = sorted(
    {
        s
        for s in named.loc[
            (named.subregion == "SQ") & (named.technology_depth == "shallow"), "station"
        ]
        if any(abs(x) > STRICT for x in station_contribution(s, "2028-29"))
    }
)


def subset_vectors(stations: list[str], fy: str):
    out = []
    for r in range(len(stations) + 1):
        for combo in combinations(stations, r):
            vals = [station_contribution(s, fy) for s in combo]
            out.append((combo, sum(p for p, _ in vals), sum(e for _, e in vals)))
    return out


medium_subsets = subset_vectors(sq_medium, "2028-29")
shallow_subsets = subset_vectors(sq_shallow, "2028-29")
sq_solutions = []
for m_combo, m_mw, m_mwh in medium_subsets:
    if not m_combo:
        continue
    for s_combo, s_mw, s_mwh in shallow_subsets:
        if not s_combo:
            continue
        if abs((m_mw - s_mw) - 0.0) < STRICT and abs((m_mwh - s_mwh) - 400.0) < STRICT:
            sq_solutions.append((m_combo, s_combo))

assert sq_solutions == [(("Noblevale BESS",), ("Punchs Creek Solar Farm BESS",))]
assert station_contribution("Noblevale BESS", "2028-29") == (200.0, 600.0)
assert station_contribution("Punchs Creek Solar Farm BESS", "2028-29") == (200.0, 200.0)

teebar = named[named.station == "Teebar Creek BESS"].iloc[0]
assert abs(float(teebar.pmax) - 400.0) < STRICT
assert abs(float(teebar.emax) - 1600.0) < STRICT
assert abs(float(teebar.duration_hours) - 4.0) < STRICT
print("SQ unique swap: Noblevale medium → shallow; Punchs Creek shallow → medium")
print("net transfer: 0 MW / +400 MWh to shallow; Teebar remains 4 h")

# %% [markdown]
# ## 5. Full map
#
# Relative to generic IASR duration buckets, the complete station-level Core-accounting map is:
#
# | Station | IASR depth | Core depth |
# |---|---|---|
# | Phoenix Pumped Hydro Project | medium | deep |
# | Liddell BESS | shallow | medium |
# | Eraring Big Battery 2 | medium | shallow |
# | Stanwell BESS | medium | shallow |
# | Summerfield BESS 1 | medium | shallow |
# | Summerfield BESS 2 | medium | shallow |
# | Baranduda BESS | medium | shallow |
# | Kiamal BESS | medium | shallow |
# | Mortlake Energy Hub BESS | medium | shallow |
# | Noblevale BESS | medium | shallow |
# | Punchs Creek Solar Farm BESS | shallow | medium |
#
# The scratch builder applies all 11. Check the regenerated matrix: 0 depth negatives,
# 0 one-sided keys, aggregate invariant.

# %%
FINAL_MAP = {
    "Phoenix Pumped Hydro Project": "deep",
    "Liddell BESS": "medium",
    "Eraring Big Battery 2": "shallow",
    "Stanwell BESS": "shallow",
    "Summerfield BESS 1": "shallow",
    "Summerfield BESS 2": "shallow",
    "Baranduda BESS": "shallow",
    "Kiamal BESS": "shallow",
    "Mortlake Energy Hub BESS": "shallow",
    "Noblevale BESS": "shallow",
    "Punchs Creek Solar Farm BESS": "medium",
}

for station, target_depth in FINAL_MAP.items():
    assets = named[named.station == station]
    assert len(assets), station
    assert set(assets.depth) == {target_depth}, (
        station,
        set(assets.depth),
        target_depth,
    )
    assert set(assets.technology_depth) != {target_depth}, station


def residual_classes(df: pd.DataFrame) -> pd.Series:
    pz = df.power_residual.abs() <= STRICT
    ez = df.energy_residual.abs() <= STRICT
    negative = (df.power_residual < -STRICT) | (df.energy_residual < -STRICT)
    one_sided = (pz ^ ez) & ~negative
    out = pd.Series("positive", index=df.index, dtype="object")
    out[pz & ez] = "zero"
    out[one_sided] = "one_sided"
    out[negative] = "negative"
    return out


depth_classes = residual_classes(matrix)
aggregate = matrix.groupby(
    ["scenario", "financial_year", "subregion"], as_index=False
).agg(
    power_residual=("power_residual", "sum"),
    energy_residual=("energy_residual", "sum"),
)
agg_classes = residual_classes(aggregate)

assert len(matrix) == 3240
assert int((depth_classes == "negative").sum()) == 0
assert int((depth_classes == "one_sided").sum()) == 0
assert int((agg_classes == "negative").sum()) == 0
assert int((agg_classes == "one_sided").sum()) == 0

zero_keys = aggregate[
    (aggregate.power_residual.abs() <= STRICT)
    & (aggregate.energy_residual.abs() <= STRICT)
][["scenario", "financial_year", "subregion"]]
zero_depth = matrix.merge(zero_keys, on=["scenario", "financial_year", "subregion"])
assert (zero_depth.power_residual.abs() <= STRICT).all()
assert (zero_depth.energy_residual.abs() <= STRICT).all()

print("depth:", depth_classes.value_counts().to_dict())
print("aggregate:", agg_classes.value_counts().to_dict())
print("PASS: builder depth map has 0 negative and 0 one-sided depth keys.")

# %% [markdown]
# ## 6. Builder patch
#
# These eight keys are in `CORE_ACCOUNTING_DEPTH_BY_STATION` in
# `build_isp2026_ess_residuals_matrix.py`. Punchs Creek is a 1 h equal-MW counter-swap
# with Noblevale, not a general 1 h → medium rule. Regenerate the matrix before this notebook.

# %%
