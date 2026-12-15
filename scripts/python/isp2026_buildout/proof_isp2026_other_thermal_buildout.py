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
# # ISP 2026 other-thermal buildout — proof and algorithm
#
# This notebook extends the **same thermal reconstruction contract used by the gas proof**
# to the remaining thermal Generator classes across **all released 2026 Core development
# paths**.  The aim is not to invent a separate coal/biomass/liquid-fuel algorithm.
#
# ## Common thermal algorithm
#
# ```text
# Core Capacity
# - Core-FY-aligned named/fixed contribution
# = cumulative New Entrant residual MW
#               |
#               v
# map Core class to a published New Entrant technology
#               |
#               v
# read source-native unit size
#               |
#               v
# process cumulative target sequentially:
# required MW = target residual - MW already represented by carried-forward units
#               |
#               v
# integerise with the shared >=50%-up unit threshold
#               |
#               v
# carry integer n forward; retain represented MW and error
# ```
#
# Gas has one extra source-backed allocation step because `Flexible gas` can use two OCGT
# sizes: choose the cheaper 265 MW large blocks first, then the 33.7 MW small remainder.
# A single-size thermal class skips only that allocation step; the residual/accounting,
# sequential carry-forward, rounding, validation, and schedule semantics are the same.
#
# ## Evidence labels used below
#
# - **SOURCE**: directly published by AEMO (Core, IASR workbook, or methodology).
# - **INFERRED**: ParseISP applies one consistent thermal rule where the released source does
#   not separately restate it.  The inference must be explicit and must fail if future source
#   evidence contradicts it.
# - **CURRENT 2026 RESULT**: what the released 2026 Core workbooks actually build across all
#   published development paths; a zero residual means the inferred unitisation path is dormant
#   and cannot change any released 2026 output.
#
# The source hierarchy is the same as gas:
#
# ```text
# Core Capacity / Built / Retired
#     -> SOURCE aggregate development-path financial-year accounting
#
# Summary Mapping + Maximum capacity + Retirement
#     -> SOURCE named/fixed identity and lifecycle
#
# Maximum capacity -> New generation technologies
#     -> SOURCE New Entrant technology and unit size, when one exists
#
# ISP Methodology >=50% fossil-unit threshold
#     -> SOURCE for fossil technologies (gas/coal/liquid fuel)
#     -> INFERRED shared thermal threshold for Biomass, because no separate biomass rule is
#        published and using a different arithmetic rule without evidence would be arbitrary
# ```
#
# Exact IASR/PLEXOS lifecycle dates remain the unit-level schedule source.  Core FY
# accounting is used only when reconstructing the aggregate residual.

# %%
from __future__ import annotations

import math
from pathlib import Path

import pandas as pd
from openpyxl import load_workbook

try:
    from IPython.display import display
except ImportError:
    display = print

pd.set_option("display.max_columns", 80)
pd.set_option("display.width", 180)
pd.set_option("display.float_format", lambda x: f"{x:,.6f}")

TOL_MW = 1e-5
ODP = "CDP4 (ODP)"

# %% [markdown]
# ## 1. Locate the released workbooks

# %%
SEARCH_ROOTS = [
    Path("../../../data/ISP26/pisp-downloads"),
    Path("/mnt/data"),
    Path.cwd(),
]


def locate(filename: str, *, nested: str | None = None) -> Path:
    for root in SEARCH_ROOTS:
        candidate = root / filename if nested is None else root / nested / filename
        if candidate.exists():
            return candidate
    raise FileNotFoundError(filename)


INPUTS_PATH = locate("2026-isp-inputs-and-assumptions-workbook.xlsm")
CORE_PATHS = {
    "Slower Growth": locate(
        "2026 ISP - Slower Growth - Core.xlsx", nested="Core Scenarios"
    )
    if (
        SEARCH_ROOTS[0] / "Core Scenarios" / "2026 ISP - Slower Growth - Core.xlsx"
    ).exists()
    else locate("2026 ISP - Slower Growth - Core.xlsx"),
    "Step Change": locate("2026 ISP - Step Change - Core.xlsx", nested="Core Scenarios")
    if (
        SEARCH_ROOTS[0] / "Core Scenarios" / "2026 ISP - Step Change - Core.xlsx"
    ).exists()
    else locate("2026 ISP - Step Change - Core.xlsx"),
    "Accelerated Transition": locate(
        "2026 ISP - Accelerated Transition - Core.xlsx", nested="Core Scenarios"
    )
    if (
        SEARCH_ROOTS[0]
        / "Core Scenarios"
        / "2026 ISP - Accelerated Transition - Core.xlsx"
    ).exists()
    else locate("2026 ISP - Accelerated Transition - Core.xlsx"),
}

