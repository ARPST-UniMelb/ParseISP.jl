```@meta
EditURL = "../../../../literate/isp2024/analysis/demand_stress_low_solar.jl"
```

# 2024 ISP: Demand stress and low-solar coincidence

Daily Victorian demand from `schedule-2030` and Bannerton solar availability from reference trace `4006` identify days when high demand coincides with low solar output.

## Definitions and data

| Item | Definition |
|---|---|
| ISP edition | 2024 ISP |
| Demand | ParseISP POE10 demand for Victorian area `3`, averaged across the three Core scenarios |
| Solar | `4006` trace for `Bannerton_SAT` |
| Time aggregation | Half-hourly inputs reduced to daily mean demand and daily mean solar capacity factor |
| Coincidence screen | Demand above P90 and solar capacity factor below P10 within the matched sample |
| Demand-stress group | Demand at or above P95 |
| Normal group | Demand below P90; P90-P95 days are excluded from both groups |
| Date alignment | Inner match on exact calendar date |

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using Markdown
using Printf
using Statistics
using ParseISP
using Plots

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")
dataset_root = joinpath(working_directory, "data", "ISP24", "pisp-datasets")

TRACES = joinpath(download_root, "Traces")
reftrace_tag = "ref4006"
schedule_tag = "schedule-2030"
SCHEDULE_DIR = joinpath(dataset_root, "ODP", reftrace_tag, schedule_tag)
DEMAND_LOAD_TABLE = "Demand_load_poe10_sched"

HH_COLS_SOL = [lpad(i, 2, '0') for i = 1:48]

function daily_cf(df::DataFrame, half_hour_cols)
    return [mean(Float64(row[col]) for col in half_hour_cols) for row in eachrow(df)]
end

function load_solar_4006(locations)
    schedule_start, schedule_end = ParseISP._isp_schedule_bounds(Val(2024))
    table = ParseISP._read_isp2024_availability_traces(
        TRACES,
        :solar;
        reference_year = 4006,
        target_years = year(schedule_start):year(schedule_end),
    )
    traces = Dict{String,DataFrame}()
    for loc in intersect(locations, table.site_id)
        df = select(table[table.site_id .== loc, :], ParseISP._TRACE_PARQUET_COLUMNS)
        df.datetime = Date.(df.Year, df.Month, df.Day)
        traces[loc] = df
    end
    return traces
end

"""
    solar_cf_by_date(df)

Maps each exact calendar date in a composite RefYear4006 trace to its half-hourly-mean solar capacity factor for that date.
"""
function solar_cf_by_date(df::DataFrame)
    cfs = daily_cf(df, HH_COLS_SOL)
    return Dict(zip(df.datetime, cfs))
end
````

```@raw html
</details>
```

## Demand input inventory

The `demand_VIC_Step Change` trace folder has one POE10 `OPSO_MODELLING` file for each reference year.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
dem_dir = joinpath(TRACES, "demand_VIC_Step Change")
dem_files = sort(
    filter(
        name -> endswith(name, "_POE10_OPSO_MODELLING.csv"),
        ParseISP._trace_source_files(dem_dir),
    ),
)

demand_trace_inventory = DataFrame(file = dem_files)
demand_trace_inventory
````

```@raw html
</details>
```

| file |
|:--|
| VIC_RefYear_2011_STEP_CHANGE_POE10_OPSO_MODELLING.csv |
| VIC_RefYear_2012_STEP_CHANGE_POE10_OPSO_MODELLING.csv |
| VIC_RefYear_2013_STEP_CHANGE_POE10_OPSO_MODELLING.csv |
| VIC_RefYear_2014_STEP_CHANGE_POE10_OPSO_MODELLING.csv |
| VIC_RefYear_2015_STEP_CHANGE_POE10_OPSO_MODELLING.csv |
| VIC_RefYear_2016_STEP_CHANGE_POE10_OPSO_MODELLING.csv |
| VIC_RefYear_2017_STEP_CHANGE_POE10_OPSO_MODELLING.csv |
| VIC_RefYear_2018_STEP_CHANGE_POE10_OPSO_MODELLING.csv |
| VIC_RefYear_2019_STEP_CHANGE_POE10_OPSO_MODELLING.csv |
| VIC_RefYear_2020_STEP_CHANGE_POE10_OPSO_MODELLING.csv |
| VIC_RefYear_2021_STEP_CHANGE_POE10_OPSO_MODELLING.csv |
| VIC_RefYear_2022_STEP_CHANGE_POE10_OPSO_MODELLING.csv |
| VIC_RefYear_2023_STEP_CHANGE_POE10_OPSO_MODELLING.csv |


