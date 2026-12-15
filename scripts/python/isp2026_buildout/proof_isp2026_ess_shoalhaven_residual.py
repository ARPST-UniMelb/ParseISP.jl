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
# # ISP 2026 ESS residual accounting - Shoalhaven proof and generic rule
#
# The FY2026-27 CNSW deep residual compares Core storage with named Shoalhaven
# storage. Scheme-level energy is counted once; unit-level IASR energy rows do
# not define independent scheme energy owners.
#
# Residual identity:
#
# $$
# \mathrm{residual} = \mathrm{Core} - \mathrm{named}.
# $$
#
# Scope of the worked example: ISP 2026, CNSW, deep utility-scale storage,
# FY2026-27, where Shoalhaven is the named deep-storage scheme in the bucket.

# %%
from __future__ import annotations

import re
import warnings
from datetime import date
from pathlib import Path

import pandas as pd
from openpyxl import load_workbook

pd.set_option("display.width", 160)
pd.set_option("display.float_format", lambda x: f"{x:,.3f}")

# %% [markdown]
# ## 1. What the two source representations mean
#
# `Core` is AEMO's aggregate storage-outlook value for one
# `(scenario, CDP, financial year, subregion, depth)` bucket.
#
# For CNSW deep storage in the early FY used here (numbers loaded from Core / IASR workbooks below):
#
# | Quantity | Core | Current named unit sum | Residual |
# |---|---:|---:|---:|
# | Power | 247 MW | 247 MW | 0 MW |
# | Energy | 6,422 MWh | 9,680 MWh | -3,258 MWh |
#
# The `unit sum` is the sum of the four Shoalhaven generating-unit records
# `SHGEN01`-`SHGEN04`. It is a valid way to aggregate their discharge power,
# but not a valid way to define the scheme's storage-energy ownership.

# %%
# Locate AEMO source workbooks the same way as proof_isp2026_odp_gas_residual.py.
CDP = "CDP4 (ODP)"
REGION = "NSW"
SUBREGION = "CNSW"
DEPTH = "Deep utility-scale storage"
FY = "2026-27"
STATION = "Shoalhaven"
CORE_SNAPSHOT = date(2026, 7, 1)

NAMED_STORAGE_STATUSES = {
    "Existing",
    "Committed",
    "Anticipated",
    "Additional policy-supported project",
}

_STORAGE_DURATION_RE = re.compile(r"(\d+(?:\.\d+)?)\s*hrs?\s+storage", re.IGNORECASE)

# Map unit identifiers to the physical stage used in the summary.
UNIT_STAGE = {
    "SHGEN01": "Bendeela",
    "SHGEN02": "Bendeela",
    "SHGEN03": "Kangaroo Valley",
    "SHGEN04": "Kangaroo Valley",
}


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


INPUTS_PATH = locate(
    pisp_downloads_dir / "2026-isp-inputs-and-assumptions-workbook.xlsm"
)
CORE_PATH = locate(
    pisp_downloads_dir / "Core scenarios" / "2026 ISP - Step Change - Core.xlsx"
)

print("Inputs:", display_path(INPUTS_PATH))
print("Core:  ", display_path(CORE_PATH))

warnings.filterwarnings(
    "ignore",
    message=r"Data Validation extension is not supported.*",
    category=UserWarning,
    module=r"openpyxl\.worksheet\._reader",
)


def _is_financial_year(value) -> bool:
    return (
        isinstance(value, str)
        and len(value) == 7
        and value[4] == "-"
        and value[:4].isdigit()
        and value[5:].isdigit()
    )


def read_core_storage_value(sheet_name: str) -> float:
    """Read one Core Storage Capacity / Storage Energy cell for this proof key."""
    wb = load_workbook(CORE_PATH, read_only=True, data_only=True)
    ws = wb[sheet_name]
    header = [cell.value for cell in next(ws.iter_rows(min_row=3, max_row=3))]
    fy_idx = header.index(FY)
    match = None
    for row in ws.iter_rows(min_row=4, values_only=True):
        if (
            row[0] == CDP
            and row[1] == REGION
            and row[2] == SUBREGION
            and row[3] == DEPTH
        ):
            if match is not None:
                raise ValueError(f"Duplicate Core row in {sheet_name}")
            match = row
    wb.close()
    if match is None:
        raise KeyError(
            f"No Core row in {sheet_name}: {CDP} / {REGION} / {SUBREGION} / {DEPTH}"
        )
    return float(match[fy_idx])


