```@meta
EditURL = "../../../../literate/isp2024/analysis/reference_trace_4006.jl"
```

# 2024 ISP: Reference trace 4006

Reference trace `4006` maps each planning-horizon financial year to a historical weather year and reuses that year's solar and wind profiles.
This page first shows the mapping and its effect on grouped renewable statistics, then examines the selected `4006` traces by location, day, season, and financial year.

| Item | Definition |
|---|---|
| Runtime mapping | `ParseISP.ISP24_REFTRACE4006_SEQUENCE` |
| Historical labels | 2011-2023 |
| Spatial sample | One representative solar and one representative wind location for each NEM state |
| Detailed Victorian sites | `Bannerton_SAT` for solar and `DUNDWF1` for wind |
| Near-term group | Financial years ending 2025-2029 |
| Far-term group | Financial years ending 2045-2049 |
| Units | Capacity factor in per unit |

Reference trace `4006` is not a climate projection.
[2024 ISP: Parameters and mappings](@ref) lists the same mapping alongside the AEMO source table.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using Printf
using Statistics
using ParseISP
using Plots

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")

TRACES = joinpath(download_root, "Traces")

SOLAR_LOCATIONS = [
    ("VIC", "Bannerton_SAT"),
    ("NSW", "Darlington_Point_SAT"),
    ("QLD", "Banksia_SAT"),
    ("SA", "Bungala_One_SAT"),
    ("TAS", "Derby_SAT"),
]

WIND_LOCATIONS = [
    ("VIC", "DUNDWF1"),
    ("NSW", "GULLRWF1"),
    ("QLD", "KABANWF1"),
    ("SA", "CLEMGPWF"),
    ("TAS", "MUSSELR1"),
]

SOLAR_LOC = "Bannerton_SAT"
WIND_LOC = "DUNDWF1"

HH_COLS_SOL = [lpad(i, 2, '0') for i = 1:48]
HH_COLS_WIND = [lpad(i, 2, '0') for i = 1:48]
HALF_HOURS = collect(0.5:0.5:24.0)

NEAR_YEARS = [2025, 2026, 2027, 2028, 2029]
FAR_YEARS = [2045, 2046, 2047, 2048, 2049]

SCHEDULE_START, SCHEDULE_END = ParseISP._isp_schedule_bounds(Val(2024))
FY_STARTS = year(SCHEDULE_START):(year(SCHEDULE_END)-1)
REFTRACE_4006_RANGES = [
    (
        Date(y, 7, 1),
        Date(y + 1, 6, 30),
        ParseISP._isp_reftrace_selector(2024, Date(y, 7, 1), :reference),
    ) for y in FY_STARTS
]

read_trace(path) = ParseISP._read_source_trace(path)

trace_path(tech, yr, loc) = joinpath(TRACES, "$(tech)_$(yr)", "$(loc)_RefYear$(yr).csv")

daily_cf(df::DataFrame, hh_cols) =
    [mean(row[col] for col in hh_cols) for row in eachrow(df)]

function rolling_mean(values, window)
    result = Vector{Union{Missing,Float64}}(missing, length(values))
    for index = window:length(values)
        result[index] = mean(values[(index-window+1):index])
    end
    return result
end
````

```@raw html
</details>
```

`ref_year_for_fy_end` takes a financial-year ending year such as 2025 and returns its mapped historical reference year.
`load_year_cf` averages the daily capacity factor of the mapped traces day by day.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function ref_year_for_fy_end(yr::Int)
    idx = findfirst(t -> year(t[2]) == yr, REFTRACE_4006_RANGES)
    idx === nothing && return nothing
    return REFTRACE_4006_RANGES[idx][3]
end

function load_year_cf(years, tech, loc, hh_cols)
    all_cfs = Vector{Float64}[]
    for yr in years
        ref = ref_year_for_fy_end(yr)
        ref === nothing && continue
        path = trace_path(tech, ref, loc)
        ParseISP._source_trace_present(path) || continue
        push!(all_cfs, daily_cf(read_trace(path), hh_cols))
    end
    isempty(all_cfs) && return nothing
    n = length(all_cfs[1])
    return [mean(cfs[i] for cfs in all_cfs) for i = 1:n]
end

function load_4006_traces(tech, locations)
    table = ParseISP._read_isp2024_availability_traces(
        TRACES,
        Symbol(tech);
        reference_year = 4006,
        target_years = year(SCHEDULE_START):year(SCHEDULE_END),
    )
    absent = setdiff(locations, table.site_id)
    isempty(absent) || error(
        "curated $tech trace locations are absent from trace 4006: $(join(absent, ", ")); " *
        "update the curated location list or confirm the trace download",
    )
    dfs = Dict{String,DataFrame}()
    for loc in locations
        df = select(table[table.site_id .== loc, :], ParseISP._TRACE_PARQUET_COLUMNS)
        df.datetime = Date.(df.Year, df.Month, df.Day)
        dfs[loc] = df
    end
    return dfs
end

"""
    fy_year(date, n = 6)

Buckets a day into an Australian financial year (ending June), returned as the ending year. A date that already falls on the last day of its month
advances `n` month-ends forward; any other date first rolls forward to its
own month's end (consuming one step), then advances `n - 1` more
month-ends. The bucket year is the year of that final month-end.
"""
function fy_year(date::Date, n::Int = 6)
    absolute_month = year(date) * 12 + (month(date) - 1)
    on_offset = day(date) == daysinmonth(date)
    shifted = absolute_month + n - (on_offset ? 0 : 1)
    return fld(shifted, 12)
end

function daily_cf_row(tech, state, loc, df::DataFrame, hh_cols)
    daily = daily_cf(df, hh_cols)
    rolling7 = rolling_mean(daily, 7)
    return (
        tech = tech,
        state = state,
        location = loc,
        n_days = length(daily),
        mean_daily_cf = mean(daily),
        std_daily_cf = std(daily),
        min_daily_cf = minimum(daily),
        max_daily_cf = maximum(daily),
        mean_rolling7_cf = mean(skipmissing(rolling7)),
    )
end
````

```@raw html
</details>
```

## Planning-year to weather-year mapping

Each row assigns one planning-horizon financial year to the historical weather year whose trace it reuses.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
mapping_table = DataFrame(
    fy_start = [t[1] for t in REFTRACE_4006_RANGES],
    fy_end = [t[2] for t in REFTRACE_4006_RANGES],
    ref_year = [t[3] for t in REFTRACE_4006_RANGES],
    fy_label = ["FY$(year(t[2]))" for t in REFTRACE_4006_RANGES],
    ref_label = string.([t[3] for t in REFTRACE_4006_RANGES]),
)
mapping_table
````

```@raw html
</details>
```