## Regional demand construction

Demand nodes join to NEM areas through their buses. Daily area demand sums each area's nodes and averages each day over its half-hours and the three scenarios.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
dem_load = ParseISP.read_table(SCHEDULE_DIR, DEMAND_LOAD_TABLE)
dem_df = ParseISP.read_table(dataset_root, "Demand")
bus_df = ParseISP.read_table(dataset_root, "Bus")

area_map = Dict(row.id_bus => row.id_area for row in eachrow(bus_df))
bus_of_dem = Dict(row.id_dem => row.id_bus for row in eachrow(dem_df))

dem_load.area = [area_map[bus_of_dem[d]] for d in dem_load.id_dem]
dem_load.date_only = Date.(dem_load.date)

area_load = combine(groupby(dem_load, [:scenario, :date, :area]), :value => sum => :value)
area_load.date_only = Date.(area_load.date)
dem_daily = combine(groupby(area_load, [:date_only, :area]), :value => mean => :demand_mw)
rename!(dem_daily, :date_only => :date)

area_demand_summary = combine(
    groupby(dem_daily, :area),
    :demand_mw => mean => :mean_demand_mw,
    :demand_mw => minimum => :min_demand_mw,
    :demand_mw => maximum => :max_demand_mw,
    nrow => :n_days,
)
sort!(area_demand_summary, :area)
area_demand_summary
````

```@raw html
</details>
```

| area | mean_demand_mw | min_demand_mw | max_demand_mw | n_days |
|--:|--:|--:|--:|--:|
| 1 | 7464.48 | 6507.1 | 10031.8 | 365 |
| 2 | 9401.41 | 7860.93 | 13795.3 | 365 |
| 3 | 6486.5 | 4943.57 | 10002.6 | 365 |
| 4 | 1290.81 | 1083.71 | 1586.97 | 365 |
| 5 | 2111.92 | 1671.18 | 3340.92 | 365 |


## Representative Victorian solar input

`Bannerton_SAT` is the Victorian solar site of this page, and `Darlington_Point_SAT` is listed for comparison.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
locations = ["Bannerton_SAT", "Darlington_Point_SAT"]
sol_4006 = load_solar_4006(locations)
````

```@raw html
</details>
```

## Victorian daily demand series

The daily series averages half-hourly demand across the three scenarios for Victoria, area `3`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
vic_dem = dem_load[dem_load.area .== 3, :]
vic_daily = combine(groupby(vic_dem, :date_only), :value => mean => :demand)
sort!(vic_daily, :date_only)
````

```@raw html
</details>
```

## Daily alignment and matched coverage

Only dates in both the Victorian demand schedule and the Bannerton trace are kept, and the summary gives the coverage and range of the matched sample.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
merged = DataFrame(date = Date[], demand = Float64[], solar_cf = Float64[])
if haskey(sol_4006, "Bannerton_SAT")
    cf_of_date = solar_cf_by_date(sol_4006["Bannerton_SAT"])
    for row in eachrow(vic_daily)
        haskey(cf_of_date, row.date_only) || continue
        push!(
            merged,
            (
                date = row.date_only,
                demand = row.demand,
                solar_cf = cf_of_date[row.date_only],
            ),
        )
    end
end

