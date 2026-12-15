# ---
# jupyter:
#   jupytext:
#     formats: scripts/python/scratch//ipynb,scripts/python/scratch//py:percent
#     text_representation:
#       extension: .py
#       format_name: percent
#       format_version: '1.3'
#       jupytext_version: 1.19.5
# ---

# %% [markdown]
# # Build ISP 2026 ESS residual matrix
#
# Regenerates sibling gitignored CSVs used by the ESS residual proofs:
#
# - `residuals_matrix.csv` (per-depth diagnostics)
# - `named_utility_storage.csv`
# - `ess_aggregate_residuals.csv` (work queue: one row per scenario/FY/subregion)
#
# Residual identity: $\mathrm{residual} = \mathrm{Core} - \mathrm{named}$.
#
# **Two-level reconciliation**
#
# 1. **Level 1 — utility-scale aggregate** (`shallow+medium+deep` per scenario/FY/subregion).
#    Work-queue class is on the merged total, not a single depth.
#    Only a **positive aggregate** residual (both MW and MWh) can become candidate New Entrant storage (`1 MW` steps, `MWh = MW × T h`).
# 2. **Level 2 — depth allocation** after Level 1.
#    If aggregate energy closes, depth ± splits that conserve are `cross_depth_allocation_mismatch` (not New Entrant energy).
#
# **Run this notebook before** ESS residual proofs.
#
# Named-side Core-accounting rules:
# - Named storage MW = Seasonal ratings Winter of the FY end year
#   (FY2026-27 → Winter 2027 = PLEXOS Max Power on 1 July 2027).
#   This is storage-specific. Generator/REZ Core FY stays 1 July of the start year.
#   Published 0 is 0, not Typical. Missing Winter cell falls back to Summer typical / nameplate.
#   Eraring BB2 FY2026-27 is an explicit Core exception (240 / 1390) despite Winter 2026 = 0.
# - include small BESS (no `pmax <= 30` drop; keeps QPBESS)
# - FY gate: commission < next 1 July; retire from 1 July of Expected Closure Year
# - depth exceptions: 11 stations in `CORE_ACCOUNTING_DEPTH_BY_STATION` (`technology_depth` kept).
#   Punchs Creek is an equal-MW counter-swap with Noblevale, not a 1 h → medium rule.
# - Waratah contributes zero in FY2026-27 only; later FYs use its FY-end Winter MW and 1679 MWh
# - scheme energy: Shoalhaven → 6422; Kidston → 2000 once (pmax unchanged)
# - Core generic duration emax: Wivenhoe units → pmax × 10 h (2850 each; replaces IASR 3000)
#
# Pure Python (`openpyxl` + `pandas`). `*.csv` is gitignored.

# %%
from __future__ import annotations

import math
import re
import warnings
from dataclasses import dataclass, replace
from datetime import date, datetime
from pathlib import Path

import pandas as pd
from openpyxl import load_workbook

CDP = "CDP4 (ODP)"
DEPTH_FROM_LABEL = {
    "Shallow utility-scale storage": "shallow",
    "Medium utility-scale storage": "medium",
    "Deep utility-scale storage": "deep",
}
CORE_FILES = {
    1: "2026 ISP - Slower Growth - Core.xlsx",
    2: "2026 ISP - Step Change - Core.xlsx",
    3: "2026 ISP - Accelerated Transition - Core.xlsx",
}
EXCLUDE_STATIONS = {
    "Snowy 2.0",
    "Borumba Pumped Hydro",
}

# Core-accounting depth exceptions (technology/duration depth unchanged in comments;
# named residual booking uses these overrides).
CORE_ACCOUNTING_DEPTH_BY_STATION = {
    "Phoenix Pumped Hydro Project": "deep",  # tech duration → medium
    "Liddell BESS": "medium",  # tech duration → shallow
    "Eraring Big Battery 2": "shallow",  # tech 4 h → medium; Core SNW shallow
    "Stanwell BESS": "shallow",  # tech 4 h → medium; Core CQ shallow 300/1200
    "Summerfield BESS 1": "shallow",  # tech 4 h → medium; Core CSA shallow
    "Summerfield BESS 2": "shallow",
    "Baranduda BESS": "shallow",  # tech 4 h → medium; Core WNV shallow
    "Kiamal BESS": "shallow",  # with Baranduda + Mortlake Energy Hub
    "Mortlake Energy Hub BESS": "shallow",  # completes WNV shallow from FY2028-29
    "Noblevale BESS": "shallow",  # SQ 0 MW / +400 MWh split; pair with Punchs Creek
    "Punchs Creek Solar Farm BESS": "medium",  # 1 h tech; equal-MW counter-swap, not a 1 h→medium rule
}