print("Inputs:", INPUTS_PATH)
for scenario, path in CORE_PATHS.items():
    print(f"{scenario:23s}: {path}")

# %% [markdown]
# ## 2. Read the source-native thermal catalogue
#
# `Summary Mapping` owns asset identity/fuel/technology/status.  `Maximum capacity`
# owns installed MW for named assets and the standard unit size for New Entrants.
#
# The first proof is structural: the 2026 New Entrant catalogue contains **no coal or
# liquid-fuel technology**.  The only non-gas thermal New Entrant is `Biomass`.


# %%
def read_inputs_catalogue() -> tuple[pd.DataFrame, pd.DataFrame, pd.DataFrame]:
    wb = load_workbook(INPUTS_PATH, read_only=True, data_only=True)

    capacity = {}
    ws = wb["Maximum capacity"]
    for source_row, row in enumerate(
        ws.iter_rows(min_row=11, max_row=736, values_only=True), 11
    ):
        if row[1] is None:
            continue
        capacity[str(row[1]).strip()] = {
            "installed_mw": None if row[6] is None else float(row[6]),
            "commissioning_date": row[8],
            "capacity_source_row": source_row,
        }

    retirement = {}
    ws = wb["Retirement"]
    for source_row, row in enumerate(
        ws.iter_rows(min_row=13, max_row=738, values_only=True), 13
    ):
        if row[1] is None:
            continue
        retirement[str(row[1]).strip()] = {
            "retirement_year": row[5],
            "retirement_source_row": source_row,
        }

    named = []
    ws = wb["Summary Mapping"]
    for source_row, row in enumerate(
        ws.iter_rows(min_row=7, max_row=732, values_only=True), 7
    ):
        if row[1] is None or row[2] is None:
            continue
        key = str(row[2]).strip()
        mc = capacity.get(key, {})
        rt = retirement.get(key, {})
        named.append(
            {
                "source_row": source_row,
                "asset_key": key,
                "station": row[3],
                "technology": row[4],
                "region": row[5],
                "subregion": row[6],
                "status": row[9],
                "fuel": row[12],
                "installed_mw": mc.get("installed_mw"),
                "commissioning_date": mc.get("commissioning_date"),
                "capacity_source_row": mc.get("capacity_source_row"),
                "retirement_year": rt.get("retirement_year"),
                "retirement_source_row": rt.get("retirement_source_row"),
            }
        )

    entrants = []
    for source_row, row in enumerate(
        ws.iter_rows(min_row=793, max_row=1316, values_only=True), 793
    ):
        if row[1] is None or row[2] is None:
            continue
        entrants.append(
            {
                "source_row": source_row,
                "asset_key": str(row[2]).strip(),
                "technology": row[4],
                "region": row[5],
                "subregion": row[6],
                "fuel": row[12],
            }
        )

    unit_sizes = []
    ws = wb["Maximum capacity"]
    for source_row, row in enumerate(
        ws.iter_rows(min_row=11, max_row=31, values_only=True), 11
    ):
        if row[11] is None:
            continue
        unit_sizes.append(
            {
                "source_row": source_row,
                "technology": str(row[11]).strip(),
                "unit_size_mw": float(row[12]),
                "template_n": int(row[13]),
                "template_total_mw": float(row[14]),
            }
        )

    wb.close()
    return pd.DataFrame(named), pd.DataFrame(entrants), pd.DataFrame(unit_sizes)


named, entrants, unit_sizes = read_inputs_catalogue()

