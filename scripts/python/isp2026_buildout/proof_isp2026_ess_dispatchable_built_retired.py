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
# # ISP 2026 ESS — gross storage build and retirement from Core
#
# Core `Storage Capacity` publishes installed utility-scale storage MW by CDP, subregion, depth, and FY. Core `Dispatchable Built` and `Dispatchable Retired` publish, on the same keys, cumulative MW built and cumulative MW retired. This proof tests four statements:
#
# 1. Built and Retired decompose every published storage stock change, so `Capacity − Built − Retired` is constant in time.
# 2. After removing the named-storage gross changes, the New Entrant gross build `b` and gross retirement `r` are non-negative and satisfy `b − r = ΔP`, where `P` is the Core-minus-named residual MW.
# 3. The minimum-turnover witness `b = max(ΔP, 0)`, `r = max(−ΔP, 0)` matches the published gross turnover, or it does not.
# 4. Core books the Waratah Super Battery FY2029-30 rating increase as a build.
#
# Built and Retired publish MW only, at Core depth. They carry no MWh and no 2 h / 4 h / 8 h split.

# %%
from __future__ import annotations

import importlib.util
import sys
import warnings
from datetime import date
from pathlib import Path

import numpy as np
import pandas as pd
from IPython.display import display
from openpyxl import load_workbook

pd.set_option("display.width", 180)
pd.set_option("display.max_columns", 30)
pd.set_option("display.float_format", lambda x: f"{x:.12g}")

warnings.filterwarnings(
    "ignore",
    message="Data Validation extension is not supported and will be removed",
    category=UserWarning,
    module=r"openpyxl\.",
)

CDP = "CDP4 (ODP)"
SCENARIOS = {1: "Slower Growth", 2: "Step Change", 3: "Accelerated Transition"}
DEPTH_LABEL = {
    "Shallow utility-scale storage": "shallow",
    "Medium utility-scale storage": "medium",
    "Deep utility-scale storage": "deep",
}
SHEETS = ("Storage Capacity", "Dispatchable Built", "Dispatchable Retired")
# Identity checks use a tolerance far above the observed float drift (≤ 3e-12)
# and far below the smallest published storage change.
TOLERANCE = 1e-9


def find_project_root() -> Path:
    """Find the repository containing the local ISP source cache."""
    starts = [Path.cwd().resolve()]
    if "__file__" in globals():
        starts.insert(0, Path(__file__).resolve().parent)
    for start in starts:
        for candidate in (start, *start.parents):
            if (candidate / "Project.toml").is_file() and (
                candidate / "data" / "ISP26" / "pisp-downloads"
            ).is_dir():
                return candidate
    raise FileNotFoundError(
        "Could not locate the repository and local ISP source cache"
    )


ROOT = find_project_root()
CACHE = ROOT / "data" / "ISP26" / "pisp-downloads"
HERE = ROOT / "scripts" / "python" / "scratch"
IASR_PATH = CACHE / "2026-isp-inputs-and-assumptions-workbook.xlsm"
CORE_PATHS = {
    sid: CACHE / "Core scenarios" / f"2026 ISP - {label} - Core.xlsx"
    for sid, label in SCENARIOS.items()
}
RESIDUAL_PATH = HERE / "residuals_matrix.csv"
for path in (IASR_PATH, RESIDUAL_PATH, *CORE_PATHS.values()):
    if not path.is_file():
        raise FileNotFoundError(path.name)

# The residual builder owns the named-side Core accounting rules. Load its
# definitions without running it, so named gross changes use the same rules as
# the residual matrix.
_spec = importlib.util.spec_from_file_location(
    "ess_residuals_builder", HERE / "build_isp2026_ess_residuals_matrix.py"
)
builder = importlib.util.module_from_spec(_spec)
sys.modules[_spec.name] = builder
_spec.loader.exec_module(builder)

print("IASR:", IASR_PATH.name)
print("Core:", [path.name for path in CORE_PATHS.values()])
print("Residual matrix:", RESIDUAL_PATH.name)

