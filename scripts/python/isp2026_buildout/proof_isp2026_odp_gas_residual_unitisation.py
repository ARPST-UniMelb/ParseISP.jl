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
# # ISP 2026 ODP gas buildout — Flexible-gas unitisation proof
#
# This is a focused companion to:
#
# - `proof_isp2026_odp_gas_residual.py`;
# - `proof_isp2026_odp_gas_residual_fy.py`; and
# - `proof_isp2026_odp_gas_residual_dubbo.py`.
#
# ## Blocker being resolved
#
# AEMO Core publishes one aggregate `Flexible gas` capacity/build trajectory, while the IASR
# publishes two standard OCGT New Entrant sizes:
#
# ```text
# OCGT (large GT) = 265.0 MW
# OCGT (small GT) =  33.7 MW
# ```
#
# Therefore the aggregate `Flexible gas` residual does not directly state `n_large` and
# `n_small`. Treating this as a required one-to-one mapping (`Flexible gas -> large` or
# `Flexible gas -> small`) creates a false blocker.
#
# ## Reconstruction rule proved here
#
# Reconstruct the build **sequentially by financial year**:
#
# ```text
# target cumulative Flexible-gas New Entrant MW
#                 │
#                 ▼
# subtract MW already represented by carried-forward units
#                 │
#                 ▼
# take the maximum whole 265 MW OCGT-large blocks (DIV/MOD)
#                 │
#                 ▼
# represent the remainder with 33.7 MW OCGT-small units
#                 │
#                 ▼
# apply AEMO's >=50% fossil-unit rounding rule to the small-unit remainder
#                 │
#                 ▼
# carry cumulative n_large / n_small into the next FY
# ```
#
# The `large-first` priority is not arbitrary. The authoritative IASR `Build costs` table makes
# OCGT-large materially cheaper per kW than OCGT-small in every published scenario/year, and
# the technology-specific locational factors do not reverse that ordering.
#
# This notebook proves the source inputs and three released-Core cases:
#
# 1. **QLD/GG** — sequential pure-large build: 530 -> 795 -> 1325 -> 1590 MW;
# 2. **QLD/CQ** — mixed-size build: 399.885 MW ~= 1 x 265 + 4 x 33.7 MW;
# 3. **VIC/MEL** — larger sequential mixed-size trajectory, including the 1000.11 MW case.
#
# This is an investigation/proof notebook, not production parser code.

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

pd.set_option("display.max_columns", 60)
pd.set_option("display.width", 220)
pd.set_option("display.float_format", lambda x: f"{x:,.6f}")

# %% [markdown]
# ## 1. Locate released sources

# %%
pisp_downloads_dir = Path("../../../data/ISP26/pisp-downloads")


def first_existing(*paths: Path) -> Path:
    for path in paths:
        if path.exists():
            return path
    raise FileNotFoundError(
        "Could not find any of:\n" + "\n".join(str(p) for p in paths)
    )


INPUTS_PATH = first_existing(
    pisp_downloads_dir / "2026-isp-inputs-and-assumptions-workbook.xlsm",
    Path("/mnt/data/2026-isp-inputs-and-assumptions-workbook.xlsm"),
)
CORE_PATH = first_existing(
    pisp_downloads_dir / "Core Scenarios" / "2026 ISP - Step Change - Core.xlsx",
    pisp_downloads_dir / "Core scenarios" / "2026 ISP - Step Change - Core.xlsx",
    Path("/mnt/data/2026 ISP - Step Change - Core.xlsx"),
)

print("Inputs:", INPUTS_PATH)
print("Core:  ", CORE_PATH)

# Open each large workbook once. Re-opening the IASR workbook for every proof cell is slow and
# adds no evidentiary value.
INPUTS_WB = load_workbook(INPUTS_PATH, read_only=True, data_only=True)
CORE_WB = load_workbook(CORE_PATH, read_only=True, data_only=True)

# %% [markdown]
# ## 2. Authoritative standard OCGT sizes
#
# Source: `2026-isp-inputs-and-assumptions-workbook.xlsm`,
# `Maximum capacity` -> `New generation technologies`.
#
# The right-hand table is the semantic owner of the standard unit sizes. Its `Number of units`
# and `Total plant size` fields describe the generic plant template; they are **not** the realised
# ODP subregional build count.


