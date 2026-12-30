```@meta
EditURL = "../../../../literate/isp2026/validation/timeslice_reference_years.jl"
```

# 2026 ISP: Timeslice calendars in the built schedules

Changing `reftrace` changes both the weather traces and the calendar of Hot Day, Typical Summer, and Winter used for seasonal ratings.
`5000` uses AEMO's rolling calendar, while `2017` [repeats one regional calendar template](../../../editions/seasonal-ratings-and-timeslices.md#Repeat-one-Timeslice-reference-year) in each financial year.
The generator and line examples use Step Change. The file comparison covers all scenarios in the two 2035 folders.

- `ODP/ref5000/schedule-2035`
- `ODP/ref2017/schedule-2035`

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")

YEAR = 2035
SCENARIO = ParseISP.isp2026_scenario_id("Step Change")
ROLLING = "ref5000"
FIXED = "ref2017"
REFERENCES = (FIXED, ROLLING)
DAYS = collect(Date(YEAR, 1, 1):Day(1):Date(YEAR, 12, 31))

isdir(dataset_root) || error(
    "2026 ISP dataset root does not exist: $(dataset_root). Build one with " *
    "build_datasets(ISP26()).",
)

schedule_path(reference, file) =
    joinpath(dataset_root, "ODP", reference, "schedule-$(YEAR)", file)

function schedule_steps(reference, table, key, id)
    rows = ParseISP.read_table(schedule_path(reference, table))
    rows = rows[(rows.scenario .== SCENARIO) .& (rows[!, key] .== id), [:date, :value]]
    return sort!(rows, :date)
end

step_at(steps, date) = steps.value[findlast(<=(DateTime(date)), steps.date)]
daily_values(steps) = [step_at(steps, day) for day in DAYS]

function by_reference(steps, dates)
    table = DataFrame(date = Date.(dates))
    for reference in REFERENCES
        table[!, reference] = [step_at(steps[reference], date) for date in dates]
    end
    return table
end
format_days(days) = join(Dates.format.(days, "d u"), ", ")
````

```@raw html
</details>
```

## Queensland's Hot Days in each calendar

AEMO's `timeslice_RefYear5000.csv` gives the dates of each region's states throughout the rolling sequence.
With `reftrace = [2017]`, each day in 2035 takes the state of the same month and day in FY2032–33, the period that Table 1 of the PLEXOS Model Instructions assigns to FY2016–17 weather.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
released =
    ParseISP.normalize_timeslice_trace(ParseISP.read_timeslice_trace(download_root, 2026))
queensland = ParseISP.timeslice_region_transitions(released)["QLD"]
state_on(day) = ParseISP.step_value_at(queensland, DateTime(day), :winter)

TEMPLATE_START = 2032
template_day(day) = day - Year(ParseISP.financial_year_start_year(day) - TEMPLATE_START)

hot_days = Dict(
    ROLLING => filter(day -> state_on(day) == :peak, DAYS),
    FIXED => filter(day -> state_on(template_day(day)) == :peak, DAYS),
)
(frame -> rename(frame, Pair.(names(frame), ["Reference year", "Queensland Hot Days"])))(
    DataFrame(
        reftrace = collect(REFERENCES),
        hot_days = [format_days(hot_days[reference]) for reference in REFERENCES],
    ),
)
````

```@raw html
</details>
```

| Reference year | Queensland Hot Days |
|:--|:--|
| ref2017 | 1 Jan, 12 Jan, 14 Jan, 18 Jan, 11 Feb, 12 Feb, 5 Nov, 13 Nov, 21 Dec |
| ref5000 | 11 Mar, 12 Mar, 24 Mar, 8 Nov, 16 Nov, 5 Dec, 6 Dec, 7 Dec, 16 Dec |


## Townsville Power Station's Summer Peak rating

Townsville Power Station (`YABULU`) is a gas-fired generator in North Queensland, so its seasonal `pmax` follows Queensland's state.
Hot Day selects its Summer Peak rating, the lowest of its three seasonal ratings.
The table gives each schedule's `pmax` at the dates where either schedule starts or changes.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
generator = ParseISP.read_table(dataset_root, "Generator")
townsville = only(filter(:alias => ==("YABULU"), generator)).id_gen
pmax_steps = Dict(
    reference => schedule_steps(reference, "Generator_pmax_sched", :id_gen, townsville)
    for reference in REFERENCES
)
summer_peak = minimum(pmax_steps[FIXED].value)
change_dates = sort!(union((pmax_steps[reference].date for reference in REFERENCES)...))
MW_LABELS = ["Date", ("$(reference) (MW)" for reference in REFERENCES)...]
(frame -> rename(frame, Pair.(names(frame), MW_LABELS)))(
    by_reference(pmax_steps, change_dates),
)
````

```@raw html
</details>
```