| fy_start | fy_end | ref_year | fy_label | ref_label |
|:--|:--|--:|:--|:--|
| 2024-07-01 | 2025-06-30 | 2019 | FY2025 | 2019 |
| 2025-07-01 | 2026-06-30 | 2020 | FY2026 | 2020 |
| 2026-07-01 | 2027-06-30 | 2021 | FY2027 | 2021 |
| 2027-07-01 | 2028-06-30 | 2022 | FY2028 | 2022 |
| 2028-07-01 | 2029-06-30 | 2023 | FY2029 | 2023 |
| 2029-07-01 | 2030-06-30 | 2015 | FY2030 | 2015 |
| 2030-07-01 | 2031-06-30 | 2011 | FY2031 | 2011 |
| 2031-07-01 | 2032-06-30 | 2012 | FY2032 | 2012 |
| 2032-07-01 | 2033-06-30 | 2013 | FY2033 | 2013 |
| 2033-07-01 | 2034-06-30 | 2014 | FY2034 | 2014 |
| 2034-07-01 | 2035-06-30 | 2015 | FY2035 | 2015 |
| 2035-07-01 | 2036-06-30 | 2016 | FY2036 | 2016 |
| 2036-07-01 | 2037-06-30 | 2017 | FY2037 | 2017 |
| 2037-07-01 | 2038-06-30 | 2018 | FY2038 | 2018 |
| 2038-07-01 | 2039-06-30 | 2019 | FY2039 | 2019 |
| 2039-07-01 | 2040-06-30 | 2020 | FY2040 | 2020 |
| 2040-07-01 | 2041-06-30 | 2021 | FY2041 | 2021 |
| 2041-07-01 | 2042-06-30 | 2022 | FY2042 | 2022 |
| 2042-07-01 | 2043-06-30 | 2023 | FY2043 | 2023 |
| 2043-07-01 | 2044-06-30 | 2015 | FY2044 | 2015 |
| 2044-07-01 | 2045-06-30 | 2011 | FY2045 | 2011 |
| 2045-07-01 | 2046-06-30 | 2012 | FY2046 | 2012 |
| 2046-07-01 | 2047-06-30 | 2013 | FY2047 | 2013 |
| 2047-07-01 | 2048-06-30 | 2014 | FY2048 | 2014 |
| 2048-07-01 | 2049-06-30 | 2015 | FY2049 | 2015 |
| 2049-07-01 | 2050-06-30 | 2016 | FY2050 | 2016 |
| 2050-07-01 | 2051-06-30 | 2017 | FY2051 | 2017 |
| 2051-07-01 | 2052-06-30 | 2018 | FY2052 | 2018 |


## How often each historical year is reused

Some historical years appear more than once, so the planning horizon does not move through new weather conditions year by year.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
println("Total years: ", nrow(mapping_table))
println("Unique historical years used: ", sort(unique(mapping_table.ref_year)))

ref_year_counts = combine(groupby(mapping_table, :ref_year), nrow => :count)
sort!(ref_year_counts, :ref_year)
ref_year_counts
````

```@raw html
</details>
```

| ref_year | count |
|--:|--:|
| 2011 | 2 |
| 2012 | 2 |
| 2013 | 2 |
| 2014 | 2 |
| 2015 | 4 |
| 2016 | 2 |
| 2017 | 2 |
| 2018 | 2 |
| 2019 | 2 |
| 2020 | 2 |
| 2021 | 2 |
| 2022 | 2 |
| 2023 | 2 |


Each bar below is one financial year coloured by its source historical year, so repeated colours mark reused years.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
unique_years = sort(unique(mapping_table.ref_year))
color_map = Dict(yr => palette(:tab20)[i%20+1] for (i, yr) in enumerate(unique_years))

p_timeline = plot(
    xlim = (0, nrow(mapping_table)),
    ylim = (0.5, 1.5),
    legend = :none,
    title = "4006 Reference Trace — Historical Year Mapping\n(Each bar = one financial year, color = source historical year)",
    xlabel = "Financial Year",
    ylabel = "",
    yticks = ([1], ["4006 Trace"]),
    size = (1400, 400),
    grid = false,
)

for (idx, row) in enumerate(eachrow(mapping_table))
    bar!(
        p_timeline,
        [idx],
        [1.0],
        color = color_map[row.ref_year],
        alpha = 0.8,
        legend = false,
        width = 1,
    )
    if idx % 2 == 1
        annotate!(p_timeline, idx, 1.1, text("$(row.ref_year)", 7, :center))
    end
end

plot!(
    p_timeline,
    xticks = (1:nrow(mapping_table), [string(year(d)) for d in mapping_table.fy_start]),
    xrotation = 90,
)
````

```@raw html
</details>
```

![](reference-trace-4006-fig-1.png)

## Renewable statistics by historical year

For each historical year in the mapping, the table gives the annual mean and the summer (December to February) mean, minimum, and 5th-percentile daily capacity factor at `Bannerton_SAT` and `DUNDWF1`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
historical_year_vre_stats_rows = NamedTuple[]
for yr in unique_years
    for (tech, loc, hh_cols) in
        (("solar", SOLAR_LOC, HH_COLS_SOL), ("wind", WIND_LOC, HH_COLS_WIND))
        path = trace_path(tech, yr, loc)
        ParseISP._source_trace_present(path) || continue
        df = read_trace(path)
        summer = df[in.(df.Month, Ref((12, 1, 2))), :]
        nrow(summer) == 0 && continue
        summer_cf = daily_cf(summer, hh_cols)
        push!(
            historical_year_vre_stats_rows,
            (
                ref_year = yr,
                tech = tech,
                annual_mean_cf = mean(daily_cf(df, hh_cols)),
                summer_mean_cf = mean(summer_cf),
                summer_min_cf = minimum(summer_cf),
                summer_p5_cf = quantile(summer_cf, 0.05),
            ),
        )
    end
end
historical_year_vre_stats = DataFrame(historical_year_vre_stats_rows)
historical_year_vre_stats
````

```@raw html
</details>
```

| ref_year | tech | annual_mean_cf | summer_mean_cf | summer_min_cf | summer_p5_cf |
|--:|:--|--:|--:|--:|--:|
| 2011 | solar | 0.257362 | 0.361699 | 0.0145063 | 0.0377352 |
| 2011 | wind | 0.361648 | 0.307114 | 0.020218 | 0.0412972 |
| 2012 | solar | 0.274037 | 0.38577 | 0.0311683 | 0.102937 |
| 2012 | wind | 0.390979 | 0.347821 | 0.0419995 | 0.120625 |
| 2013 | solar | 0.287337 | 0.404471 | 0.0175779 | 0.149914 |
| 2013 | wind | 0.374104 | 0.323963 | 0.0140656 | 0.0776668 |
| 2014 | solar | 0.274026 | 0.395343 | 0.0167056 | 0.119831 |
| 2014 | wind | 0.421323 | 0.337852 | 0.0472683 | 0.0970499 |
| 2015 | solar | 0.29051 | 0.394685 | 0.0329821 | 0.109433 |
| 2015 | wind | 0.363535 | 0.305119 | 0.0250786 | 0.0803984 |
| 2016 | solar | 0.28018 | 0.393496 | 0.110095 | 0.152268 |
| 2016 | wind | 0.362167 | 0.283479 | 0.0494088 | 0.0812237 |
| 2017 | solar | 0.280107 | 0.382376 | 0.0515059 | 0.120608 |
| 2017 | wind | 0.375569 | 0.296865 | 0.0357853 | 0.0484888 |
| 2018 | solar | 0.289739 | 0.385712 | 0.0689566 | 0.170206 |
| 2018 | wind | 0.395895 | 0.305462 | 0.0543059 | 0.0746259 |
| 2019 | solar | 0.296915 | 0.404872 | 0.0890162 | 0.204355 |
| 2019 | wind | 0.394096 | 0.26196 | 0.0309094 | 0.0619373 |
| 2020 | solar | 0.297859 | 0.403192 | 0.0773021 | 0.182836 |
| 2020 | wind | 0.412785 | 0.344116 | 0.0156713 | 0.0933679 |
| 2021 | solar | 0.284485 | 0.409647 | 0.0689535 | 0.174614 |
| 2021 | wind | 0.401134 | 0.368448 | 0.0474335 | 0.0892813 |
| 2022 | solar | 0.281107 | 0.410353 | 0.158083 | 0.229602 |
| 2022 | wind | 0.404672 | 0.355404 | 0.0125 | 0.105401 |
| 2023 | solar | 0.276166 | 0.426174 | 0.0907033 | 0.168359 |
| 2023 | wind | 0.369846 | 0.321152 | 0.0375621 | 0.094468 |