# %%
def read_standard_unit_sizes() -> dict[str, float]:
    ws = INPUTS_WB["Maximum capacity"]
    sizes = {}
    for row in ws.iter_rows(min_row=11, max_row=31, values_only=True):
        technology = row[11]
        unit_size = row[12]
        if technology is not None and isinstance(unit_size, (int, float)):
            sizes[str(technology).strip()] = float(unit_size)
    return sizes


unit_sizes = read_standard_unit_sizes()
SMALL_MW = unit_sizes["OCGT (small GT)"]
LARGE_MW = unit_sizes["OCGT (large GT)"]

assert abs(SMALL_MW - 33.7) <= 1e-9
assert abs(LARGE_MW - 265.0) <= 1e-9

print(f"OCGT small standard unit: {SMALL_MW:g} MW")
print(f"OCGT large standard unit: {LARGE_MW:g} MW")

# %% [markdown]
# ## 3. Source check: OCGT-large is cheaper per kW
#
# The large-first priority has direct workbook support.
#
# **Base build cost source**
#
# - workbook: `2026-isp-inputs-and-assumptions-workbook.xlsm`;
# - sheet: `Build costs`;
# - technologies: `OCGT (small GT)` and `OCGT (large GT)`;
# - sheet source field: `CSIRO GenCost 2025-26 Consultation Draft`.
#
# **Location adjustment source**
#
# - sheet: `Locational Cost Factors`;
# - table: `Technology-specific locational cost factors`;
# - workbook notes state that these factors convert the base build cost to region-specific cost.
#
# We test every numeric scenario/year pair and every numeric OCGT cost-zone pair rather than
# selecting only one favourable example.


# %%
def read_ocgt_build_costs() -> pd.DataFrame:
    ws = INPUTS_WB["Build costs"]

    headers = {c: ws.cell(10, c).value for c in range(6, ws.max_column + 1)}
    rows = []
    for r in range(11, ws.max_row + 1):
        technology = ws.cell(r, 2).value
        scenario = ws.cell(r, 4).value
        source = ws.cell(r, 5).value
        if technology not in {"OCGT (small GT)", "OCGT (large GT)"}:
            continue
        for c, fy in headers.items():
            value = ws.cell(r, c).value
            if isinstance(fy, str) and isinstance(value, (int, float)):
                rows.append(
                    {
                        "scenario": scenario,
                        "financial_year": fy,
                        "technology": technology,
                        "build_cost_per_kw": float(value),
                        "source": source,
                        "source_row": r,
                    }
                )

    return pd.DataFrame(rows)


build_costs = read_ocgt_build_costs()
wide_cost = build_costs.pivot(
    index=["scenario", "financial_year"],
    columns="technology",
    values="build_cost_per_kw",
)
wide_cost["large/small"] = wide_cost["OCGT (large GT)"] / wide_cost["OCGT (small GT)"]
wide_cost["large_is_cheaper"] = (
    wide_cost["OCGT (large GT)"] < wide_cost["OCGT (small GT)"]
)

assert wide_cost["large_is_cheaper"].all()
assert len(wide_cost) == 87  # 29 numeric FYs x 3 IASR scenarios

print(
    "Base build cost: large is cheaper in "
    f"{wide_cost['large_is_cheaper'].sum()}/{len(wide_cost)} scenario-year pairs"
)
print(
    "Base large/small $/kW ratio: "
    f"{wide_cost['large/small'].min():.6f} to {wide_cost['large/small'].max():.6f}"
)

display(
    wide_cost.loc[
        [
            ("Slower Growth", "2025-26"),
            ("Step Change", "2025-26"),
            ("Accelerated Transition", "2025-26"),
            ("Step Change", "2049-50"),
        ],
        ["OCGT (small GT)", "OCGT (large GT)", "large/small"],
    ]
)


# %%
def read_ocgt_locational_factors() -> pd.DataFrame:
    ws = INPUTS_WB["Locational Cost Factors"]

    rows = []
    # The technology-specific table begins at row 162; D/E are small/large OCGT.
    for r in range(163, ws.max_row + 1):
        zone = ws.cell(r, 2).value
        description = ws.cell(r, 3).value
        small = ws.cell(r, 4).value
        large = ws.cell(r, 5).value
        if isinstance(small, (int, float)) and isinstance(large, (int, float)):
            rows.append(
                {
                    "zone": zone,
                    "description": description,
                    "small_lcf": float(small),
                    "large_lcf": float(large),
                    "large/small_lcf": float(large) / float(small),
                    "source_row": r,
                }
            )

    return pd.DataFrame(rows)


