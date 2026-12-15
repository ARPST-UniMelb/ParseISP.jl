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
# # ISP 2026 ESS residual accounting — Phoenix proof
#
# At FY2032-33, Core books Phoenix's 810 MW / 9,720 MWh step in CNSW deep.
# IASR's 12 h technology classifies it as medium, so Core residual accounting
# places named Phoenix in deep while keeping the generic duration rule.
#
# Residual identity:
#
# $$
# \mathrm{residual} = \mathrm{Core} - \mathrm{named}.
# $$
#
# Scope: ISP 2026 · Phoenix Pumped Hydro · CNSW · FY boundary 2031-32 → 2032-33.
# Sources: Core `Storage Capacity` /
# `Storage Energy`; IASR `Maximum capacity` + `Storage properties`; named
# pre/post totals from `residuals_matrix.csv`.
#
#
#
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
# From **FY2032-33**, CNSW **medium** residual flips from healthy positive to
# **negative** on both power and energy.
#
# | FY | Core P | Named P | Res P | Core E | Named E | Res E | Phoenix in named? |
# |---|---:|---:|---:|---:|---:|---:|---|
# | 2031-32 | 4720 | 4224.5 | **+495.5** | 20748.4 | 19748.4 | **+1000** | no |
# | 2032-33 | 4720 | 5034.5 | **−314.5** | 20748.4 | 29468.4 | **−8720** | yes |
#
# Core medium **does not step**; named jumps exactly by Phoenix. At the same FY,
# Core **deep** steps +810 MW / +9.72 GWh.

# %% [markdown]
# ## 2. Load inputs (gas / Shoalhaven locate pattern)

# %%
CDP = "CDP4 (ODP)"
REGION = "NSW"
SUBREGION = "CNSW"
DEPTH_MEDIUM = "Medium utility-scale storage"
DEPTH_DEEP = "Deep utility-scale storage"
FY_PRE = "2031-32"
FY_POST = "2032-33"
PHOENIX_NAME = "Phoenix Pumped Hydro Project"
SCENARIO = 2


def find_project_root() -> Path:
    """Find the repository containing data/ISP26/pisp-downloads."""
    starts = [Path.cwd().resolve()]
    if "__file__" in globals():
        starts.insert(0, Path(__file__).resolve().parent)
    seen = set()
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
    raise FileNotFoundError(
        "Could not find any of:\n" + "\n".join(str(p) for p in paths)
    )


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


def read_core_storage_value(sheet_name: str, fy: str, depth: str) -> float:
    wb = load_workbook(CORE_PATH, read_only=True, data_only=True)
    ws = wb[sheet_name]
    header = [cell.value for cell in next(ws.iter_rows(min_row=3, max_row=3))]
    fy_idx = header.index(fy)
    match = None
    for row in ws.iter_rows(min_row=4, values_only=True):
        if (
            row[0] == CDP
            and row[1] == REGION
            and row[2] == SUBREGION
            and row[3] == depth
        ):
            if match is not None:
                raise ValueError(f"Duplicate Core row in {sheet_name}")
            match = row
    wb.close()
    if match is None:
        raise KeyError(
            f"No Core row in {sheet_name}: {CDP} / {REGION} / {SUBREGION} / {depth}"
        )
    return float(match[fy_idx])


def read_phoenix_from_iasr() -> tuple[float, float, float, object, float]:
    """Return Maximum-capacity MW, Storage-properties MW, MWh, commission, duration."""
    wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)

    ws = wb["Maximum capacity"]
    maximum_capacity_mw = e_mwh = commission = None
    for row in ws.iter_rows(min_row=2, values_only=True):
        if row[1] == PHOENIX_NAME or row[2] == PHOENIX_NAME:
            maximum_capacity_mw = float(row[6])
            e_mwh = float(row[7])
            commission = row[8]
            break

    ws = wb["Storage properties"]
    storage_properties_mw = duration_h = None
    for row in ws.iter_rows(min_row=6, values_only=True):
        if row[1] == PHOENIX_NAME:
            duration_h = float(row[3])
            storage_properties_mw = float(row[2])
            break
    wb.close()

    if (
        maximum_capacity_mw is None
        or storage_properties_mw is None
        or e_mwh is None
        or commission is None
        or duration_h is None
    ):
        raise KeyError(f"Incomplete IASR Phoenix rows for {PHOENIX_NAME!r}")
    return maximum_capacity_mw, storage_properties_mw, e_mwh, commission, duration_h


