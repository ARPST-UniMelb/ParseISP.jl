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
# # ISP 2026 ESS ODP residual — SQ medium / Wivenhoe scheme energy
#
# Core assigns 2,850 MWh to each Wivenhoe unit in FY2026-27 (5,700 MWh total),
# while IASR lists 3,000 MWh per unit. This explains the −300 MWh SQ medium
# residual. Including anticipated SQ medium batteries leaves a separate
# −400 MWh energy residual.

# %%
from __future__ import annotations

import warnings
from pathlib import Path

import pandas as pd

warnings.filterwarnings(
    "ignore",
    message=r"Data Validation extension is not supported.*",
    category=UserWarning,
    module=r"openpyxl\.worksheet\._reader",
)

try:
    from openpyxl import load_workbook
except ImportError as exc:  # pragma: no cover
    raise SystemExit("openpyxl required") from exc

try:
    from IPython.display import display
except ImportError:
    display = print

pd.set_option("display.max_columns", 40)
pd.set_option("display.width", 180)
pd.set_option("display.float_format", lambda x: f"{x:,.4f}")

# %% [markdown]
# ## 1. Paths (repo-relative; no host absolutes)


# %%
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
    raise FileNotFoundError(f"Could not find {display_path(path)}")


INPUTS_PATH = locate(
    pisp_downloads_dir / "2026-isp-inputs-and-assumptions-workbook.xlsm"
)
CORE_PATH = locate(
    pisp_downloads_dir / "Core scenarios" / "2026 ISP - Step Change - Core.xlsx"
)
print("Inputs:", display_path(INPUTS_PATH))
print("Core:  ", display_path(CORE_PATH))

# %% [markdown]
# ## 2. IASR Storage properties — Wivenhoe is station-level (scheme)

# %%
wb_in = load_workbook(INPUTS_PATH, read_only=True, data_only=True)
ws = wb_in["Storage properties"]
rows = []
for row in ws.iter_rows(min_row=23, max_row=35, max_col=5, values_only=True):
    if row[1] in (None, "Power Station"):
        continue
    rows.append(
        {
            "station": row[1],
            "installed_mw": row[2],
            "storage_hours": row[3],
            "pumping_efficiency_pct": row[4],
            "scheme_emax_mwh": (row[2] or 0) * (row[3] or 0)
            if row[3] not in (None, "")
            else None,
        }
    )
props = pd.DataFrame(rows)
display(props)
wiv = props.loc[props["station"] == "Wivenhoe"].iloc[0]
SCHEME_EMAX = float(wiv["scheme_emax_mwh"])
print(
    f"Wivenhoe scheme emax = {wiv['installed_mw']} MW × {wiv['storage_hours']} h = {SCHEME_EMAX} MWh"
)

# %% [markdown]
# ## 3. Existing Gen unit inventory — W/HOE#1/#2 each 3000 MWh

# %%
ws = wb_in["Existing Gen Data Summary"]
# Header row 10 (B=IASR ID ... L=MW, M=MWh)
unit_rows = []
for row in ws.iter_rows(min_row=11, max_col=13, values_only=True):
    iasr = row[1]
    if (
        iasr in ("W/HOE#1", "W/HOE#2")
        or (isinstance(row[2], str) and "Supernode" in row[2])
        or (
            isinstance(row[2], str)
            and any(
                k in row[2]
                for k in (
                    "Guthries Gap Solar Power Station BESS",
                    "Lower Wonga BESS",
                    "Noblevale BESS",
                    "Teebar Creek BESS",
                )
            )
        )
    ):
        unit_rows.append(
            {
                "iasr_id": row[1],
                "station": row[2],
                "technology": row[3],
                "subregion": row[6],
                "status": row[9],
                "pmax": row[11],
                "emax": row[12],
            }
        )
units = pd.DataFrame(unit_rows)
display(units)
whoe = units.loc[units["iasr_id"].isin(["W/HOE#1", "W/HOE#2"])]
UNIT_SUM = float(whoe["emax"].sum())
print(f"Wivenhoe unit-sum emax = {UNIT_SUM} (over scheme by {UNIT_SUM - SCHEME_EMAX})")

# %% [markdown]
# ## 4. Core CDP4 (ODP) SQ medium Storage Energy / Capacity

# %%
wb_core = load_workbook(CORE_PATH, read_only=True, data_only=True)