thermal_named = named[
    named["fuel"].isin(["Black Coal", "Brown Coal", "Biomass", "Liquid Fuel"])
]
thermal_entrants = entrants[
    entrants["fuel"].isin(["Black Coal", "Brown Coal", "Biomass", "Liquid Fuel"])
]

print("Named non-gas thermal fuels:")
display(
    thermal_named.groupby(["fuel", "technology"], dropna=False)
    .size()
    .rename("named_assets")
    .reset_index()
)

print("New Entrant non-gas thermal catalogue:")
display(
    thermal_entrants.groupby(["fuel", "technology"], dropna=False)
    .size()
    .rename("candidates")
    .reset_index()
)

assert set(thermal_entrants["fuel"]) == {"Biomass"}
assert set(thermal_entrants["technology"]) == {"Biomass"}

biomass_unit = unit_sizes.loc[unit_sizes["technology"] == "Biomass"]
assert len(biomass_unit) == 1
assert abs(float(biomass_unit.iloc[0]["unit_size_mw"]) - 30.0) <= TOL_MW

# %% [markdown]
# ## 3. Read every released 2026 Core development path
#
# Each scenario workbook publishes the same 35 development paths: `CDP1` through `CDP34`
# (with `CDP4 (ODP)` as the optimal development path) plus `Counterfactual`.  Keep all of
# them here.  Production currently materialises ODP only, but the proof should not mistake
# that implementation scope for a source limitation.


# %%
def is_fy(value) -> bool:
    return isinstance(value, str) and len(value) == 7 and value[4] == "-"


def read_core_tables(path: Path) -> dict[str, pd.DataFrame]:
    wb = load_workbook(path, read_only=True, data_only=True)
    result = {}
    for sheet in ("Capacity", "Dispatchable Built", "Dispatchable Retired"):
        ws = wb[sheet]
        header = [cell.value for cell in ws[3]]
        rows = []
        for source_row, row in enumerate(ws.iter_rows(min_row=4, values_only=True), 4):
            if row[0] is None or row[3] is None:
                continue
            base = {
                "source_row": source_row,
                "CDP": row[0],
                "region": row[1],
                "subregion": row[2],
                "technology": row[3],
            }
            for fy, value in zip(header[4:], row[4:]):
                if is_fy(fy):
                    base[str(fy)] = 0.0 if value is None else float(value)
            rows.append(base)
        result[sheet] = pd.DataFrame(rows)
    wb.close()
    return result


core = {scenario: read_core_tables(path) for scenario, path in CORE_PATHS.items()}

development_paths_by_scenario = {
    scenario: set(tables["Capacity"]["CDP"].astype(str))
    for scenario, tables in core.items()
}
reference_paths = next(iter(development_paths_by_scenario.values()))
assert all(paths == reference_paths for paths in development_paths_by_scenario.values())
assert len(reference_paths) == 35
assert ODP in reference_paths
assert "Counterfactual" in reference_paths
DEVELOPMENT_PATHS = sorted(reference_paths)

for scenario, tables in core.items():
    for sheet, table in tables.items():
        assert set(table["CDP"].astype(str)) == reference_paths, (scenario, sheet)

print(
    f"Auditing {len(DEVELOPMENT_PATHS)} development paths in each of 3 Core scenarios"
)

# %% [markdown]
# ## 4. Coal proof: retirement-only, zero New Entrant residual in every 2026 path
#
# The named IASR fleet exactly reproduces each Core opening coal capacity by
# subregion.  Core publishes **no `Dispatchable Built` row for Black coal or Brown
# coal** in any released development path.  Therefore there is no source basis for a
# synthetic coal New Entrant in the released 2026 Core workbooks.
#
# For every scenario/year:
#
# $$
# \text{Core coal capacity}
# = \text{opening named coal MW}
# + \text{cumulative Core Retired MW}.
# $$
#
# A non-zero residual is an error, not a buildout signal.

# %%
COAL_FUEL_BY_CORE = {
    "Black coal": "Black Coal",
    "Brown coal": "Brown Coal",
}


def opening_named_by_bucket(fuel: str) -> dict[tuple[str, str], float]:
    selected = named[named["fuel"] == fuel]
    result = {}
    for (region, subregion), group in selected.groupby(["region", "subregion"]):
        result[(str(region), str(subregion))] = float(group["installed_mw"].sum())
    return result