# Core FY2026-27 SNW shallow contains Eraring BB2 (240 MW / 1390 MWh).
# End-year Winter 2027 is already 240; keep the override explicit anyway.
# Do not generalise Winter 0 → Typical.
CORE_FY_NAMED_OVERRIDE = {
    ("Eraring Big Battery 2", "2026-27"): (240.0, 1390.0),
    # Core begins accounting for Waratah in FY2027-28, not at commissioning.
    ("Waratah Super Battery", "2026-27"): (0.0, 0.0),
}

# Shared-reservoir / Core-accounting scheme energy: keep unit pmax, count energy once.
# owner_asset_key receives scheme_emax_mwh; sibling units in the scheme get emax=0.
SCHEME_ENERGY_OWNERSHIP = (
    {
        "name": "Shoalhaven",
        "asset_keys": frozenset({"SHGEN01", "SHGEN02", "SHGEN03", "SHGEN04"}),
        "scheme_emax_mwh": 6422.0,  # Core CNSW deep energy owner (not unit-sum 9680)
        "owner_asset_key": "SHGEN01",
    },
    {
        "name": "Kidston",
        "asset_keys": frozenset(
            {
                "Kidston Pumped Storage Hydro 1",
                "Kidston Pumped Storage Hydro 2",
            }
        ),
        "scheme_emax_mwh": 2000.0,  # Core NQ medium accounting (not unit-sum 1800)
        "owner_asset_key": "Kidston Pumped Storage Hydro 1",
    },
)

# Core workbook replaces IASR unit emax with generic duration × unit pmax.
# Keep 2026 unit granularity (W/HOE#1, W/HOE#2); do not merge into one scheme row.
# NOTE: for these assets Core uses generic * 10h rather than IASR Maximum-capacity MWh.
CORE_UNIT_EMAX_HOURS = (
    {
        "name": "Wivenhoe",
        "asset_keys": frozenset({"W/HOE#1", "W/HOE#2"}),
        "hours": 10.0,  # Core: emax = pmax × 10 h → 285 × 10 = 2850 each
    },
)


def apply_scheme_energy_ownership(assets: list[NamedAsset]) -> list[NamedAsset]:
    """Rewrite emax for shared-reservoir schemes; pmax unchanged."""
    by_key = {a.asset_key: a for a in assets}
    for scheme in SCHEME_ENERGY_OWNERSHIP:
        keys = scheme["asset_keys"]
        present = [k for k in keys if k in by_key]
        if not present:
            continue
        owner = scheme["owner_asset_key"]
        if owner not in by_key:
            owner = present[0]
        for key in present:
            a = by_key[key]
            new_emax = float(scheme["scheme_emax_mwh"]) if key == owner else 0.0
            by_key[key] = replace(a, emax=new_emax)
    return list(by_key.values())


def apply_core_unit_emax_hours(assets: list[NamedAsset]) -> list[NamedAsset]:
    """Rewrite unit emax as pmax × Core generic hours; pmax unchanged."""
    by_key = {a.asset_key: a for a in assets}
    for rule in CORE_UNIT_EMAX_HOURS:
        hours = float(rule["hours"])
        for key in rule["asset_keys"]:
            if key not in by_key:
                continue
            a = by_key[key]
            by_key[key] = replace(a, emax=float(a.pmax) * hours)
    return list(by_key.values())


