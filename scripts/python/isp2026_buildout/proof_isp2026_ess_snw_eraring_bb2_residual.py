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
# # ISP 2026 ESS residual accounting — SNW / Eraring BB2 / Waratah
#
# Residual identity:
#
# $$
# \mathrm{residual} = \mathrm{Core} - \mathrm{named}.
# $$
#
# Scope: ISP 2026 · SNW · utility-scale storage · all three Core scenarios.
# The nine early-FY SNW aggregate negatives come from two named-side
# Core-accounting mismatches; they do not indicate missing Core storage.
#
# 1. **Waratah Super Battery** has zero Core contribution in FY2026-27 only.
#    From FY2027-28 include FY-end Winter MW and 1679 MWh on the named side.
# 2. **Eraring Big Battery 2** is IASR `4hrs` → generic **medium**, but Core books
#    the 240 MW / 1390 MWh in SNW **shallow**. Keep `technology_depth = medium`;
#    set `core_accounting_depth = shallow`.
#
# Together, FY2026-27 Core SNW shallow equals the other four SNW named batteries
# exactly. Later-FY Core steps include Waratah as well as New Entrants;
# `Dispatchable Built` alone does not identify the split.
#
# Keep the generic duration boundary (`h < 4` shallow; `h ≤ 12` medium) and
# retain BB2 as named storage.
#
# Sources: Core `Storage Capacity` / `Storage Energy` / `Dispatchable Built`;
# IASR `Existing Gen Data Summary`, `Maximum capacity`, `Network capability`.
#
# **Regenerate first:** run `build_isp2026_ess_residuals_matrix.py` so sibling
# `residuals_matrix.csv` / `named_utility_storage.csv` /
# `ess_aggregate_residuals.csv` exist.

# %%
from __future__ import annotations

import warnings
from datetime import date, datetime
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

CDP = "CDP4 (ODP)"
REGION = "NSW"
SUBREGION = "SNW"
DEPTH_MEDIUM = "Medium utility-scale storage"
DEPTH_SHALLOW = "Shallow utility-scale storage"
FY26 = "2026-27"
FY27 = "2027-28"
ASSET_BB2 = "Eraring Big Battery 2"
STATION_WARATAH = "Waratah Super Battery"
CORE_FILES = {
    1: "2026 ISP - Slower Growth - Core.xlsx",
    2: "2026 ISP - Step Change - Core.xlsx",
    3: "2026 ISP - Accelerated Transition - Core.xlsx",
}

# IASR Core-accounting MW/MWh for SNW named batteries that Core actually books.
SNW_CORE_NAMED = (
    ("WALGRV1", "Wallgrove Grid Battery project", 50.0, 2700.0),
    ("Eraring Big Battery", "Eraring Big Battery", 460.0, 1730.0),
    ("Smithfield BESS", "Smithfield BESS", 65.0, 130.0),
    (ASSET_BB2, ASSET_BB2, 240.0, 1390.0),
)
NAMED_P = sum(row[2] for row in SNW_CORE_NAMED)
NAMED_E = sum(row[3] for row in SNW_CORE_NAMED)
WARATAH_P = 763.2
WARATAH_E = 1679.0
BUILT_DELTAS = {1: 593.0, 2: 532.0, 3: 400.99746054297896}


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
    root = (root or PROJECT_ROOT).resolve()
    try:
        return path.resolve().relative_to(root).as_posix()
    except ValueError:
        return path.name


def locate(path: Path) -> Path:
    if path.exists():
        return path
    raise FileNotFoundError(f"Could not find {path}")


def parse_date(value) -> date | None:
    if isinstance(value, datetime):
        return value.date()
    if isinstance(value, date):
        return value
    return None


PROJECT_ROOT = find_project_root()
pisp = PROJECT_ROOT / "data" / "ISP26" / "pisp-downloads"
INPUTS_PATH = locate(pisp / "2026-isp-inputs-and-assumptions-workbook.xlsm")
CORE_PATHS = {
    sc: locate(pisp / "Core scenarios" / name) for sc, name in CORE_FILES.items()
}
_here = Path(__file__).resolve().parent if "__file__" in globals() else Path.cwd()
MATRIX_PATH = locate(_here / "residuals_matrix.csv")
NAMED_PATH = locate(_here / "named_utility_storage.csv")
AGG_PATH = locate(_here / "ess_aggregate_residuals.csv")