lcf = read_ocgt_locational_factors()
assert len(lcf) == 15

print(
    "Locational large/small factor ratio: "
    f"{lcf['large/small_lcf'].min():.6f} to {lcf['large/small_lcf'].max():.6f} "
    f"across {len(lcf)} cost zones"
)

# Combine every scenario-year base-cost ratio with every published OCGT location ratio.
combined_ratios = [
    base_ratio * location_ratio
    for base_ratio in wide_cost["large/small"]
    for location_ratio in lcf["large/small_lcf"]
]

assert max(combined_ratios) < 1.0
print(
    "Worst tested localised large/small build-cost ratio: "
    f"{max(combined_ratios):.6f} (< 1, so large remains cheaper)"
)

# %% [markdown]
# **Result:** after the published location adjustment, OCGT-large remains only about 60-61% of
# OCGT-small's build cost per kW across all tested scenario/year/zone combinations. This is
# sufficient source support for a deterministic **large-first** reconstruction preference.
#
# This does not claim that AEMO publishes an explicit prose rule saying "always choose large
# first". It shows that the chosen priority follows the workbook's own investment-cost ordering.

# %% [markdown]
# ## 4. AEMO fossil-unit rounding rule
#
# Source: `2025-isp-methodology.pdf`, Section 2.4.6, **Fossil-fuelled generation investments**.
# AEMO states that continuous MW fossil builds are converted to discrete standard turbine sizes,
# and a unit is committed when **at least 50%** of its notional size is built.
#
# Therefore exact `.5` must round upward. Do not use banker's rounding (`np.rint`, Python `round`)
# for this rule.

# %%
ROUND_TOL = 1e-10


def aemo_round_nonnegative_units(value: float) -> int:
    if value < -ROUND_TOL:
        raise ValueError(f"Expected non-negative unit quantity, got {value}")
    value = max(value, 0.0)
    return math.floor(value + 0.5 + ROUND_TOL)


assert aemo_round_nonnegative_units(0.49) == 0
assert aemo_round_nonnegative_units(0.50) == 1
assert aemo_round_nonnegative_units(0.51) == 1
assert aemo_round_nonnegative_units(4.50) == 5

# %% [markdown]
# ## 5. Read Step Change ODP Flexible-gas Core controls
#
# We use `Dispatchable Built` as the **case-study cumulative New Entrant target only where the
# named source audit confirms there is no future named/fixed Flexible-gas build in that bucket**.
# This is not a general statement that `Dispatchable Built == New Entrant`.

# %%
CDP = "CDP4 (ODP)"
CORE_TECHNOLOGY = "Flexible gas"
TOL_MW = 1e-5
CASE_BUCKETS = {("QLD", "GG"), ("QLD", "CQ"), ("VIC", "MEL")}


def _is_financial_year(value) -> bool:
    return (
        isinstance(value, str)
        and len(value) == 7
        and value[4] == "-"
        and value[:4].isdigit()
        and value[5:].isdigit()
    )


def read_core_case_index() -> dict[tuple[str, str, str], pd.Series]:
    result = {}
    for sheet_name in ("Capacity", "Dispatchable Built", "Dispatchable Retired"):
        ws = CORE_WB[sheet_name]
        header = [cell.value for cell in ws[3]]
        for row in ws.iter_rows(min_row=4, values_only=True):
            if row[0] != CDP or row[3] != CORE_TECHNOLOGY:
                continue
            bucket = (row[1], row[2])
            if bucket not in CASE_BUCKETS:
                continue
            key = (row[1], row[2], sheet_name)
            if key in result:
                raise ValueError(
                    f"Duplicate Core row in {sheet_name}: {row[1]}/{row[2]}"
                )
            result[key] = pd.Series(
                {
                    fy: float(value or 0.0)
                    for fy, value in zip(header[4:], row[4:])
                    if _is_financial_year(fy)
                },
                name=sheet_name,
                dtype=float,
            )

    expected = {
        (region, subregion, sheet_name)
        for region, subregion in CASE_BUCKETS
        for sheet_name in ("Capacity", "Dispatchable Built", "Dispatchable Retired")
    }
    missing = expected - result.keys()
    if missing:
        raise KeyError(f"Missing Core proof rows: {sorted(missing)}")
    return result