def fy_end(fy: str) -> date:
    """Exclusive end of financial year: 1 July of the ending calendar year + 0 days → next FY start."""
    start_year = int(fy.split("-")[0])
    return date(start_year + 1, 7, 1)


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
            if (cand / "data" / "ISP26" / "pisp-downloads").is_dir() and (
                cand / "Project.toml"
            ).is_file():
                return cand
    raise FileNotFoundError("project root not found")


def locate(path: Path) -> Path:
    if path.exists():
        return path
    # Prefer the path as provided (usually already relative); never require callers
    # to pass absolute host paths into notebooks.
    raise FileNotFoundError(f"Could not find {path.as_posix()}")


def repo_rel(path: Path, root: Path) -> str:
    """Printable path relative to the ParseISP project root (never absolute)."""
    path = path.resolve()
    root = root.resolve()
    try:
        return path.relative_to(root).as_posix()
    except ValueError:
        return path.name


def storage_depth(hours: float) -> str:
    if hours < 4:
        return "shallow"
    if hours <= 12:
        return "medium"
    return "deep"


def fy_start(fy: str) -> date:
    return date(int(fy.split("-")[0]), 7, 1)


def parse_date(value) -> date | None:
    if value is None or value == "":
        return None
    if isinstance(value, datetime):
        return value.date()
    if isinstance(value, date):
        return value
    if isinstance(value, (int, float)):
        try:
            from datetime import timedelta

            return date(1899, 12, 30) + timedelta(days=int(value))
        except OverflowError, ValueError, OSError:
            return None
    text = str(value).strip()
    if len(text) >= 10 and text[4] == "-" and text[7] == "-":
        try:
            return date.fromisoformat(text[:10])
        except ValueError:
            return None
    for sep in ("/", "-"):
        parts = text.split(sep)
        if len(parts) == 3 and all(p.isdigit() for p in parts):
            a, b, c = map(int, parts)
            # d/m/Y or Y/m/d
            if c >= 1000:
                d, mo, y = a, b, c
            elif a >= 1000:
                y, mo, d = a, b, c
            else:
                continue
            try:
                return date(y, mo, d)
            except ValueError:
                return None
    return None


def failure_class(source_p, source_e, res_p, res_e) -> str:
    vals = (source_p, source_e, res_p, res_e)
    if not all(math.isfinite(x) for x in vals):
        return "non_finite"
    if min(source_p, source_e) < -1e-9:
        return "negative_source"
    # Near-zero float noise must not become a false negative residual.
    if res_p < -1e-6 or res_e < -1e-6:
        return "negative_residual"
    p_zero = abs(res_p) <= 1e-6
    e_zero = abs(res_e) <= 1e-6
    if p_zero != e_zero:
        return "one_sided_mw_mwh"
    return "ok"


def apply_cross_depth_allocation_classes(matrix: pd.DataFrame) -> pd.DataFrame:
    """Reclassify energy-only depth overshoots when aggregate energy closes.

    Visible Core Capacity reports merged utility-scale storage. If
    shallow+medium+deep energy residuals sum to ~0 for a
    (scenario, FY, subregion), an energy-only ``negative_residual`` at one
    depth is a ``cross_depth_allocation_mismatch`` (Level 1 closed), not a
    New Entrant energy gap.
    """
    out = matrix.copy()
    depth_mask = out["depth"].isin(["shallow", "medium", "deep"])
    keys = ["scenario", "financial_year", "subregion"]
    agg = (
        out.loc[depth_mask]
        .groupby(keys, sort=False)
        .agg(
            aggregate_power_residual=("power_residual", "sum"),
            aggregate_energy_residual=("energy_residual", "sum"),
        )
        .reset_index()
    )
    out = out.merge(agg, on=keys, how="left")
    # Non utility-scale depths (if any) leave aggregates NaN → fill from row
    out["aggregate_power_residual"] = out["aggregate_power_residual"].fillna(
        out["power_residual"]
    )
    out["aggregate_energy_residual"] = out["aggregate_energy_residual"].fillna(
        out["energy_residual"]
    )

    energy_closed = out["aggregate_energy_residual"].abs() <= 1e-6
    energy_only_neg = (
        (out["failure_class"] == "negative_residual")
        & (out["power_residual"] >= -1e-6)
        & (out["energy_residual"] < -1e-6)
        & depth_mask
    )
    reclass = energy_closed & energy_only_neg
    out.loc[reclass, "failure_class"] = "cross_depth_allocation_mismatch"
    out.loc[reclass, "consistent"] = True
    n = int(reclass.sum())
    if n:
        print(
            f"Reclassified {n} depth rows as cross_depth_allocation_mismatch "
            "(aggregate energy residual ~0)."
        )
    return out


