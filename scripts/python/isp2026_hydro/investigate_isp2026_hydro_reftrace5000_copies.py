# ---
# jupyter:
#   jupytext:
#     formats: ipynb,py:percent
#     text_representation:
#       extension: .py
#       format_name: percent
#       format_version: '1.3'
#       jupytext_version: 1.19.6
#   kernelspec:
#     display_name: .venv
#     language: python
#     name: python3
# ---

# %% [markdown]
# # 2026 ISP RefYear5000 hydro traces — repeated hydrological years
#
# Table 1 of the 2026 ISP PLEXOS Model Instructions (page 6) repeats a 16-year sequence of
# reference years from FY2025-26. Each position in the sequence is a *slot*. A RefYear5000
# hydro trace that covers more than 16 financial years holds each slot more than once. A
# single-reference-year build (for example `reftrace = 2017`) reads one copy of its slot for
# each target year.
#
# This notebook checks:
#
# 1. whether the copies of one slot hold the same data,
# 2. whether slot 15 (FY2040-41) holds the same data as slot 10 (FY2035-36), as Table 1
#    footnote 3 says,
# 3. why the Tasmanian copies are one day apart, and
# 4. whether the Table 1 hydro years hold for the Tasmanian daily traces.
#
# **Alignment matters.** Two financial years can hold the same data but disagree on most days
# if one of them has a 29 February. Every comparison below is therefore made two ways:
#
# - *by calendar date*: 29 February dropped, then 1 July to 30 June day by day, and
# - *by day index*: day 1, day 2, and so on from 1 July, ignoring dates.
#
# A pair counts as the same data when either alignment matches. Comparing by calendar date
# alone makes a leap year and a non-leap year look different from March to June.
#
# Labels name the financial year by its ending year, as Table 1 does: `2011` is FY2010-11 and
# `2007D` is the 2006-07 dry year. `fy` is the starting year.

# %%
import itertools
import os
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from IPython.display import display


def _repo_root() -> Path:
    for path in (Path.cwd(), *Path.cwd().parents):
        if (path / "Project.toml").is_file() and (path / "scripts/python").is_dir():
            return path
    raise FileNotFoundError("Run from inside the ParseISP.jl checkout.")


ROOT = _repo_root()
SCENARIO = os.environ.get("PARSEISP_2026_SCENARIO", "Step Change")
HYDRO = (
    ROOT / f"data/ISP26/pisp-downloads/2026 ISP Model/2026 ISP {SCENARIO}/Traces/hydro"
)
TOLERANCE = 1e-3

# Table 1 hydro year of FY2025-26, FY2026-27, ... (ending-year labels).
SEQUENCE = ["2007D", *map(str, range(2011, 2024)), "2024", "2020"]


def slot(fy_start: int) -> int:
    return (fy_start - 2025) % 16


def hydro_year(fy_start: int) -> str:
    return SEQUENCE[slot(fy_start)]


def fy_label(fy_start: int) -> str:
    return f"FY{fy_start}-{(fy_start + 1) % 100:02d}"


def is_leap(ending_year: int) -> bool:
    return ending_year % 4 == 0 and (ending_year % 100 != 0 or ending_year % 400 == 0)


def calendar_days(fy_start: int) -> int:
    """Days in the target financial year starting 1 July `fy_start`."""
    return 366 if is_leap(fy_start + 1) else 365


def historical_days(fy_start: int) -> int:
    """Days in the historical hydrological year that Table 1 puts in `fy_start`."""
    label = hydro_year(fy_start)
    return 366 if is_leap(2007 if label == "2007D" else int(label)) else 365


# %%
def by_financial_year(frame: pd.DataFrame) -> dict[int, pd.DataFrame]:
    """Return each complete financial year's rows from 1 July, 29 February included."""
    frame = frame.copy()
    frame["fy"] = frame.Year.where(frame.Month >= 7, frame.Year - 1)
    return {
        int(fy): rows.drop(columns="fy").reset_index(drop=True)
        for fy, rows in frame.groupby("fy")
        if len(rows) == calendar_days(int(fy))
    }


def values(rows: pd.DataFrame) -> np.ndarray:
    return rows.drop(columns=["Year", "Month", "Day"]).to_numpy(float)


def without_leap_day(rows: pd.DataFrame) -> pd.DataFrame:
    return rows[~((rows.Month == 2) & (rows.Day == 29))]


def share_equal(x: np.ndarray, y: np.ndarray) -> float:
    """Share of rows whose every column agrees to within `TOLERANCE`."""
    n = min(len(x), len(y))
    return float(np.mean(np.all(np.abs(x[:n] - y[:n]) < TOLERANCE, axis=1)))