The figure plots the summer mean for each historical year, with a downward error bar to the summer 5th percentile.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
stats = historical_year_vre_stats

p_summer = plot(
    layout = (1, 2),
    size = (1400, 650),
    left_margin = 10Plots.mm,
    right_margin = 10Plots.mm,
    top_margin = 12Plots.mm,
    bottom_margin = 16Plots.mm,
)

for (idx, tech) in enumerate(("solar", "wind"))
    tech_df = sort(filter(row -> row.tech == tech, stats), :ref_year)
    for (i, (yr, cf)) in enumerate(zip(tech_df.ref_year, tech_df.summer_mean_cf))
        bar!(
            p_summer[idx],
            [i],
            [cf],
            color = color_map[yr],
            alpha = 0.8,
            legend = false,
            width = 0.8,
        )
    end

    errors = tech_df.summer_mean_cf .- tech_df.summer_p5_cf
    scatter!(
        p_summer[idx],
        1:nrow(tech_df),
        tech_df.summer_mean_cf,
        yerror = (errors, zeros(length(errors))),
        color = :black,
        markersize = 3,
        label = "",
    )

    loc = tech == "solar" ? SOLAR_LOC : WIND_LOC
    plot!(
        p_summer[idx],
        title = "$(uppercase(tech)) $(loc)\n— Summer CF by Historical Year",
        titlefont = font(12),
        xlabel = "Historical Year",
        ylabel = "Summer Daily Mean CF",
        xticks = (1:nrow(tech_df), string.(tech_df.ref_year)),
        xrotation = 45,
        xtickfont = font(8),
        ylim = (0, 0.5),
        grid = true,
        gridalpha = 0.3,
    )
end
p_summer
````

```@raw html
</details>
```

![](reference-trace-4006-fig-2.png)

The annual mean capacity factor by historical year and technology feeds the heatmap below.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
vre_heatmap_rows = NamedTuple[]
for (tech, loc, hh_cols) in
    (("solar", SOLAR_LOC, HH_COLS_SOL), ("wind", WIND_LOC, HH_COLS_WIND))
    for yr in unique_years
        path = trace_path(tech, yr, loc)
        val =
            ParseISP._source_trace_present(path) ?
            mean(daily_cf(read_trace(path), hh_cols)) : missing
        push!(vre_heatmap_rows, (tech = tech, ref_year = yr, annual_mean_cf = val))
    end
end
vre_heatmap = DataFrame(vre_heatmap_rows)
vre_heatmap
````

```@raw html
</details>
```

| tech | ref_year | annual_mean_cf |
|:--|--:|--:|
| solar | 2011 | 0.257362 |
| solar | 2012 | 0.274037 |
| solar | 2013 | 0.287337 |
| solar | 2014 | 0.274026 |
| solar | 2015 | 0.29051 |
| solar | 2016 | 0.28018 |
| solar | 2017 | 0.280107 |
| solar | 2018 | 0.289739 |
| solar | 2019 | 0.296915 |
| solar | 2020 | 0.297859 |
| solar | 2021 | 0.284485 |
| solar | 2022 | 0.281107 |
| solar | 2023 | 0.276166 |
| wind | 2011 | 0.361648 |
| wind | 2012 | 0.390979 |
| wind | 2013 | 0.374104 |
| wind | 2014 | 0.421323 |
| wind | 2015 | 0.363535 |
| wind | 2016 | 0.362167 |
| wind | 2017 | 0.375569 |
| wind | 2018 | 0.395895 |
| wind | 2019 | 0.394096 |
| wind | 2020 | 0.412785 |
| wind | 2021 | 0.401134 |
| wind | 2022 | 0.404672 |
| wind | 2023 | 0.369846 |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
heatmap_df = vre_heatmap

years_unique = sort(unique(heatmap_df.ref_year))
solar_vals = sort(filter(row -> row.tech == "solar", heatmap_df), :ref_year).annual_mean_cf
wind_vals = sort(filter(row -> row.tech == "wind", heatmap_df), :ref_year).annual_mean_cf
heatmap_matrix = [solar_vals'; wind_vals']
clim_vals = skipmissing(heatmap_matrix)

p_heatmap = heatmap(
    years_unique,
    ["Solar", "Wind"],
    heatmap_matrix,
    c = :YlOrRd,
    title = "Annual Mean CF by Historical Year and Technology",
    xlabel = "Historical Year",
    ylabel = "",
    size = (1200, 400),
    clim = (minimum(clim_vals), maximum(clim_vals)),
    colorbar_title = "Annual Mean CF",
    xticks = (years_unique, string.(years_unique)),
    xrotation = 45,
)

for (i, tech) in enumerate(["Solar", "Wind"])
    for (j, yr) in enumerate(years_unique)
        val = heatmap_matrix[i, j]
        if !ismissing(val) && !isnan(val)
            text_color = val > 0.25 ? :black : :white
            annotate!(
                p_heatmap,
                years_unique[j],
                i,
                text(@sprintf("%.3f", val), 7, text_color),
                legend = false,
            )
        end
    end
end
p_heatmap
````

```@raw html
</details>
```

![](reference-trace-4006-fig-3.png)

## Near-term and far-term composition

The near-term (financial years ending 2025-2029) and far-term (2045-2049) groups are translated to their historical reference years and averaged day by day.
The `near_vs_far_term_daily_cf` table holds the full daily series, and the summary groups it by technology and term.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
near_vs_far_term_rows = NamedTuple[]
for (tech, loc, hh_cols) in
    (("solar", SOLAR_LOC, HH_COLS_SOL), ("wind", WIND_LOC, HH_COLS_WIND))
    for (term, years) in (("near", NEAR_YEARS), ("far", FAR_YEARS))
        cf = load_year_cf(years, tech, loc, hh_cols)
        cf === nothing && continue
        for (day, value) in enumerate(cf)
            push!(
                near_vs_far_term_rows,
                (tech = tech, term = term, day_of_year = day, daily_cf = value),
            )
        end
    end
end
near_vs_far_term_daily_cf = DataFrame(near_vs_far_term_rows)

near_vs_far_term_summary = combine(
    groupby(near_vs_far_term_daily_cf, [:tech, :term]),
    :daily_cf => mean => :mean_cf,
    :daily_cf => minimum => :min_cf,
    :daily_cf => maximum => :max_cf,
    nrow => :n_days,
)
sort!(near_vs_far_term_summary, [:tech, :term])
near_vs_far_term_summary
````