def build_aggregate_table(matrix: pd.DataFrame) -> pd.DataFrame:
    """One row per scenario/FY/subregion over shallow+medium+deep.

    The work queue is every row whose merged utility-scale total does not
    reconcile. New Entrant is eligible only when the aggregate residual is
    positive on both MW and MWh and no depth still overshoots Core.
    """
    depth = matrix[matrix["depth"].isin(["shallow", "medium", "deep"])]
    rows: list[dict] = []
    for (scenario, fy, subregion), g in depth.groupby(
        ["scenario", "financial_year", "subregion"], sort=False
    ):
        agg_p = float(g["power_residual"].sum())
        agg_e = float(g["energy_residual"].sum())
        p_zero = abs(agg_p) <= 1e-6
        e_zero = abs(agg_e) <= 1e-6
        p_neg = agg_p < -1e-6
        e_neg = agg_e < -1e-6
        p_pos = agg_p > 1e-6
        e_pos = agg_e > 1e-6
        depth_overshoot = bool(
            ((g["power_residual"] < -1e-6) | (g["energy_residual"] < -1e-6)).any()
        )
        if p_zero and e_zero:
            cls = "reconciled"
            status = "cross_depth_allocation_mismatch" if depth_overshoot else "ok"
            eligible = False
        elif p_zero != e_zero:
            cls = "one_sided"
            status = "unresolved"
            eligible = False
        elif p_neg or e_neg:
            cls = "negative"
            status = "unresolved"
            eligible = False
        elif p_pos and e_pos and depth_overshoot:
            cls = "positive_depth_unresolved"
            status = "unresolved"
            eligible = False
        elif p_pos and e_pos:
            cls = "positive_usable"
            status = "ok"
            eligible = True
        else:
            cls = "one_sided"
            status = "unresolved"
            eligible = False
        rows.append(
            {
                "scenario": scenario,
                "financial_year": fy,
                "subregion": subregion,
                "core_total_mw": float(g["source_power"].sum()),
                "named_total_mw": float(g["named_power"].sum()),
                "aggregate_residual_mw": agg_p,
                "core_total_mwh": float(g["source_energy"].sum()),
                "named_total_mwh": float(g["named_energy"].sum()),
                "aggregate_residual_mwh": agg_e,
                "depth_allocation_status": status,
                "new_entrant_eligible": eligible,
                "aggregate_class": cls,
            }
        )
    return pd.DataFrame(rows)


def print_aggregate_counts(agg: pd.DataFrame) -> None:
    labels = (
        ("negative", "aggregate negative"),
        ("one_sided", "aggregate one-sided"),
        ("reconciled", "aggregate zero/reconciled"),
        ("positive_usable", "aggregate positive usable"),
        (
            "positive_depth_unresolved",
            "aggregate positive but depth allocation unresolved",
        ),
    )
    counts = agg["aggregate_class"].value_counts()
    print(f"Aggregate keys: {len(agg)}")
    for key, label in labels:
        print(f"  {label}: {int(counts.get(key, 0))}")
    known = [k for k, _ in labels]
    leftover = counts.drop(
        labels=[k for k in known if k in counts.index], errors="ignore"
    )
    if len(leftover):
        print("  other:")
        print(leftover.to_string())
    hard = agg[agg["aggregate_class"].isin(["negative", "one_sided"])]
    print(f"Hard accounting (negative + one-sided): {len(hard)}")
    print(
        "Investigate only hard rows; positive_usable is New Entrant, "
        "not a named-side defect."
    )