coal_audit = []
for scenario, tables in core.items():
    for core_tech, fuel in COAL_FUEL_BY_CORE.items():
        cap = tables["Capacity"]
        built = tables["Dispatchable Built"]
        retired = tables["Dispatchable Retired"]
        opening_by_bucket = opening_named_by_bucket(fuel)

        assert built[built["technology"] == core_tech].empty, (
            scenario,
            core_tech,
            "released 2026 Core unexpectedly publishes coal Dispatchable Built rows",
        )

        for _, row in cap[cap["technology"] == core_tech].iterrows():
            cdp = str(row["CDP"])
            key = (str(row["region"]), str(row["subregion"]))
            fy_cols = [c for c in cap.columns if is_fy(c)]
            opening_fy = fy_cols[0]
            opening_mw = opening_by_bucket.get(key, 0.0)
            assert abs(float(row[opening_fy]) - opening_mw) <= TOL_MW, (
                scenario,
                core_tech,
                key,
                row[opening_fy],
                opening_mw,
            )

            rmatch = retired[
                (retired["CDP"] == cdp)
                & (retired["technology"] == core_tech)
                & (retired["region"] == key[0])
                & (retired["subregion"] == key[1])
            ]
            assert len(rmatch) <= 1
            rrow = None if rmatch.empty else rmatch.iloc[0]

            for fy in fy_cols:
                retired_mw = 0.0
                if rrow is not None and fy in rmatch.columns:
                    retired_mw = float(rrow[fy])
                expected = opening_mw + retired_mw
                observed = float(row[fy])
                error = observed - expected
                assert abs(error) <= TOL_MW, (
                    scenario,
                    core_tech,
                    key,
                    fy,
                    observed,
                    expected,
                )
                coal_audit.append(
                    {
                        "scenario": scenario,
                        "CDP": cdp,
                        "core_technology": core_tech,
                        "region": key[0],
                        "subregion": key[1],
                        "financial_year": fy,
                        "opening_named_mw": opening_mw,
                        "core_retired_cumulative_mw": retired_mw,
                        "core_capacity_mw": observed,
                        "new_entrant_residual_mw": error,
                    }
                )

coal_audit = pd.DataFrame(coal_audit)
print(
    "Coal maximum absolute residual (MW):",
    coal_audit["new_entrant_residual_mw"].abs().max(),
)
assert coal_audit["new_entrant_residual_mw"].abs().max() <= TOL_MW
assert set(coal_audit["CDP"]) == reference_paths

# %% [markdown]
# ### Coal result under the common thermal algorithm
#
# **SOURCE:** the released 2026 New Entrant catalogue contains no Black-coal or Brown-coal
# candidate/unit size.  **CURRENT 2026 RESULT:** the residual is exactly zero across all 35
# published development paths in all three scenarios, so the common algorithm terminates
# before unitisation and emits no synthetic row.
#
# This is not a separate coal rule.  If a future source supplies a coal New Entrant archetype,
# the same sequential residual -> source unit size -> >=50%-up thermal unitisation path applies.
# Until such a source unit size exists, a positive coal residual must fail at the source-mapping
# step rather than inventing a quantum.

# %% [markdown]
# ## 5. Biomass proof: published candidate exists, but no 2026 path builds it
#
# The source catalogue does publish `Biomass` as a 30 MW New Entrant technology.
# However, every released 2026 Core development path is fully explained by the two named
# biomass projects:
#
# - Tully Sugar Mill Biomass — 32 MW, Existing, QLD/NQ.
# - Mugga Lane Renewable Hybrid — 36 MW, Committed, NSW/SNSW.
#
# Mugga Lane exposes the same representation distinction found in the gas proof:
# its IASR commissioning date is `2024-12-01`, but Core represents its 36 MW from
# FY `2026-27`.  For aggregate residual accounting, Core FY representation wins;
# the exact source date remains unit-lifecycle evidence.
#
# Core drops the SNSW 36 MW in FY `2044-45`, consistent with the IASR retirement
# year 2044.  No synthetic 30 MW Biomass unit is required.