CORE_CASE_INDEX = read_core_case_index()


def read_named_flexible_gas_assets(region: str, subregion: str) -> pd.DataFrame:
    maximum = {}
    ws = INPUTS_WB["Maximum capacity"]
    for row in ws.iter_rows(min_row=11, max_row=736, values_only=True):
        if row[1] is not None:
            maximum[str(row[1]).strip()] = {
                "capacity_mw": float(row[6])
                if isinstance(row[6], (int, float))
                else None,
                "commissioning_date": row[8],
            }

    retirement = {}
    ws = INPUTS_WB["Retirement"]
    for row in ws.iter_rows(min_row=13, max_row=738, values_only=True):
        if row[1] is not None:
            retirement[str(row[1]).strip()] = row[5]

    allowed = {"OCGT (small GT)", "OCGT (large GT)", "Reciprocating engine"}
    records = []
    ws = INPUTS_WB["Summary Mapping"]
    for source_row, row in enumerate(
        ws.iter_rows(min_row=7, max_row=732, values_only=True), start=7
    ):
        if row[12] != "Gas" or row[5] != region or row[6] != subregion:
            continue
        if row[4] not in allowed:
            continue
        key = str(row[2]).strip()
        mc = maximum.get(key, {})
        records.append(
            {
                "asset_key": key,
                "station": row[3],
                "technology": row[4],
                "status": row[9],
                "capacity_mw": mc.get("capacity_mw"),
                "commissioning_date": mc.get("commissioning_date"),
                "retirement_year": retirement.get(key),
                "summary_mapping_row": source_row,
            }
        )

    return pd.DataFrame(records)


def case_core(region: str, subregion: str) -> pd.DataFrame:
    capacity = CORE_CASE_INDEX[(region, subregion, "Capacity")]
    built = CORE_CASE_INDEX[(region, subregion, "Dispatchable Built")].reindex(
        capacity.index, fill_value=0.0
    )
    retired = CORE_CASE_INDEX[(region, subregion, "Dispatchable Retired")].reindex(
        capacity.index, fill_value=0.0
    )
    return pd.DataFrame(
        {
            "Core Capacity (MW)": capacity,
            "Core Built cumulative (MW)": built,
            "Core Retired cumulative (MW)": retired,
        }
    )


# %% [markdown]
# ## 6. Sequential large-first / small-remainder solver
#
# Important: solve against the **current cumulative target minus capacity already represented by
# carried-forward units**, not by independently re-solving every cumulative year.
#
# This prevents unit identities from changing between years and also prevents a small prior
# representation error from accumulating blindly.


# %%
def unitise_cumulative_flexible_gas(target: pd.Series) -> pd.DataFrame:
    previous_target = 0.0
    represented_mw = 0.0
    n_large = 0
    n_small = 0
    records = []

    for fy, target_mw in target.items():
        target_mw = float(target_mw)
        if target_mw < previous_target - TOL_MW:
            raise AssertionError(
                f"New Entrant Flexible-gas target decreases in {fy}: "
                f"{previous_target} -> {target_mw} MW; investigate retirement/cohort semantics"
            )

        required_addition_mw = max(target_mw - represented_mw, 0.0)

        add_large = math.floor((required_addition_mw + TOL_MW) / LARGE_MW)
        remainder_mw = required_addition_mw - add_large * LARGE_MW
        if abs(remainder_mw) <= TOL_MW:
            remainder_mw = 0.0

        continuous_small = remainder_mw / SMALL_MW
        add_small = aemo_round_nonnegative_units(continuous_small)

        n_large += int(add_large)
        n_small += int(add_small)
        represented_mw = n_large * LARGE_MW + n_small * SMALL_MW
        representation_error_mw = represented_mw - target_mw

        records.append(
            {
                "financial_year": fy,
                "target_cumulative_mw": target_mw,
                "required_addition_mw": required_addition_mw,
                "add_large": int(add_large),
                "large_remainder_mw": remainder_mw,
                "small_continuous_units": continuous_small,
                "add_small": int(add_small),
                "n_large": n_large,
                "n_small": n_small,
                "represented_cumulative_mw": represented_mw,
                "representation_error_mw": representation_error_mw,
            }
        )

        # Once the remainder is assigned to the small-unit family, the final rounding error
        # must be bounded by half one small unit (plus numerical tolerance).
        assert abs(representation_error_mw) <= 0.5 * SMALL_MW + TOL_MW
        previous_target = target_mw

    return pd.DataFrame(records).set_index("financial_year")