merged_summary = DataFrame(
    matched_days = nrow(merged),
    date_min = isempty(merged.date) ? missing : minimum(merged.date),
    date_max = isempty(merged.date) ? missing : maximum(merged.date),
    demand_mean_mw = isempty(merged.demand) ? missing : mean(merged.demand),
    demand_min_mw = isempty(merged.demand) ? missing : minimum(merged.demand),
    demand_max_mw = isempty(merged.demand) ? missing : maximum(merged.demand),
    solar_cf_mean = isempty(merged.solar_cf) ? missing : mean(merged.solar_cf),
    solar_cf_min = isempty(merged.solar_cf) ? missing : minimum(merged.solar_cf),
    solar_cf_max = isempty(merged.solar_cf) ? missing : maximum(merged.solar_cf),
)
DataFrame(
    Metric = [
        "Matched days",
        "First date",
        "Last date",
        "Mean demand (MW)",
        "Minimum demand (MW)",
        "Maximum demand (MW)",
        "Mean solar capacity factor",
        "Minimum solar capacity factor",
        "Maximum solar capacity factor",
    ],
    Value = Any[
        merged_summary.matched_days[1],
        merged_summary.date_min[1],
        merged_summary.date_max[1],
        merged_summary.demand_mean_mw[1],
        merged_summary.demand_min_mw[1],
        merged_summary.demand_max_mw[1],
        merged_summary.solar_cf_mean[1],
        merged_summary.solar_cf_min[1],
        merged_summary.solar_cf_max[1],
    ],
)
````

```@raw html
</details>
```

| Metric | Value |
|:--|:--|
| Matched days | 365 |
| First date | 2030-01-01 |
| Last date | 2030-12-31 |
| Mean demand (MW) | 6486.5 |
| Minimum demand (MW) | 4943.57 |
| Maximum demand (MW) | 10002.6 |
| Mean solar capacity factor | 0.26346 |
| Minimum solar capacity factor | 0.0095789 |
| Maximum solar capacity factor | 0.499403 |


## Coincidence results

The screen flags matched days above the 90th demand percentile and below the 10th solar percentile.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
if haskey(sol_4006, "Bannerton_SAT")
    threshold_demand = quantile(merged.demand, 0.9)
    threshold_solar = quantile(merged.solar_cf, 0.1)
    bad_days = merged[
        (merged.demand .> threshold_demand) .& (merged.solar_cf .< threshold_solar),
        :,
    ]
    @printf("\nHigh-demand + Low-solar days: %d\n", nrow(bad_days))
    @printf(
        "  Threshold: demand > %.0f MW, solar CF < %.3f\n",
        threshold_demand,
        threshold_solar
    )

    high_demand_low_solar_summary = DataFrame(
        demand_quantile = 0.9,
        solar_quantile = 0.1,
        threshold_demand_mw = threshold_demand,
        threshold_solar_cf = threshold_solar,
        bad_day_count = nrow(bad_days),
        total_day_count = nrow(merged),
    )
    DataFrame(
        Metric = [
            "Demand quantile",
            "Solar quantile",
            "Demand threshold (MW)",
            "Solar threshold (capacity factor)",
            "Coincident days",
            "Days checked",
        ],
        Value = Any[
            high_demand_low_solar_summary.demand_quantile[1],
            high_demand_low_solar_summary.solar_quantile[1],
            high_demand_low_solar_summary.threshold_demand_mw[1],
            high_demand_low_solar_summary.threshold_solar_cf[1],
            high_demand_low_solar_summary.bad_day_count[1],
            high_demand_low_solar_summary.total_day_count[1],
        ],
    )
end
````

```@raw html
</details>
```

| Metric | Value |
|:--|--:|
| Demand quantile | 0.9 |
| Solar quantile | 0.1 |
| Demand threshold (MW) | 7313.93 |
| Solar threshold (capacity factor) | 0.0912422 |
| Coincident days | 3 |
| Days checked | 365 |


## Demand-stress and normal-day groups

