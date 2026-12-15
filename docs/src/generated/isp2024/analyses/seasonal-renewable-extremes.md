```@meta
EditURL = "../../../../literate/isp2024/analysis/seasonal_renewable_extremes.jl"
```

# 2024 ISP: Seasonal renewable extremes

Mean capacity factors do not show how long low output lasts, when it happens, or its shape within the day.
This page screens the 2024 ISP historical solar and wind traces for summer low-output events below a threshold.

## Data coverage

| Item | Definition |
|---|---|
| Solar location | `Bannerton_SAT` in Victoria |
| Wind location | `DUNDWF1` in Victoria |
| Historical labels | 2011-2023 |
| Summer window | December, January, and February rows within each trace |
| Solar event threshold | Daily mean capacity factor below `0.10` for at least three consecutive calendar days |
| Wind event threshold | Daily mean capacity factor below `0.15` for at least three consecutive calendar days |
| Smoothing | Trailing 3-day mean for descriptive plots only |

The hot and cool year lists are grouping labels, and the event definitions are trace screens, not an adequacy criterion.
Each historical label names a weather pattern reused across the planning horizon, not one observed season.
One `RefYear<label>.csv` spans about three decades of financial years (2021-2055 for the 2011 label), so a per-label summer statistic describes a reused shape rather than distinct weather each year. [2024 ISP: Reference trace 4006](@ref) gives the financial-year mapping.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using Statistics
using ParseISP
using Plots

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")

TRACES = joinpath(download_root, "Traces")

HH_COLS_SOL = [lpad(i, 2, '0') for i = 1:48]
HH_COLS_WIND = [lpad(i, 2, '0') for i = 1:48]
````

```@raw html
</details>
```

Predefined hot and cool (La Nina) Australian historical-summer groups.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
HOT_SUMMERS = [2019, 2013, 2017, 2015, 2023]
COOL_SUMMERS = [2011, 2016, 2020, 2022]

SOLAR_LOC = "Bannerton_SAT"
WIND_LOC = "DUNDWF1"

row_mean(df::DataFrame, cols) = [mean(row[col] for col in cols) for row in eachrow(df)]

function rolling_mean(values, window)
    result = Vector{Union{Missing,Float64}}(missing, length(values))
    for index = window:length(values)
        result[index] = mean(values[(index-window+1):index])
    end
    return result
end

trace_cache = Dict{Tuple{String,Int,String},Union{Nothing,DataFrame}}()

function load_trace(tech, yr, loc)
    return get!(trace_cache, (tech, yr, loc)) do
        file = joinpath(TRACES, "$(tech)_$(yr)", "$(loc)_RefYear$(yr).csv")
        ParseISP._source_trace_present(file) || return nothing
        df = ParseISP._read_source_trace(file)
        df.datetime = Date.(df.Year, df.Month, df.Day)
        return df
    end
end
````

```@raw html
</details>
```

An event needs `s_pos:e_pos` to span at least 3 consecutive below-threshold calendar days, counted by date rather than array position, so it cannot cross the non-summer gap.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function push_low_output_event!(rows, s_pos, e_pos, dates, daily, tech, yr)
    duration = (dates[e_pos] - dates[s_pos]).value + 1
    duration >= 3 || return nothing
    vals = view(daily, s_pos:e_pos)
    push!(
        rows,
        NamedTuple{(:year, :start, :end, :duration, :min_cf, :mean_cf, :tech)}((
            yr,
            Dates.format(dates[s_pos], "yyyy-mm-dd"),
            Dates.format(dates[e_pos], "yyyy-mm-dd"),
            duration,
            minimum(vals),
            mean(vals),
            tech,
        ),),
    )
    return nothing
end
````

```@raw html
</details>
```