# %%
biomass_named = named[named["fuel"] == "Biomass"].copy()
display(
    biomass_named[
        [
            "asset_key",
            "status",
            "region",
            "subregion",
            "installed_mw",
            "commissioning_date",
            "retirement_year",
            "source_row",
            "capacity_source_row",
        ]
    ]
)

assert set(biomass_named["asset_key"]) == {
    "Tully Sugar Mill Biomass",
    "Mugga Lane Renewable Hybrid",
}

tully = biomass_named.loc[
    biomass_named["asset_key"] == "Tully Sugar Mill Biomass"
].iloc[0]
mugga = biomass_named.loc[
    biomass_named["asset_key"] == "Mugga Lane Renewable Hybrid"
].iloc[0]
assert abs(float(tully["installed_mw"]) - 32.0) <= TOL_MW
assert abs(float(mugga["installed_mw"]) - 36.0) <= TOL_MW
assert str(mugga["commissioning_date"]).startswith("2024-12-01")
assert int(mugga["retirement_year"]) == 2044


def biomass_core_aligned_named_mw(region: str, subregion: str, fy: str) -> float:
    start = int(fy[:4])
    if (region, subregion) == ("QLD", "NQ"):
        return 32.0
    if (region, subregion) == ("NSW", "SNSW"):
        # Core FY representation: absent in opening 2025-26, present from
        # 2026-27, and removed in the FY beginning with the source retirement year.
        return 36.0 if 2026 <= start < 2044 else 0.0
    return 0.0


biomass_audit = []
for scenario, tables in core.items():
    cap = tables["Capacity"]
    built = tables["Dispatchable Built"]
    selected = cap[cap["technology"] == "Other renewable fuels"]
    fy_cols = [c for c in cap.columns if is_fy(c)]

    # Important negative finding: Dispatchable Built is not New Entrant-only.
    # Every development path reports the same 32 MW NQ value from 2026-27 even though
    # Tully is an Existing 32 MW asset.  SNSW likewise reports the named 36 MW Mugga Lane.
    nqb = built[
        (built["technology"] == "Other renewable fuels")
        & (built["region"] == "QLD")
        & (built["subregion"] == "NQ")
    ]
    assert len(nqb) == len(DEVELOPMENT_PATHS)
    assert set(nqb["CDP"].astype(str)) == reference_paths
    assert all(abs(float(value) - 32.0) <= TOL_MW for value in nqb["2026-27"])

    snswb = built[
        (built["technology"] == "Other renewable fuels")
        & (built["region"] == "NSW")
        & (built["subregion"] == "SNSW")
    ]
    assert len(snswb) == len(DEVELOPMENT_PATHS)
    assert set(snswb["CDP"].astype(str)) == reference_paths
    assert all(abs(float(value) - 36.0) <= TOL_MW for value in snswb["2026-27"])

    for _, row in selected.iterrows():
        cdp = str(row["CDP"])
        for fy in fy_cols:
            named_mw = biomass_core_aligned_named_mw(
                str(row["region"]), str(row["subregion"]), fy
            )
            observed = float(row[fy])
            residual = observed - named_mw
            assert abs(residual) <= TOL_MW, (
                scenario,
                row["region"],
                row["subregion"],
                fy,
                observed,
                named_mw,
            )
            biomass_audit.append(
                {
                    "scenario": scenario,
                    "CDP": cdp,
                    "region": row["region"],
                    "subregion": row["subregion"],
                    "financial_year": fy,
                    "core_capacity_mw": observed,
                    "named_fixed_core_accounting_mw": named_mw,
                    "new_entrant_residual_mw": residual,
                }
            )

biomass_audit = pd.DataFrame(biomass_audit)
print(
    "Biomass maximum absolute residual (MW):",
    biomass_audit["new_entrant_residual_mw"].abs().max(),
)
assert biomass_audit["new_entrant_residual_mw"].abs().max() <= TOL_MW
assert set(biomass_audit["CDP"]) == reference_paths