NAMED_STATUSES = {
    "Existing",
    "Committed",
    "Anticipated",
    "Additional policy-supported project",
}


def is_storage_technology(technology: object) -> bool:
    text = str(technology or "")
    return "Battery storage" in text or "Pumped Hydro" in text


def date_tuple(value: object) -> tuple[int, int, int]:
    return (int(value.year), int(value.month), int(value.day))


def read_cnsw_named_storage_commissioning_between(
    start_exclusive: tuple[int, int, int],
    end_inclusive: tuple[int, int, int],
) -> pd.DataFrame:
    """Scan all named CNSW storage commissioned between two Core snapshots."""
    wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)

    summary = {}
    for row in wb["Summary Mapping"].iter_rows(min_row=7, values_only=True):
        asset_key = row[2]
        if asset_key is None:
            continue
        asset_key = str(asset_key).strip()
        status = str(row[9] or "").strip()
        subregion = str(row[6] or "").strip()
        technology = str(row[4] or "").strip()
        if (
            status not in NAMED_STATUSES
            or subregion != SUBREGION
            or not is_storage_technology(technology)
        ):
            continue
        if asset_key in summary:
            raise ValueError(f"Duplicate Summary Mapping IASR ID {asset_key!r}")
        summary[asset_key] = {
            "station": str(row[3] or "").strip(),
            "technology": technology,
            "status": status,
        }

    commissioned = []
    seen_capacity = set()
    for row in wb["Maximum capacity"].iter_rows(min_row=11, values_only=True):
        asset_key = row[1]
        if asset_key is None:
            continue
        asset_key = str(asset_key).strip()
        if asset_key not in summary:
            continue
        if asset_key in seen_capacity:
            raise ValueError(f"Duplicate Maximum capacity IASR ID {asset_key!r}")
        seen_capacity.add(asset_key)
        commission = row[8]
        if commission is None:
            continue
        commission_date = date_tuple(commission)
        if not (start_exclusive < commission_date <= end_inclusive):
            continue
        meta = summary[asset_key]
        commissioned.append(
            {
                "asset_key": asset_key,
                "station": meta["station"],
                "technology": meta["technology"],
                "status": meta["status"],
                "power_mw": float(row[6]),
                "energy_mwh": float(row[7]),
                "commission": commission,
            }
        )

    missing_capacity_rows = sorted(set(summary) - seen_capacity)
    if missing_capacity_rows:
        raise KeyError(
            "Named CNSW storage identities missing from Maximum capacity: "
            + ", ".join(missing_capacity_rows)
        )

    wb.close()
    return pd.DataFrame(
        commissioned,
        columns=[
            "asset_key",
            "station",
            "technology",
            "status",
            "power_mw",
            "energy_mwh",
            "commission",
        ],
    )


def read_named_bucket(fy: str, depth: str) -> tuple[float, float, str]:
    df = pd.read_csv(MATRIX_PATH)
    q = df[
        (df["scenario"] == SCENARIO)
        & (df["subregion"].astype(str) == SUBREGION)
        & (df["depth"].astype(str) == depth)
        & (df["financial_year"].astype(str) == fy)
    ]
    if q.empty:
        raise KeyError(
            f"No matrix row for scenario={SCENARIO} {SUBREGION}/{depth}/{fy}"
        )
    row = q.iloc[0]
    return (
        float(row["named_power"]),
        float(row["named_energy"]),
        str(row["named_assets"]),
    )


def depth_from_duration_h(duration_h: float) -> str:
    """Utility-scale depth class from storage duration hours (type rule)."""
    if duration_h < 4.0:
        return "shallow"
    if duration_h <= 12.0:
        return "medium"
    return "deep"