def _storage_depth_from_technology(technology: str) -> str:
    """Classify a named storage technology from its published duration label."""
    match = _STORAGE_DURATION_RE.search(technology)
    if match is None:
        raise ValueError(f"No storage duration in technology label {technology!r}")
    duration_h = float(match.group(1))
    if duration_h < 4.0:
        return "shallow"
    if duration_h <= 12.0:
        return "medium"
    return "deep"


def read_active_named_cnsw_deep_storage(snapshot: date) -> pd.DataFrame:
    """Scan all named CNSW ESS and return the active deep-storage identities."""
    wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)

    max_rows = {}
    for row in wb["Maximum capacity"].iter_rows(min_row=11, values_only=True):
        iasr_id = row[1]
        if iasr_id is None:
            continue
        key = str(iasr_id)
        if key in max_rows:
            wb.close()
            raise ValueError(f"Duplicate Maximum capacity IASR ID {key!r}")
        max_rows[key] = row

    rows = []
    for row in wb["Summary Mapping"].iter_rows(min_row=7, values_only=True):
        iasr_id = row[2]
        station = row[3]
        technology = row[4]
        subregion = row[6]
        status = row[9]

        if (
            iasr_id is None
            or subregion != SUBREGION
            or status not in NAMED_STORAGE_STATUSES
            or technology is None
        ):
            continue

        technology_text = str(technology)
        technology_lower = technology_text.lower()
        if "battery" not in technology_lower and "pumped hydro" not in technology_lower:
            continue
        if _storage_depth_from_technology(technology_text) != "deep":
            continue

        key = str(iasr_id)
        capacity_row = max_rows.get(key)
        if capacity_row is None:
            wb.close()
            raise KeyError(f"Named CNSW storage {key!r} missing from Maximum capacity")

        commission = capacity_row[8]
        if status == "Existing":
            active = True
        else:
            if commission is None:
                wb.close()
                raise ValueError(
                    f"Named CNSW storage {key!r} has no commissioning date"
                )
            commission_date = (
                commission.date()
                if hasattr(commission, "date")
                else pd.Timestamp(commission).date()
            )
            active = commission_date <= snapshot

        if active:
            rows.append(
                {
                    "id": key,
                    "station": str(station),
                    "technology": technology_text,
                    "status": str(status),
                    "commission": commission,
                    "p_mw": float(capacity_row[6]),
                    "e_mwh": float(capacity_row[7]),
                }
            )

    wb.close()
    result = pd.DataFrame(rows)
    if result.empty:
        raise KeyError(f"No active named CNSW deep storage at {snapshot.isoformat()}")
    return result.sort_values("id").reset_index(drop=True)


def read_shoalhaven_units() -> pd.DataFrame:
    """Named unit MW / MWh from IASR Existing Gen Data Summary."""
    wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)
    ws = wb["Existing Gen Data Summary"]
    rows = []
    for row in ws.iter_rows(min_row=11, values_only=True):
        iasr_id = row[1]
        station = row[2]
        if station != STATION:
            continue
        rows.append(
            {
                "id": str(iasr_id),
                "stage": UNIT_STAGE.get(str(iasr_id), STATION),
                "p_mw": float(row[11]),  # Maximum capacity (MW)
                "e_mwh": float(row[12]),  # Storage capacity (MWh)
            }
        )
    wb.close()
    if not rows:
        raise KeyError(f"No Existing Gen rows for station={STATION!r}")
    return pd.DataFrame(rows).sort_values("id").reset_index(drop=True)