# %% [markdown]
# ## 7. Case A — QLD/GG: sequential pure-large trajectory
#
# `Summary Mapping` contains no named gaseous Flexible-gas asset in GG. Therefore the Step Change
# ODP Core trajectory is a particularly clean unitisation control: `Capacity == Dispatchable Built`
# and there is no named future build to subtract.

# %%
gg_named = read_named_flexible_gas_assets("QLD", "GG")
assert gg_named.empty

gg_core = case_core("QLD", "GG")
gg_target = gg_core["Core Built cumulative (MW)"]
gg_target = gg_target[gg_target > TOL_MW]
gg_units = unitise_cumulative_flexible_gas(gg_target)

print("QLD/GG source target and reconstructed units:")
display(
    gg_units.loc[
        gg_units["required_addition_mw"] > TOL_MW,
        [
            "target_cumulative_mw",
            "required_addition_mw",
            "add_large",
            "add_small",
            "n_large",
            "n_small",
            "represented_cumulative_mw",
            "representation_error_mw",
        ],
    ]
)

# Expected released-Core pattern: 2 -> 3 -> 5 -> 6 large OCGTs.
for fy, expected_large in {
    "2043-44": 2,
    "2044-45": 3,
    "2045-46": 5,
    "2049-50": 6,
}.items():
    assert gg_units.loc[fy, "n_large"] == expected_large
    assert gg_units.loc[fy, "n_small"] == 0

assert gg_units["representation_error_mw"].abs().max() < 1e-3

# %% [markdown]
# This proves why the algorithm must be sequential. The `2044-45` target is not solved as a new
# unrelated 795 MW plant mix: the two large units already built in `2043-44` are carried forward
# and only one additional large unit is added.

# %% [markdown]
# ## 8. Case B — QLD/CQ: the mixed-size blocker resolves arithmetically
#
# CQ has one named gaseous Flexible-gas asset: 37 MW Barcaldine, status `Existing`. There is no
# future named/fixed Flexible-gas build in CQ. The Core `Dispatchable Built` trajectory is therefore
# the New Entrant build target for this focused case.
#
# Released Step Change ODP controls:
#
# ```text
# opening Core Capacity        37 MW
# Dispatchable Built        399.885 MW from 2029-30
# Dispatchable Retired      -37 MW from 2034-35
# ```
#
# The 399.885 MW build is the useful mixed-size proof point.

# %%
cq_named = read_named_flexible_gas_assets("QLD", "CQ")
display(cq_named)

assert len(cq_named) == 1
assert cq_named.iloc[0]["asset_key"] == "BARCALDN"
assert cq_named.iloc[0]["status"] == "Existing"
assert abs(float(cq_named.iloc[0]["capacity_mw"]) - 37.0) <= TOL_MW
assert int(cq_named.iloc[0]["retirement_year"]) == 2034

cq_core = case_core("QLD", "CQ")
assert abs(cq_core.loc["2025-26", "Core Capacity (MW)"] - 37.0) <= TOL_MW
assert abs(cq_core.loc["2029-30", "Core Built cumulative (MW)"] - 399.885) <= TOL_MW
assert abs(cq_core.loc["2034-35", "Core Retired cumulative (MW)"] + 37.0) <= TOL_MW

cq_target = cq_core["Core Built cumulative (MW)"]
cq_target = cq_target[cq_target > TOL_MW]
cq_units = unitise_cumulative_flexible_gas(cq_target)

cq_first = cq_units.loc["2029-30"]
print("QLD/CQ 2029-30 mixed-size reconstruction:")
display(cq_first.to_frame("value"))