def max_energy_year(frame: pd.DataFrame) -> dict[int, np.ndarray]:
    """`MaxEnergyYear` rows are labelled by the year the financial year ends."""
    return {
        int(row.Year) - 1: frame[frame.Year == row.Year]
        .drop(columns="Year")
        .to_numpy(float)
        for row in frame.itertuples()
    }


def trace_group(name: str) -> str:
    if name == "MaxEnergyYear":
        return "MaxEnergyYear"
    return {
        "Daily": "Tasmania daily",
        "HalfHourly": "Mainland half-hourly",
        "Monthly": "Snowy monthly",
    }[name.split("NaturalInflow_")[0]]


frames = {}
traces = {}
for path in sorted(HYDRO.glob("*_RefYear5000_Flat.parquet")):
    name = path.name.removesuffix("_RefYear5000_Flat.parquet")
    frames[name] = pd.read_parquet(path)
    traces[name] = (
        max_energy_year(frames[name])
        if name == "MaxEnergyYear"
        else by_financial_year(frames[name])
    )

display(
    pd.DataFrame(
        [
            {
                "trace": name,
                "group": trace_group(name),
                "first": fy_label(min(y)),
                "last": fy_label(max(y)),
                "years": len(y),
            }
            for name, y in traces.items()
        ]
    )
)


# %% [markdown]
# ## Every pair of financial years in each trace
#
# For each pair: the share of days equal by calendar date and by day index, the volume ratio
# (second year over first, 29 February dropped), and the correlation of the two years by
# calendar date. `MaxEnergyYear` has one row per year, so both alignments are the same.


# %%
def compare(name: str, a: int, b: int) -> dict:
    rows_a, rows_b = traces[name][a], traces[name][b]
    if name == "MaxEnergyYear":
        by_date = by_index = share_equal(rows_a, rows_b)
        x, y = rows_a.ravel(), rows_b.ravel()
    else:
        x2 = values(without_leap_day(rows_a))
        y2 = values(without_leap_day(rows_b))
        by_date = share_equal(x2, y2)
        by_index = share_equal(values(rows_a), values(rows_b))
        x, y = x2.ravel(), y2.ravel()
    return {
        "trace": name,
        "group": trace_group(name),
        "fy_a": a,
        "fy_b": b,
        "slot_a": slot(a),
        "slot_b": slot(b),
        "hydro_year_a": hydro_year(a),
        "hydro_year_b": hydro_year(b),
        "same_slot": slot(a) == slot(b),
        "same_hydro_year": hydro_year(a) == hydro_year(b),
        "equal_by_date": by_date,
        "equal_by_index": by_index,
        "same_data": max(by_date, by_index) == 1.0,
        "volume_ratio": y.sum() / x.sum() if x.sum() else np.nan,
        "shape_corr": float(np.corrcoef(x, y)[0, 1]) if x.std() and y.std() else np.nan,
    }


pairs = pd.DataFrame(
    [
        compare(name, a, b)
        for name, years in traces.items()
        for a, b in itertools.combinations(sorted(years), 2)
    ]
)
same_slot = pairs[pairs.same_slot]

# %% [markdown]
# ## 1. Copies of one slot
#
# Copies of one slot are 16 or 32 years apart, so both are leap years or neither is. The
# Tasmanian copies match under neither alignment here; section 3 shows why.

# %%
summary = same_slot.groupby(["group", "trace"]).agg(
    pairs=("same_data", "size"),
    same_by_date=("equal_by_date", lambda s: int((s == 1).sum())),
    same_by_index=("equal_by_index", lambda s: int((s == 1).sum())),
    min_volume_ratio=("volume_ratio", "min"),
    max_volume_ratio=("volume_ratio", "max"),
)
display(summary)

# %% [markdown]
# ## 2. Slot 15 against slot 10 (Table 1 footnote 3)
#
# Footnote 3: "Hydrological data for the 2024-25 reference year was unavailable at the time of
# modelling, and substituted with data from the 2019-20 reference year as the next most similar
# in profile."
#
# So slot 15 (FY2024-25, FY2040-41, FY2056-57) should hold the slot 10 data (FY2019-20,
# FY2035-36, FY2051-52). The footnote says the data is substituted. It does not say the rows
# are identical. Slot 10 years are leap years and slot 15 years are not, so this is exactly
# the comparison where alignment matters. The table compares FY2035-36 with FY2040-41, which
# every trace covers.

# %%
substitute = pairs[(pairs.fy_a == 2035) & (pairs.fy_b == 2040)].set_index("trace")
snowy_names = [n for n in traces if trace_group(n) == "Snowy monthly"]


def february_rate_ratio(name: str) -> float:
    """Slot 15 over slot 10 February value, for traces with one value per month."""
    rate = [
        values(traces[name][fy][traces[name][fy].Month == 2])[0, 0]
        for fy in (2035, 2040)
    ]
    return rate[1] / rate[0]