biomass_path_summary = biomass_audit.groupby(["scenario", "CDP"], as_index=False).agg(
    max_abs_residual_mw=("new_entrant_residual_mw", lambda s: s.abs().max())
)
assert len(biomass_path_summary) == 3 * len(DEVELOPMENT_PATHS)
assert biomass_path_summary["max_abs_residual_mw"].max() <= TOL_MW
print(
    "Biomass audited scenario-development-path pairs:",
    len(biomass_path_summary),
)

# Compact representative display for the two non-zero source buckets.  The assertions above
# audit all 105 scenario-development-path combinations; show ODP and Counterfactual only here
# to keep notebook output readable.
changes = biomass_audit[
    biomass_audit["CDP"].isin([ODP, "Counterfactual"])
    & (
        ((biomass_audit["region"] == "QLD") & (biomass_audit["subregion"] == "NQ"))
        | ((biomass_audit["region"] == "NSW") & (biomass_audit["subregion"] == "SNSW"))
    )
]
changes = changes[
    changes["financial_year"].isin(["2025-26", "2026-27", "2043-44", "2044-45"])
]
display(changes)

# %% [markdown]
# ### Biomass result under the common thermal algorithm
#
# **SOURCE:** `Biomass` has a 30 MW New Entrant unit size.  **CURRENT 2026 RESULT:** Core minus
# Core-aligned named/fixed Biomass is zero for every released development path in all three
# scenarios, so no realised Biomass row is emitted anywhere in the released 2026 Core set.
#
# **INFERRED:** if a future positive Biomass residual appears, ParseISP should use the same
# sequential >=50%-up thermal unitisation rather than inventing a biomass-specific rounding
# rule.  The methodology passage explicitly documents that threshold for fossil investment,
# so its extension to Biomass must remain labelled as an inference, not misquoted as an AEMO
# Biomass rule.  This inference is dormant for every released 2026 development path because
# the residual is zero.

# %% [markdown]
# ## 5b. Shared single-size thermal unitisation helper
#
# This is the single-size analogue of the gas solver.  The crucial state is represented MW,
# not the previous continuous target: a later FY must be able to cross the 50% threshold even
# if an earlier FY rounded to zero.


# %%
def round_units_half_up(units: float, tol: float = 1e-10) -> int:
    if units < -tol:
        raise ValueError(units)
    return math.floor(max(units, 0.0) + 0.5 + tol)


def unitise_single_size_cumulative(
    targets: list[float], unit_mw: float
) -> pd.DataFrame:
    previous_target = 0.0
    represented_mw = 0.0
    n = 0
    rows = []
    for index, target in enumerate(targets):
        target = float(target)
        if target < previous_target - TOL_MW:
            raise ValueError(
                f"cumulative residual decreases: {previous_target} -> {target}"
            )
        required_mw = max(target - represented_mw, 0.0)
        continuous_units = required_mw / unit_mw
        add_n = round_units_half_up(continuous_units)
        n += add_n
        represented_mw = n * unit_mw
        rows.append(
            {
                "index": index,
                "target_mw": target,
                "required_mw": required_mw,
                "continuous_units": continuous_units,
                "add_n": add_n,
                "n": n,
                "represented_mw": represented_mw,
                "error_mw": represented_mw - target,
            }
        )
        previous_target = target
    return pd.DataFrame(rows)


# Threshold-crossing regression: the earlier 16 MW target rounds to zero, but the later 20 MW
# target must still see the full unrepresented 20 MW and commit one 33.7 MW unit.
threshold_crossing = unitise_single_size_cumulative([16.0, 20.0], 33.7)
assert threshold_crossing["n"].tolist() == [0, 1]

# Every released 2026 Biomass path has zero residual, so the inferred single-size path is
# dormant.  Keep the helper tested because a future ISP can activate it without new arithmetic.
biomass_zero = unitise_single_size_cumulative([0.0], 30.0)
assert biomass_zero.iloc[0]["n"] == 0

# %% [markdown]
# ## 6. Liquid fuel under the common thermal algorithm
#
# **SOURCE:** the IASR contains named `Liquid Fuel` OCGT and reciprocating-engine assets,
# but the 2026 New Entrant catalogue contains no liquid-fuel candidate and Core has no
# separate liquid-fuel New Entrant bucket to unitise.  **CURRENT 2026 RESULT:** no released
# development path supplies a source-backed liquid-fuel residual/candidate pair that can reach
# the unitisation step.
#
# Again, this is not a different arithmetic rule.  If a future source publishes a liquid-fuel
# candidate/unit size and positive residual, use the same sequential thermal unitisation and
# the methodology's source-backed fossil >=50%-up threshold.