# %% [markdown]
# ## 1. Built and Retired decompose every published storage stock change
#
# The Built sheet note reads: "Capacity calculated on 1 July. Capacity built in 2024 includes all capacity built since 2021-22. For storage depth classifications, please refer to the 2024 Final ISP report." The 2026 FY axis has no 2024 column, so the note does not settle how the sheets accumulate. The identity below does. If Built and Retired are cumulative levels that account for every stock change, then for every CDP, subregion, and depth
#
# \[
# P^{Core}_t-B^{cum}_t-R^{cum}_t=\text{constant},
# \]
#
# with `B^cum` non-decreasing and `R^cum` non-positive and non-increasing. The check covers all 35 published CDPs in each scenario, not only the ODP.


# %%
def read_core_storage_sheets(path: Path) -> tuple[dict[str, dict], list[str]]:
    workbook = load_workbook(path, read_only=True, data_only=True)
    try:
        tables = {}
        fy_axis = None
        for sheet in SHEETS:
            rows = list(workbook[sheet].iter_rows(values_only=True))
            header = rows[2]
            if header[0] != "CDP" or header[1] != "Region":
                raise ValueError(f"Unexpected {sheet} header: {header[:4]}")
            fys = [value for value in header[4:] if isinstance(value, str)]
            if fy_axis is None:
                fy_axis = fys
            elif fys != fy_axis:
                raise ValueError(f"{sheet} FY axis differs from Storage Capacity")
            table = {}
            for row in rows[3:]:
                if row[3] not in DEPTH_LABEL:
                    continue
                key = (str(row[0]), str(row[2]), DEPTH_LABEL[row[3]])
                if key in table:
                    raise ValueError(f"Duplicate {sheet} key {key}")
                table[key] = np.array(
                    [float(value or 0.0) for value in row[4 : 4 + len(fys)]]
                )
            tables[sheet] = table
        return tables, fy_axis
    finally:
        workbook.close()


CORE = {}
FYS = None
for sid, path in CORE_PATHS.items():
    CORE[sid], fys = read_core_storage_sheets(path)
    FYS = FYS or fys
    assert fys == FYS

identity_rows = []
for sid, tables in CORE.items():
    capacity, built, retired = (tables[sheet] for sheet in SHEETS)
    assert set(capacity) == set(built) == set(retired), SCENARIOS[sid]
    for key in capacity:
        base = capacity[key] - built[key] - retired[key]
        identity_rows.append(
            {
                "scenario": SCENARIOS[sid],
                "cdp": key[0],
                "subregion": key[1],
                "depth": key[2],
                "base_mw": base[0],
                "base_drift_mw": float(np.ptp(base)),
                "min_annual_built_mw": float(np.diff(built[key]).min()),
                "max_annual_retired_change_mw": float(np.diff(retired[key]).max()),
                "max_cumulative_retired_mw": float(retired[key].max()),
            }
        )
identity = pd.DataFrame(identity_rows)

print("FY axis:", FYS[0], "to", FYS[-1], f"({len(FYS)} columns)")
print("CDPs per scenario:", identity.groupby("scenario").cdp.nunique().to_dict())
print("Keys per scenario:", identity.groupby("scenario").size().to_dict())
print("Largest base drift (MW):", identity.base_drift_mw.max())
print("Smallest annual Built change (MW):", identity.min_annual_built_mw.min())
print(
    "Largest annual Retired change (MW):", identity.max_annual_retired_change_mw.max()
)
print(
    "Largest cumulative Retired value (MW):", identity.max_cumulative_retired_mw.max()
)
assert identity.cdp.nunique() == 35
assert identity.base_drift_mw.max() < TOLERANCE
assert identity.min_annual_built_mw.min() >= 0.0
assert identity.max_annual_retired_change_mw.max() <= 0.0
assert identity.max_cumulative_retired_mw.max() <= 0.0

# %% [markdown]
# ## 2. Named-storage gross changes in the ODP
#
# The named side uses the residual builder's rules: FY-end Winter MW, the commissioning and Expected Closure Year gates, and the Eraring BB2 and Waratah FY2026-27 exceptions. Each named asset gets an annual MW series. Its positive annual changes are named gross build, and its negative annual changes are named gross retirement. A rating reduction on an asset that is still operating therefore counts as retirement.
#
# The named series sum must reproduce the `named_power` column of the residual matrix exactly.