def other_months_equal(name: str) -> bool:
    a = without_leap_day(traces[name][2035])
    b = without_leap_day(traces[name][2040])
    keep = (a.Month != 2).to_numpy()
    return share_equal(values(a)[keep], values(b)[keep]) == 1.0


substitute["february_rate_ratio"] = pd.Series(
    {n: february_rate_ratio(n) for n in snowy_names}
)
substitute["months_other_than_february_equal"] = pd.Series(
    {n: other_months_equal(n) for n in snowy_names}
)
display(
    substitute[
        [
            "group",
            "equal_by_date",
            "equal_by_index",
            "same_data",
            "february_rate_ratio",
            "months_other_than_february_equal",
        ]
    ]
)

# %% [markdown]
# Result, slot 15 against slot 10:
#
# | Traces | Slot 15 against slot 10 |
# |---|---|
# | Mainland half-hourly | Identical when matched by calendar date. Only 29 February is dropped. |
# | Tasmania daily | Identical when matched by day index from 1 July. After 29 February, every date moves by one day. |
# | `MaxEnergyYear` | Identical. |
# | Snowy monthly | Identical in 11 months. February's rate is 0.8% to 2.9% higher in the 28-day year. |
#
# So the released data agrees with footnote 3. Compared by calendar date only, the Tasmanian
# traces match on about two thirds of days. That looks like different data, but it is the March
# to June days moving by one day.
#
# The Snowy February difference is consistent with AEMO storing a monthly average rate and
# recomputing it without 29 February for a 28-day February. That cause is not verified.

# %%
fig, axes = plt.subplots(1, 2, figsize=(13, 5), sharey=True)
order = substitute.reset_index().sort_values(["group", "trace"])
labels = order.trace.str.replace(r"^\w+NaturalInflow_", "", regex=True)
for ax, column, title in (
    (axes[0], "equal_by_date", "Share of days equal, by calendar date"),
    (axes[1], "equal_by_index", "Share of days equal, by day index"),
):
    ax.barh(labels, order[column], color="tab:blue")
    ax.set_xlim(0, 1)
    ax.set_xlabel(title)
    ax.grid(axis="x", alpha=0.3)
axes[0].invert_yaxis()
fig.suptitle(f"{SCENARIO}: FY2040-41 (slot 15) against FY2035-36 (slot 10)")
fig.tight_layout()
plt.show()

# %%
gordon_a = traces["DailyNaturalInflow_Gordon"][2035]
gordon_b = traces["DailyNaturalInflow_Gordon"][2040]
fig, axes = plt.subplots(2, 1, figsize=(13, 6), sharex=True)
for ax, (title, series_a) in zip(
    axes,
    (
        ("By calendar date (29 Feb dropped)", values(without_leap_day(gordon_a))[:, 0]),
        ("By day index from 1 July", values(gordon_a)[:365, 0]),
    ),
    strict=True,
):
    ax.plot(series_a, lw=1, label="FY2035-36 (slot 10, leap year)")
    ax.plot(values(gordon_b)[:, 0], "--", lw=1, label="FY2040-41 (slot 15)")
    ax.axvline(243, color="gray", lw=0.8)
    ax.set_title(title, loc="left", fontsize=10)
    ax.set_ylabel("Inflow")
axes[0].legend(fontsize=8)
axes[1].set_xlabel("Day of financial year (grey line: 1 March)")
fig.suptitle("Gordon daily inflow: the same data under two alignments")
fig.tight_layout()
plt.show()

# %% [markdown]
# ## 3. Why Tasmanian copies are one day apart
#
# Hypothesis: AEMO builds the Tasmanian daily traces by concatenating the historical
# hydrological years in Table 1 order, each at its own historical length, and lays them on the
# calendar from 1 July 2026. The 16 historical years hold five leap years (2011-12, 2015-16,
# 2019-20, 2023-24, and 2019-20 again in slot 15), so one sequence is 5,845 days. Sixteen
# calendar years hold four leap days, 5,844 days. Each later copy then starts one day later.
#
# Test: for every pair of financial years with the same hydro year, predict the lag as the
# historical days minus the calendar days between them, then check that the two years are equal
# at that lag.


# %%
def predicted_lag(a: int, b: int) -> int:
    span = range(a, b)
    return sum(map(historical_days, span)) - sum(map(calendar_days, span))


def equal_at_lag(frame: pd.DataFrame, a: int, b: int, lag: int) -> float:
    dates = pd.to_datetime(frame[["Year", "Month", "Day"]])
    start_a = int(np.flatnonzero(dates == pd.Timestamp(a, 7, 1))[0])
    start_b = int(np.flatnonzero(dates == pd.Timestamp(b, 7, 1))[0]) + lag
    n = min(calendar_days(a), calendar_days(b)) - abs(lag)
    x = values(frame.iloc[start_a : start_a + n])
    y = values(frame.iloc[start_b : start_b + n])
    return share_equal(x, y)