```@raw html
</details>
```

| tech | term | mean_cf | min_cf | max_cf | n_days |
|:--|:--|--:|--:|--:|--:|
| solar | far | 0.276654 | 0.0462443 | 0.495946 | 12418 |
| solar | near | 0.287307 | 0.0886683 | 0.491964 | 12418 |
| wind | far | 0.382318 | 0.0602974 | 0.748947 | 12418 |
| wind | near | 0.396507 | 0.0745325 | 0.828956 | 12418 |


The figure overlays each group's daily capacity factor with its 30-day rolling average.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
p_terms = plot(
    layout = (2, 1),
    size = (1200, 800),
    left_margin = 8Plots.mm,
    bottom_margin = 8Plots.mm,
)

for (idx, (tech, loc, hh_cols, color)) in enumerate([
    ("solar", SOLAR_LOC, HH_COLS_SOL, :orange),
    ("wind", WIND_LOC, HH_COLS_WIND, :steelblue),
])
    near_cf = load_year_cf(NEAR_YEARS, tech, loc, hh_cols)
    far_cf = load_year_cf(FAR_YEARS, tech, loc, hh_cols)

    if near_cf !== nothing
        plot!(
            p_terms[idx],
            near_cf,
            color = color,
            linewidth = 0.5,
            alpha = 0.5,
            label = "Near-term 2025-2029",
        )
        near_rolling =
            [i < 30 ? NaN : mean(near_cf[max(1, i-29):i]) for i = 1:length(near_cf)]
        plot!(
            p_terms[idx],
            near_rolling,
            color = color,
            linewidth = 2,
            label = "Near-term 30d avg",
        )
    end

    if far_cf !== nothing
        plot!(
            p_terms[idx],
            far_cf,
            color = :grey,
            linewidth = 0.5,
            alpha = 0.5,
            label = "Far-term 2045-2049",
        )
        far_rolling = [i < 30 ? NaN : mean(far_cf[max(1, i-29):i]) for i = 1:length(far_cf)]
        plot!(
            p_terms[idx],
            far_rolling,
            color = :black,
            linewidth = 2,
            linestyle = :dash,
            label = "Far-term 30d avg",
        )
    end

    plot!(
        p_terms[idx],
        title = "$(uppercase(tech)) $(loc) — Near-term vs Far-term Daily CF",
        xlabel = "Day of Year",
        ylabel = "Daily Mean CF",
        ylim = (0, 0.6),
        legend = :topright,
        grid = true,
        gridalpha = 0.3,
    )
end
p_terms
````

```@raw html
</details>
```

![](reference-trace-4006-fig-4.png)

## Trace 4006 files

One representative solar and one representative wind location per state are loaded from trace `4006`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
sol_4006 = load_4006_traces("solar", last.(SOLAR_LOCATIONS))
wind_4006 = load_4006_traces("wind", last.(WIND_LOCATIONS))

loaded_location_rows = NamedTuple[]
for (tech, locations, loaded) in
    (("solar", SOLAR_LOCATIONS, sol_4006), ("wind", WIND_LOCATIONS, wind_4006))
    for (state, loc) in locations
        df = get(loaded, loc, nothing)
        push!(
            loaded_location_rows,
            (
                tech = tech,
                state = state,
                location = loc,
                file_name = "$(loc)_RefYear4006.csv",
                loaded = df === nothing ? 0 : 1,
                rows = df === nothing ? missing : nrow(df),
                columns = df === nothing ? missing : ncol(df),
            ),
        )
    end
end

loaded_locations = DataFrame(loaded_location_rows)
loaded_locations
````

```@raw html
</details>
```

| tech | state | location | file_name | loaded | rows | columns |
|:--|:--|:--|:--|--:|--:|--:|
| solar | VIC | Bannerton_SAT | Bannerton_SAT_RefYear4006.csv | 1 | 10227 | 52 |
| solar | NSW | Darlington_Point_SAT | Darlington_Point_SAT_RefYear4006.csv | 1 | 10227 | 52 |
| solar | QLD | Banksia_SAT | Banksia_SAT_RefYear4006.csv | 1 | 10227 | 52 |
| solar | SA | Bungala_One_SAT | Bungala_One_SAT_RefYear4006.csv | 1 | 10227 | 52 |
| solar | TAS | Derby_SAT | Derby_SAT_RefYear4006.csv | 1 | 10227 | 52 |
| wind | VIC | DUNDWF1 | DUNDWF1_RefYear4006.csv | 1 | 10227 | 52 |
| wind | NSW | GULLRWF1 | GULLRWF1_RefYear4006.csv | 1 | 10227 | 52 |
| wind | QLD | KABANWF1 | KABANWF1_RefYear4006.csv | 1 | 10227 | 52 |
| wind | SA | CLEMGPWF | CLEMGPWF_RefYear4006.csv | 1 | 10227 | 52 |
| wind | TAS | MUSSELR1 | MUSSELR1_RefYear4006.csv | 1 | 10227 | 52 |


## Daily capacity factor by location

The summary gives descriptive statistics of daily mean capacity factor for each loaded location, including the mean of a 7-day rolling average.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
daily_cf_summary_rows = NamedTuple[]
for (tech, locations, loaded, hh_cols) in (
    ("solar", SOLAR_LOCATIONS, sol_4006, HH_COLS_SOL),
    ("wind", WIND_LOCATIONS, wind_4006, HH_COLS_WIND),
)
    for (state, loc) in locations
        df = get(loaded, loc, nothing)
        df === nothing && continue
        push!(daily_cf_summary_rows, daily_cf_row(tech, state, loc, df, hh_cols))
    end
end

daily_cf_summary = DataFrame(daily_cf_summary_rows)
daily_cf_summary
````

```@raw html
</details>
```

| tech | state | location | n_days | mean_daily_cf | std_daily_cf | min_daily_cf | max_daily_cf | mean_rolling7_cf |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|
| solar | VIC | Bannerton_SAT | 10227 | 0.282755 | 0.131951 | 0.0095789 | 0.500514 | 0.282823 |
| solar | NSW | Darlington_Point_SAT | 10227 | 0.275729 | 0.130218 | 0.00911927 | 0.495879 | 0.2758 |
| solar | QLD | Banksia_SAT | 10227 | 0.262995 | 0.106228 | 0.00712346 | 0.46654 | 0.26304 |
| solar | SA | Bungala_One_SAT | 10227 | 0.295472 | 0.126436 | 0.0122899 | 0.492928 | 0.295525 |
| solar | TAS | Derby_SAT | 10227 | 0.256992 | 0.137548 | 0.00850535 | 0.500684 | 0.257065 |
| wind | VIC | DUNDWF1 | 10227 | 0.38563 | 0.265356 | 0.000649813 | 0.96303 | 0.385482 |
| wind | NSW | GULLRWF1 | 10227 | 0.326027 | 0.234427 | 0.0 | 0.9737 | 0.326075 |
| wind | QLD | KABANWF1 | 10227 | 0.340004 | 0.226991 | 0.00196788 | 0.864389 | 0.339832 |
| wind | SA | CLEMGPWF | 10227 | 0.352498 | 0.211693 | 0.0 | 0.948054 | 0.352411 |
| wind | TAS | MUSSELR1 | 10227 | 0.377225 | 0.286636 | 0.0 | 0.987126 | 0.377288 |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
state_names = Dict(v => k for (k, v) in SOLAR_LOCATIONS)
plots_sol = []
for (loc, df) in sort(collect(sol_4006); by = first)
    state = get(state_names, loc, loc)
    daily = daily_cf(df, HH_COLS_SOL)
    rolling7 = rolling_mean(daily, 7)
    p = plot(
        df.datetime,
        daily,
        linewidth = 0.3,
        alpha = 0.7,
        color = :darkorange,
        label = "",
        legend = :topright,
        legendfontsize = 8,
    )
    plot!(p, df.datetime, rolling7, linewidth = 1.5, color = :darkred, label = "7-day avg")
    plot!(p, ylabel = "$(state)\nCF", ylim = (0, 1), grid = true, gridalpha = 0.3)
    push!(plots_sol, p)