# Core medium flat across Phoenix commission boundary.
CORE_MED_P_PRE = read_core_storage_value("Storage Capacity", FY_PRE, DEPTH_MEDIUM)
CORE_MED_P_POST = read_core_storage_value("Storage Capacity", FY_POST, DEPTH_MEDIUM)
CORE_MED_E_PRE = (
    read_core_storage_value("Storage Energy", FY_PRE, DEPTH_MEDIUM) * 1000.0
)
CORE_MED_E_POST = (
    read_core_storage_value("Storage Energy", FY_POST, DEPTH_MEDIUM) * 1000.0
)
assert abs(CORE_MED_P_PRE - CORE_MED_P_POST) < 1e-6
assert abs(CORE_MED_E_PRE - CORE_MED_E_POST) < 1e-6
CORE_MED_P = CORE_MED_P_PRE
CORE_MED_E = CORE_MED_E_PRE

CORE_DEEP_P_PRE = read_core_storage_value("Storage Capacity", FY_PRE, DEPTH_DEEP)
CORE_DEEP_P_POST = read_core_storage_value("Storage Capacity", FY_POST, DEPTH_DEEP)
CORE_DEEP_E_PRE = read_core_storage_value("Storage Energy", FY_PRE, DEPTH_DEEP) * 1000.0
CORE_DEEP_E_POST = (
    read_core_storage_value("Storage Energy", FY_POST, DEPTH_DEEP) * 1000.0
)

(
    PHOENIX_P_MAXIMUM_CAPACITY,
    PHOENIX_P_STORAGE_PROPERTIES,
    PHOENIX_E,
    PHOENIX_COMMISSION,
    PHOENIX_DURATION_H,
) = read_phoenix_from_iasr()
assert abs(PHOENIX_P_MAXIMUM_CAPACITY - PHOENIX_P_STORAGE_PROPERTIES) < 1e-6
PHOENIX_P = PHOENIX_P_MAXIMUM_CAPACITY

# Core FY2031-32 and FY2032-33 are 1 July snapshots. Scan every named CNSW
# storage becoming active between those snapshots, not only Phoenix itself.
CNSW_STORAGE_COMMISSIONS = read_cnsw_named_storage_commissioning_between(
    (2031, 7, 1),
    (2032, 7, 1),
)
print("Named CNSW storage commissioned between Core snapshots:")
print(CNSW_STORAGE_COMMISSIONS.to_string(index=False))
assert len(CNSW_STORAGE_COMMISSIONS) == 1, CNSW_STORAGE_COMMISSIONS.to_dict("records")
boundary_asset = CNSW_STORAGE_COMMISSIONS.iloc[0]
assert boundary_asset.asset_key == PHOENIX_NAME
assert abs(float(boundary_asset.power_mw) - PHOENIX_P) < 1e-6
assert abs(float(boundary_asset.energy_mwh) - PHOENIX_E) < 1e-6
assert date_tuple(boundary_asset.commission) == (2032, 7, 1)

NAMED_MED_P_PRE, NAMED_MED_E_PRE, NAMED_MED_ASSETS_PRE = read_named_bucket(
    FY_PRE, "medium"
)
NAMED_MED_P_POST, NAMED_MED_E_POST, NAMED_MED_ASSETS_POST = read_named_bucket(
    FY_POST, "medium"
)
NAMED_DEEP_P_PRE, NAMED_DEEP_E_PRE, NAMED_DEEP_ASSETS_PRE = read_named_bucket(
    FY_PRE, "deep"
)
NAMED_DEEP_P_POST, NAMED_DEEP_E_POST, NAMED_DEEP_ASSETS_POST = read_named_bucket(
    FY_POST, "deep"
)

print(
    f"Core {SUBREGION} medium {FY_PRE}/{FY_POST}: "
    f"{CORE_MED_P} MW / {CORE_MED_E} MWh (flat)"
)
print(
    f"Core {SUBREGION} deep {FY_PRE}→{FY_POST}: "
    f"{CORE_DEEP_P_PRE}→{CORE_DEEP_P_POST} MW / "
    f"{CORE_DEEP_E_PRE}→{CORE_DEEP_E_POST} MWh"
)
print(
    f"Phoenix IASR: {PHOENIX_P} MW / {PHOENIX_E} MWh, "
    f"duration {PHOENIX_DURATION_H:g} h, commission {PHOENIX_COMMISSION}"
)
print(f"Named medium {FY_PRE}: {NAMED_MED_P_PRE} MW / {NAMED_MED_E_PRE} MWh")
print(f"Named medium {FY_POST}: {NAMED_MED_P_POST} MW / {NAMED_MED_E_POST} MWh")
print(f"Named deep {FY_POST}: {NAMED_DEEP_P_POST} MW / {NAMED_DEEP_E_POST} MWh")