# %%
named_assets = builder.apply_core_unit_emax_hours(
    builder.apply_scheme_energy_ownership(builder.build_named(IASR_PATH))
)


def named_mw_series(asset) -> np.ndarray:
    values = []
    for fy in FYS:
        start = builder.fy_start(fy)
        end = builder.fy_end(fy)
        active = not (
            (asset.commission is not None and asset.commission >= end)
            or (
                asset.retirement_year is not None
                and start >= date(asset.retirement_year, 7, 1)
            )
        )
        values.append(builder.named_mw_mwh_for_core_fy(asset, fy)[0] if active else 0.0)
    return np.array(values)


NAMED_SERIES = {asset.asset_key: named_mw_series(asset) for asset in named_assets}
NAMED_KEY = {asset.asset_key: (asset.subregion, asset.depth) for asset in named_assets}

residuals = pd.read_csv(RESIDUAL_PATH)
residual_series = {
    (int(sid), subregion, depth): group.set_index("financial_year").reindex(FYS)
    for (sid, subregion, depth), group in residuals.groupby(
        ["scenario", "subregion", "depth"]
    )
}

named_check = []
for (sid, subregion, depth), frame in residual_series.items():
    members = [key for key, loc in NAMED_KEY.items() if loc == (subregion, depth)]
    total = sum((NAMED_SERIES[key] for key in members), np.zeros(len(FYS)))
    named_check.append(float(np.abs(total - frame.named_power.to_numpy()).max()))
print("Named assets:", len(named_assets))
print(
    "Largest named-series mismatch against the residual matrix (MW):", max(named_check)
)
assert max(named_check) < TOLERANCE

# %% [markdown]
# ## 3. New Entrant gross build and retirement
#
# For each ODP subregion and depth, and each FY from FY2027-28, Core gross changes split into named and New Entrant parts:
#
# \[
# \Delta B^{Core}_t=b^{named}_t+b^{NE}_t,\qquad
# -\Delta R^{Core}_t=r^{named}_t+r^{NE}_t,\qquad
# b^{NE}_t-r^{NE}_t=\Delta P_t.
# \]
#
# The third equation is the stock identity for the residual. It holds by construction when section 1 holds, so the informative tests are `b^NE ≥ 0` and `r^NE ≥ 0`. FY2026-27 is the first column, so it has no annual change. Its Built and Retired values are cumulative levels, and `Capacity − Built − Retired` is a nonzero base in many keys.

# %%
flow_rows = []
for sid, scenario in SCENARIOS.items():
    built = CORE[sid]["Dispatchable Built"]
    retired = CORE[sid]["Dispatchable Retired"]
    for (cdp, subregion, depth), built_series in built.items():
        if cdp != CDP:
            continue
        members = [key for key, loc in NAMED_KEY.items() if loc == (subregion, depth)]
        named_delta = (
            np.diff(np.array([NAMED_SERIES[key] for key in members]), axis=1)
            if members
            else np.zeros((1, len(FYS) - 1))
        )
        named_build = np.clip(named_delta, 0.0, None).sum(axis=0)
        named_retire = np.clip(-named_delta, 0.0, None).sum(axis=0)
        core_build = np.diff(built_series)
        core_retire = -np.diff(retired[(cdp, subregion, depth)])
        power = residual_series[(sid, subregion, depth)].power_residual.to_numpy()
        for i, fy in enumerate(FYS[1:]):
            flow_rows.append(
                {
                    "scenario": scenario,
                    "subregion": subregion,
                    "depth": depth,
                    "financial_year": fy,
                    "core_build_mw": core_build[i],
                    "core_retire_mw": core_retire[i],
                    "named_build_mw": named_build[i],
                    "named_retire_mw": named_retire[i],
                    "ne_build_mw": core_build[i] - named_build[i],
                    "ne_retire_mw": core_retire[i] - named_retire[i],
                    "residual_change_mw": power[i + 1] - power[i],
                }
            )