print("Inputs:", display_path(INPUTS_PATH))
print("Matrix:", display_path(MATRIX_PATH))
print("Named: ", display_path(NAMED_PATH))
print("Aggreg:", display_path(AGG_PATH))

# %% [markdown]
# ## 1. IASR — five SNW batteries; four contribute to Core in FY2026-27
#
# Summer typical when published, else nameplate. Waratah summer typical is
# 763.2 MW (peak published 0). BB2 summer typical is 240 MW (peak published 0).
# Read the `Summer typical` and `Summer peak` columns by header: Waratah is
# 763.2 MW and BB2 is 240 MW typical, while both summer peak values are 0.

# %%
wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)
ws = wb["Existing Gen Data Summary"]
headers = None
for row in ws.iter_rows(min_row=1, max_row=15, values_only=True):
    if row[1] == "IASR ID":
        headers = list(row)
        break
assert headers is not None


def col(name: str) -> int:
    return headers.index(name)


iasr_by_station: dict[str, dict] = {}
for row in ws.iter_rows(values_only=True):
    station = row[col("Power Station")]
    tech = row[col("Technology Type")]
    if not isinstance(station, str) or not isinstance(tech, str):
        continue
    if row[col("Sub-region")] != SUBREGION:
        continue
    if not tech.startswith("Battery storage"):
        continue
    typical = row[col("Summer typical rating (MW)")]
    nameplate = float(row[col("Maximum capacity (MW)")])
    pmax = (
        float(typical)
        if isinstance(typical, (int, float)) and float(typical) > 0
        else nameplate
    )
    iasr_by_station[station] = {
        "asset_key": row[col("IASR ID")],
        "tech": tech,
        "status": row[col("Status")],
        "nameplate": nameplate,
        "typical": typical,
        "peak": row[col("Summer peak rating (MW)")],
        "pmax": pmax,
        "emax": float(row[col("Storage capacity (MWh)")]),
    }
wb.close()

for key, station, pmax, emax in SNW_CORE_NAMED:
    row = iasr_by_station[station]
    print(station, row)
    assert row["asset_key"] == key
    assert abs(row["pmax"] - pmax) < 1e-9
    assert abs(row["emax"] - emax) < 1e-9

waratah = iasr_by_station[STATION_WARATAH]
print("Waratah", waratah)
assert waratah["asset_key"] == "WTAHB1"
assert waratah["status"] == "Committed"
assert "2hrs" in waratah["tech"]
assert abs(waratah["pmax"] - WARATAH_P) < 1e-9
assert abs(waratah["emax"] - WARATAH_E) < 1e-9
assert float(waratah["peak"] or 0) == 0.0

bb2 = iasr_by_station[ASSET_BB2]
assert bb2["status"] == "Committed"
assert "4hrs" in bb2["tech"]
assert float(bb2["typical"]) == 240.0
assert float(bb2["peak"] or 0) == 0.0
assert abs(NAMED_P - 815.0) < 1e-9
assert abs(NAMED_E - 5950.0) < 1e-9
print(f"Four Core-booked batteries: {NAMED_P:g} MW / {NAMED_E:g} MWh")

# %% [markdown]
# ## 2. Duration — BB2 is generic medium; Core still books it in shallow
#
# `Battery storage (4hrs storage)` → 4 h. Generic rule: `h < 4` shallow,
# `h ≤ 12` medium. Do not move the 4 h boundary; this is a Phoenix/Liddell-style
# Core-accounting exception.

# %%
hours = 4.0
assert "4hrs" in bb2["tech"]
technology_depth = "shallow" if hours < 4 else "medium" if hours <= 12 else "deep"
assert technology_depth == "medium"
CORE_ACCOUNTING_DEPTH = "shallow"
assert CORE_ACCOUNTING_DEPTH != technology_depth
print(
    f"BB2 technology_depth={technology_depth}; "
    f"core_accounting_depth={CORE_ACCOUNTING_DEPTH}"
)