Multi-day low-output events are found within one technology/location/year's December-February rows.
A reference-year file places January-February near the start and December near the end, about 9 months apart, so a run only extends across dates exactly one day apart, and no event crosses the excluded March-November gap.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function low_output_events_for(tech, loc, hh_cols, threshold, yr)
    df = load_trace(tech, yr, loc)
    df === nothing && return NamedTuple[]
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    any(summer_mask) || return NamedTuple[]

    summer = df[summer_mask, :]
    dates = summer.datetime
    daily = row_mean(summer, hh_cols)
    below = daily .< threshold
    n = length(below)

    rows = NamedTuple[]
    run_start = below[1] ? 1 : nothing
    for i = 2:n
        contiguous = (dates[i] - dates[i-1]) == Day(1)
        if run_start !== nothing && (!below[i] || !contiguous)
            push_low_output_event!(rows, run_start, i - 1, dates, daily, tech, yr)
            run_start = nothing
        end
        if below[i] && run_start === nothing
            run_start = i
        end
    end
    run_start !== nothing &&
        push_low_output_event!(rows, run_start, n, dates, daily, tech, yr)
    return rows
end
````

```@raw html
</details>
```

## Seasonal patterns

The mean daily capacity factor of each hot or cool summer, with its spread and range.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rows = NamedTuple[]
for (season_type, year_list) in
    (("Hot Summers", HOT_SUMMERS), ("Cool Summers", COOL_SUMMERS))
    for yr in year_list
        df = load_trace("solar", yr, SOLAR_LOC)
        df === nothing && continue
        summer_mask = in.(df.Month, Ref((12, 1, 2)))
        any(summer_mask) || continue
        vals = row_mean(df[summer_mask, :], HH_COLS_SOL)
        push!(
            rows,
            (
                season_type = season_type,
                year = yr,
                n_days = length(vals),
                mean_daily_cf = mean(vals),
                std_daily_cf = std(vals),
                min_daily_cf = minimum(vals),
                max_daily_cf = maximum(vals),
            ),
        )
    end
end

hot_cool_summer_solar_summary = DataFrame(rows)
hot_cool_summer_solar_summary
````

```@raw html
</details>
```

| season_type | year | n_days | mean_daily_cf | std_daily_cf | min_daily_cf | max_daily_cf |
|:--|--:|--:|--:|--:|--:|--:|
| Hot Summers | 2019 | 3068 | 0.404872 | 0.089915 | 0.0890162 | 0.497658 |
| Hot Summers | 2013 | 3068 | 0.404471 | 0.114939 | 0.0175779 | 0.500016 |
| Hot Summers | 2017 | 3068 | 0.382376 | 0.116568 | 0.0515059 | 0.496493 |
| Hot Summers | 2015 | 3068 | 0.394685 | 0.118126 | 0.0329821 | 0.500514 |
| Hot Summers | 2023 | 3068 | 0.426174 | 0.0863665 | 0.0907033 | 0.498261 |
| Cool Summers | 2011 | 3068 | 0.361699 | 0.138521 | 0.0145063 | 0.499403 |
| Cool Summers | 2016 | 3068 | 0.393496 | 0.0995262 | 0.110095 | 0.494742 |
| Cool Summers | 2020 | 3068 | 0.403192 | 0.0968427 | 0.0773021 | 0.492177 |
| Cool Summers | 2022 | 3068 | 0.410353 | 0.0854116 | 0.158083 | 0.498602 |


## Persistent low-output periods

An event is at least 3 consecutive summer days below the technology threshold.
The summary gives event counts and durations by technology and year.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rows = NamedTuple[]
for (tech, loc, hh_cols, threshold) in
    (("solar", SOLAR_LOC, HH_COLS_SOL, 0.1), ("wind", WIND_LOC, HH_COLS_WIND, 0.15))
    for yr = 2011:2023
        append!(rows, low_output_events_for(tech, loc, hh_cols, threshold, yr))
    end
end

low_output_events = DataFrame(rows)

low_output_event_summary = if isempty(low_output_events)
    DataFrame()