flows = pd.DataFrame(flow_rows)
flows["identity_error_mw"] = (
    flows.ne_build_mw - flows.ne_retire_mw - flows.residual_change_mw
)
flows["witness_build_mw"] = flows.residual_change_mw.clip(lower=0.0)
flows["witness_retire_mw"] = (-flows.residual_change_mw).clip(lower=0.0)

print("ODP subregion-depth-FY flows:", len(flows))
print("Largest identity error (MW):", flows.identity_error_mw.abs().max())
print("Most negative New Entrant build (MW):", flows.ne_build_mw.min())
print("Most negative New Entrant retirement (MW):", flows.ne_retire_mw.min())
assert flows.identity_error_mw.abs().max() < TOLERANCE
assert flows.ne_build_mw.min() > -TOLERANCE
assert flows.ne_retire_mw.min() > -TOLERANCE

ne_retirements = flows[flows.ne_retire_mw > TOLERANCE]
print("New Entrant retirement FYs:", sorted(ne_retirements.financial_year.unique()))
display(
    ne_retirements[
        [
            "scenario",
            "subregion",
            "depth",
            "financial_year",
            "core_build_mw",
            "core_retire_mw",
            "named_retire_mw",
            "ne_build_mw",
            "ne_retire_mw",
            "residual_change_mw",
        ]
    ].reset_index(drop=True)
)

# %% [markdown]
# ### Gross turnover against the minimum-turnover witness
#
# The witness books only the net change. It understates gross turnover whenever the New Entrant pool builds and retires in the same FY. The table lists every such state.

# %%
turnover_gap = flows[
    (flows.ne_build_mw > TOLERANCE) & (flows.ne_retire_mw > TOLERANCE)
].copy()
turnover_gap["unbooked_turnover_mw"] = (
    turnover_gap.ne_retire_mw - turnover_gap.witness_retire_mw
)
print("States where the witness understates gross turnover:", len(turnover_gap))
print("By scenario:", turnover_gap.groupby("scenario").size().to_dict())
display(
    turnover_gap[
        [
            "scenario",
            "subregion",
            "depth",
            "financial_year",
            "ne_build_mw",
            "ne_retire_mw",
            "witness_build_mw",
            "witness_retire_mw",
            "unbooked_turnover_mw",
        ]
    ].reset_index(drop=True)
)

# %% [markdown]
# ## 4. Named rating reductions appear in Core Retired
#
# A named asset whose Winter MW falls while it remains in service contributes to Core Retired. The table lists every such ODP change.

# %%
derates = []
for key, series in NAMED_SERIES.items():
    subregion, depth = NAMED_KEY[key]
    for i, fy in enumerate(FYS[1:]):
        before, after = series[i], series[i + 1]
        if after < before - TOLERANCE and after > 0.0:
            derates.append(
                {
                    "asset_key": key,
                    "subregion": subregion,
                    "depth": depth,
                    "financial_year": fy,
                    "mw_before": before,
                    "mw_after": after,
                }
            )
derates = pd.DataFrame(derates)
print("Named in-service rating reductions:", len(derates))
display(derates)
derate_flows = flows.merge(
    derates.groupby(["subregion", "depth", "financial_year"], as_index=False).apply(
        lambda group: pd.Series(
            {"derate_mw": float((group.mw_before - group.mw_after).sum())}
        ),
        include_groups=False,
    ),
    on=["subregion", "depth", "financial_year"],
)
assert (derate_flows.core_retire_mw >= derate_flows.derate_mw - TOLERANCE).all()
print(
    "Every rating reduction fits inside Core Retired in all scenarios:",
    bool((derate_flows.core_retire_mw >= derate_flows.derate_mw - TOLERANCE).all()),
)