assert cq_first["add_large"] == 1
assert cq_first["add_small"] == 4
assert cq_first["n_large"] == 1
assert cq_first["n_small"] == 4
assert abs(cq_first["represented_cumulative_mw"] - 399.8) <= TOL_MW
assert abs(cq_first["representation_error_mw"] + 0.085) <= 1e-6

print(
    f"399.885 MW -> 1 x {LARGE_MW:g} + 4 x {SMALL_MW:g} "
    f"= {cq_first['represented_cumulative_mw']:.3f} MW "
    f"(error {cq_first['representation_error_mw']:+.3f} MW)"
)

# %% [markdown]
# The former blocker is therefore not evidence that `Flexible gas` lacks a usable unitisation.
# It is evidence that the Core bucket can contain **both** OCGT standard sizes.
#
# ```text
# 399.885 MW target
# - 1 x 265.0 MW large
# ------------------
# 134.885 MW remainder
# / 33.7 MW small = 4.0025 notional small units
# >=50% rounding  = 4 small units
# represented     = 399.8 MW
# error           = -0.085 MW
# ```

# %% [markdown]
# ## 9. Case C — VIC/MEL: sequential mixed-size stress check
#
# MEL has existing named Flexible-gas units but no future named/fixed Flexible-gas build. Its
# `Dispatchable Built` trajectory therefore supplies a second focused New Entrant target with the
# previously awkward `1000.11 MW` value and several later increments.

# %%
mel_named = read_named_flexible_gas_assets("VIC", "MEL")
assert not mel_named.empty
assert set(mel_named["status"]) == {"Existing"}

mel_core = case_core("VIC", "MEL")
mel_target = mel_core["Core Built cumulative (MW)"]
mel_target = mel_target[mel_target > TOL_MW]
mel_units = unitise_cumulative_flexible_gas(mel_target)

mel_changes = mel_units.loc[
    mel_units["required_addition_mw"] > TOL_MW,
    [
        "target_cumulative_mw",
        "required_addition_mw",
        "add_large",
        "add_small",
        "n_large",
        "n_small",
        "represented_cumulative_mw",
        "representation_error_mw",
    ],
]

display(mel_changes)

# First MEL build: 1000.11 ~= 3 large + 6 small.
first_mel = mel_units.loc["2034-35"]
assert first_mel["n_large"] == 3
assert first_mel["n_small"] == 6
assert abs(first_mel["represented_cumulative_mw"] - 997.2) <= TOL_MW
assert abs(first_mel["representation_error_mw"] + 2.91) <= 1e-6

print(
    f"MEL 2034-35: {first_mel['target_cumulative_mw']:.3f} MW -> "
    f"3 x {LARGE_MW:g} + 6 x {SMALL_MW:g} = "
    f"{first_mel['represented_cumulative_mw']:.3f} MW "
    f"(error {first_mel['representation_error_mw']:+.3f} MW)"
)

# All sequential MEL errors remain inside half one small standard unit.
assert mel_units["representation_error_mw"].abs().max() <= 0.5 * SMALL_MW + TOL_MW

# %% [markdown]
# ## 10. Conclusion
#
# The released sources support the following production direction for 2026 ODP `Flexible gas`:
#
# ```text
# Flexible-gas unitisation: RESOLVED
#
# 1. process cumulative New Entrant MW sequentially by FY;
# 2. subtract capacity already represented by carried-forward units;
# 3. allocate the maximum whole 265 MW OCGT-large blocks first;
# 4. convert the remainder to 33.7 MW OCGT-small units;
# 5. apply AEMO's explicit >=50% fossil-unit threshold;
# 6. carry n_large/n_small forward and retain representation error.
# ```
#
# Source support:
#
# - `Maximum capacity` owns the 265 MW and 33.7 MW standard unit sizes;
# - `Build costs` makes OCGT-large cheaper per kW in all 87 published scenario/year pairs;
# - `Locational Cost Factors` does not reverse that ordering in any of the 15 published OCGT
#   cost zones tested here;
# - the released Core arithmetic independently exhibits both pure-large and mixed-size patterns;
# - AEMO's 2025 ISP Methodology Section 2.4.6 supplies the >=50% fossil-unit rounding rule.
#
# The remaining implementation work is therefore mechanical validation/integration, not a source
# decision about whether `Flexible gas` can be unitised.

# %%
INPUTS_WB.close()
CORE_WB.close()

# %%