end
p_sol = plot(
    plots_sol...,
    layout = (length(plots_sol), 1),
    size = (1800, 300*length(plots_sol)),
    left_margin = 6Plots.mm,
    right_margin = 3Plots.mm,
    top_margin = 5Plots.mm,
    bottom_margin = 4Plots.mm,
)
plot!(p_sol, plot_title = "Solar 4006 — Daily Mean Capacity Factor by State")
````

```@raw html
</details>
```

![](reference-trace-4006-fig-5.png)

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
state_names_w = Dict(v => k for (k, v) in WIND_LOCATIONS)
plots_wind = []
for (loc, df) in sort(collect(wind_4006); by = first)
    state = get(state_names_w, loc, loc)
    daily = daily_cf(df, HH_COLS_WIND)
    rolling7 = rolling_mean(daily, 7)
    p = plot(
        df.datetime,
        daily,
        linewidth = 0.3,
        alpha = 0.7,
        color = :steelblue,
        label = "",
        legend = :topright,
        legendfontsize = 8,
    )
    plot!(p, df.datetime, rolling7, linewidth = 1.5, color = :darkblue, label = "7-day avg")
    plot!(p, ylabel = "$(state)\nCF", ylim = (0, 1), grid = true, gridalpha = 0.3)
    push!(plots_wind, p)
end
p_wind = plot(
    plots_wind...,
    layout = (length(plots_wind), 1),
    size = (1800, 300*length(plots_wind)),
    left_margin = 6Plots.mm,
    right_margin = 3Plots.mm,
    top_margin = 5Plots.mm,
    bottom_margin = 4Plots.mm,
)
plot!(p_wind, plot_title = "Wind 4006 — Daily Mean Capacity Factor by State")
````

```@raw html
</details>
```

![](reference-trace-4006-fig-6.png)

## Victorian solar diurnal profile

Summer (December to February) and winter (June to August) days at `Bannerton_SAT` give the mean, 10th, and 90th percentile capacity factor for each half hour.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
df_prof = sol_4006["Bannerton_SAT"]
summer_mask = in.(df_prof.Month, Ref((12, 1, 2)))
winter_mask = in.(df_prof.Month, Ref((6, 7, 8)))

solar_diurnal_profile_rows = NamedTuple[]
for (season, mask) in (("Summer", summer_mask), ("Winter", winter_mask))
    df_season = df_prof[mask, :]
    n_days_season = nrow(df_season)
    for (hh, hh_col) in zip(HALF_HOURS, HH_COLS_SOL)
        vals = df_season[!, hh_col]
        push!(
            solar_diurnal_profile_rows,
            (
                location = "Bannerton_SAT",
                season = season,
                half_hour = hh,
                n_days = n_days_season,
                mean_cf = mean(vals),
                p10_cf = quantile(vals, 0.1),
                p90_cf = quantile(vals, 0.9),
            ),
        )
    end
end

solar_diurnal_profile = DataFrame(solar_diurnal_profile_rows)
solar_diurnal_profile
````

```@raw html
</details>
```