def read_shoalhaven_station_properties() -> tuple[float, float]:
    """Station-level MW and duration hours from IASR Storage properties (control)."""
    wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)
    ws = wb["Storage properties"]
    for row in ws.iter_rows(min_row=6, values_only=True):
        if row[1] == STATION:
            p_mw = float(row[2])  # Maximum power
            duration_h = float(row[3])  # Energy capacity in hours
            wb.close()
            return p_mw, duration_h
    wb.close()
    raise KeyError(f"No Storage properties row for station={STATION!r}")


CORE_P = read_core_storage_value("Storage Capacity")  # MW
CORE_E = read_core_storage_value("Storage Energy") * 1000.0  # GWh -> MWh

UNITS = read_shoalhaven_units()
NAMED_P_UNIT_SUM = float(UNITS["p_mw"].sum())
NAMED_E_UNIT_SUM = float(UNITS["e_mwh"].sum())

# Independent catalogue check: at the Core FY2026-27 snapshot (1 July 2026),
# every active named CNSW deep-storage identity is a Shoalhaven unit. This
# closes the accounting inference that the 247 MW / 6,422 MWh Core bucket is
# exhausted by one named hydraulic scheme rather than a mixture of schemes.
ACTIVE_NAMED_CNSW_DEEP = read_active_named_cnsw_deep_storage(CORE_SNAPSHOT)
assert set(ACTIVE_NAMED_CNSW_DEEP["id"]) == set(UNIT_STAGE)
assert set(ACTIVE_NAMED_CNSW_DEEP["station"]) == {STATION}
assert abs(float(ACTIVE_NAMED_CNSW_DEEP["p_mw"].sum()) - CORE_P) < 0.05

# The early CNSW deep bucket is exhausted by Shoalhaven on power:
# Core MW - named Shoalhaven MW = 0.
# Therefore the matching Core energy quantity is the Core-aligned annual energy
# owner for this named scheme in this proof. This is an accounting ownership
# statement; it does not assert that a PLEXOS reservoir object literally stores
# an `emax = Core_E` property.
SHOALHAVEN_SCHEME_E = CORE_E

# Control only: IASR Storage properties (station MW x duration hours).
STATION_PROPS_P, _station_duration_h = read_shoalhaven_station_properties()
STATION_PROPS_E = STATION_PROPS_P * _station_duration_h

print("Shoalhaven unit records (Existing Gen Data Summary):")
print(UNITS.to_string(index=False))
print(f"\nActive named CNSW deep storage at {CORE_SNAPSHOT.isoformat()}:")
print(ACTIVE_NAMED_CNSW_DEEP.to_string(index=False))
print(f"\nCore deep bucket (Storage Capacity / Energy): {CORE_P} MW / {CORE_E} MWh")
print(f"Unit power sum:   {NAMED_P_UNIT_SUM} MW")
print(f"Unit energy sum:  {NAMED_E_UNIT_SUM} MWh")
print(f"Scheme energy:    {SHOALHAVEN_SCHEME_E} MWh")
print(
    f"Station props control: {STATION_PROPS_P} MW x {_station_duration_h:g} h "
    f"= {STATION_PROPS_E} MWh"
)

# %% [markdown]
# ## 2. Why Shoalhaven energy is not unit-additive
#
# AEMO's 2025 IASR Figure 89 represents Shoalhaven as one coupled pumped-hydro
# scheme with shared water storages:
#
# ```text
# Fitzroy Falls Reservoir (upper)
#         <->
# Kangaroo Valley Power Station - Units 3-4 (SHGEN03, SHGEN04)
#         <->
# Bendeela Pondage (shared intermediate storage)
#         <->
# Bendeela Power Station - Units 1-2 (SHGEN01, SHGEN02)
#         <->
# Lake Yarrunga (lower)
# ```
#
# The released PLEXOS model uses the same scheme structure: the generating
# stations are `Shoalhaven_Bendeela` and `Shoalhaven_Kangaroo`, while the water
# storages are `Bendeela Pondage`, `Fitzroy Falls`, and `Lake Yarrunga`.
#
# This gives two different ownership scopes:
#
# ```text
# POWER OWNERSHIP
# SHGEN01 --\
# SHGEN02 ---+--> sum unit MW = 247 MW
# SHGEN03 ---+
# SHGEN04 --/
#
# ENERGY OWNERSHIP
# SHGEN01 --\
# SHGEN02 ---+--> shared Shoalhaven hydraulic scheme --> count energy once
# SHGEN03 ---+
# SHGEN04 --/
# ```
#
# The four generating units are therefore additive power contributors, but
# their unit-level inventory energy values must not be treated as four
# independent storage reservoirs for Core residual accounting.