Demand-stress days are at or above the 95th demand percentile, normal days are below the 90th, and days in between belong to neither group.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
demand_p90 = quantile(vic_daily.demand, 0.9)
demand_p95 = quantile(vic_daily.demand, 0.95)

demand_stress_days = vic_daily[vic_daily.demand .>= demand_p95, :date_only]
normal_days = Set(vic_daily[vic_daily.demand .< demand_p90, :date_only])
demand_stress_days_set = Set(demand_stress_days)

@printf("\nDemand thresholds: P90=%.0f MW, P95=%.0f MW\n", demand_p90, demand_p95)
println("Demand-stress days (>P95): ", length(demand_stress_days))
println("Normal days (<P90): ", length(normal_days))
````

```@raw html
</details>
```

````

Demand thresholds: P90=7314 MW, P95=7443 MW
Demand-stress days (>P95): 19
Normal days (<P90): 328

````

## Intraday demand shape on stress and normal days

Half-hourly demand on stress days and on normal days, each averaged by hour of day.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
demand_stress_df = vic_dem[in.(vic_dem.date_only, Ref(demand_stress_days_set)), :]
normal_df = vic_dem[in.(vic_dem.date_only, Ref(normal_days)), :]
demand_stress_df = transform(demand_stress_df, :date => ByRow(hour) => :hour)
normal_df = transform(normal_df, :date => ByRow(hour) => :hour)

demand_stress_hourly = Dict(
    row.hour => row.value_mean for row in
    eachrow(combine(groupby(demand_stress_df, :hour), :value => mean => :value_mean))
)
normal_hourly = Dict(
    row.hour => row.value_mean for
    row in eachrow(combine(groupby(normal_df, :hour), :value => mean => :value_mean))
)

stress_normal_hourly_profile = DataFrame(
    hour = 0:23,
    demand_stress_mean_demand_mw = [get(demand_stress_hourly, h, missing) for h = 0:23],
    normal_mean_demand_mw = [get(normal_hourly, h, missing) for h = 0:23],
)
stress_normal_hourly_profile
````

```@raw html
</details>
```

| hour | demand_stress_mean_demand_mw | normal_mean_demand_mw |
|--:|--:|--:|
| 0 | 6621.06 | 5633.84 |
| 1 | 6510.36 | 5442.19 |
| 2 | 6143.05 | 5094.39 |
| 3 | 5909.05 | 4909.51 |
| 4 | 5907.5 | 4931.7 |
| 5 | 6282.61 | 5264.24 |
| 6 | 7259.85 | 5930.72 |
| 7 | 8231.84 | 6415.63 |
| 8 | 8876.57 | 6825.24 |
| 9 | 9197.01 | 7053.38 |
| 10 | 9308.45 | 7163.66 |
| 11 | 9368.55 | 7197.25 |
| 12 | 9397.89 | 7167.64 |
| 13 | 9412.28 | 7107.42 |
| 14 | 9264.0 | 6976.0 |
| 15 | 9160.84 | 6897.39 |
| 16 | 9241.6 | 6885.78 |
| 17 | 9407.82 | 6923.68 |
| 18 | 9288.72 | 6916.95 |
| 19 | 8905.59 | 6798.69 |
| 20 | 8550.83 | 6597.54 |
| 21 | 8006.59 | 6217.22 |
| 22 | 7394.43 | 5886.7 |
| 23 | 7132.91 | 5994.54 |


## Demand duration evidence

Daily Victorian demand sorted from highest to lowest gives the demand duration curve, shown in the overview, and the table gives selected quantiles.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
sorted_demand = sort(vic_daily.demand; rev = true)
demand_duration_curve =
    DataFrame(day_rank = 1:length(sorted_demand), demand_mw = sorted_demand)

duration_curve_quantile_marks = DataFrame(
    quantile_label = ["max", "p95", "p90", "p75", "median", "p25", "min"],
    demand_mw = [
        maximum(vic_daily.demand),
        demand_p95,
        demand_p90,
        quantile(vic_daily.demand, 0.75),
        quantile(vic_daily.demand, 0.5),
        quantile(vic_daily.demand, 0.25),
        minimum(vic_daily.demand),
    ],
)
duration_curve_quantile_marks
````