| location | season | half_hour | n_days | mean_cf | p10_cf | p90_cf |
|:--|:--|--:|--:|--:|--:|--:|
| Bannerton_SAT | Summer | 0.5 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 1.0 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 1.5 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 2.0 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 2.5 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 3.0 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 3.5 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 4.0 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 4.5 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 5.0 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 5.5 | 2527 | 0.00112645 | 0.0 | 0.00225437 |
| Bannerton_SAT | Summer | 6.0 | 2527 | 0.0338496 | 0.0 | 0.101698 |
| Bannerton_SAT | Summer | 6.5 | 2527 | 0.158414 | 0.00515178 | 0.405485 |
| Bannerton_SAT | Summer | 7.0 | 2527 | 0.293433 | 0.0506821 | 0.506098 |
| Bannerton_SAT | Summer | 7.5 | 2527 | 0.551065 | 0.0791632 | 0.989672 |
| Bannerton_SAT | Summer | 8.0 | 2527 | 0.7242 | 0.119949 | 1.0 |
| Bannerton_SAT | Summer | 8.5 | 2527 | 0.808047 | 0.186438 | 1.0 |
| Bannerton_SAT | Summer | 9.0 | 2527 | 0.835295 | 0.240157 | 1.0 |
| Bannerton_SAT | Summer | 9.5 | 2527 | 0.852268 | 0.310091 | 1.0 |
| Bannerton_SAT | Summer | 10.0 | 2527 | 0.859632 | 0.333368 | 1.0 |
| Bannerton_SAT | Summer | 10.5 | 2527 | 0.869157 | 0.366343 | 1.0 |
| Bannerton_SAT | Summer | 11.0 | 2527 | 0.878689 | 0.455965 | 1.0 |
| Bannerton_SAT | Summer | 11.5 | 2527 | 0.880964 | 0.456015 | 1.0 |
| Bannerton_SAT | Summer | 12.0 | 2527 | 0.878934 | 0.482956 | 1.0 |
| Bannerton_SAT | Summer | 12.5 | 2527 | 0.880215 | 0.497711 | 1.0 |
| Bannerton_SAT | Summer | 13.0 | 2527 | 0.878858 | 0.487522 | 1.0 |
| Bannerton_SAT | Summer | 13.5 | 2527 | 0.88244 | 0.515594 | 1.0 |
| Bannerton_SAT | Summer | 14.0 | 2527 | 0.878134 | 0.481139 | 1.0 |
| Bannerton_SAT | Summer | 14.5 | 2527 | 0.865373 | 0.447599 | 1.0 |
| Bannerton_SAT | Summer | 15.0 | 2527 | 0.848161 | 0.348466 | 1.0 |
| Bannerton_SAT | Summer | 15.5 | 2527 | 0.837886 | 0.308027 | 1.0 |
| Bannerton_SAT | Summer | 16.0 | 2527 | 0.823186 | 0.238623 | 1.0 |
| Bannerton_SAT | Summer | 16.5 | 2527 | 0.800563 | 0.169806 | 1.0 |
| Bannerton_SAT | Summer | 17.0 | 2527 | 0.771119 | 0.131601 | 1.0 |
| Bannerton_SAT | Summer | 17.5 | 2527 | 0.737642 | 0.105189 | 1.0 |
| Bannerton_SAT | Summer | 18.0 | 2527 | 0.597066 | 0.0795343 | 0.95063 |
| Bannerton_SAT | Summer | 18.5 | 2527 | 0.345505 | 0.0567868 | 0.484176 |
| Bannerton_SAT | Summer | 19.0 | 2527 | 0.189567 | 0.034255 | 0.379718 |
| Bannerton_SAT | Summer | 19.5 | 2527 | 0.0412864 | 0.0 | 0.0969854 |
| Bannerton_SAT | Summer | 20.0 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 20.5 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 21.0 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 21.5 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 22.0 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 22.5 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 23.0 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 23.5 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Summer | 24.0 | 2527 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 0.5 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 1.0 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 1.5 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 2.0 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 2.5 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 3.0 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 3.5 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 4.0 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 4.5 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 5.0 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 5.5 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 6.0 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 6.5 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 7.0 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 7.5 | 2576 | 0.00464521 | 0.0 | 0.0135734 |
| Bannerton_SAT | Winter | 8.0 | 2576 | 0.041447 | 0.00302342 | 0.10273 |
| Bannerton_SAT | Winter | 8.5 | 2576 | 0.165315 | 0.0435124 | 0.395085 |
| Bannerton_SAT | Winter | 9.0 | 2576 | 0.331962 | 0.0751844 | 0.748802 |
| Bannerton_SAT | Winter | 9.5 | 2576 | 0.520152 | 0.0887947 | 0.823594 |
| Bannerton_SAT | Winter | 10.0 | 2576 | 0.534694 | 0.0998846 | 0.832588 |
| Bannerton_SAT | Winter | 10.5 | 2576 | 0.532482 | 0.114233 | 0.811134 |
| Bannerton_SAT | Winter | 11.0 | 2576 | 0.533879 | 0.141766 | 0.791824 |
| Bannerton_SAT | Winter | 11.5 | 2576 | 0.521858 | 0.166427 | 0.760644 |
| Bannerton_SAT | Winter | 12.0 | 2576 | 0.503675 | 0.185524 | 0.728361 |
| Bannerton_SAT | Winter | 12.5 | 2576 | 0.481561 | 0.190961 | 0.6933 |
| Bannerton_SAT | Winter | 13.0 | 2576 | 0.464815 | 0.185816 | 0.682444 |
| Bannerton_SAT | Winter | 13.5 | 2576 | 0.463837 | 0.171167 | 0.685816 |
| Bannerton_SAT | Winter | 14.0 | 2576 | 0.469031 | 0.146434 | 0.713409 |
| Bannerton_SAT | Winter | 14.5 | 2576 | 0.46738 | 0.125491 | 0.732354 |
| Bannerton_SAT | Winter | 15.0 | 2576 | 0.465009 | 0.0931319 | 0.776375 |
| Bannerton_SAT | Winter | 15.5 | 2576 | 0.461251 | 0.0815028 | 0.781373 |
| Bannerton_SAT | Winter | 16.0 | 2576 | 0.467479 | 0.0769725 | 0.792466 |
| Bannerton_SAT | Winter | 16.5 | 2576 | 0.328269 | 0.0646505 | 0.75967 |
| Bannerton_SAT | Winter | 17.0 | 2576 | 0.179456 | 0.0419698 | 0.393809 |
| Bannerton_SAT | Winter | 17.5 | 2576 | 0.0579395 | 0.00310549 | 0.124155 |
| Bannerton_SAT | Winter | 18.0 | 2576 | 0.00543513 | 0.0 | 0.0223187 |
| Bannerton_SAT | Winter | 18.5 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 19.0 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 19.5 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 20.0 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 20.5 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 21.0 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 21.5 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 22.0 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 22.5 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 23.0 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 23.5 | 2576 | 0.0 | 0.0 | 0.0 |
| Bannerton_SAT | Winter | 24.0 | 2576 | 0.0 | 0.0 | 0.0 |


The figure draws up to 200 individual days per season with the mean profile and the P10-P90 band.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
plots_diurnal = []
for (season, mask, color) in
    [("Summer", summer_mask, :darkorange), ("Winter", winter_mask, :steelblue)]
    df_season = df_prof[mask, :]
    hh_vals = Matrix(df_season[!, HH_COLS_SOL])

    p = plot(legend = :topright, legendfontsize = 8)
    for i = 1:min(200, size(hh_vals, 1))
        plot!(
            p,
            HALF_HOURS,
            hh_vals[i, :],
            linewidth = 0.3,
            alpha = 0.15,
            color = color,
            label = "",
        )
    end

    mean_profile = vec(mean(hh_vals, dims = 1))
    plot!(p, HALF_HOURS, mean_profile, linewidth = 2.5, color = :black, label = "Mean")

    p10 = [quantile(hh_vals[:, j], 0.1) for j = 1:size(hh_vals, 2)]
    p90 = [quantile(hh_vals[:, j], 0.9) for j = 1:size(hh_vals, 2)]
    plot!(
        p,
        HALF_HOURS,
        p10,
        fillrange = p90,
        alpha = 0.3,
        color = color,
        label = "P10-P90",
        linewidth = 0,
    )

    plot!(
        p,
        title = "Bannerton_SAT $(season) ($(count(mask)) days)",
        ylabel = "Capacity Factor",
        ylim = (0, 1.05),
        xlabel = "Hour of day",
        grid = true,
        gridalpha = 0.3,
    )
    push!(plots_diurnal, p)
end
p_diu = plot(
    plots_diurnal...,
    layout = (2, 1),
    size = (1600, 1000),
    left_margin = 6Plots.mm,
    right_margin = 3Plots.mm,
    top_margin = 5Plots.mm,
    bottom_margin = 4Plots.mm,
)
plot!(p_diu, plot_title = "Solar 4006 — Diurnal Profiles: Summer vs Winter")
````

```@raw html
</details>
```

![](reference-trace-4006-fig-7.png)

## Victorian wind by month

The `wind_monthly_diurnal_profile` table gives the mean half-hourly profile at `DUNDWF1` for each calendar month, and the preview shows January.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
df_wind_prof = wind_4006["DUNDWF1"]

wind_monthly_diurnal_profile_rows = NamedTuple[]
for m = 1:12
    mask = df_wind_prof.Month .== m
    any(mask) || continue
    df_month = df_wind_prof[mask, :]
    for (hh, hh_col) in zip(HALF_HOURS, HH_COLS_WIND)
        push!(
            wind_monthly_diurnal_profile_rows,
            (
                location = "DUNDWF1",
                month = m,
                half_hour = hh,
                mean_cf = mean(df_month[!, hh_col]),
            ),
        )
    end
end

wind_monthly_diurnal_profile = DataFrame(wind_monthly_diurnal_profile_rows)
first(wind_monthly_diurnal_profile, 48)
````

```@raw html
</details>
```