else
    sort(
        combine(
            groupby(low_output_events, [:tech, :year]),
            nrow => :n_events,
            :duration => minimum => :min_duration,
            :duration => (x -> round(mean(x), digits = 1)) => :mean_duration,
            :duration => maximum => :max_duration,
        ),
        [:tech, :year],
    )
end
low_output_event_summary
````

```@raw html
</details>
```

| tech | year | n_events | min_duration | mean_duration | max_duration |
|:--|--:|--:|--:|--:|--:|
| solar | 2011 | 37 | 3 | 3.0 | 3 |
| solar | 2012 | 1 | 3 | 3.0 | 3 |
| wind | 2011 | 83 | 3 | 4.1 | 6 |
| wind | 2013 | 79 | 3 | 3.0 | 3 |
| wind | 2014 | 34 | 4 | 4.0 | 4 |
| wind | 2016 | 123 | 3 | 3.9 | 4 |
| wind | 2017 | 94 | 3 | 3.2 | 5 |
| wind | 2018 | 92 | 3 | 3.2 | 5 |
| wind | 2019 | 190 | 3 | 3.5 | 5 |
| wind | 2020 | 14 | 4 | 4.0 | 4 |
| wind | 2023 | 89 | 3 | 3.4 | 5 |


## Extreme summer days

For each historical year, the first table gives the summer day with the lowest daily mean solar capacity factor.
The profile table gives the half-hourly shape of the lowest of these days, which shows whether the low output lasts all day or only a short interval.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
worst_rows = NamedTuple[]
for yr = 2011:2023
    df = load_trace("solar", yr, SOLAR_LOC)
    df === nothing && continue
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    any(summer_mask) || continue
    summer = df[summer_mask, :]
    daily = row_mean(summer, HH_COLS_SOL)
    worst_pos = argmin(daily)  # first occurrence on ties
    push!(
        worst_rows,
        (
            year = yr,
            date = Dates.format(summer.datetime[worst_pos], "yyyy-mm-dd"),
            cf = daily[worst_pos],
            is_hot_summer = yr in HOT_SUMMERS ? 1 : 0,
        ),
    )
end

worst_solar_day_summary = DataFrame(worst_rows)
worst_solar_day_summary
````

```@raw html
</details>
```

| year | date | cf | is_hot_summer |
|--:|:--|--:|--:|
| 2011 | 2022-01-09 | 0.0145063 | 0 |
| 2012 | 2048-02-29 | 0.0311683 | 0 |
| 2013 | 2021-12-17 | 0.0175779 | 1 |
| 2014 | 2022-02-11 | 0.0167056 | 0 |
| 2015 | 2022-01-07 | 0.0329821 | 1 |
| 2016 | 2022-01-13 | 0.110095 | 0 |
| 2017 | 2022-02-07 | 0.0515059 | 1 |
| 2018 | 2021-12-04 | 0.0689566 | 0 |
| 2019 | 2021-12-16 | 0.0890162 | 1 |
| 2020 | 2022-01-02 | 0.0773021 | 0 |
| 2021 | 2021-12-20 | 0.0689535 | 0 |
| 2022 | 2021-12-15 | 0.158083 | 0 |
| 2023 | 2022-01-30 | 0.0907033 | 1 |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rows = NamedTuple[]
if !isempty(worst_rows)
    best_idx = argmin([r.cf for r in worst_rows])
    worst = worst_rows[best_idx]
    yr = worst.year
    worst_date = Date(worst.date, "yyyy-mm-dd")
    df = load_trace("solar", yr, SOLAR_LOC)
    if df !== nothing
        mask = df.datetime .== worst_date
        if any(mask)
            row_idx = findfirst(mask)
            half_hours = collect(0.5:0.5:24.0)
            for (hh, col) in zip(half_hours, HH_COLS_SOL)
                push!(
                    rows,
                    (year = yr, date = worst.date, half_hour = hh, cf = df[row_idx, col]),
                )
            end
        end
    end
end