@dataclass
class NamedAsset:
    asset_key: str
    subregion: str
    depth: str  # Core-accounting depth used in residual named totals
    technology_depth: str  # generic duration depth (before exceptions)
    pmax: float  # Summer typical / nameplate fallback (not Core-FY MW)
    emax: float
    nameplate_mw: float
    station: str
    technology: str
    duration_hours: float
    commission: date | None
    retirement_year: int | None
    winter_mw_by_fy: dict[str, float]


def read_duration_hours(path: Path) -> dict[str, float]:
    wb = load_workbook(path, read_only=True, data_only=True)
    ws = wb["Storage properties"]
    out: dict[str, float] = {}
    for row in ws.iter_rows(min_row=1, values_only=True):
        name, energy = row[1], row[3]
        if isinstance(name, str) and isinstance(energy, (int, float)) and energy > 0:
            out[name.strip()] = float(energy)
    wb.close()
    return out


def read_commissioning(path: Path) -> dict[str, date]:
    wb = load_workbook(path, read_only=True, data_only=True)
    ws = wb["Maximum capacity"]
    headers = header_row = None
    for i, row in enumerate(ws.iter_rows(min_row=1, max_row=20, values_only=True), 1):
        vals = list(row)
        if "IASR ID" in vals:
            headers = vals
            header_row = i
            break
    if headers is None:
        wb.close()
        raise RuntimeError("Maximum capacity: IASR ID header not found")
    id_i = headers.index("IASR ID")
    c_i = (
        headers.index("Commissioning date")
        if "Commissioning date" in headers
        else (
            headers.index("Commissioning Date")
            if "Commissioning Date" in headers
            else 7
        )
    )
    station_i = headers.index("Power Station") if "Power Station" in headers else 1
    out: dict[str, date] = {}
    for row in ws.iter_rows(min_row=header_row + 1, values_only=True):
        key = row[id_i] if id_i < len(row) else None
        if not isinstance(key, str) or not key.strip():
            continue
        d = parse_date(row[c_i] if c_i < len(row) else None)
        if d is None:
            continue
        out[key.strip()] = d
        station = row[station_i] if station_i < len(row) else None
        if isinstance(station, str) and station.strip():
            out.setdefault(station.strip(), d)
    wb.close()
    return out


def read_retirements(path: Path) -> dict[str, int]:
    wb = load_workbook(path, read_only=True, data_only=True)
    ws = wb["Retirement"]
    headers = header_row = None
    for i, row in enumerate(ws.iter_rows(min_row=1, max_row=20, values_only=True), 1):
        vals = list(row)
        if "IASR ID" in vals:
            headers = vals
            header_row = i
            break
    if headers is None:
        wb.close()
        raise RuntimeError("Retirement: IASR ID header not found")
    id_i = headers.index("IASR ID")
    # Expected Closure Year (Calendar year)
    year_i = None
    for h in headers:
        if isinstance(h, str) and "Closure Year" in h:
            year_i = headers.index(h)
            break
    if year_i is None:
        wb.close()
        raise RuntimeError("Retirement: Closure Year column not found")
    station_i = headers.index("Power Station") if "Power Station" in headers else 2
    out: dict[str, int] = {}
    for row in ws.iter_rows(min_row=header_row + 1, values_only=True):
        key = row[id_i] if id_i < len(row) else None
        if not isinstance(key, str) or not key.strip():
            continue
        year = row[year_i] if year_i < len(row) else None
        if not isinstance(year, (int, float)):
            continue
        y = int(year)
        out[key.strip()] = y
        station = row[station_i] if station_i < len(row) else None
        if isinstance(station, str) and station.strip():
            out.setdefault(station.strip(), y)
    wb.close()
    return out


def duration_for(
    tech: str, station: str, asset_key: str, lookup: dict[str, float]
) -> float:
    for key in (station, asset_key, tech):
        if key in lookup:
            return lookup[key]
    m = re.search(r"(\d+)\s*hrs?", tech, re.IGNORECASE)
    if m:
        return float(m.group(1))
    if "1wk" in tech.lower() or "1 week" in tech.lower():
        return 168.0
    raise KeyError(f"No duration for {asset_key} / {tech}")


SEASONAL_WINTER_YEARS = tuple(f"{y}-{str(y + 1)[-2:]}" for y in range(2025, 2035))