| location | month | half_hour | mean_cf |
|:--|--:|--:|--:|
| DUNDWF1 | 1 | 0.5 | 0.310919 |
| DUNDWF1 | 1 | 1.0 | 0.309558 |
| DUNDWF1 | 1 | 1.5 | 0.309992 |
| DUNDWF1 | 1 | 2.0 | 0.308409 |
| DUNDWF1 | 1 | 2.5 | 0.305367 |
| DUNDWF1 | 1 | 3.0 | 0.305224 |
| DUNDWF1 | 1 | 3.5 | 0.305995 |
| DUNDWF1 | 1 | 4.0 | 0.308799 |
| DUNDWF1 | 1 | 4.5 | 0.312317 |
| DUNDWF1 | 1 | 5.0 | 0.310048 |
| DUNDWF1 | 1 | 5.5 | 0.303957 |
| DUNDWF1 | 1 | 6.0 | 0.299077 |
| DUNDWF1 | 1 | 6.5 | 0.286254 |
| DUNDWF1 | 1 | 7.0 | 0.273518 |
| DUNDWF1 | 1 | 7.5 | 0.273388 |
| DUNDWF1 | 1 | 8.0 | 0.283653 |
| DUNDWF1 | 1 | 8.5 | 0.283428 |
| DUNDWF1 | 1 | 9.0 | 0.282451 |
| DUNDWF1 | 1 | 9.5 | 0.283205 |
| DUNDWF1 | 1 | 10.0 | 0.284297 |
| DUNDWF1 | 1 | 10.5 | 0.28504 |
| DUNDWF1 | 1 | 11.0 | 0.282411 |
| DUNDWF1 | 1 | 11.5 | 0.283309 |
| DUNDWF1 | 1 | 12.0 | 0.28339 |
| DUNDWF1 | 1 | 12.5 | 0.287288 |
| DUNDWF1 | 1 | 13.0 | 0.293583 |
| DUNDWF1 | 1 | 13.5 | 0.300178 |
| DUNDWF1 | 1 | 14.0 | 0.305076 |
| DUNDWF1 | 1 | 14.5 | 0.309665 |
| DUNDWF1 | 1 | 15.0 | 0.314961 |
| DUNDWF1 | 1 | 15.5 | 0.325784 |
| DUNDWF1 | 1 | 16.0 | 0.343966 |
| DUNDWF1 | 1 | 16.5 | 0.357296 |
| DUNDWF1 | 1 | 17.0 | 0.371007 |
| DUNDWF1 | 1 | 17.5 | 0.3846 |
| DUNDWF1 | 1 | 18.0 | 0.401118 |
| DUNDWF1 | 1 | 18.5 | 0.406243 |
| DUNDWF1 | 1 | 19.0 | 0.41736 |
| DUNDWF1 | 1 | 19.5 | 0.414948 |
| DUNDWF1 | 1 | 20.0 | 0.41257 |
| DUNDWF1 | 1 | 20.5 | 0.399103 |
| DUNDWF1 | 1 | 21.0 | 0.391665 |
| DUNDWF1 | 1 | 21.5 | 0.369269 |
| DUNDWF1 | 1 | 22.0 | 0.355134 |
| DUNDWF1 | 1 | 22.5 | 0.34204 |
| DUNDWF1 | 1 | 23.0 | 0.331154 |
| DUNDWF1 | 1 | 23.5 | 0.320918 |
| DUNDWF1 | 1 | 24.0 | 0.316191 |


The `wind_monthly_mean_cf` table averages daily capacity factor by calendar month across the full trace, and the preview shows the first two years.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
daily_wind = daily_cf(df_wind_prof, HH_COLS_WIND)
wind_month_starts = [Date(year(d), month(d), 1) for d in df_wind_prof.datetime]
wind_month_summary = combine(
    groupby(DataFrame(month_start = wind_month_starts, cf = daily_wind), :month_start),
    :cf => mean => :mean_cf,
)

wind_monthly_mean_cf = DataFrame([
    (
        location = "DUNDWF1",
        month_start = Dates.format(row.month_start, "yyyy-mm-dd"),
        mean_cf = row.mean_cf,
    ) for row in eachrow(wind_month_summary)
])
first(wind_monthly_mean_cf, 24)
````

```@raw html
</details>
```

| location | month_start | mean_cf |
|:--|:--|--:|
| DUNDWF1 | 2024-07-01 | 0.632757 |
| DUNDWF1 | 2024-08-01 | 0.582657 |
| DUNDWF1 | 2024-09-01 | 0.427451 |
| DUNDWF1 | 2024-10-01 | 0.390287 |
| DUNDWF1 | 2024-11-01 | 0.333989 |
| DUNDWF1 | 2024-12-01 | 0.256684 |
| DUNDWF1 | 2025-01-01 | 0.238217 |
| DUNDWF1 | 2025-02-01 | 0.310401 |
| DUNDWF1 | 2025-03-01 | 0.300776 |
| DUNDWF1 | 2025-04-01 | 0.355824 |
| DUNDWF1 | 2025-05-01 | 0.459771 |
| DUNDWF1 | 2025-06-01 | 0.419686 |
| DUNDWF1 | 2025-07-01 | 0.530267 |
| DUNDWF1 | 2025-08-01 | 0.51671 |
| DUNDWF1 | 2025-09-01 | 0.37134 |
| DUNDWF1 | 2025-10-01 | 0.416739 |
| DUNDWF1 | 2025-11-01 | 0.440677 |
| DUNDWF1 | 2025-12-01 | 0.361783 |
| DUNDWF1 | 2026-01-01 | 0.318526 |
| DUNDWF1 | 2026-02-01 | 0.361456 |
| DUNDWF1 | 2026-03-01 | 0.374958 |
| DUNDWF1 | 2026-04-01 | 0.425556 |
| DUNDWF1 | 2026-05-01 | 0.45991 |
| DUNDWF1 | 2026-06-01 | 0.393556 |


The top panel shows the mean diurnal profile for each month, and the bottom panel shows daily capacity factor with the monthly mean.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
monthly_cf =
    combine(groupby(df_wind_prof, :Month), [col => mean => col for col in HH_COLS_WIND])

p_wind_month = plot(legend = false)
for m = 1:12
    if m in monthly_cf.Month
        row_idx = findfirst(==(m), monthly_cf.Month)
        vals = Vector(monthly_cf[row_idx, 2:49])
        plot!(
            p_wind_month,
            HALF_HOURS,
            vals,
            linewidth = 1,
            alpha = 0.8,
            label = "Month $m",
        )
    end
end
plot!(
    p_wind_month,
    title = "Wind 4006 — Mean Diurnal Profile by Month: DUNDWF1",
    ylabel = "Capacity Factor",
    ylim = (0, 1),
    grid = true,
    gridalpha = 0.3,
    legend = :topright,
    legendfontsize = 7,
    ncol = 4,
)

p_wind_daily = plot(
    df_wind_prof.datetime,
    daily_wind,
    linewidth = 0.3,
    alpha = 0.5,
    color = :steelblue,
    label = "",
    legend = false,
)
plot!(
    p_wind_daily,
    wind_month_summary.month_start,
    wind_month_summary.mean_cf,
    linewidth = 1.5,
    color = :darkblue,
    label = "",
)
plot!(
    p_wind_daily,
    title = "Wind 4006 — Daily & Monthly Mean CF: DUNDWF1",
    ylabel = "Capacity Factor",
    ylim = (0, 1),
    grid = true,
    gridalpha = 0.3,
)

plot(
    p_wind_month,
    p_wind_daily,
    layout = (2, 1),
    size = (1600, 900),
    left_margin = 6Plots.mm,
    right_margin = 3Plots.mm,
    top_margin = 5Plots.mm,
    bottom_margin = 4Plots.mm,
)
````