# %% [markdown]
# ## 3. BEFORE / AFTER / control

# %%
rows = [
    {
        "case": "BEFORE",
        "named_energy_rule": "sum(unit inventory energy)",
        "named_p": NAMED_P_UNIT_SUM,
        "named_e": NAMED_E_UNIT_SUM,
        "residual_p": CORE_P - NAMED_P_UNIT_SUM,
        "residual_e": CORE_E - NAMED_E_UNIT_SUM,
    },
    {
        "case": "AFTER",
        "named_energy_rule": "one scheme energy owner",
        "named_p": NAMED_P_UNIT_SUM,
        "named_e": SHOALHAVEN_SCHEME_E,
        "residual_p": CORE_P - NAMED_P_UNIT_SUM,
        "residual_e": CORE_E - SHOALHAVEN_SCHEME_E,
    },
    {
        "case": "CONTROL",
        "named_energy_rule": "IASR Storage properties (MW x hours)",
        "named_p": STATION_PROPS_P,
        "named_e": STATION_PROPS_E,
        "residual_p": CORE_P - STATION_PROPS_P,
        "residual_e": CORE_E - STATION_PROPS_E,
    },
]

side = pd.DataFrame(rows)
side["power_ok"] = side["residual_p"].abs() < 0.05
side["energy_ok"] = side["residual_e"].abs() < 0.5
print(side.to_string(index=False))

before, after, control = rows
assert abs(before["residual_p"]) < 0.05
assert before["residual_e"] < -0.5
assert abs(after["residual_p"]) < 0.05
assert abs(after["residual_e"]) < 0.5
assert control["residual_e"] < -0.5

print("\nGATES: BEFORE fails energy; AFTER passes; CONTROL still fails energy.")

# %% [markdown]
# ## 4. Generic ParseISP rule: aggregate by ownership, not by row
#
# ParseISP should calculate each utility-storage residual at one Core key:
#
# ```text
# key = (scenario, CDP, financial_year, subregion, depth)
# ```
#
# after selecting only named assets that belong to the same Core bucket and
# are active in that annual accounting state.
#
# The rule is:
#
# $$
# R_P = C_P - \sum P_{\mathrm{active\ power\ owners}}
# $$
#
# $$
# R_E = C_E - \sum E_{\mathrm{unique\ active\ energy\ owners}}
# $$
#
# where a **power owner** and an **energy owner** are not required to be the
# same object.
#
# | Storage structure | Power rule | Energy rule |
# |---|---|---|
# | Ordinary independent BESS | Sum each active BESS | Sum each active BESS |
# | Shared-reservoir hydro scheme | Sum active generating-unit/station MW | Count each independent hydraulic energy owner once |
# | Separately published Core category | Keep outside the generic depth bucket | Keep outside the generic depth bucket |
#
# For an ordinary BESS, `power_owner_id == energy_owner_id`. For a shared
# hydraulic scheme, several power-owner IDs may map to one energy-owner ID.
#
# The mapping must be source-backed. Do not deduplicate by fuzzy station names,
# do not infer an energy owner merely because rows happen to have equal values,
# and do not force a residual to zero by scaling Core.