worst_solar_day_profile = DataFrame(rows)
worst_solar_day_profile
````

```@raw html
</details>
```

| year | date | half_hour | cf |
|--:|:--|--:|--:|
| 2011 | 2022-01-09 | 0.5 | 0.0 |
| 2011 | 2022-01-09 | 1.0 | 0.0 |
| 2011 | 2022-01-09 | 1.5 | 0.0 |
| 2011 | 2022-01-09 | 2.0 | 0.0 |
| 2011 | 2022-01-09 | 2.5 | 0.0 |
| 2011 | 2022-01-09 | 3.0 | 0.0 |
| 2011 | 2022-01-09 | 3.5 | 0.0 |
| 2011 | 2022-01-09 | 4.0 | 0.0 |
| 2011 | 2022-01-09 | 4.5 | 0.0 |
| 2011 | 2022-01-09 | 5.0 | 0.0 |
| 2011 | 2022-01-09 | 5.5 | 0.0 |
| 2011 | 2022-01-09 | 6.0 | 0.00428803 |
| 2011 | 2022-01-09 | 6.5 | 0.0101904 |
| 2011 | 2022-01-09 | 7.0 | 0.0126238 |
| 2011 | 2022-01-09 | 7.5 | 0.0105536 |
| 2011 | 2022-01-09 | 8.0 | 0.00773084 |
| 2011 | 2022-01-09 | 8.5 | 0.00935496 |
| 2011 | 2022-01-09 | 9.0 | 0.0122468 |
| 2011 | 2022-01-09 | 9.5 | 0.0178283 |
| 2011 | 2022-01-09 | 10.0 | 0.0239241 |
| 2011 | 2022-01-09 | 10.5 | 0.0251329 |
| 2011 | 2022-01-09 | 11.0 | 0.0243254 |
| 2011 | 2022-01-09 | 11.5 | 0.0252249 |
| 2011 | 2022-01-09 | 12.0 | 0.0268889 |
| 2011 | 2022-01-09 | 12.5 | 0.0282818 |
| 2011 | 2022-01-09 | 13.0 | 0.0293787 |
| 2011 | 2022-01-09 | 13.5 | 0.0358903 |
| 2011 | 2022-01-09 | 14.0 | 0.0440908 |
| 2011 | 2022-01-09 | 14.5 | 0.0455812 |
| 2011 | 2022-01-09 | 15.0 | 0.0456214 |
| 2011 | 2022-01-09 | 15.5 | 0.0453891 |
| 2011 | 2022-01-09 | 16.0 | 0.0440116 |
| 2011 | 2022-01-09 | 16.5 | 0.0318094 |
| 2011 | 2022-01-09 | 17.0 | 0.0203476 |
| 2011 | 2022-01-09 | 17.5 | 0.0295542 |
| 2011 | 2022-01-09 | 18.0 | 0.043779 |
| 2011 | 2022-01-09 | 18.5 | 0.0297961 |
| 2011 | 2022-01-09 | 19.0 | 0.0102454 |
| 2011 | 2022-01-09 | 19.5 | 0.00221341 |
| 2011 | 2022-01-09 | 20.0 | 0.0 |
| 2011 | 2022-01-09 | 20.5 | 0.0 |
| 2011 | 2022-01-09 | 21.0 | 0.0 |
| 2011 | 2022-01-09 | 21.5 | 0.0 |
| 2011 | 2022-01-09 | 22.0 | 0.0 |
| 2011 | 2022-01-09 | 22.5 | 0.0 |
| 2011 | 2022-01-09 | 23.0 | 0.0 |
| 2011 | 2022-01-09 | 23.5 | 0.0 |
| 2011 | 2022-01-09 | 24.0 | 0.0 |


The midday maximum is the highest capacity factor between 12:00 and 18:00.
The day with the lowest midday maximum in each summer is a day on which solar never reached a normal midday peak.
Ties resolve to the first occurrence.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
MIDDAY_COLS = string.(24:35)  # hours 12-18