# %% [markdown]
# ## 3. Core FY2026-27 SNW = those four batteries, BB2 in shallow, no Waratah
#
# Storage Energy is GWh. All three scenarios share the same FY2026-27 stock.


# %%
def read_core_cell(path: Path, sheet: str, fy: str, depth_label: str) -> float:
    wb = load_workbook(path, read_only=True, data_only=True)
    ws = wb[sheet]
    header = [c.value for c in next(ws.iter_rows(min_row=3, max_row=3))]
    fy_idx = header.index(fy)
    match = None
    for row in ws.iter_rows(min_row=4, values_only=True):
        if (
            row[0] == CDP
            and row[1] == REGION
            and row[2] == SUBREGION
            and row[3] == depth_label
        ):
            if match is not None:
                raise ValueError(f"duplicate Core row in {sheet}")
            match = row
    wb.close()
    if match is None:
        raise KeyError(depth_label)
    return float(match[fy_idx] or 0.0)


def read_built_delta(path: Path) -> float:
    wb = load_workbook(path, read_only=True, data_only=True)
    ws = wb["Dispatchable Built"]
    header = [c.value for c in next(ws.iter_rows(min_row=3, max_row=3))]
    i26, i27 = header.index(FY26), header.index(FY27)
    match = None
    for row in ws.iter_rows(min_row=4, values_only=True):
        if row[0] == CDP and row[2] == SUBREGION and row[3] == DEPTH_SHALLOW:
            if match is not None:
                raise ValueError("duplicate Built row")
            match = row
    wb.close()
    if match is None:
        raise KeyError("Dispatchable Built")
    return float(match[i27] or 0.0) - float(match[i26] or 0.0)


for sc, path in CORE_PATHS.items():
    cap_s = read_core_cell(path, "Storage Capacity", FY26, DEPTH_SHALLOW)
    cap_m = read_core_cell(path, "Storage Capacity", FY26, DEPTH_MEDIUM)
    ene_s = read_core_cell(path, "Storage Energy", FY26, DEPTH_SHALLOW) * 1000.0
    ene_m = read_core_cell(path, "Storage Energy", FY26, DEPTH_MEDIUM) * 1000.0
    print(
        f"sc{sc} FY2026-27 Core shallow {cap_s:g} MW / {ene_s:g} MWh; "
        f"medium {cap_m:g} MW / {ene_m:g} MWh"
    )
    assert abs(cap_s - NAMED_P) < 1e-9
    assert abs(ene_s - NAMED_E) < 1e-9
    assert abs(cap_m) < 1e-9
    assert abs(ene_m) < 1e-9

# %% [markdown]
# ## 4. Waratah enters Core in FY2027-28
#
# The FY2026-27 stock is exact without Waratah. From FY2027-28 the named
# contribution includes 150 MW and 1679 MWh; subtracting it leaves exactly
# 2 h New Entrant stock. FY2029-30 uses 850.2 MW under FY-end Winter ratings.
# A matching `Dispatchable Built` increase does not establish that the whole
# increase is New Entrant. The SIPS classification is not a global exclusion.

# %%
wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)
ws = wb["Maximum capacity"]
waratah_commission = bb2_commission = None
for row in ws.iter_rows(min_row=10, values_only=True):
    if row[2] == STATION_WARATAH:
        waratah_commission = parse_date(row[8])
    if row[2] == ASSET_BB2:
        bb2_commission = parse_date(row[8])
wb.close()
print("Waratah commission:", waratah_commission)
print("BB2 commission:    ", bb2_commission)
assert waratah_commission == date(2025, 1, 1)
assert bb2_commission == date(2027, 3, 1)
# FY gate: commission < next 1 July. BB2 2027-03-01 is inside FY2026-27.
assert bb2_commission < date(2027, 7, 1)

wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)
ws = wb["Network capability"]
header_blob = []
for row in ws.iter_rows(min_row=50, max_row=52, values_only=True):
    header_blob.extend(str(c) for c in row if isinstance(c, str))