# %% [markdown]
# ## 5. New Entrant retirements against 20-year cohorts
#
# The released PLEXOS BESS candidates have a 20-year technical life. A New Entrant built in FY`t−20` would therefore retire in FY`t`. On the 24-column FY axis, the first such retirement year is FY2046-47, whose cohort is FY2026-27. The New Entrant residual is zero in FY2026-27 in every ODP key, so FY2046-47 has no cohort to retire.
#
# The first table lists New Entrant retirements that fall before FY2046-47 and so cannot be 20-year retirements. The second table compares, for FY2046-47 to FY2049-50, the New Entrant retirement with the net stock added 20 years earlier in each duration group. The groups use the exact shallow and medium splits `x2 = P`, `x4 = (8P−E)/4`, and `x8 = (E−4P)/4`. Depth-level Built and Retired cannot separate the 4 h and 8 h retirements, so the comparison is an observation and not a rule. The third table lists the rows where the retirement and the cohort total differ by more than 0.01 MW.


# %%
def duration_stock(sid: int, subregion: str, depth: str) -> dict[str, np.ndarray]:
    frame = residual_series[(sid, subregion, depth)]
    power = frame.power_residual.to_numpy()
    energy = frame.energy_residual.to_numpy()
    if depth == "shallow":
        return {"2h": power}
    if depth == "medium":
        return {"4h": (8.0 * power - energy) / 4.0, "8h": (energy - 4.0 * power) / 4.0}
    return {"deep": power}


LIFE = 20
FIRST_COHORT_RETIREMENT = FYS[LIFE]
assert FIRST_COHORT_RETIREMENT == "2046-47"
assert all(
    abs(frame.power_residual.iloc[0]) < TOLERANCE
    for (sid, subregion, depth), frame in residual_series.items()
)

early = ne_retirements[ne_retirements.financial_year < FIRST_COHORT_RETIREMENT]
print("New Entrant retirements before FY2046-47:", len(early))
print("Largest of them (MW):", float(early.ne_retire_mw.max()) if len(early) else 0.0)
display(
    early[
        ["scenario", "subregion", "depth", "financial_year", "ne_retire_mw"]
    ].reset_index(drop=True)
)

sid_by_label = {label: sid for sid, label in SCENARIOS.items()}
cohort_rows = []
for row in flows[flows.financial_year >= FIRST_COHORT_RETIREMENT].itertuples():
    t = FYS.index(row.financial_year)
    groups = duration_stock(sid_by_label[row.scenario], row.subregion, row.depth)
    added = {
        group: float(stock[t - LIFE] - (stock[t - LIFE - 1] if t > LIFE else 0.0))
        for group, stock in groups.items()
    }
    cohort_total = sum(max(value, 0.0) for value in added.values())
    if row.ne_retire_mw <= TOLERANCE and cohort_total <= TOLERANCE:
        continue
    record = {
        "scenario": row.scenario,
        "subregion": row.subregion,
        "depth": row.depth,
        "financial_year": row.financial_year,
        "cohort_fy": FYS[t - LIFE],
        "ne_retire_mw": row.ne_retire_mw,
        "cohort_total_mw": cohort_total,
    }
    record.update({f"cohort_{group}_mw": value for group, value in added.items()})
    cohort_rows.append(record)
cohorts = pd.DataFrame(cohort_rows)
cohorts["difference_mw"] = cohorts.ne_retire_mw - cohorts.cohort_total_mw
display(cohorts)
cohort_mismatch = cohorts[cohorts.difference_mw.abs() > 0.01]
print(
    "Rows with |retirement − cohort total| > 0.01 MW:",
    len(cohort_mismatch),
    "of",
    len(cohorts),
)
display(cohort_mismatch.reset_index(drop=True))

# %% [markdown]
# ## 6. Waratah Super Battery FY2029-30
#
# Waratah's Winter rating rises from 150 MW to 850.2 MW in FY2029-30. If Core books the increase as a build, SNW shallow Built rises by 700.2 MW that year, Retired does not change, and the New Entrant residual does not move.