# The matrix assigns Phoenix to the Core deep accounting bucket.
assert abs(NAMED_MED_P_POST - NAMED_MED_P_PRE) < 1e-6
assert abs(NAMED_MED_E_POST - NAMED_MED_E_PRE) < 1e-6
assert "Phoenix" not in NAMED_MED_ASSETS_PRE
assert "Phoenix" not in NAMED_MED_ASSETS_POST
assert "Phoenix" not in NAMED_DEEP_ASSETS_PRE
assert "Phoenix" in NAMED_DEEP_ASSETS_POST
assert abs((NAMED_DEEP_P_POST - NAMED_DEEP_P_PRE) - PHOENIX_P) < 1e-6
assert abs((NAMED_DEEP_E_POST - NAMED_DEEP_E_PRE) - PHOENIX_E) < 1e-6
assert abs((CORE_DEEP_P_POST - CORE_DEEP_P_PRE) - PHOENIX_P) < 1e-6
assert abs((CORE_DEEP_E_POST - CORE_DEEP_E_PRE) - PHOENIX_E) < 1e-6
assert str(PHOENIX_COMMISSION).startswith("2032-07-01") or (
    getattr(PHOENIX_COMMISSION, "year", None) == 2032
    and getattr(PHOENIX_COMMISSION, "month", None) == 7
    and getattr(PHOENIX_COMMISSION, "day", None) == 1
)

# %% [markdown]
# ## 3. Type depth vs product exception
#
# Generic utility-scale depth-from-duration (keep this rule unchanged):
#
# | Duration $h$ (hours) | Type depth |
# |---|---|
# | $h < 4$ | shallow |
# | $4 \le h \le 12$ | **medium** |
# | $h > 12$ | deep |
#
# Phoenix IASR duration is **12 h** → type depth **medium**. Do **not** change
# the generic rule.
#
# AEMO Core, however, books the Phoenix-sized step in **deep** (see §9). So the
# residual fix is a **narrow, source-evidenced exception**:
#
# ```text
# generic:   4 ≤ h ≤ 12  → medium
# exception: Phoenix Pumped Hydro Project → deep   (Core ODP accounting)
# ```
#
# That is an AEMO source classification inconsistency (published 12 h implies
# medium; Core ODP assigns Phoenix to deep). ParseISP residual accounting must
# follow **Core**.

# %%
TECHNOLOGY_DEPTH = depth_from_duration_h(PHOENIX_DURATION_H)
CORE_ACCOUNTING_DEPTH = "deep"  # narrow exception for Core residual accounting

assert TECHNOLOGY_DEPTH == "medium", (
    f"Phoenix type depth should be medium at {PHOENIX_DURATION_H} h; got {TECHNOLOGY_DEPTH}"
)
assert CORE_ACCOUNTING_DEPTH == "deep"
assert TECHNOLOGY_DEPTH != CORE_ACCOUNTING_DEPTH

print(
    f"TECHNOLOGY DEPTH: duration {PHOENIX_DURATION_H:g} h → {TECHNOLOGY_DEPTH} "
    "(generic duration rule unchanged)."
)
print(
    f"CORE ACCOUNTING EXCEPTION: matrix books named Phoenix → {CORE_ACCOUNTING_DEPTH} "
    f"(match Core CNSW deep +{PHOENIX_P:g} MW / +{PHOENIX_E / 1000:g} GWh)."
)