wb.close()
joined = " ".join(header_blob)
assert "Waratah Super Battery" in joined
assert "SIPS" in joined
print("Network capability uplift headers mention Waratah Super Battery SIPS")

wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)
seasonal = list(wb["Seasonal ratings"].iter_rows(values_only=True))
wb.close()
winter_header = next(r for r in seasonal if r[1] == "IASR ID" and r[15] == "2025-26")
winter_source = next(r for r in seasonal if r[1] == "WTAHB1")
waratah_winter = {
    int(winter_header[25 + j]): float(winter_source[25 + j]) for j in range(10)
}
assert abs(waratah_winter[2028] - 150.0) < 1e-9
assert abs(waratah_winter[2030] - 850.2) < 1e-9

for sc, path in CORE_PATHS.items():
    cap26 = read_core_cell(path, "Storage Capacity", FY26, DEPTH_SHALLOW)
    cap27 = read_core_cell(path, "Storage Capacity", FY27, DEPTH_SHALLOW)
    ene26 = read_core_cell(path, "Storage Energy", FY26, DEPTH_SHALLOW) * 1000.0
    ene27 = read_core_cell(path, "Storage Energy", FY27, DEPTH_SHALLOW) * 1000.0
    built = read_built_delta(path)
    d_cap = cap27 - cap26
    d_ene = ene27 - ene26
    print(
        f"sc{sc} FY2027-28 Core Δ {d_cap:.3f} MW / {d_ene:.3f} MWh; "
        f"Built Δ {built:.3f} MW"
    )
    assert abs(d_cap - BUILT_DELTAS[sc]) < 1e-6
    assert abs(built - BUILT_DELTAS[sc]) < 1e-6
    assert abs(d_cap - WARATAH_P) > 100.0
    leftover_p = cap27 - NAMED_P - waratah_winter[2028]
    leftover_e = ene27 - NAMED_E - 1679.0
    assert leftover_p > 0.0
    assert abs(leftover_e - 2.0 * leftover_p) < 1e-6

# %% [markdown]
# ## 5. Core accounting after the named-side mapping
#
# | Rule | Value |
# |---|---|
# | Waratah Core contribution | zero in FY2026-27; FY-end Winter MW + 1679 MWh thereafter |
# | BB2 `technology_depth` | medium (4 h) |
# | BB2 `core_accounting_depth` | **shallow** |
#
# After the mapping, FY2026-27 SNW aggregate residual is 0; the nine SNW aggregate
# negatives are gone; later-FY leftover is positive New Entrant headroom.

# %%
n = pd.read_csv(NAMED_PATH)
m = pd.read_csv(MATRIX_PATH)
agg = pd.read_csv(AGG_PATH)

waratah_named = n[n.asset_key == "WTAHB1"]
assert len(waratah_named) == 1
assert waratah_named.iloc[0].depth == "shallow"
assert abs(float(waratah_named.iloc[0].emax) - 1679.0) < 1e-9

bb2_named = n[n.asset_key == ASSET_BB2].iloc[0]
assert bb2_named.technology_depth == "medium"
assert bb2_named.depth == "shallow"
assert abs(float(bb2_named.pmax) - 240.0) < 1e-9
assert abs(float(bb2_named.emax) - 1390.0) < 1e-9

snw_neg = agg[
    (agg.subregion.astype(str) == SUBREGION) & (agg.aggregate_class == "negative")
]
print(f"SNW aggregate negatives: {len(snw_neg)}")
assert len(snw_neg) == 0

hard_neg = agg[
    (agg.aggregate_class == "negative")
    & ((agg.aggregate_residual_mw.abs() > 1) | (agg.aggregate_residual_mwh.abs() > 1))
]
print(f"All-region hard aggregate negatives: {len(hard_neg)}")
assert len(hard_neg) == 0