function worst_midday_summer_day(yr)
    df = load_trace("solar", yr, SOLAR_LOC)
    df === nothing && return nothing
    summer = df[in.(df.Month, Ref((12, 1, 2))), :]
    nrow(summer) == 0 && return nothing
    midday_max = [maximum(row[col] for col in MIDDAY_COLS) for row in eachrow(summer)]
    worst_pos = argmin(midday_max)  # first occurrence on ties
    return (
        year = yr,
        date = Dates.format(summer.datetime[worst_pos], "yyyy-mm-dd"),
        midday_max_cf = midday_max[worst_pos],
    )
end

worst_midday_summer_days =
    DataFrame(filter(!isnothing, worst_midday_summer_day.(2011:2023)))
worst_midday_summer_days
````

```@raw html
</details>
```

| year | date | midday_max_cf |
|--:|:--|--:|
| 2011 | 2022-01-09 | 0.0456214 |
| 2012 | 2022-01-30 | 0.135249 |
| 2013 | 2021-12-17 | 0.0892427 |
| 2014 | 2022-02-11 | 0.0779296 |
| 2015 | 2022-01-07 | 0.0631645 |
| 2016 | 2022-01-13 | 0.438618 |
| 2017 | 2022-02-07 | 0.290899 |
| 2018 | 2021-12-09 | 0.282819 |
| 2019 | 2044-02-29 | 0.455299 |
| 2020 | 2022-01-02 | 0.257957 |
| 2021 | 2021-12-20 | 0.308981 |
| 2022 | 2022-01-26 | 0.813782 |
| 2023 | 2021-12-22 | 0.315597 |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
p_worst = bar(
    string.(worst_midday_summer_days.year),
    worst_midday_summer_days.midday_max_cf,
    color = :darkorange,
    alpha = 0.7,
    legend = false,
    title = "Solar $(SOLAR_LOC): worst summer day (midday maximum CF) by year",
    ylabel = "Midday maximum capacity factor",
    ylim = (0, 1),
    size = (1200, 600),
    left_margin = 8Plots.mm,
    bottom_margin = 8Plots.mm,
)
for (i, cf) in enumerate(worst_midday_summer_days.midday_max_cf)
    annotate!(p_worst, i, cf + 0.02, text(string(round(cf, digits = 2)), 8, :center))
end
p_worst
````

```@raw html
</details>
```

![](seasonal-renewable-extremes-fig-1.png)

## 2019 reference-year context

The monthly table puts the 2019 series in calendar context.
Each half-hourly column is first summarised across the days of the month, and the 48 column summaries are then averaged into one monthly value.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
df = load_trace("solar", 2019, SOLAR_LOC)
rows = NamedTuple[]
if df !== nothing
    for m = 1:12
        mask = df.Month .== m
        if any(mask)
            sub = df[mask, :]
            col_means = [mean(sub[!, col]) for col in HH_COLS_SOL]
            col_stds = [std(sub[!, col]) for col in HH_COLS_SOL]
            push!(rows, (month = m, mean_cf = mean(col_means), std_cf = mean(col_stds)))
        else
            push!(rows, (month = m, mean_cf = 0.0, std_cf = 0.0))
        end
    end
end

monthly_cf_2019_summary = DataFrame(rows)
monthly_cf_2019_summary
````

```@raw html
</details>
```

| month | mean_cf | std_cf |
|--:|--:|--:|
| 1 | 0.427211 | 0.102535 |
| 2 | 0.409629 | 0.0914763 |
| 3 | 0.326171 | 0.10768 |
| 4 | 0.255254 | 0.0934389 |
| 5 | 0.190201 | 0.0668752 |
| 6 | 0.162797 | 0.0605264 |
| 7 | 0.170442 | 0.0630134 |
| 8 | 0.221814 | 0.0857514 |
| 9 | 0.317571 | 0.0859169 |
| 10 | 0.342657 | 0.131934 |
| 11 | 0.36839 | 0.144209 |
| 12 | 0.3782 | 0.15342 |