# %% [markdown]
# ## 4. Investigation
#
# 1. Phoenix named inventory: **810 MW / 9720 MWh**, duration **12 h** → type
#    **medium**.
# 2. Commission events (all scenarios 1–3): inactive `2020-01-01`, active
#    **`2032-07-01`**.
# 3. FY gate uses 1 July → first FY with Phoenix named = **2032-33**.
# 4. Full named scan over `(1 Jul 2031, 1 Jul 2032]`: **Phoenix is the only
#    named CNSW storage commissioning**, at +810 MW / +9720 MWh.
# 5. Δnamed medium (2031-32 → 2032-33) = **+810 / +9720** = Phoenix alone.
# 6. ΔCore deep (same FY) = **+810 / +9720**; Core medium flat.
# 7. Pre-Phoenix medium headroom = **+495.5 / +1000**; overshoot after =
#    Phoenix − headroom = **314.5 / 8720** (matches matrix).

# %% [markdown]
# ## 5. Findings
#
# 1. The named medium residual changes when Phoenix enters service.
# 2. Same FY2032-33 boundary: Core medium flat; Core deep += Phoenix-sized step;
#    named deep stays Shoalhaven-only.
# 3. Core deep increases in the commissioning FY; no delayed medium step occurs
#    in FY2033-34.
# 4. `Dispatchable Built` CNSW deep goes 0 → 810 MW
#    at FY2032-33 in all three scenarios; `Dispatchable Retired` deep stays 0; no
#    other named CNSW storage commissions between the two Core snapshots. The
#    complete Summary Mapping → Maximum capacity scan returns Phoenix alone
#    (810 MW / 9720 MWh, 2032-07-01).
# 5. Diagnosis: AEMO source classification inconsistency — published 12 h implies
#    medium, but Core ODP accounts Phoenix as **deep**.
# 6. Core residual accounting places named Phoenix in deep while the generic
#    `12 h → medium` duration rule remains unchanged.

# %% [markdown]
# ## 6. Core-accounting rule
#
# | Piece | Rule |
# |---|---|
# | Named lifecycle | Phoenix **on** from `2032-07-01` |
# | Generic type rule | keep `4 ≤ h ≤ 12 → medium` unchanged |
# | Phoenix exception | named Phoenix → **deep** (Core ODP accounting) |
# | Residual | `Core − named` with Phoenix in the deep book once active |
# | Not a fix | Lag retiming; anonymous residual; scale Core; remap Core deep → medium; change the generic duration rule |
# | Composition | Core `Dispatchable Built` / `Retired` and named commission scan |

# %% [markdown]
# ## 7. Residual change at the FY boundary
#
# ### BEFORE (today — type path: Phoenix in named medium)
#
# ```text
# medium residual_P = 4720 − 5034.5 = −314.5   FAIL
# medium residual_E = 20748.4 − 29468.4 = −8720 FAIL
# ```
#
# ### Medium balance without Phoenix
#
# ```text
# medium residual_P = 4720 − 4224.5 = +495.5   PASS
# medium residual_E = 20748.4 − 19748.4 = +1000 PASS
# ```
#
# ### Medium accounting with Phoenix assigned to deep
#
# ### Deep accounting with Phoenix included
#
# Shoalhaven deep energy uses scheme owner (= Core deep energy at FY_PRE =
# 6422 MWh), not unit-sum 9680 — see Shoalhaven proof.
#
# ```text
# Core_deep  = 1057 MW / 16142 MWh
# named_deep = (247 + 810) / (6422 + 9720) = 1057 / 16142
# residual_deep = 0 / 0   PASS
# ```

# %%
# Shoalhaven scheme energy owner for deep residual (not unit-sum emax).
SHOALHAVEN_SCHEME_E = CORE_DEEP_E_PRE  # 6422 MWh
# Matrix already books Phoenix in deep for power; energy still needs scheme owner.
NAMED_DEEP_P_MATRIX = NAMED_DEEP_P_POST  # already includes Phoenix
NAMED_DEEP_E_FIXED = SHOALHAVEN_SCHEME_E + PHOENIX_E  # 6422 + 9720