```@raw html
</details>
```

| quantile_label | demand_mw |
|:--|--:|
| max | 10002.6 |
| p95 | 7443.21 |
| p90 | 7313.93 |
| p75 | 6939.36 |
| median | 6391.19 |
| p25 | 6100.47 |
| min | 4943.57 |


## Normalised demand and solar comparison

Demand and Bannerton solar capacity factor are each divided by their maximum and ranked by ascending demand, so both shapes share a 0-to-1 scale in the overview.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
if nrow(merged) > 0
    merged_sorted = sort(merged, :demand)
    normalized_vre_demand_summary = DataFrame(
        day_rank = 1:nrow(merged_sorted),
        demand_norm = merged_sorted.demand ./ maximum(merged_sorted.demand),
        solar_norm = merged_sorted.solar_cf ./ maximum(merged_sorted.solar_cf),
    )

    normalized_demand_solar_correlation = DataFrame(
        day_count = nrow(normalized_vre_demand_summary),
        demand_solar_correlation = cor(
            normalized_vre_demand_summary.demand_norm,
            normalized_vre_demand_summary.solar_norm,
        ),
    )
    normalized_demand_solar_correlation
end
````

```@raw html
</details>
```

| day_count | demand_solar_correlation |
|--:|--:|
| 365 | -0.254149 |


## Key demand statistics

Day count, demand-stress share, peak-demand day, and mean demand.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
total_days = nrow(vic_daily)
peak_row = vic_daily[argmax(vic_daily.demand), :]
println("\n=== DEMAND-STRESS ANALYSIS ===")
println("Total days: ", total_days)
@printf(
    "Demand-stress days (>P95): %d (%.1f%%)\n",
    length(demand_stress_days),
    100 * length(demand_stress_days) / total_days
)
@printf("Peak demand: %.0f MW on %s\n", peak_row.demand, peak_row.date_only)
@printf("Mean demand: %.0f MW\n", mean(vic_daily.demand))
````

```@raw html
</details>
```

````

=== DEMAND-STRESS ANALYSIS ===
Total days: 365
Demand-stress days (>P95): 19 (5.2%)
Peak demand: 10003 MW on 2030-01-09
Mean demand: 6486 MW

````

## Solar availability on the highest-demand days

The Bannerton solar capacity factor on the ten highest-demand days.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
if haskey(sol_4006, "Bannerton_SAT")
    cf_of_date = solar_cf_by_date(sol_4006["Bannerton_SAT"])
    top10_days = demand_stress_days[1:min(10, length(demand_stress_days))]
    stress_day_cfs = Float64[]
    for hd in top10_days
        haskey(cf_of_date, hd) || continue
        push!(stress_day_cfs, cf_of_date[hd])
    end
    mean_cf = mean(stress_day_cfs)
    @printf("\nSolar CF on top 10 demand-stress days: mean=%.4f\n", mean_cf)
    println("  Individual CFs: ", [@sprintf("%.4f", c) for c in stress_day_cfs])

    stress_day_solar_cf_detail = DataFrame(
        rank = 1:length(stress_day_cfs),
        date = top10_days[1:length(stress_day_cfs)],
        solar_cf = stress_day_cfs,
        mean_solar_cf_top10 = fill(mean_cf, length(stress_day_cfs)),
    )
    stress_day_solar_cf_detail
end
````

```@raw html
</details>
```

| rank | date | solar_cf | mean_solar_cf_top10 |
|--:|:--|--:|--:|
| 1 | 2030-01-02 | 0.483717 | 0.294279 |
| 2 | 2030-01-09 | 0.483717 | 0.294279 |
| 3 | 2030-01-24 | 0.47003 | 0.294279 |
| 4 | 2030-02-13 | 0.42786 | 0.294279 |
| 5 | 2030-05-15 | 0.217938 | 0.294279 |
| 6 | 2030-06-03 | 0.211081 | 0.294279 |
| 7 | 2030-06-04 | 0.148711 | 0.294279 |
| 8 | 2030-06-05 | 0.186725 | 0.294279 |
| 9 | 2030-06-06 | 0.140501 | 0.294279 |
| 10 | 2030-06-14 | 0.172506 | 0.294279 |