def read_sq_medium(sheet_name: str) -> dict:
    ws = wb_core[sheet_name]
    header = None
    out = {}
    for i, row in enumerate(ws.iter_rows(values_only=True), start=1):
        if i == 3:
            header = list(row)
            continue
        if header is None:
            continue
        if (
            row[0] == "CDP4 (ODP)"
            and row[2] == "SQ"
            and row[3]
            and "Medium" in str(row[3])
        ):
            for h, v in zip(header[4:], row[4:]):
                if isinstance(h, str) and len(h) == 7 and h[4] == "-":
                    out[h] = float(v) if v is not None else None
            out["_row"] = i
            break
    return out


cap = read_sq_medium("Storage Capacity")
ene = read_sq_medium("Storage Energy")  # GWh in workbook
print("Capacity row", cap["_row"], "Energy row", ene["_row"])
core = pd.DataFrame(
    {
        "fy": list(cap.keys())[:-1],
        "core_power_mw": [cap[fy] for fy in cap if fy != "_row"],
        "core_energy_mwh": [ene[fy] * 1000.0 for fy in ene if fy != "_row"],
    }
)
display(core.head(6))

# %% [markdown]
# ## 5. Decompose Core energy by timing (Built sheet is tech-aggregate only)
#
# Dispatchable Built / Storage sheets have no named-asset rows. Composition is recovered
# from FY step-ups that match named commissions:

# %%
s1 = 618.6  # Supernode BESS 1
s2 = 1238.0  # Supernode BESS 2
s3 = 1216.6  # Supernode BESS 3
anticipated = {
    "Guthries Gap Solar Power Station BESS": 1200.0,
    "Lower Wonga BESS": 843.0,
    "Noblevale BESS": 600.0,
    "Teebar Creek BESS": 1600.0,
}
ant_sum = sum(anticipated.values())

fy26 = SCHEME_EMAX + s1 + s2
fy27 = fy26 + s3
print(
    "FY2026-27 reconstructed (scheme Wivenhoe + Super1/2):",
    fy26,
    "Core:",
    core.loc[core.fy == "2026-27", "core_energy_mwh"].iloc[0],
)
print(
    "FY2027-28 reconstructed (+ Super3):",
    fy27,
    "Core:",
    core.loc[core.fy == "2027-28", "core_energy_mwh"].iloc[0],
)
core_plateau = float(core.loc[core.fy == "2028-29", "core_energy_mwh"].iloc[0])
delta_ant = core_plateau - fy27
print("FY2028-29 Core plateau:", core_plateau)
print("Core energy step for anticipated BESS:", delta_ant)
print("Named anticipated emax sum:", ant_sum)
print("Anticipated under-book in Core vs named:", ant_sum - delta_ant)

# %% [markdown]
# ## 5b. Why pmax × 10 h per unit (not IASR 3000, not merged 5700)
#
# Keep **2026 unit granularity**:
#
# ```text
# W/HOE#1 → Wivenhoe → 285 MW → 2850 MWh   (hard-coded Core duration)
# W/HOE#2 → Wivenhoe → 285 MW → 2850 MWh
# sum                                 5700 MWh
# ```
#
# **NOTE:** the Core workbook replaces IASR unit Maximum-capacity MWh with a
# **generic × 10 h** duration on unit pmax. IASR inventory still shows 3000 MWh
# per unit; that field is an unresolved source inconsistency, not used for Core
# residual accounting.
#
# Evidence Core uses 5700 total (2850+2850):
# SQ medium FY2026-27 Core = 7556.6 = 5700 + Supernode1 618.6 + Supernode2 1238.
# If Core used IASR 3000+3000, the bucket would be 7856.6 — it is not.
#
# Prefer this per-unit hard-code over merging into one scheme ESS row (5700/0).
#
#
# ## 6. CORE_UNIT_EMAX_HOURS (applied in matrix builder)
#
# ```python
# CORE_UNIT_EMAX_HOURS = (
#     {
#         "name": "Wivenhoe",
#         "asset_keys": frozenset({"W/HOE#1", "W/HOE#2"}),
#         "hours": 10.0,  # NOTE: Core replaces IASR emax with generic × 10h
#     },
# )
# # each unit: emax = pmax × 10 → 2850; pmax unchanged
# ```
#
# Clears the **-300** FY2026-27 (and ongoing Wivenhoe) gap. The later SQ
# **0 MW / ±400 MWh** split is Noblevale medium → shallow plus Punchs Creek
# shallow → medium in `CORE_ACCOUNTING_DEPTH_BY_STATION`; see
# `proof_isp2026_ess_named_core_vs_iasr_depth.py`.

# %%
print("Done.")