rows = [
    {
        "case": "BEFORE_TYPE_PATH",
        "rule": "hypothetical: Phoenix still in named medium (old matrix)",
        "core_p": CORE_MED_P,
        "named_p": NAMED_MED_P_POST + PHOENIX_P,
        "core_e": CORE_MED_E,
        "named_e": NAMED_MED_E_POST + PHOENIX_E,
    },
    {
        "case": "AFTER_MEDIUM",
        "rule": "exception: Phoenix not in named medium (current matrix)",
        "core_p": CORE_MED_P,
        "named_p": NAMED_MED_P_POST,
        "core_e": CORE_MED_E,
        "named_e": NAMED_MED_E_POST,
    },
    {
        "case": "AFTER_DEEP_POWER",
        "rule": "exception: Phoenix in named deep (matrix power)",
        "core_p": CORE_DEEP_P_POST,
        "named_p": NAMED_DEEP_P_MATRIX,
        "core_e": CORE_DEEP_E_POST,
        "named_e": NAMED_DEEP_E_FIXED,
    },
    {
        "case": "PRE_FY",
        "rule": "FY2031-32 medium baseline",
        "core_p": CORE_MED_P,
        "named_p": NAMED_MED_P_PRE,
        "core_e": CORE_MED_E,
        "named_e": NAMED_MED_E_PRE,
    },
]
side = pd.DataFrame(rows)
side["residual_p"] = side["core_p"] - side["named_p"]
side["residual_e"] = side["core_e"] - side["named_e"]
side["ok"] = (side["residual_p"] > -0.05) & (side["residual_e"] > -0.5)
print(side.to_string(index=False))

before = side[side.case == "BEFORE_TYPE_PATH"].iloc[0]
after_med = side[side.case == "AFTER_MEDIUM"].iloc[0]
after_deep = side[side.case == "AFTER_DEEP_POWER"].iloc[0]
pre = side[side.case == "PRE_FY"].iloc[0]

assert before.residual_p < -0.05 and before.residual_e < -0.5
assert after_med.ok and abs(after_med.residual_p - pre.residual_p) < 0.05
assert abs(after_deep.residual_p) < 0.05 and abs(after_deep.residual_e) < 0.5
assert after_deep.ok
print(
    "\nGATES: type-path BEFORE fails on medium; current matrix clears medium; "
    "deep power + Shoalhaven scheme energy clears deep."
)

# %% [markdown]
# ## 8. Live matrix check

# %%
df = pd.read_csv(MATRIX_PATH)
q = df[
    (df.subregion.astype(str) == SUBREGION)
    & (df.depth.astype(str) == "medium")
    & (df.financial_year.astype(str).isin([FY_PRE, FY_POST]))
]
cols = [
    c
    for c in [
        "scenario",
        "financial_year",
        "source_power",
        "source_energy",
        "named_power",
        "named_energy",
        "power_residual",
        "energy_residual",
        "named_assets",
    ]
    if c in q.columns
]
print("Matrix medium FY boundary:")
print(
    q[cols]
    .drop_duplicates()
    .sort_values(["scenario", "financial_year"])
    .to_string(index=False)
)
post_med = q[q.financial_year.astype(str) == FY_POST]
assert not post_med.named_assets.astype(str).str.contains("Phoenix").any()
assert (post_med.power_residual - (CORE_MED_P - NAMED_MED_P_POST)).abs().max() < 0.05
assert (post_med.energy_residual - (CORE_MED_E - NAMED_MED_E_POST)).abs().max() < 0.5

q_deep = df[
    (df.subregion.astype(str) == SUBREGION)
    & (df.depth.astype(str) == "deep")
    & (df.financial_year.astype(str).isin([FY_PRE, FY_POST]))
]
print("Matrix deep FY boundary:")
print(
    q_deep[cols]
    .drop_duplicates()
    .sort_values(["scenario", "financial_year"])
    .to_string(index=False)
)
post_deep = q_deep[q_deep.financial_year.astype(str) == FY_POST]
assert post_deep.named_assets.astype(str).str.contains("Phoenix").all()
assert (post_deep.named_power - NAMED_DEEP_P_POST).abs().max() < 0.05
print(
    "Matrix: Phoenix absent from medium; present in deep from FY2032-33 "
    "(Core-accounting exception applied)."
)

# %% [markdown]
# ## 9. Same-boundary depth evidence (not a one-FY lag)
#
# Auxiliary Outlook (`CDP4 (ODP)`, CNSW), all scenarios: Core medium flat;
# Core deep +810 / +9.72 at FY2032-33; no delayed medium step in 2033-34.