def read_seasonal_winter_mw(path: Path) -> dict[str, dict[str, float]]:
    """IASR Seasonal ratings Winter block, keyed by IASR ID and station name.

    Winter headers are calendar years (2025, 2026, ...). Named storage MW for
    Core FY2026-27 joins Winter of the FY *end* calendar year (2027), matching
    PLEXOS Max Power on 1 July 2027. This is not a Core FY-axis shift.
    Same-index Typical/Winter columns are start-year aligned. Store the series
    under the Core FY label.
    """
    wb = load_workbook(path, read_only=True, data_only=True)
    ws = wb["Seasonal ratings"]
    rows = list(ws.iter_rows(min_row=40, values_only=True))
    wb.close()
    header = None
    header_i = None
    winter_start = 25
    for i, row in enumerate(rows):
        if row[1] == "IASR ID" and row[15] == "2025-26" and row[25] == 2025:
            header = list(row)
            header_i = i
            break
    if header is None or header_i is None:
        raise RuntimeError("Seasonal ratings: Winter calendar-year header not found")
    typical_start = 15
    years = []
    winter_col_by_fy: dict[str, int] = {}
    for j in range(10):
        fy_label = str(header[typical_start + j])
        if fy_label != SEASONAL_WINTER_YEARS[j]:
            raise RuntimeError(
                f"Seasonal ratings Typical FY mismatch at col {typical_start + j}: "
                f"{fy_label!r} != {SEASONAL_WINTER_YEARS[j]!r}"
            )
        end_year = int(fy_label[:4]) + 1
        col = None
        for k in range(10):
            wy = header[winter_start + k]
            if isinstance(wy, (int, float)) and int(wy) == end_year:
                col = winter_start + k
                break
        years.append(fy_label)
        if col is not None:
            winter_col_by_fy[fy_label] = col
    if "2026-27" not in winter_col_by_fy:
        raise RuntimeError("Seasonal ratings: Winter 2027 column missing for FY2026-27")
    out: dict[str, dict[str, float]] = {}
    for row in rows[header_i + 1 :]:
        key = row[1]
        if not isinstance(key, str) or not key.strip():
            continue
        series: dict[str, float] = {}
        for fy, col in winter_col_by_fy.items():
            val = row[col]
            if isinstance(val, (int, float)):
                series[fy] = float(val)
        if not series:
            continue
        station = str(row[2]).strip() if isinstance(row[2], str) else ""
        for name in (key.strip(), station):
            if name:
                out[name] = series
    return out


def named_mw_mwh_for_core_fy(asset: NamedAsset, fy: str) -> tuple[float, float]:
    """Named MW/MWh subtracted from a Core FY column.

    Named storage MW for Core FY2026-27 uses Seasonal ratings Winter 2027
    (FY end calendar year / Max Power on 1 July 2027). A published 0 is 0
    (MW and MWh). A missing Winter cell falls back to typical/nameplate and
    static emax. After the last published end-year Winter, continue that last
    value, including 0.
    """
    override = CORE_FY_NAMED_OVERRIDE.get((asset.station, fy))
    if override is not None:
        return override
    series = asset.winter_mw_by_fy
    mw = None
    if fy in series:
        mw = series[fy]
    elif series:
        fy_year = int(fy[:4])
        last_fy = max(series, key=lambda label: int(label[:4]))
        if fy_year > int(last_fy[:4]):
            mw = series[last_fy]
    if mw is None:
        return float(asset.pmax), float(asset.emax)
    if mw == 0.0:
        return 0.0, 0.0
    return mw, float(asset.emax)