| Date | ref2017 (MW) | ref5000 (MW) |
|:--|--:|--:|
| 2035-01-01 | 150.0 | 155.0 |
| 2035-01-02 | 155.0 | 155.0 |
| 2035-01-12 | 150.0 | 155.0 |
| 2035-01-13 | 155.0 | 155.0 |
| 2035-01-14 | 150.0 | 155.0 |
| 2035-01-15 | 155.0 | 155.0 |
| 2035-01-18 | 150.0 | 155.0 |
| 2035-01-19 | 155.0 | 155.0 |
| 2035-02-11 | 150.0 | 155.0 |
| 2035-02-13 | 155.0 | 155.0 |
| 2035-03-11 | 155.0 | 150.0 |
| 2035-03-13 | 155.0 | 155.0 |
| 2035-03-24 | 155.0 | 150.0 |
| 2035-03-25 | 155.0 | 155.0 |
| 2035-04-01 | 165.0 | 165.0 |
| 2035-11-01 | 155.0 | 155.0 |
| 2035-11-05 | 150.0 | 155.0 |
| 2035-11-06 | 155.0 | 155.0 |
| 2035-11-08 | 155.0 | 150.0 |
| 2035-11-09 | 155.0 | 155.0 |
| 2035-11-13 | 150.0 | 155.0 |
| 2035-11-14 | 155.0 | 155.0 |
| 2035-11-16 | 155.0 | 150.0 |
| 2035-11-17 | 155.0 | 155.0 |
| 2035-12-05 | 155.0 | 150.0 |
| 2035-12-08 | 155.0 | 155.0 |
| 2035-12-16 | 155.0 | 150.0 |
| 2035-12-17 | 155.0 | 155.0 |
| 2035-12-21 | 150.0 | 155.0 |
| 2035-12-22 | 155.0 | 155.0 |


In the two 2035 schedules, the Summer Peak rating applies exactly on the Hot Days of the corresponding calendar.


## Terranora into Queensland

The forward direction of `NNSW-SQ (Terranora)` goes from northern New South Wales into southern Queensland, so the limit follows Queensland's calendar.
The IASR network sheet gives a 0 MW forward limit on Hot Days.
The table gives both forward limits on the first date when each calendar selects Hot Day and the other calendar selects a different state.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
line = ParseISP.read_table(dataset_root, "Line")
terranora = only(filter(:alias => ==("NNSW-SQ (Terranora)"), line)).id_lin
limit_steps = Dict(
    reference => schedule_steps(reference, "Line_fwcap_sched", :id_lin, terranora) for
    reference in REFERENCES
)
example_days = [
    first(setdiff(hot_days[FIXED], hot_days[ROLLING])),
    first(setdiff(hot_days[ROLLING], hot_days[FIXED])),
]
terranora_examples = by_reference(limit_steps, example_days)
rename(terranora_examples, MW_LABELS)
````

```@raw html
</details>
```

| Date | ref2017 (MW) | ref5000 (MW) |
|:--|--:|--:|
| 2035-01-01 | 0.0 | 50.0 |
| 2035-03-11 | 50.0 | 0.0 |


## Schedule files in both reference years

Demand, EVVPP load and charging limits, and hydro inflow follow the weather traces.
Storage `pmax`, line limits, and line counts follow the Timeslice calendar.
Generator `pmax` follows the weather traces and the calendar.
A line count drops to 0 only when both directional limits are 0 MW.
In 2035 the two folders have identical line and circuit counts, even though the transfer limits differ.
In this build, the schedules independent of the weather traces and the calendar are identical in the two folders.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function follows(file)
    startswith(file, "Generator_pmax") && return "weather and Timeslice"
    occursin(r"^(ESS_pmax|Line_)", file) && return "Timeslice"
    weather = r"^(Demand_load|Demand_icl|EVVPP_load|EVVPP_lmax|Generator_inflow|ESS_inflow)"
    occursin(weather, file) && return "weather"
    return "neither"
end
files = sort!(readdir(schedule_path(ROLLING, "")))
schedules = DataFrame(
    table = first.(splitext.(files)),
    follows = follows.(files),
    identical = [
        read(schedule_path(ROLLING, f)) == read(schedule_path(FIXED, f)) for f in files
    ],
)
rename(schedules, ["Schedule", "Follows", "Identical"])
````

```@raw html
</details>
```

| Schedule | Follows | Identical |
|:--|:--|:--|
| DER_pred_sched | neither | true |
| DataCentre_energy_sched | neither | true |
| Demand_furnace_sched | neither | true |
| Demand_icl_poe10_sched | weather | false |
| Demand_icl_poe50_sched | weather | false |
| Demand_load_modelling_poe10_sched | weather | false |
| Demand_load_modelling_poe50_sched | weather | false |
| Demand_load_modelling_poe90_sched | weather | false |
| Demand_load_poe10_sched | weather | false |
| Demand_load_poe50_sched | weather | false |
| ESS_capacity_sched | neither | true |
| ESS_emax_sched | neither | true |
| ESS_inflow_sched | weather | false |
| ESS_lmax_sched | neither | true |
| ESS_n_sched | neither | true |
| ESS_pmax_sched | Timeslice | false |
| EVVPP_energy_sched | neither | true |
| EVVPP_lmax_sched | weather | false |
| EVVPP_load_poe10_sched | weather | false |
| EVVPP_load_poe50_sched | weather | false |
| Electrolyser_energy_sched | neither | true |
| Electrolyser_lmax_sched | neither | true |
| Electrolyser_load_sched | neither | true |
| GasOfftake_limit_sched | neither | true |
| Generator_capacity_sched | neither | true |
| Generator_inflow_sched | weather | false |
| Generator_n_sched | neither | true |
| Generator_pmax_sched | weather and Timeslice | false |
| Line_fwcap_sched | Timeslice | false |
| Line_n_cir_sched | Timeslice | true |
| Line_n_tl_sched | Timeslice | true |
| Line_rvcap_sched | Timeslice | false |