## Threshold and event-count summary

The thresholds, counts, and demand statistics above in one row.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
demand_stress_event_summary = DataFrame(
    total_days = total_days,
    demand_p90_mw = demand_p90,
    demand_p95_mw = demand_p95,
    demand_stress_day_count = length(demand_stress_days),
    normal_day_count = length(normal_days),
    demand_stress_event_pct = 100 * length(demand_stress_days) / total_days,
    peak_demand_mw = peak_row.demand,
    peak_date = peak_row.date_only,
    mean_demand_mw = mean(vic_daily.demand),
)
DataFrame(
    Metric = [
        "Total days",
        "Demand P90 (MW)",
        "Demand P95 (MW)",
        "Demand-stress days",
        "Normal days",
        "Demand-stress share (%)",
        "Peak demand (MW)",
        "Peak date",
        "Mean demand (MW)",
    ],
    Value = Any[
        demand_stress_event_summary.total_days[1],
        demand_stress_event_summary.demand_p90_mw[1],
        demand_stress_event_summary.demand_p95_mw[1],
        demand_stress_event_summary.demand_stress_day_count[1],
        demand_stress_event_summary.normal_day_count[1],
        demand_stress_event_summary.demand_stress_event_pct[1],
        demand_stress_event_summary.peak_demand_mw[1],
        demand_stress_event_summary.peak_date[1],
        demand_stress_event_summary.mean_demand_mw[1],
    ],
)
````

```@raw html
</details>
```

| Metric | Value |
|:--|:--|
| Total days | 365 |
| Demand P90 (MW) | 7313.93 |
| Demand P95 (MW) | 7443.21 |
| Demand-stress days | 19 |
| Normal days | 328 |
| Demand-stress share (%) | 5.20548 |
| Peak demand (MW) | 10002.6 |
| Peak date | 2030-01-09 |
| Mean demand (MW) | 6486.5 |


## Time-series evidence

Bannerton solar capacity factor (top) and Victorian daily mean demand (bottom), each with a 7-day rolling average.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
p1 = plot(
    layout = (2, 1),
    size = (1400, 900),
    left_margin = 6Plots.mm,
    right_margin = 3Plots.mm,
    top_margin = 5Plots.mm,
    bottom_margin = 4Plots.mm,
)

if haskey(sol_4006, "Bannerton_SAT")
    sol_vic = sol_4006["Bannerton_SAT"]
    sol_vic_daily = daily_cf(sol_vic, HH_COLS_SOL)
    sol_vic_dates = sol_vic.datetime
    sol_rolling =
        [i < 7 ? NaN : mean(sol_vic_daily[max(1, i-6):i]) for i = 1:length(sol_vic_daily)]

    plot!(
        p1[1],
        sol_vic_dates,
        sol_vic_daily,
        color = :orange,
        linewidth = 0.5,
        alpha = 0.7,
        label = "Solar CF (Bannerton)",
    )
    plot!(
        p1[1],
        sol_vic_dates,
        sol_rolling,
        color = :darkred,
        linewidth = 2,
        label = "7-day avg",
    )
    plot!(
        p1[1],
        title = "4006 Solar CF — Bannerton VIC (Full Period)",
        ylabel = "Daily Mean CF",
        ylim = (0, 0.4),
        legend = :topright,
        grid = true,
        gridalpha = 0.3,
    )
end

vic_dem_dates = vic_daily.date_only
vic_dem_values = vic_daily.demand
vic_rolling =
    [i < 7 ? NaN : mean(vic_dem_values[max(1, i-6):i]) for i = 1:length(vic_dem_values)]