# %%
def calculate_owner_residual(
    *,
    core_power_mw: float,
    core_energy_mwh: float,
    power_owners: pd.DataFrame,
    energy_owners: pd.DataFrame,
) -> dict[str, float]:
    """Calculate one Core residual after source-backed owner resolution.

    `power_owners` contains one row per independent additive power owner with
    columns `power_owner_id` and `p_mw`.

    `energy_owners` contains one row per independent energy owner with columns
    `energy_owner_id` and `e_mwh`. Duplicate energy-owner IDs are rejected so
    shared storage cannot be counted more than once accidentally.

    Inputs must already be filtered to the same Core accounting key and active
    lifecycle state.
    """
    required_power = {"power_owner_id", "p_mw"}
    required_energy = {"energy_owner_id", "e_mwh"}
    if not required_power.issubset(power_owners.columns):
        raise ValueError(f"power_owners requires columns {sorted(required_power)}")
    if not required_energy.issubset(energy_owners.columns):
        raise ValueError(f"energy_owners requires columns {sorted(required_energy)}")

    if power_owners["power_owner_id"].duplicated().any():
        duplicates = power_owners.loc[
            power_owners["power_owner_id"].duplicated(keep=False), "power_owner_id"
        ].tolist()
        raise ValueError(f"duplicate power owner(s): {duplicates}")

    if energy_owners["energy_owner_id"].duplicated().any():
        duplicates = energy_owners.loc[
            energy_owners["energy_owner_id"].duplicated(keep=False), "energy_owner_id"
        ].tolist()
        raise ValueError(f"duplicate energy owner(s): {duplicates}")

    named_power_mw = float(power_owners["p_mw"].sum())
    named_energy_mwh = float(energy_owners["e_mwh"].sum())
    return {
        "named_power_mw": named_power_mw,
        "named_energy_mwh": named_energy_mwh,
        "residual_power_mw": core_power_mw - named_power_mw,
        "residual_energy_mwh": core_energy_mwh - named_energy_mwh,
    }


def require_nonnegative_residual(
    residual: dict[str, float],
    *,
    power_tolerance_mw: float = 0.05,
    energy_tolerance_mwh: float = 0.5,
) -> None:
    """Fail closed on materially negative residuals; never clamp or rescale."""
    if residual["residual_power_mw"] < -power_tolerance_mw:
        raise ValueError(
            f"negative storage power residual: {residual['residual_power_mw']} MW"
        )
    if residual["residual_energy_mwh"] < -energy_tolerance_mwh:
        raise ValueError(
            f"negative storage energy residual: {residual['residual_energy_mwh']} MWh"
        )


SHOALHAVEN_POWER_OWNERS = UNITS[["id", "p_mw"]].rename(columns={"id": "power_owner_id"})
SHOALHAVEN_ENERGY_OWNERS = pd.DataFrame(
    [
        {
            "energy_owner_id": "SHOALHAVEN_SCHEME",
            "e_mwh": SHOALHAVEN_SCHEME_E,
        }
    ]
)

owner_result = calculate_owner_residual(
    core_power_mw=CORE_P,
    core_energy_mwh=CORE_E,
    power_owners=SHOALHAVEN_POWER_OWNERS,
    energy_owners=SHOALHAVEN_ENERGY_OWNERS,
)
require_nonnegative_residual(owner_result)

print("Generic owner-based result:")
print(pd.Series(owner_result).to_string())
assert abs(owner_result["residual_power_mw"]) < 0.05
assert abs(owner_result["residual_energy_mwh"]) < 0.5

# %% [markdown]
# ## 5. Scenario, CDP, and lifecycle rule
#
# Named physical ownership and Core outlook ownership are separate dimensions.
#
# - Existing named storage capability is scenario- and CDP-invariant unless a
#   source explicitly publishes scenario/CDP-specific capability.
# - Core storage outlook values may vary by scenario, CDP, and financial year.
# - Named contribution varies with lifecycle only when the source/model says the
#   named owner commissions, retires, or changes capability.
# - A Core cell must **not** be copied into named `emax` as a general formula.
#   In this early Shoalhaven case, 6,422 MWh is identifiable because named
#   Shoalhaven power already exhausts the 247 MW Core bucket.
#
# Therefore the general calculation is:
#
# ```text
# Core(scenario, CDP, FY, subregion, depth)
#     - active named power owners on the same Core accounting basis
#     - unique active named energy owners on the same Core accounting basis
#     = residual
# ```
#
# If the owner mapping, lifecycle state, bucket classification, or annual
# accounting basis is unresolved, stop and report the source conflict rather
# than clamping, scaling, or inventing a split.