`RefYear2019` reuses the 2019 historical weather pattern across the planning horizon; it does not represent only one 2018-19 season.
The historical label includes the 2019-20 Black Summer context, but this capacity-factor trace does not isolate effects from heat, smoke, cloud, or bushfire conditions.
The table shows the first 15 rows.
`rolling3_cf` is a trailing 3-day mean, so its first two values are `missing`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
df = load_trace("solar", 2019, SOLAR_LOC)
rows = NamedTuple[]
if df !== nothing
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    summer = df[summer_mask, :]
    daily = row_mean(summer, HH_COLS_SOL)
    rolling3 = rolling_mean(daily, 3)
    for (i, d) in enumerate(summer.datetime)
        push!(
            rows,
            (
                date = Dates.format(d, "yyyy-mm-dd"),
                daily_mean_cf = daily[i],
                rolling3_cf = rolling3[i],
            ),
        )
    end
end

black_summer_2019_daily_cf = DataFrame(rows)
first(black_summer_2019_daily_cf, 15)
````

```@raw html
</details>
```

| date | daily_mean_cf | rolling3_cf |
|:--|--:|--:|
| 2021-12-01 | 0.469144 | missing |
| 2021-12-02 | 0.478529 | missing |
| 2021-12-03 | 0.480572 | 0.476081 |
| 2021-12-04 | 0.40653 | 0.45521 |
| 2021-12-05 | 0.4805 | 0.455867 |
| 2021-12-06 | 0.45622 | 0.44775 |
| 2021-12-07 | 0.48078 | 0.4725 |
| 2021-12-08 | 0.47843 | 0.47181 |
| 2021-12-09 | 0.454311 | 0.471174 |
| 2021-12-10 | 0.354046 | 0.428929 |
| 2021-12-11 | 0.21802 | 0.342126 |
| 2021-12-12 | 0.161514 | 0.244527 |
| 2021-12-13 | 0.36446 | 0.247998 |
| 2021-12-14 | 0.429491 | 0.318488 |
| 2021-12-15 | 0.234228 | 0.342726 |


## Predefined summer-group profiles

Each panel overlays every year in the group as a thin line with its own 3-day rolling mean drawn on top, so persistent dips stand out from single-day noise.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
plots_hot_cool = []
let
    for (season_type, year_list, color) in
        [("Hot Summers", HOT_SUMMERS, :darkred), ("Cool Summers", COOL_SUMMERS, :steelblue)]
        p = plot(legend = false, size = (1400, 400))
        for yr in year_list
            df = load_trace("solar", yr, SOLAR_LOC)
            df === nothing && continue
            summer_mask = in.(df.Month, Ref((12, 1, 2)))
            any(summer_mask) || continue
            summer = df[summer_mask, :]
            daily =
                [mean(skipmissing(Vector(summer[i, HH_COLS_SOL]))) for i = 1:nrow(summer)]
            rolling3 = rolling_mean(daily, 3)
            plot!(
                p,
                summer.datetime,
                daily,
                linewidth = 0.5,
                alpha = 0.6,
                color = color,
                label = "$yr",
            )
            plot!(
                p,
                summer.datetime,
                rolling3,
                linewidth = 1.5,
                color = :black,
                alpha = 0.8,
                label = "",
            )
        end
        plot!(
            p,
            title = "Solar $(SOLAR_LOC) — $(season_type) Daily Mean CF",
            ylabel = "Daily Mean CF",
            ylim = (0, 0.5),
            grid = true,
            gridalpha = 0.3,
        )
        push!(plots_hot_cool, p)
    end
end
plot(
    plots_hot_cool...,
    layout = (2, 1),
    size = (1400, 800),
    left_margin = 5Plots.mm,
    bottom_margin = 5Plots.mm,
)
````