plot!(
    p1[2],
    vic_dem_dates,
    vic_dem_values,
    color = :grey,
    linewidth = 0.5,
    alpha = 0.7,
    label = "VIC Demand",
)
plot!(p1[2], vic_dem_dates, vic_rolling, color = :black, linewidth = 2, label = "7-day avg")
plot!(
    p1[2],
    title = "2030 VIC Daily Mean Demand (MW)",
    xlabel = "Date",
    ylabel = "Demand (MW)",
    legend = :topright,
    grid = true,
    gridalpha = 0.3,
)
p1
````

```@raw html
</details>
```

![](demand-stress-low-solar-fig-1.png)

## Coincidence scatter

Each point is one day's demand against its Bannerton solar capacity factor, with the coincidence days in red.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
p2 = plot(
    size = (800, 600),
    title = "VIC Demand vs Solar CF (2030, Bannerton)",
    xlabel = "Daily Mean Solar CF",
    ylabel = "Daily Mean Demand (MW)",
    legend = :bottomright,
    grid = true,
    gridalpha = 0.3,
)

if nrow(merged) > 0
    scatter!(
        p2,
        merged.solar_cf,
        merged.demand,
        markersize = 2,
        alpha = 0.3,
        color = :purple,
        label = "",
    )

    threshold_demand = quantile(merged.demand, 0.9)
    threshold_solar = quantile(merged.solar_cf, 0.1)
    bad_days = merged[
        (merged.demand .> threshold_demand) .& (merged.solar_cf .< threshold_solar),
        :,
    ]

    scatter!(
        p2,
        bad_days.solar_cf,
        bad_days.demand,
        markersize = 4,
        color = :red,
        label = "High demand (>$(round(Int, threshold_demand)) MW) + Low solar (<$(round(threshold_solar, digits=3)) CF)",
    )
end
p2
````

```@raw html
</details>
```

![](demand-stress-low-solar-fig-2.png)

## Demand-stress overview

The four panels show the hourly stress and normal profiles, the demand duration curve with P90 and P95 lines, demand by month and hour, and the normalised demand and solar comparison.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
month_labels =
    ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
p3 = plot(
    layout = (2, 2),
    size = (1200, 1000),
    left_margin = 6Plots.mm,
    right_margin = 3Plots.mm,
    top_margin = 5Plots.mm,
    bottom_margin = 5Plots.mm,
)

hours = 0:23
demand_stress_vals = [get(demand_stress_hourly, h, NaN) for h in hours]
normal_vals = [get(normal_hourly, h, NaN) for h in hours]

plot!(
    p3[1],
    hours,
    demand_stress_vals,
    color = :red,
    linewidth = 2,
    marker = :o,
    markersize = 3,
    label = "Demand-stress days (>$(round(Int, demand_p95)) MW, n=$(length(demand_stress_days)))",
)
plot!(
    p3[1],
    hours,
    normal_vals,
    color = :blue,
    linewidth = 2,
    marker = :s,
    markersize = 3,
    label = "Normal days (<$(round(Int, demand_p90)) MW, n=$(length(normal_days)))",
)
plot!(
    p3[1],
    title = "VIC Demand: Stress Days vs Normal Days",
    xlabel = "Hour",
    ylabel = "Demand (MW)",
    legend = :topright,
    grid = true,
    gridalpha = 0.3,
)

sorted_demand = sort(vic_daily.demand; rev = true)
plot!(p3[2], sorted_demand, color = :grey, linewidth = 1.5, label = "", legend = false)
hline!(
    p3[2],
    [demand_p90],
    color = :blue,
    linestyle = :dash,
    label = "P90=$(round(Int, demand_p90))",
)
hline!(
    p3[2],
    [demand_p95],
    color = :red,
    linestyle = :dash,
    label = "P95=$(round(Int, demand_p95))",
)
plot!(
    p3[2],
    title = "VIC Demand Duration Curve (2030)",
    xlabel = "Day Rank",
    ylabel = "Demand (MW)",
    legend = :topright,
    grid = true,
    gridalpha = 0.3,
)