# %%
liquid_named = named[named["fuel"] == "Liquid Fuel"]
liquid_entrants = entrants[entrants["fuel"] == "Liquid Fuel"]
print("Named liquid-fuel assets:", len(liquid_named))
print("Liquid-fuel New Entrant candidates:", len(liquid_entrants))
assert len(liquid_named) > 0
assert liquid_entrants.empty

# %% [markdown]
# ## 7. One thermal algorithm, with source-gated mappings
#
# ```text
# ALL THERMAL CLASSES
#     Core - Core-aligned named/fixed = residual
#     process residual sequentially against already represented MW
#     map to published candidate/unit size
#     apply shared >=50%-up thermal threshold
#     carry n forward and retain representation error
#
# Flexible gas
#     extra step only: 265 MW OCGT-large first, then 33.7 MW OCGT-small remainder
#
# Mid-merit gas / gas with CCS
#     single-size path
#
# Black coal / Brown coal
#     CURRENT 2026 residual = 0 across every released development path
#     SOURCE has no New Entrant unit size -> no synthetic row
#     positive future residual -> fail at source mapping until a unit size is published
#
# Biomass
#     SOURCE unit size = 30 MW
#     CURRENT 2026 residual = 0 across every released development path -> no synthetic row
#     future positive residual -> same single-size sequential threshold path
#                              (threshold extension labelled INFERRED)
#
# Liquid Fuel
#     CURRENT 2026 has no candidate/buildout source -> no synthetic row
#     future published candidate -> same single-size fossil threshold path
# ```
#
# The implementation difference is therefore **source availability**, not arithmetic policy.

# %% [markdown]
# ## 8. Shared realised-New-Entrant static/schedule contract
#
# This output contract is independent of thermal fuel and should be shared by gas, coal,
# Biomass, and liquid fuel whenever a source-supported New Entrant realisation exists:
#
# ```text
# Generator.csv
#     pmax = source-native per-unit MW
#     n    = 0                         # not yet built in the static baseline
#
# Generator_n_sched.csv
#     cumulative integer unit count
#     standalone yearly slices seed the active count at 1 January
#
# Generator_pmax_sched.csv
#     0 -> pmax when the aggregate identity first becomes built
#     NO change when n goes 1 -> 2 -> 3 ... because pmax is per-unit
#     standalone yearly slices seed pmax at 1 January when n is already > 0
#
# effective installed maximum = pmax * n
# ```
#
# Therefore an aggregated New Entrant identity scales through `n`, not by rewriting `pmax`
# every time another unit is built.  Smart slicing must make each `(static + one schedule)`
# pair self-contained: a user opening, for example, only the 2040 schedule still receives the
# 1 January `n` and `pmax` state implied by all earlier build events.

# %% [markdown]
# ## Conclusion
#
# The released 2026 Core workbooks require **no additional non-gas thermal New Entrant
# materialisation in any published development path**:
#
# 1. Black coal and Brown coal are fully explained by their opening named fleets plus
#    Core cumulative retirement trajectories across all 35 paths in all three scenarios.
# 2. Other renewable fuels are fully explained by the two named Biomass projects after
#    applying Core FY accounting to Mugga Lane; the published 30 MW Biomass New Entrant
#    template is not realised in ODP, any alternative CDP, or Counterfactual.
# 3. Liquid-fuel generators remain named assets; no liquid-fuel New Entrant catalogue
#    exists.
#
# Therefore the production design should expose one reusable thermal residual/unitisation
# pipeline.  For the released 2026 Core set, coal/Biomass/liquid-fuel simply stop earlier in
# that pipeline because their residual is zero and/or no source candidate exists.  Do not
# encode separate per-fuel arithmetic branches when the only difference is source evidence
# availability.  A future ISP can activate the same path without adding a new fuel-specific
# arithmetic implementation.

# %%