# %%
_aux = (pisp_downloads_dir / "Auxiliary").resolve()
_cap = pd.read_csv(_aux / "StorageCapacityOutlook2026.csv")
_eng = pd.read_csv(_aux / "StorageEnergyOutlook2026.csv")

_CDP = "CDP4 (ODP)"
_SUB = "CNSW"
_MED = "Medium utility-scale storage"
_DEEP = "Deep utility-scale storage"


def _bucket_pair(
    frame: pd.DataFrame, category_col: str, category: str, fy_a: str, fy_b: str
) -> pd.DataFrame:
    rows = []
    for scen in sorted(frame.scenario.unique()):
        r = frame[
            (frame.scenario == scen)
            & (frame.Subregion == _SUB)
            & (frame.CDP == _CDP)
            & (frame[category_col] == category)
        ]
        assert len(r) == 1, (scen, category, len(r))
        a = float(r.iloc[0][fy_a])
        b = float(r.iloc[0][fy_b])
        rows.append({"scenario": scen, "fy_pre": a, "fy_post": b, "delta": b - a})
    return pd.DataFrame(rows)


med_p = _bucket_pair(_cap, "storage category", _MED, FY_PRE, FY_POST)
deep_p = _bucket_pair(_cap, "storage category", _DEEP, FY_PRE, FY_POST)
med_e = _bucket_pair(_eng, "Technology", _MED, FY_PRE, FY_POST)
deep_e = _bucket_pair(_eng, "Technology", _DEEP, FY_PRE, FY_POST)

print("Core CNSW medium capacity delta:")
print(med_p.to_string(index=False))
print("Core CNSW deep capacity delta:")
print(deep_p.to_string(index=False))
print("Core CNSW medium energy delta (GWh):")
print(med_e.to_string(index=False))
print("Core CNSW deep energy delta (GWh):")
print(deep_e.to_string(index=False))

assert (med_p["delta"].abs() < 0.01).all()
assert (med_e["delta"].abs() < 1e-4).all()
assert (deep_p["delta"] - PHOENIX_P).abs().max() < 1e-6
assert (deep_e["delta"] - (PHOENIX_E / 1000.0)).abs().max() < 1e-6
med_p_next = _bucket_pair(_cap, "storage category", _MED, FY_POST, "2033-34")
assert (med_p_next["delta"].abs() < 0.01).all()

_mat = pd.read_csv(MATRIX_PATH)
_ph = _mat[_mat.named_assets.astype(str).str.contains("Phoenix", na=False)]
assert set(_ph.depth.astype(str)) == {"deep"}  # Core-accounting exception in matrix

print(
    "\nLAG TEST: FAIL (no delayed medium step). "
    "DEPTH TEST: PASS (Core deep absorbs +810/+9.72 at same FY; "
    "matrix books Phoenix in deep via Core-accounting exception)."
)
print(
    f"TECHNOLOGY DEPTH→{TECHNOLOGY_DEPTH}; "
    f"CORE ACCOUNTING EXCEPTION→{CORE_ACCOUNTING_DEPTH}."
)


# %% [markdown]
# ## 9b. Core composition: Dispatchable Built / Retired
#
# Hidden Core sheets `Dispatchable Built` and `Dispatchable Retired`, CDP4 ODP,
# CNSW, all three scenario workbooks. The deep step is a pure **build** of
# exactly Phoenix MW with **zero** deep retirement — not a net of mixed builds.

# %%
CORE_SCENARIO_FILES = {
    "Step Change": locate(
        pisp_downloads_dir / "Core scenarios" / "2026 ISP - Step Change - Core.xlsx"
    ),
    "Slower Growth": locate(
        pisp_downloads_dir / "Core scenarios" / "2026 ISP - Slower Growth - Core.xlsx"
    ),
    "Accelerated Transition": locate(
        pisp_downloads_dir
        / "Core scenarios"
        / "2026 ISP - Accelerated Transition - Core.xlsx"
    ),
}