def build_named(path: Path) -> list[NamedAsset]:
    hours = read_duration_hours(path)
    commission = read_commissioning(path)
    retirements = read_retirements(path)
    winter_mw = read_seasonal_winter_mw(path)
    wb = load_workbook(path, read_only=True, data_only=True)
    ws = wb["Existing Gen Data Summary"]
    headers = header_row = None
    for i, row in enumerate(ws.iter_rows(min_row=1, max_row=15, values_only=True), 1):
        if row[1] == "IASR ID":
            headers = list(row)
            header_row = i
            break
    if headers is None:
        wb.close()
        raise RuntimeError("Existing Gen Data Summary: IASR ID header not found")

    def col(name: str) -> int:
        return headers.index(name)

    assets: list[NamedAsset] = []
    for row in ws.iter_rows(min_row=header_row + 1, values_only=True):
        asset_key = row[col("IASR ID")]
        if not isinstance(asset_key, str) or not asset_key.strip():
            continue
        tech = row[col("Technology Type")]
        if not isinstance(tech, str):
            continue
        if not tech.startswith(("Battery storage", "Pumped Hydro")):
            continue
        station = str(row[col("Power Station")]).strip()
        if station in EXCLUDE_STATIONS:
            continue
        nameplate = row[col("Maximum capacity (MW)")]
        emax = row[col("Storage capacity (MWh)")]
        if not isinstance(nameplate, (int, float)) or float(nameplate) <= 0:
            continue
        if not isinstance(emax, (int, float)):
            continue
        # Static fallback MW: Summer typical when published, else nameplate.
        # Core-FY named MW is Winter[FY end calendar year] via
        # named_mw_mwh_for_core_fy. Do not drop small BESS (QPBESS).
        typical = row[col("Summer typical rating (MW)")]
        if isinstance(typical, (int, float)) and float(typical) > 0:
            pmax = float(typical)
        else:
            pmax = float(nameplate)
        subregion = str(row[col("Sub-region")]).strip()
        duration = duration_for(tech, station, asset_key.strip(), hours)
        tech_depth = storage_depth(duration)
        depth = CORE_ACCOUNTING_DEPTH_BY_STATION.get(station, tech_depth)
        key = asset_key.strip()
        cdate = commission.get(key) or commission.get(station)
        ryear = retirements.get(key) or retirements.get(station)
        assets.append(
            NamedAsset(
                asset_key=key,
                subregion=subregion,
                depth=depth,
                technology_depth=tech_depth,
                pmax=pmax,
                emax=float(emax),
                nameplate_mw=float(nameplate),
                station=station,
                technology=tech.strip(),
                duration_hours=float(duration),
                commission=cdate,
                retirement_year=ryear,
                winter_mw_by_fy=winter_mw.get(key) or winter_mw.get(station) or {},
            )
        )
    wb.close()
    return assets


def read_core_storage(path: Path, sheet: str) -> tuple[pd.DataFrame, list[str]]:
    wb = load_workbook(path, read_only=True, data_only=True)
    ws = wb[sheet]
    header = [c.value for c in next(ws.iter_rows(min_row=3, max_row=3))]
    fys = [
        h
        for h in header
        if isinstance(h, str) and len(h) == 7 and h[4] == "-" and h[:4].isdigit()
    ]
    records = []
    for excel_row, row in enumerate(ws.iter_rows(min_row=4, values_only=True), start=4):
        if row[0] != CDP:
            continue
        if row[3] not in DEPTH_FROM_LABEL:
            continue
        rec = {
            "subregion": row[2],
            "depth": DEPTH_FROM_LABEL[row[3]],
            "source_row": excel_row,
        }
        for fy in fys:
            rec[fy] = float(row[header.index(fy)] or 0.0)
        records.append(rec)
    wb.close()
    return pd.DataFrame(records), fys


def named_totals(
    assets: list[NamedAsset], subregion: str, depth: str, fy: str
) -> tuple[float, float, str]:
    # Core FY column includes assets that commission during the FY
    # (commission < next 1 July) and excludes assets from the FY that begins
    # in their Expected Closure Year (calendar year → 1 July of that year).
    start = fy_start(fy)
    end = fy_end(fy)
    selected = []
    for a in assets:
        if a.subregion != subregion or a.depth != depth:
            continue
        if a.commission is not None and a.commission >= end:
            continue
        if a.retirement_year is not None and start >= date(a.retirement_year, 7, 1):
            continue
        selected.append(a)
    contrib = [named_mw_mwh_for_core_fy(a, fy) for a in selected]
    return (
        sum(p for p, _ in contrib),
        sum(e for _, e in contrib),
        ";".join(a.asset_key for a in selected),
    )