```@raw html
</details>
```

![](seasonal-renewable-extremes-fig-2.png)

## Low-output event overview

The four panels show the durations of solar and wind low-output events, each year's worst solar day sorted by capacity factor, and the half-hourly profile of the worst solar day of all years.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
solar_low_events = []
wind_low_events = []
worst_solar_days_data = Dict()

let
    for yr = 2011:2023
        df = load_trace("solar", yr, SOLAR_LOC)
        df === nothing && continue
        summer_mask = in.(df.Month, Ref((12, 1, 2)))
        any(summer_mask) || continue
        summer = df[summer_mask, :]
        daily = [mean(skipmissing(Vector(summer[i, HH_COLS_SOL]))) for i = 1:nrow(summer)]

        events = low_output_events_for("solar", SOLAR_LOC, HH_COLS_SOL, 0.1, yr)
        for row in events
            push!(solar_low_events, row.duration)
        end

        worst_pos = argmin(daily)
        worst_solar_days_data[yr] =
            (date = summer.datetime[worst_pos], cf = daily[worst_pos])
    end
end

let
    for yr = 2011:2023
        df = load_trace("wind", yr, WIND_LOC)
        df === nothing && continue
        summer_mask = in.(df.Month, Ref((12, 1, 2)))
        any(summer_mask) || continue
        summer = df[summer_mask, :]
        daily = [mean(skipmissing(Vector(summer[i, HH_COLS_WIND]))) for i = 1:nrow(summer)]

        events = low_output_events_for("wind", WIND_LOC, HH_COLS_WIND, 0.15, yr)
        for row in events
            push!(wind_low_events, row.duration)
        end
    end
end

p_sol_hist = histogram(
    solar_low_events,
    bins = 1:(maximum(solar_low_events)+1),
    color = :darkorange,
    alpha = 0.7,
    legend = false,
    title = "Solar $(SOLAR_LOC) — Duration of Low-Output Events (≥3 days)",
    xlabel = "Consecutive Days Below Threshold",
    ylabel = "Count",
    grid = true,
    gridalpha = 0.3,
)

p_wind_hist = histogram(
    wind_low_events,
    bins = 1:(maximum(wind_low_events)+1),
    color = :steelblue,
    alpha = 0.7,
    legend = false,
    title = "Wind $(WIND_LOC) — Duration of Low-Output Events (≥3 days)",
    xlabel = "Consecutive Days Below Threshold",
    ylabel = "Count",
    grid = true,
    gridalpha = 0.3,
)

worst_yrs = collect(keys(worst_solar_days_data))
sort!(worst_yrs, by = yr -> worst_solar_days_data[yr].cf)
worst_cfs = [worst_solar_days_data[yr].cf for yr in worst_yrs]
worst_colors = [yr in HOT_SUMMERS ? :darkred : :steelblue for yr in worst_yrs]
p_worst_days = bar(
    string.(worst_yrs),
    worst_cfs,
    color = worst_colors,
    alpha = 0.7,
    legend = false,
    title = "Solar $(SOLAR_LOC) — Worst Summer Day by Year (sorted by CF)",
    ylabel = "Daily Mean CF",
    grid = true,
    gridalpha = 0.3,
)

if !isempty(worst_rows)
    best_idx = argmin([r.cf for r in worst_rows])
    worst = worst_rows[best_idx]
    yr = worst.year
    worst_date = Date(worst.date, "yyyy-mm-dd")
    df = load_trace("solar", yr, SOLAR_LOC)
    if df !== nothing
        mask = df.datetime .== worst_date
        if any(mask)
            row_idx = findfirst(mask)
            half_hours = collect(0.5:0.5:24.0)
            hh_vals = Vector(df[row_idx, HH_COLS_SOL])
            p_worst_profile = plot(
                half_hours,
                hh_vals,
                linewidth = 2,
                marker = :circle,
                markersize = 3,
                color = :darkred,
                legend = false,
                title = "Worst Solar Day: $(worst.date) (CF=$(round(worst.cf, digits=3)))",
                xlabel = "Hour",
                ylabel = "Capacity Factor",
                ylim = (0, 1),
                grid = true,
                gridalpha = 0.3,
            )
        else
            p_worst_profile = plot(legend = false)
        end
    else
        p_worst_profile = plot(legend = false)
    end