tas_names = [n for n in traces if trace_group(n) == "Tasmania daily"]
tas_lags = pd.DataFrame(
    [
        {
            "station": name.removeprefix("DailyNaturalInflow_"),
            "fy_a": a,
            "fy_b": b,
            "years_apart": b - a,
            "predicted_lag": (lag := predicted_lag(a, b)),
            "equal_at_predicted_lag": equal_at_lag(frames[name], a, b, lag),
        }
        for name in tas_names
        for a, b in itertools.combinations(sorted(traces[name]), 2)
        if hydro_year(a) == hydro_year(b)
    ]
)
display(
    tas_lags.groupby(["years_apart", "predicted_lag"]).agg(
        pairs=("station", "size"),
        min_equal_at_predicted_lag=("equal_at_predicted_lag", "min"),
    )
)

# %% [markdown]
# The prediction holds for every pair. Copies 16 years apart are equal one day later. Slot 10
# and slot 15, 5 years apart, are equal at lag zero, because the historical and calendar days
# between FY2035-36 and FY2040-41 are both 1,827. The one-day lag is a leap-day effect.
#
# The mainland half-hourly traces are laid on the calendar by date instead, so their copies
# match by calendar date.

# %% [markdown]
# ## 4. Does Table 1 hold for the Tasmanian traces?
#
# If it does, copies of the same hydro year should have nearly equal volume and similar shape,
# and copies of different hydro years should not. Correlation is measured by calendar date, so
# the one-day lag above lowers it for same-year pairs; it still separates the two groups.

# %%
tas = pairs[pairs.group == "Tasmania daily"].assign(
    station=lambda d: d.trace.str.removeprefix("DailyNaturalInflow_"),
    volume_gap=lambda d: np.abs(np.log(d.volume_ratio)),
)
display(
    tas.groupby(["station", "same_hydro_year"])
    .agg(
        median_shape_corr=("shape_corr", "median"),
        median_volume_gap=("volume_gap", "median"),
    )
    .unstack()
)

# %%
fig, axes = plt.subplots(1, 2, figsize=(13, 5), sharey=True)
stations = sorted(tas.station.unique())
for ax, column, label in (
    (axes[0], "shape_corr", "Correlation between the two years"),
    (axes[1], "volume_gap", "|log volume ratio|"),
):
    for offset, (flag, colour, name) in enumerate(
        (
            (False, "lightgray", "different hydro year"),
            (True, "tab:red", "same hydro year"),
        )
    ):
        subset = tas[tas.same_hydro_year == flag]
        ax.scatter(
            subset[column],
            subset.station.map(stations.index) + (offset - 0.5) * 0.3,
            s=10,
            color=colour,
            label=name,
        )
    ax.set_xlabel(label)
    ax.grid(axis="x", alpha=0.3)
axes[0].set_yticks(range(len(stations)), stations)
axes[0].legend(loc="lower left")
fig.suptitle("Tasmania daily inflow: pairs of financial years")
fig.tight_layout()
plt.show()

# %% [markdown]
# ## Validation checks
#
# These assertions state the findings above, so a rerun on new AEMO data fails loudly if they
# stop holding.

# %%
mainland = same_slot[same_slot.group.isin(["Mainland half-hourly", "MaxEnergyYear"])]
assert mainland.same_data.all(), "a mainland or MaxEnergyYear copy differs"
assert same_slot[same_slot.group == "Snowy monthly"].same_data.all(), (
    "a Snowy copy of one slot differs"
)
assert (tas_lags.equal_at_predicted_lag == 1).all(), (
    "a Tasmanian copy is not equal at its leap-day predicted lag"
)

mainland_sub = substitute[substitute.group == "Mainland half-hourly"]
assert (mainland_sub.equal_by_date == 1).all(), "mainland slot 15 differs from slot 10"
tas_sub = substitute[substitute.group == "Tasmania daily"]
assert (tas_sub.equal_by_index == 1).all(), "Tasmanian slot 15 differs from slot 10"
assert substitute.loc["MaxEnergyYear", "same_data"], "MaxEnergyYear slot 15 differs"
snowy_sub = substitute[substitute.group == "Snowy monthly"]
assert snowy_sub.months_other_than_february_equal.all(), (
    "a Snowy month other than February differs between slot 15 and slot 10"
)
assert snowy_sub.february_rate_ratio.between(1.0, 1.03).all(), (
    "Snowy February slot 15 rate is not 0% to 3% above slot 10"
)
print("All checks pass.")