def read_core_cell(path: Path, sheet_name: str, fy: str, depth: str) -> float:
    wb = load_workbook(path, read_only=True, data_only=True)
    ws = wb[sheet_name]
    header = [cell.value for cell in next(ws.iter_rows(min_row=3, max_row=3))]
    fy_idx = header.index(fy)
    match = None
    for row in ws.iter_rows(min_row=4, values_only=True):
        if (
            row[0] == CDP
            and row[1] == REGION
            and row[2] == SUBREGION
            and row[3] == depth
        ):
            if match is not None:
                raise ValueError(f"Duplicate Core row in {path.name} {sheet_name}")
            match = row
    wb.close()
    if match is None:
        raise KeyError(
            f"No Core row in {path.name} {sheet_name}: "
            f"{CDP} / {REGION} / {SUBREGION} / {depth}"
        )
    return float(match[fy_idx])


built_rows = []
for scen, path in CORE_SCENARIO_FILES.items():
    built_pre = read_core_cell(path, "Dispatchable Built", FY_PRE, DEPTH_DEEP)
    built_post = read_core_cell(path, "Dispatchable Built", FY_POST, DEPTH_DEEP)
    ret_pre = read_core_cell(path, "Dispatchable Retired", FY_PRE, DEPTH_DEEP)
    ret_post = read_core_cell(path, "Dispatchable Retired", FY_POST, DEPTH_DEEP)
    med_cap_pre = read_core_cell(path, "Storage Capacity", FY_PRE, DEPTH_MEDIUM)
    med_cap_post = read_core_cell(path, "Storage Capacity", FY_POST, DEPTH_MEDIUM)
    deep_cap_pre = read_core_cell(path, "Storage Capacity", FY_PRE, DEPTH_DEEP)
    deep_cap_post = read_core_cell(path, "Storage Capacity", FY_POST, DEPTH_DEEP)
    deep_e_pre = read_core_cell(path, "Storage Energy", FY_PRE, DEPTH_DEEP)
    deep_e_post = read_core_cell(path, "Storage Energy", FY_POST, DEPTH_DEEP)
    built_rows.append(
        {
            "scenario": scen,
            "built_pre": built_pre,
            "built_post": built_post,
            "built_delta": built_post - built_pre,
            "retired_pre": ret_pre,
            "retired_post": ret_post,
            "med_cap_delta": med_cap_post - med_cap_pre,
            "deep_cap_delta": deep_cap_post - deep_cap_pre,
            "deep_e_delta_gwh": deep_e_post - deep_e_pre,
        }
    )

built = pd.DataFrame(built_rows)
print("Core CNSW deep Dispatchable Built / Retired + capacity/energy deltas:")
print(built.to_string(index=False))

assert (built["built_pre"].abs() < 1e-6).all()
assert (built["built_delta"] - PHOENIX_P).abs().max() < 1e-6
assert (built["retired_pre"].abs() < 1e-6).all()
assert (built["retired_post"].abs() < 1e-6).all()
assert (built["med_cap_delta"].abs() < 0.01).all()
assert (built["deep_cap_delta"] - PHOENIX_P).abs().max() < 1e-6
assert (built["deep_e_delta_gwh"] - (PHOENIX_E / 1000.0)).abs().max() < 1e-6

print(
    "\nCOMPOSITION TEST: PASS — Core deep Built 0→810, Retired 0, "
    "capacity/energy deltas match Phoenix; medium capacity flat; all scenarios."
)
print(
    "DIAGNOSIS: AEMO books Phoenix as DEEP in Core despite 12 h type → medium; "
    "ParseISP residual exception = named Phoenix → deep."
)

# %% [markdown]
# ## 10. Core-accounting rule
#
# - Phoenix named lifecycle from **2032-07-01**.
# - Keep generic duration rule: `4 ≤ h ≤ 12 → medium` (Phoenix is 12 h).
# - **Exception:** book named Phoenix as **deep** for ISP 2026 Core residual
#   accounting — Core already places its +810 MW / +9.72 GWh in CNSW deep
#   (`Dispatchable Built` 0→810; retired 0; all scenarios).
# - Do **not** scale Core; do **not** remap Core deep → medium; do **not** call
#   this a one-FY lag; do **not** weaken the generic duration rule.
# - Core `Dispatchable Built` / `Retired` and named commissioning identify the
#   FY2032-33 step; this comparison does not trace individual PLEXOS objects.

# %%