```@raw html
</details>
```

![](reference-trace-4006-fig-8.png)

## Annual capacity factor by financial year

Daily capacity factor at `Bannerton_SAT` and `DUNDWF1` is grouped into Australian financial years ending in June.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
annual_cf_by_fy_rows = NamedTuple[]
for (tech, loc, loaded, hh_cols) in (
    ("solar", "Bannerton_SAT", sol_4006, HH_COLS_SOL),
    ("wind", "DUNDWF1", wind_4006, HH_COLS_WIND),
)
    df = get(loaded, loc, nothing)
    df === nothing && continue
    grouped = DataFrame(fy = fy_year.(df.datetime), cf = daily_cf(df, hh_cols))
    for row in eachrow(combine(groupby(grouped, :fy), :cf => mean => :mean_cf))
        push!(
            annual_cf_by_fy_rows,
            (tech = tech, location = loc, financial_year = row.fy, mean_cf = row.mean_cf),
        )
    end
end

annual_cf_by_fy = DataFrame(annual_cf_by_fy_rows)
annual_cf_by_fy
````

```@raw html
</details>
```

| tech | location | financial_year | mean_cf |
|:--|:--|--:|--:|
| solar | Bannerton_SAT | 2024 | 0.171319 |
| solar | Bannerton_SAT | 2025 | 0.297388 |
| solar | Bannerton_SAT | 2026 | 0.297733 |
| solar | Bannerton_SAT | 2027 | 0.283699 |
| solar | Bannerton_SAT | 2028 | 0.282057 |
| solar | Bannerton_SAT | 2029 | 0.274396 |
| solar | Bannerton_SAT | 2030 | 0.289975 |
| solar | Bannerton_SAT | 2031 | 0.255611 |
| solar | Bannerton_SAT | 2032 | 0.274198 |
| solar | Bannerton_SAT | 2033 | 0.287621 |
| solar | Bannerton_SAT | 2034 | 0.274723 |
| solar | Bannerton_SAT | 2035 | 0.288487 |
| solar | Bannerton_SAT | 2036 | 0.277432 |
| solar | Bannerton_SAT | 2037 | 0.280485 |
| solar | Bannerton_SAT | 2038 | 0.290456 |
| solar | Bannerton_SAT | 2039 | 0.296413 |
| solar | Bannerton_SAT | 2040 | 0.295149 |
| solar | Bannerton_SAT | 2041 | 0.28462 |
| solar | Bannerton_SAT | 2042 | 0.282282 |
| solar | Bannerton_SAT | 2043 | 0.275654 |
| solar | Bannerton_SAT | 2044 | 0.288563 |
| solar | Bannerton_SAT | 2045 | 0.258825 |
| solar | Bannerton_SAT | 2046 | 0.275159 |
| solar | Bannerton_SAT | 2047 | 0.287679 |
| solar | Bannerton_SAT | 2048 | 0.274937 |
| solar | Bannerton_SAT | 2049 | 0.289397 |
| solar | Bannerton_SAT | 2050 | 0.280143 |
| solar | Bannerton_SAT | 2051 | 0.284045 |
| solar | Bannerton_SAT | 2052 | 0.300592 |
| wind | DUNDWF1 | 2024 | 0.645226 |
| wind | DUNDWF1 | 2025 | 0.384884 |
| wind | DUNDWF1 | 2026 | 0.399409 |
| wind | DUNDWF1 | 2027 | 0.419673 |
| wind | DUNDWF1 | 2028 | 0.390498 |
| wind | DUNDWF1 | 2029 | 0.373 |
| wind | DUNDWF1 | 2030 | 0.345239 |
| wind | DUNDWF1 | 2031 | 0.379052 |
| wind | DUNDWF1 | 2032 | 0.382921 |
| wind | DUNDWF1 | 2033 | 0.38554 |
| wind | DUNDWF1 | 2034 | 0.424437 |
| wind | DUNDWF1 | 2035 | 0.363684 |
| wind | DUNDWF1 | 2036 | 0.369277 |
| wind | DUNDWF1 | 2037 | 0.374024 |
| wind | DUNDWF1 | 2038 | 0.406603 |
| wind | DUNDWF1 | 2039 | 0.394251 |
| wind | DUNDWF1 | 2040 | 0.392789 |
| wind | DUNDWF1 | 2041 | 0.411623 |
| wind | DUNDWF1 | 2042 | 0.393033 |
| wind | DUNDWF1 | 2043 | 0.390258 |
| wind | DUNDWF1 | 2044 | 0.343069 |
| wind | DUNDWF1 | 2045 | 0.375079 |
| wind | DUNDWF1 | 2046 | 0.378997 |
| wind | DUNDWF1 | 2047 | 0.384508 |
| wind | DUNDWF1 | 2048 | 0.424584 |
| wind | DUNDWF1 | 2049 | 0.357804 |
| wind | DUNDWF1 | 2050 | 0.367271 |
| wind | DUNDWF1 | 2051 | 0.380433 |
| wind | DUNDWF1 | 2052 | 0.384275 |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
p_annual = plot(
    legend = true,
    size = (1800, 700),
    left_margin = 12Plots.mm,
    right_margin = 4Plots.mm,
    top_margin = 5Plots.mm,
    bottom_margin = 5Plots.mm,
)
for (tech, marker, color, label) in (
    ("solar", :circle, :darkorange, "Solar CF (Bannerton VIC)"),
    ("wind", :square, :darkblue, "Wind CF (DUNDWF1 VIC)"),
)
    tech_df = filter(row -> row.tech == tech, annual_cf_by_fy)
    nrow(tech_df) == 0 && continue
    plot!(
        p_annual,
        tech_df.financial_year,
        tech_df.mean_cf,
        marker = marker,
        color = color,
        linewidth = 2,
        markersize = 6,
        label = label,
    )
end
plot!(
    p_annual,
    xlabel = "Financial Year (ending)",
    ylabel = "Annual Mean Capacity Factor",
    title = "Trace 4006 — Annual Mean Capacity Factor by Financial Year",
    ylim = (0, 0.5),
    grid = true,
    gridalpha = 0.3,
)
````

```@raw html
</details>
```

![](reference-trace-4006-fig-9.png)

## Findings

- The mapping covers `28` financial years drawn from `13` historical labels.
- Historical year `2015` is used four times, and every other label is used twice.
- All five representative solar files and all five representative wind files load, and each holds `10,227` daily rows.
- Mean daily solar capacity factor across the five sites ranges from about `0.257` to `0.295`, and wind ranges from about `0.326` to `0.386`.
- The diurnal and monthly profiles show time structure that one annual mean does not capture.

A difference between the near-term and far-term groups reflects which historical years each group reuses.
It is not a climate trend, and planning year is not an independent weather dimension.

## Limitations

- One site per state is a sample, not a state-wide renewable portfolio, and the page does not quantify spatial smoothing.
- Group averages can hide adverse days and differences between the historical years in each group.
- Capacity-factor traces describe availability, not realised generation, dispatch, or adequacy.

## Using trace 4006

Report the selected location, the planning year, and its mapped historical year whenever trace `4006` is used.
Studies that depend on spatial diversity or adverse renewable conditions should test additional sites and the constituent historical years directly.