else
    p_worst_profile = plot(legend = false)
end

plot(
    p_sol_hist,
    p_wind_hist,
    p_worst_days,
    p_worst_profile,
    layout = (2, 2),
    size = (1400, 1000),
    left_margin = 5Plots.mm,
    bottom_margin = 5Plots.mm,
)
````

```@raw html
</details>
```

![](seasonal-renewable-extremes-fig-3.png)

## 2019 monthly solar capacity factor

The bar chart plots the monthly table above.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
if !isempty(monthly_cf_2019_summary)
    month_labels =
        ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
    bar(
        month_labels,
        monthly_cf_2019_summary.mean_cf,
        yerror = monthly_cf_2019_summary.std_cf,
        color = :darkorange,
        alpha = 0.6,
        edgecolor = :black,
        legend = false,
        title = "Solar $(SOLAR_LOC) 2019 — Monthly Mean CF ± Std",
        xlabel = "Month",
        ylabel = "Mean Capacity Factor",
        grid = true,
        gridalpha = 0.3,
        size = (1200, 500),
        left_margin = 5Plots.mm,
        bottom_margin = 5Plots.mm,
    )
end
````

```@raw html
</details>
```

![](seasonal-renewable-extremes-fig-4.png)

## 2019 reference-year summer profile

The daily mean capacity factor of the summer days in `RefYear2019`, with a 3-day rolling mean.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
df_2019 = load_trace("solar", 2019, SOLAR_LOC)
if df_2019 !== nothing
    summer_2019 = df_2019[in.(df_2019.Month, Ref((12, 1, 2))), :]
    daily =
        [mean(skipmissing(Vector(summer_2019[i, HH_COLS_SOL]))) for i = 1:nrow(summer_2019)]
    rolling3 = rolling_mean(daily, 3)
    p_black = plot(
        summer_2019.datetime,
        daily,
        linewidth = 0.5,
        color = :darkorange,
        alpha = 0.7,
        legend = false,
    )
    plot!(
        p_black,
        summer_2019.datetime,
        rolling3,
        linewidth = 2,
        color = :darkred,
        label = "",
    )
    plot!(
        p_black,
        title = "Solar $(SOLAR_LOC) — Summer 2019 (Black Summer)",
        ylabel = "Daily Mean CF",
        ylim = (0, 0.5),
        grid = true,
        gridalpha = 0.3,
        size = (1600, 500),
        left_margin = 5Plots.mm,
        bottom_margin = 5Plots.mm,
    )
    p_black
end
````

```@raw html
</details>
```

![](seasonal-renewable-extremes-fig-5.png)

## Findings

- Mean daily solar capacity factor ranges from about `0.382` to `0.426` in the hot-year group and from about `0.362` to `0.410` in the cool-year group, so the ranges overlap and the group label does not decide the solar outcome.
- The threshold screen finds solar events only in 2011 and 2012, and wind events, with its higher `0.15` threshold, in more years.
- The lowest summer-day solar capacity factor across the 13 years is about `0.0145`, and the highest of the yearly minima is about `0.1581`.

The event counts depend on the location, threshold, summer window, and minimum duration, so they describe these traces, not a technology risk ranking.
A system study tests other thresholds, sites, historical years, and operational constraints before it draws adequacy conclusions.

## Limitations

- The hot and cool lists are grouping labels without a meteorological validation.
- One solar and one wind location do not represent NEM-wide diversity.
- Solar and wind use different thresholds, so their event counts are not comparable.
- The analysis calculates no storage requirement, dispatch, or adequacy outcome.