for sc in (1, 2, 3):
    row = agg[
        (agg.scenario == sc)
        & (agg.subregion.astype(str) == SUBREGION)
        & (agg.financial_year == FY26)
    ].iloc[0]
    print(
        f"sc{sc} FY2026-27 aggregate residual "
        f"{row.aggregate_residual_mw} MW / {row.aggregate_residual_mwh} MWh "
        f"class={row.aggregate_class}"
    )
    assert abs(float(row.aggregate_residual_mw)) < 1e-6
    assert abs(float(row.aggregate_residual_mwh)) < 1e-6

    shallow = m[
        (m.scenario == sc)
        & (m.subregion.astype(str) == SUBREGION)
        & (m.depth.astype(str) == "shallow")
        & (m.financial_year == FY26)
    ].iloc[0]
    medium = m[
        (m.scenario == sc)
        & (m.subregion.astype(str) == SUBREGION)
        & (m.depth.astype(str) == "medium")
        & (m.financial_year == FY26)
    ].iloc[0]
    assert ASSET_BB2 in str(shallow.named_assets)
    # Named membership includes the asset even when the FY override is zero.
    assert "WTAHB1" in str(shallow.named_assets)
    assert abs(float(shallow.named_power) - NAMED_P) < 1e-6
    assert abs(float(shallow.named_energy) - NAMED_E) < 1e-6
    assert abs(float(shallow.power_residual)) < 1e-6
    assert abs(float(shallow.energy_residual)) < 1e-6
    assert abs(float(medium.named_power)) < 1e-6
    assert abs(float(medium.named_energy)) < 1e-6

    later = agg[
        (agg.scenario == sc)
        & (agg.subregion.astype(str) == SUBREGION)
        & (agg.financial_year == FY27)
    ].iloc[0]
    assert abs(float(later.named_total_mw) - (NAMED_P + 150.0)) < 1e-6
    assert abs(float(later.named_total_mwh) - (NAMED_E + 1679.0)) < 1e-6
    assert float(later.aggregate_residual_mw) > 0.0

    later_shallow = m[
        (m.scenario == sc)
        & (m.subregion.astype(str) == SUBREGION)
        & (m.depth.astype(str) == "shallow")
        & (m.financial_year == FY27)
    ].iloc[0]
    assert (
        abs(
            float(later_shallow.energy_residual)
            - 2.0 * float(later_shallow.power_residual)
        )
        < 1e-6
    )
    # Preserve the signed non-shallow residuals at their recorded magnitudes.
    non_shallow = m[
        (m.scenario == sc)
        & (m.subregion.astype(str) == SUBREGION)
        & (m.financial_year == FY27)
        & (m.depth.astype(str) != "shallow")
    ]
    print(f"Scenario {sc} non-shallow residual signs:")
    for column in ("power_residual", "energy_residual"):
        values = non_shallow[column].astype(float)
        print(
            column,
            {
                "negative": int((values < 0.0).sum()),
                "zero": int((values == 0.0).sum()),
                "positive": int((values > 0.0).sum()),
            },
        )
    print(
        non_shallow[["depth", "power_residual", "energy_residual"]].to_string(
            index=False, float_format=lambda value: f"{value:.12g}"
        )
    )
    assert later.aggregate_class in {
        "positive_usable",
        "positive_depth_unresolved",
        "reconciled",
    }

# %% [markdown]
# ## 6. Conclusion
#
# | Claim | Evidence |
# |---|---|
# | FY2026-27 Core SNW shallow = 815 MW / 5950 MWh | Storage Capacity / Energy, all 3 scenarios |
# | That stock is WALGRV + Eraring BB + Smithfield + BB2 | IASR summer typical + storage MWh |
# | BB2 generic depth is medium (4 h) | IASR tech `4hrs`; `h < 4` shallow unchanged |
# | Core books BB2 in shallow | Core medium = 0; shallow identity includes 240 / 1390 |
# | Waratah contributes zero in FY2026-27 only | First-year Core stock is exact without it |
# | Waratah contributes from FY2027-28 | Subtract 150 MW / 1679 MWh, leaving exact 2 h New Entrant stock |
# | BB2 FY gate includes FY2026-27 | commission 2027-03-01 < 2027-07-01 |
#
# Core accounting: Waratah contributes zero in FY2026-27; book named BB2 as
# shallow.

# %%
print("SNW Core accounting assertions passed.")