def main() -> None:
    # openpyxl emits this with an absolute package path; keep notebook output clean.
    warnings.filterwarnings(
        "ignore",
        message=r"Data Validation extension is not supported.*",
        category=UserWarning,
        module=r"openpyxl\.worksheet\._reader",
    )
    root = find_project_root()
    pisp = root / "data" / "ISP26" / "pisp-downloads"
    here = Path(__file__).resolve().parent if "__file__" in globals() else Path.cwd()
    # when executed via -c / stdin, write next to intended scratch path
    if here == Path.cwd() or here == Path("/tmp"):
        here = root / "scripts" / "python" / "scratch"
    inputs = locate(pisp / "2026-isp-inputs-and-assumptions-workbook.xlsm")
    cores = {
        s: locate(pisp / "Core scenarios" / name) for s, name in CORE_FILES.items()
    }
    out_named = here / "named_utility_storage.csv"
    out_matrix = here / "residuals_matrix.csv"

    print("Inputs:", repo_rel(inputs, root))
    named_assets = apply_scheme_energy_ownership(build_named(inputs))
    named_assets = apply_core_unit_emax_hours(named_assets)
    named_df = pd.DataFrame(
        [
            {
                "asset_key": a.asset_key,
                "subregion": a.subregion,
                "depth": a.depth,
                "technology_depth": a.technology_depth,
                "pmax": a.pmax,
                "emax": a.emax,
                "nameplate_mw": a.nameplate_mw,
                "station": a.station,
                "technology": a.technology,
                "duration_hours": a.duration_hours,
                "commission": a.commission.isoformat() if a.commission else "",
                "retirement_year": a.retirement_year
                if a.retirement_year is not None
                else "",
            }
            for a in named_assets
        ]
    )
    print(f"Named utility assets: {len(named_df)}")
    print(named_df.groupby("depth").size())

    matrix_rows: list[dict] = []
    for scenario, core_path in cores.items():
        cap, fys = read_core_storage(core_path, "Storage Capacity")
        en, _ = read_core_storage(core_path, "Storage Energy")
        en_idx = {
            (row["subregion"], row["depth"]): row
            for row in en.to_dict(orient="records")
        }
        for row in cap.to_dict(orient="records"):
            e = en_idx[(row["subregion"], row["depth"])]
            for fy in fys:
                source_p = float(row[fy])
                source_e = float(e[fy]) * 1000.0
                named_p, named_e, names = named_totals(
                    named_assets, row["subregion"], row["depth"], fy
                )
                res_p = source_p - named_p
                res_e = source_e - named_e
                fc = failure_class(source_p, source_e, res_p, res_e)
                matrix_rows.append(
                    {
                        "scenario": scenario,
                        "financial_year": fy,
                        "subregion": row["subregion"],
                        "depth": row["depth"],
                        "capacity_source_row": int(row["source_row"]),
                        "energy_source_row": int(e["source_row"]),
                        "source_power": source_p,
                        "source_energy": source_e,
                        "named_power": named_p,
                        "named_energy": named_e,
                        "power_residual": res_p,
                        "energy_residual": res_e,
                        "named_assets": names,
                        "failure_class": fc,
                        "consistent": fc == "ok",
                    }
                )
        print(f"Read scenario {scenario} ({repo_rel(core_path, root)})")

    matrix = pd.DataFrame(matrix_rows)
    matrix = apply_cross_depth_allocation_classes(matrix)
    print(f"Checked {len(matrix)} keys; failed {int((~matrix.consistent).sum())}.")
    print(matrix.failure_class.value_counts())

    agg = build_aggregate_table(matrix)
    print_aggregate_counts(agg)
    out_agg = here / "ess_aggregate_residuals.csv"

    named_df.to_csv(out_named, index=False)
    matrix.to_csv(out_matrix, index=False)
    agg.to_csv(out_agg, index=False)
    print("Wrote", repo_rel(out_named, root))
    print("Wrote", repo_rel(out_matrix, root))
    print("Wrote", repo_rel(out_agg, root))


if __name__ == "__main__":
    main()

# %%