# %%
waratah = flows[
    (flows.subregion == "SNW")
    & (flows.depth == "shallow")
    & (flows.financial_year == "2029-30")
][
    [
        "scenario",
        "core_build_mw",
        "core_retire_mw",
        "named_build_mw",
        "ne_build_mw",
        "residual_change_mw",
    ]
]
display(waratah.reset_index(drop=True))
assert len(waratah) == 3
assert np.allclose(waratah.core_build_mw, 700.2, atol=TOLERANCE, rtol=0.0)
assert np.allclose(waratah.core_retire_mw, 0.0, atol=TOLERANCE, rtol=0.0)
assert np.allclose(waratah.residual_change_mw, 0.0, atol=TOLERANCE, rtol=0.0)
waratah_delta = (
    NAMED_SERIES["WTAHB1"][FYS.index("2029-30")]
    - NAMED_SERIES["WTAHB1"][FYS.index("2028-29")]
)
print("WTAHB1 named MW change in FY2029-30:", waratah_delta)
assert abs(waratah_delta - 700.2) < TOLERANCE

# %% [markdown]
# ## Finding
#
# Core Built and Retired decompose every published storage stock change. In all 35 CDPs of all three scenarios, 1,575 keys per scenario, `Capacity − Built − Retired` is constant in time to within 2.84e−12 MW. Built never decreases, and Retired is never positive and never increases.
#
# In the ODP, the 161 named assets reproduce the residual matrix's named MW to within 4.55e−13 MW. After their gross changes are removed, the New Entrant gross build and gross retirement are non-negative in all 3,105 subregion-depth-FY flows. The most negative values are −2.27e−13 MW and −5.68e−14 MW, and `b − r = ΔP` holds to within 9.09e−13 MW. Given the residual builder's named-asset rules, Core therefore gives New Entrant gross build and retirement at depth resolution.
#
# New Entrant retirement occurs in 31 states. Seven are in Accelerated Transition before FY2046-47, each at most 3.03e−4 MW, so they cannot be 20-year retirements. The other 24 fall in FY2047-48 to FY2049-50. Of the 26 FY2046-47 to FY2049-50 rows with a retirement or a 20-year cohort, 23 match the cohort total to within 0.01 MW. The three exceptions are all CSA medium, where the derived New Entrant retirement is smaller than the cohort total:
#
# - In Slower Growth FY2049-50, the derived New Entrant retirement is zero against a 600 MW FY2029-30 cohort. Core Retired rises by 600 MW. Bundey Solar Farm BESS 1 and 2 (2 × 300 MW, 4 h, CSA medium, commissioned 1 July 2029, Expected Closure Year 2049) match that New Entrant cohort in size, duration, and vintage. The split of the 600 MW between named and New Entrant retirement comes from the named closure rule, not from Core.
# - In Step Change FY2048-49 and FY2049-50, the derived retirements (318.6 MW and 246.0 MW) equal the 8 h cohort built 20 years earlier, and are smaller than the cohort totals (471.0 MW and 600.0 MW).
#
# A fixed 20-year cohort rule therefore does not reproduce Core Retired in every state.
#
# The minimum-turnover witness understates gross turnover in 10 states, 3 in Step Change and 7 in Accelerated Transition. The largest gaps are Step Change CSA medium, with 215.9 MW of simultaneous build and retirement in FY2048-49 and 246.0 MW in FY2049-50.
#
# Core Retired also contains named in-service rating reductions. Seven such reductions occur, for example LaTrobe Valley BESS 100 → 98 MW in FY2027-28 and BALB1 29.9 → 19.9 MW in FY2028-29, and each fits inside Core Retired in every scenario.
#
# Waratah's FY2029-30 rating increase is a Core build. SNW shallow Built rises by 700.2 MW, Retired is unchanged, and the New Entrant residual does not move, in all three scenarios.
#
# Given the named-asset rules, New Entrant event data therefore has a source at depth resolution. Gross build is Core Built minus named gross build, and gross retirement is Core Retired minus named gross retirement. Neither the minimum-turnover witness nor a fixed 20-year cohort rule reproduces it in every state. Core does not publish MWh or 2 h / 4 h / 8 h gross flows, so duration-level build and retirement remain unidentified.
#
# These gross flows validate the installed-stock trajectory. They are not an ESS output, and the ESS capability schedules do not need them. Technical life supports degradation only and must not schedule retirement.