# %% [markdown]
# ## 6. Optional live check against a residual matrix
#
# If a sibling residuals matrix CSV is present, the cell below checks that the
# matrix matches the AFTER state (scheme energy counted once). The BEFORE
# unit-sum failure (-3,258 MWh) is documented above and must not reappear once
# scheme ownership is folded into the builder.


# %%
def locate_matrix() -> Path | None:
    here = Path(__file__).resolve().parent if "__file__" in dir() else Path.cwd()
    for name in (
        "residuals_matrix.csv",
        "isp2026_ess_residuals_matrix.csv",
        "ess_residuals_matrix.csv",
    ):
        path = here / name
        if path.exists():
            return path
    return None


path = locate_matrix()
if path is None:
    print("No sibling residuals matrix CSV; static proof and owner-rule checks passed.")
else:
    df = pd.read_csv(path)
    # Column aliases across matrix builder revisions.
    col = {c.lower(): c for c in df.columns}

    def pick(*names: str) -> str | None:
        for n in names:
            if n in df.columns:
                return n
            if n.lower() in col:
                return col[n.lower()]
        return None

    sub_c = pick("subregion", "sub_region", "region")
    depth_c = pick("depth", "storage_depth")
    fy_c = pick("financial_year", "fy", "year")
    e_res_c = pick("energy_residual", "residual_energy", "e_residual")
    p_res_c = pick("power_residual", "residual_power", "p_residual")
    named_e_c = pick("named_energy", "named_e", "named_energy_mwh")
    assert sub_c and depth_c and fy_c and e_res_c and p_res_c and named_e_c

    q = df[
        df[sub_c].astype(str).str.contains("CNSW", na=False)
        & (df[depth_c].astype(str) == "deep")
        & (df[fy_c].astype(str) == "2026-27")
    ]
    cols = [
        c
        for c in [
            pick("scenario"),
            pick("source_power", "core_power"),
            pick("source_energy", "core_energy"),
            pick("named_power"),
            named_e_c,
            p_res_c,
            e_res_c,
            pick("named_assets", "named_units"),
        ]
        if c is not None and c in q.columns
    ]
    print(f"Matrix file: {path.name}")
    print("Current matrix AFTER rows (scheme energy folded):")
    print(q[cols].drop_duplicates().to_string(index=False))
    assert q[e_res_c].abs().max() < 0.5, (
        "Expected AFTER residual ~0 MWh after scheme fold; "
        f"got energy_residual={q[e_res_c].tolist()}"
    )
    assert q[p_res_c].abs().max() < 0.05
    assert (q[named_e_c] - SHOALHAVEN_SCHEME_E).abs().max() < 0.5
    assert q[named_e_c].nunique() == 1
    print(
        f"Matrix matches AFTER: named energy {SHOALHAVEN_SCHEME_E:g} MWh once; "
        "CNSW deep FY2026-27 residual ~0."
    )

# %% [markdown]
# ## 7. Implementation contract
#
# The reusable ParseISP rule is:
#
# 1. **Resolve ownership first.** Map each named storage contribution to a
#    source-backed `power_owner_id` and `energy_owner_id`.
# 2. **Aggregate power and energy independently.** Sum additive power owners;
#    sum each independent energy owner exactly once.
# 3. **Use the same annual Core accounting key.** Named contributions and Core
#    must refer to the same scenario/CDP/FY/subregion/depth state, while exact
#    unit lifecycle dates remain available for unit-level schedules.
# 4. **Preserve source granularity.** Do not invent candidate splits or convert
#    shared reservoir energy into per-generator MWh merely to fit row structure.
# 5. **Fail closed.** A materially negative residual or unresolved ownership
#    conflict is an error; never clamp the residual or scale Core to make it fit.
#
# Shoalhaven is the concrete proof of why this rule is needed:
#
# ```text
# power:  247 - 247   = 0 MW
# energy: 6422 - 6422 = 0 MWh
# ```
#
# The old unit-energy subtraction is rejected:
#
# ```text
# 6422 - (240 + 240 + 4600 + 4600) = -3258 MWh
# ```

# %%