dem_load_heat = deepcopy(vic_dem)
dem_load_heat = transform(dem_load_heat, :date => ByRow(x -> month(x)) => :month_int)
dem_load_heat = transform(dem_load_heat, :date => ByRow(x -> hour(x)) => :hour)
heatmap_data = zeros(12, 24)
counts = zeros(12, 24)
for row in eachrow(dem_load_heat)
    m = row.month_int
    h = row.hour + 1
    if 1 <= m <= 12 && 1 <= h <= 24
        heatmap_data[m, h] += row.value
        counts[m, h] += 1
    end
end
heatmap_data = heatmap_data ./ max.(counts, 1)

heatmap!(
    p3[3],
    0:23,
    1:12,
    heatmap_data,
    c = :YlOrRd,
    title = "VIC Demand Profile: Month vs Hour",
    xlabel = "Hour",
    ylabel = "Month",
    yticks = (1:12, month_labels),
    legend = false,
)

if nrow(merged) > 0
    merged_sorted = sort(merged, :demand)
    day_ranks = 1:nrow(merged_sorted)
    demand_norm = merged_sorted.demand ./ maximum(merged_sorted.demand)
    solar_norm = merged_sorted.solar_cf ./ maximum(merged_sorted.solar_cf)

    bar!(
        p3[4],
        day_ranks,
        demand_norm,
        alpha = 0.5,
        color = :grey,
        label = "VIC Demand (norm)",
        legend = :topright,
    )
    plot!(
        p3[4],
        day_ranks,
        solar_norm,
        color = :orange,
        linewidth = 1,
        label = "Solar CF (norm)",
    )
    plot!(
        p3[4],
        title = "Normalized Demand & Solar CF (sorted by demand)",
        xlabel = "Day Rank",
        grid = true,
        gridalpha = 0.3,
    )
end
p3
````

```@raw html
</details>
```

![](demand-stress-low-solar-fig-3.png)

## Findings

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
correlation = only(normalized_demand_solar_correlation.demand_solar_correlation)
stress_share = 100 * length(demand_stress_days) / total_days
Markdown.parse(
    """
    - Victorian daily mean demand and Bannerton daily mean solar capacity factor match on $(nrow(merged)) dates.
    - Their Pearson correlation is `$(@sprintf("%.6f", correlation))`, so higher-demand days tend to have lower solar output at this site, without showing a cause or a system-wide shortfall.
    - $(length(demand_stress_days)) days, about $(@sprintf("%.1f", stress_share))% of the sample, are demand-stress days at or above P95.
    - Peak daily mean demand is `$(round(peak_row.demand; digits = 1)) MW` on `$(peak_row.date_only)`, and mean daily demand is `$(round(mean(vic_daily.demand); digits = 1)) MW`.
    """,
)
````

```@raw html
</details>
```

  * Victorian daily mean demand and Bannerton daily mean solar capacity factor match on 365 dates.
  * Their Pearson correlation is `-0.254149`, so higher-demand days tend to have lower solar output at this site, without showing a cause or a system-wide shortfall.
  * 19 days, about 5.2% of the sample, are demand-stress days at or above P95.
  * Peak daily mean demand is `10002.6 MW` on `2030-01-09`, and mean daily demand is `6486.5 MW`.


The demand schedule is the POE10 demand used for capacity outlooks ([ISP Methodology, p. 39](../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=39)).
The coincidence screen and the P95 stress-day group answer different questions, so they keep separate thresholds.
A heatwave study adds meteorological criteria, and an adequacy study tests several renewable locations, trace years, and operational constraints in a system model.

## Limitations

- Demand stress comes from the demand distribution only, not a heatwave classification.
- One solar site does not show portfolio-level spatial diversity.
- Daily means can hide the timing of the demand peak against solar output within the day.
- The page models no dispatch, storage, transmission limits, imports, or adequacy outcome.
