```@meta
EditURL = "../../../../literate/isp2024/analysis/historical_trace_years.jl"
```

# 2024 ISP: Historical trace-year comparison

A single reference year can conceal interannual variation in renewable availability.
The analysis compares the 2024 ISP historical solar and wind trace archive across 2011-2023.

## Trace-year coverage

| Item | Definition |
|---|---|
| Solar location | `Bannerton_SAT` in Victoria |
| Wind location | `DUNDWF1` in Victoria |
| Historical years | 2011-2023 |
| Seasonal summaries | Summer (Dec-Feb) and winter (Jun-Aug) daily mean capacity factor |
| Solar low-output metric | Summer-day midday maximum capacity factor below `0.05` |
| Wind low-output metric | Summer daily mean capacity factor below `0.05` |
| Units | Capacity factor in per unit |

The results describe these two locations, not every Victorian renewable resource.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using Statistics
using ParseISP
using Plots
using StatsPlots

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")

TRACES = joinpath(download_root, "Traces")
YEARS = 2011:2023
HH_COLS_SOL = [lpad(i, 2, '0') for i = 1:48]
HH_COLS_WIND = [lpad(i, 2, '0') for i = 1:48]
MIDDAY_COLS = string.(24:35)  # hours 12-18
SOLAR_LOC = "Bannerton_SAT"  # VIC solar
WIND_LOC = "DUNDWF1"         # VIC wind

function load_location_all_years(tech, location, years)
    dfs = Dict{Int,DataFrame}()
    for yr in years
        file = joinpath(TRACES, "$(tech)_$(yr)", "$(location)_RefYear$(yr).csv")
        if ParseISP._source_trace_present(file)
            df = ParseISP._read_source_trace(file)
            df.datetime = Date.(df.Year, df.Month, df.Day)
            dfs[yr] = df
        end
    end
    return dfs
end

row_mean(df::DataFrame, cols) = [mean(row[col] for col in cols) for row in eachrow(df)]
row_max(df::DataFrame, cols) = [maximum(row[col] for col in cols) for row in eachrow(df)]
````

```@raw html
</details>
```

## Historical trace ensemble

`Bannerton_SAT` (solar) and `DUNDWF1` (wind) are loaded for every historical reference year in `YEARS`.
AEMO describes a rolling reference-year approach in which a 14-year historical sequence repeats across the planning horizon ([2024 ISP PLEXOS Model Instructions, p. 5](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=5)).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
sol_years = load_location_all_years("solar", SOLAR_LOC, YEARS)
wind_years = load_location_all_years("wind", WIND_LOC, YEARS)

````

```@raw html
</details>
```

## Annual and seasonal variability

Summer (Dec-Feb) and winter (Jun-Aug) daily mean capacity factors are summarised separately for each year, so season-to-season and year-to-year variation stay apart.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
seasonal_cf_rows = NamedTuple[]
for (tech, loc, hh_cols, data) in (
    ("solar", SOLAR_LOC, HH_COLS_SOL, sol_years),
    ("wind", WIND_LOC, HH_COLS_WIND, wind_years),
)
    for yr in sort(collect(keys(data)))
        df = data[yr]
        summer_mask = in.(df.Month, Ref((12, 1, 2)))
        if any(summer_mask)
            vals = row_mean(df[summer_mask, :], hh_cols)
            push!(
                seasonal_cf_rows,
                (
                    tech = tech,
                    location = loc,
                    season = "Summer",
                    year = yr,
                    n_days = length(vals),
                    mean_cf = mean(vals),
                    std_cf = std(vals),
                    min_cf = minimum(vals),
                    max_cf = maximum(vals),
                ),
            )
        end
        winter_mask = in.(df.Month, Ref((6, 7, 8)))
        if any(winter_mask)
            vals = row_mean(df[winter_mask, :], hh_cols)
            push!(
                seasonal_cf_rows,
                (
                    tech = tech,
                    location = loc,
                    season = "Winter",
                    year = yr,
                    n_days = length(vals),
                    mean_cf = mean(vals),
                    std_cf = std(vals),
                    min_cf = minimum(vals),
                    max_cf = maximum(vals),
                ),
            )
        end
    end
end
seasonal_cf_by_year = DataFrame(seasonal_cf_rows)
seasonal_cf_by_year
````

```@raw html
</details>
```

| tech | location | season | year | n_days | mean_cf | std_cf | min_cf | max_cf |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|
| solar | Bannerton_SAT | Summer | 2011 | 3068 | 0.361699 | 0.138521 | 0.0145063 | 0.499403 |
| solar | Bannerton_SAT | Winter | 2011 | 3128 | 0.156857 | 0.0585027 | 0.0095789 | 0.320306 |
| solar | Bannerton_SAT | Summer | 2012 | 3068 | 0.38577 | 0.113911 | 0.0311683 | 0.498795 |
| solar | Bannerton_SAT | Winter | 2012 | 3128 | 0.161978 | 0.07666 | 0.0242685 | 0.323715 |
| solar | Bannerton_SAT | Summer | 2013 | 3068 | 0.404471 | 0.114939 | 0.0175779 | 0.500016 |
| solar | Bannerton_SAT | Winter | 2013 | 3128 | 0.164595 | 0.0668842 | 0.0145248 | 0.330601 |
| solar | Bannerton_SAT | Summer | 2014 | 3068 | 0.395343 | 0.118064 | 0.0167056 | 0.499387 |
| solar | Bannerton_SAT | Winter | 2014 | 3128 | 0.160146 | 0.0655081 | 0.0164728 | 0.317032 |
| solar | Bannerton_SAT | Summer | 2015 | 3068 | 0.394685 | 0.118126 | 0.0329821 | 0.500514 |
| solar | Bannerton_SAT | Winter | 2015 | 3128 | 0.182758 | 0.0753149 | 0.00962398 | 0.310632 |
| solar | Bannerton_SAT | Summer | 2016 | 3068 | 0.393496 | 0.0995262 | 0.110095 | 0.494742 |
| solar | Bannerton_SAT | Winter | 2016 | 3128 | 0.143875 | 0.071287 | 0.0195337 | 0.326874 |
| solar | Bannerton_SAT | Summer | 2017 | 3068 | 0.382376 | 0.116568 | 0.0515059 | 0.496493 |
| solar | Bannerton_SAT | Winter | 2017 | 3128 | 0.167887 | 0.0709157 | 0.00995626 | 0.307574 |
| solar | Bannerton_SAT | Summer | 2018 | 3068 | 0.385712 | 0.109853 | 0.0689566 | 0.495107 |
| solar | Bannerton_SAT | Winter | 2018 | 3128 | 0.17432 | 0.0696596 | 0.011263 | 0.329645 |
| solar | Bannerton_SAT | Summer | 2019 | 3068 | 0.404872 | 0.089915 | 0.0890162 | 0.497658 |
| solar | Bannerton_SAT | Winter | 2019 | 3128 | 0.185259 | 0.061902 | 0.0205672 | 0.312467 |
| solar | Bannerton_SAT | Summer | 2020 | 3068 | 0.403192 | 0.0968427 | 0.0773021 | 0.492177 |
| solar | Bannerton_SAT | Winter | 2020 | 3128 | 0.184591 | 0.0654046 | 0.0483061 | 0.330894 |
| solar | Bannerton_SAT | Summer | 2021 | 3068 | 0.409647 | 0.104105 | 0.0689535 | 0.49997 |
| solar | Bannerton_SAT | Winter | 2021 | 3128 | 0.16638 | 0.075526 | 0.0169242 | 0.337331 |
| solar | Bannerton_SAT | Summer | 2022 | 3068 | 0.410353 | 0.0854116 | 0.158083 | 0.498602 |
| solar | Bannerton_SAT | Winter | 2022 | 3128 | 0.161973 | 0.0652057 | 0.0323292 | 0.315824 |
| solar | Bannerton_SAT | Summer | 2023 | 3068 | 0.426174 | 0.0863665 | 0.0907033 | 0.498261 |
| solar | Bannerton_SAT | Winter | 2023 | 3128 | 0.156571 | 0.066205 | 0.0323292 | 0.335218 |
| wind | DUNDWF1 | Summer | 2011 | 3068 | 0.307114 | 0.218651 | 0.020218 | 0.906974 |
| wind | DUNDWF1 | Winter | 2011 | 3128 | 0.464632 | 0.316575 | 0.00478592 | 0.942749 |
| wind | DUNDWF1 | Summer | 2012 | 3068 | 0.347821 | 0.200946 | 0.0419995 | 0.882836 |
| wind | DUNDWF1 | Winter | 2012 | 3128 | 0.452188 | 0.298884 | 0.0172527 | 0.959405 |
| wind | DUNDWF1 | Summer | 2013 | 3068 | 0.323963 | 0.194376 | 0.0140656 | 0.905229 |
| wind | DUNDWF1 | Winter | 2013 | 3128 | 0.435014 | 0.277966 | 0.00430331 | 0.945294 |
| wind | DUNDWF1 | Summer | 2014 | 3068 | 0.337852 | 0.2068 | 0.0472683 | 0.884263 |
| wind | DUNDWF1 | Winter | 2014 | 3128 | 0.538876 | 0.309664 | 0.00746108 | 0.96303 |
| wind | DUNDWF1 | Summer | 2015 | 3068 | 0.305119 | 0.183961 | 0.0250786 | 0.769095 |
| wind | DUNDWF1 | Winter | 2015 | 3128 | 0.392061 | 0.312063 | 0.00216577 | 0.961626 |
| wind | DUNDWF1 | Summer | 2016 | 3068 | 0.283479 | 0.187852 | 0.0494088 | 0.773467 |
| wind | DUNDWF1 | Winter | 2016 | 3128 | 0.446856 | 0.279113 | 0.00287329 | 0.955865 |
| wind | DUNDWF1 | Summer | 2017 | 3068 | 0.296865 | 0.215863 | 0.0357853 | 0.922245 |
| wind | DUNDWF1 | Winter | 2017 | 3128 | 0.428238 | 0.305132 | 0.00105192 | 0.959308 |
| wind | DUNDWF1 | Summer | 2018 | 3068 | 0.305462 | 0.200279 | 0.0543059 | 0.825952 |
| wind | DUNDWF1 | Winter | 2018 | 3128 | 0.486458 | 0.312867 | 0.0184536 | 0.962258 |
| wind | DUNDWF1 | Summer | 2019 | 3068 | 0.26196 | 0.189033 | 0.0309094 | 0.91107 |
| wind | DUNDWF1 | Winter | 2019 | 3128 | 0.543819 | 0.320272 | 0.0214145 | 0.947504 |
| wind | DUNDWF1 | Summer | 2020 | 3068 | 0.344116 | 0.218582 | 0.0156713 | 0.917512 |
| wind | DUNDWF1 | Winter | 2020 | 3128 | 0.473608 | 0.324444 | 0.00307133 | 0.957016 |
| wind | DUNDWF1 | Summer | 2021 | 3068 | 0.368448 | 0.201206 | 0.0474335 | 0.952007 |
| wind | DUNDWF1 | Winter | 2021 | 3128 | 0.435217 | 0.292918 | 0.0109802 | 0.955953 |
| wind | DUNDWF1 | Summer | 2022 | 3068 | 0.355404 | 0.181833 | 0.0125 | 0.793673 |
| wind | DUNDWF1 | Winter | 2022 | 3128 | 0.543756 | 0.273844 | 0.00704862 | 0.955128 |
| wind | DUNDWF1 | Summer | 2023 | 3068 | 0.321152 | 0.192413 | 0.0375621 | 0.781755 |
| wind | DUNDWF1 | Winter | 2023 | 3128 | 0.465627 | 0.276335 | 0.00101312 | 0.960851 |


## How annual capacity factor varies by year

The annual mean shows the size of the year-to-year variation.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
annual_cf_rows = NamedTuple[]
for (tech, loc, hh_cols, data) in (
    ("solar", SOLAR_LOC, HH_COLS_SOL, sol_years),
    ("wind", WIND_LOC, HH_COLS_WIND, wind_years),
)
    for yr in sort(collect(keys(data)))
        vals = row_mean(data[yr], hh_cols)
        push!(
            annual_cf_rows,
            (tech = tech, location = loc, year = yr, mean_cf = mean(vals)),
        )
    end
end
annual_cf_by_year = DataFrame(annual_cf_rows)
annual_cf_by_year
````

```@raw html
</details>
```

| tech | location | year | mean_cf |
|:--|:--|--:|--:|
| solar | Bannerton_SAT | 2011 | 0.257362 |
| solar | Bannerton_SAT | 2012 | 0.274037 |
| solar | Bannerton_SAT | 2013 | 0.287337 |
| solar | Bannerton_SAT | 2014 | 0.274026 |
| solar | Bannerton_SAT | 2015 | 0.29051 |
| solar | Bannerton_SAT | 2016 | 0.28018 |
| solar | Bannerton_SAT | 2017 | 0.280107 |
| solar | Bannerton_SAT | 2018 | 0.289739 |
| solar | Bannerton_SAT | 2019 | 0.296915 |
| solar | Bannerton_SAT | 2020 | 0.297859 |
| solar | Bannerton_SAT | 2021 | 0.284485 |
| solar | Bannerton_SAT | 2022 | 0.281107 |
| solar | Bannerton_SAT | 2023 | 0.276166 |
| wind | DUNDWF1 | 2011 | 0.361648 |
| wind | DUNDWF1 | 2012 | 0.390979 |
| wind | DUNDWF1 | 2013 | 0.374104 |
| wind | DUNDWF1 | 2014 | 0.421323 |
| wind | DUNDWF1 | 2015 | 0.363535 |
| wind | DUNDWF1 | 2016 | 0.362167 |
| wind | DUNDWF1 | 2017 | 0.375569 |
| wind | DUNDWF1 | 2018 | 0.395895 |
| wind | DUNDWF1 | 2019 | 0.394096 |
| wind | DUNDWF1 | 2020 | 0.412785 |
| wind | DUNDWF1 | 2021 | 0.401134 |
| wind | DUNDWF1 | 2022 | 0.404672 |
| wind | DUNDWF1 | 2023 | 0.369846 |


## Near-zero-output frequency

Solar counts summer days whose midday maximum is below the threshold, and wind counts summer days whose daily mean is below it, so the two percentages measure different events.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
low_output_days_rows = NamedTuple[]
for yr in sort(collect(keys(sol_years)))
    df = sol_years[yr]
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    any(summer_mask) || continue
    summer = df[summer_mask, :]
    midday_max = row_max(summer, MIDDAY_COLS)
    n_low = count(<(0.05), midday_max)
    n_total = length(midday_max)
    push!(
        low_output_days_rows,
        (
            tech = "solar",
            location = SOLAR_LOC,
            year = yr,
            metric = "midday_max_cf",
            threshold = 0.05,
            n_low = n_low,
            n_total = n_total,
            low_percent = 100 * n_low / n_total,
        ),
    )
end
for yr in sort(collect(keys(wind_years)))
    df = wind_years[yr]
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    any(summer_mask) || continue
    summer = df[summer_mask, :]
    daily = row_mean(summer, HH_COLS_WIND)
    n_low = count(<(0.05), daily)
    n_total = length(daily)
    push!(
        low_output_days_rows,
        (
            tech = "wind",
            location = WIND_LOC,
            year = yr,
            metric = "daily_mean_cf",
            threshold = 0.05,
            n_low = n_low,
            n_total = n_total,
            low_percent = 100 * n_low / n_total,
        ),
    )
end
low_output_days_by_year = DataFrame(low_output_days_rows)
low_output_days_by_year
````

```@raw html
</details>
```

| tech | location | year | metric | threshold | n_low | n_total | low_percent |
|:--|:--|--:|:--|--:|--:|--:|--:|
| solar | Bannerton_SAT | 2011 | midday_max_cf | 0.05 | 34 | 3068 | 1.10821 |
| solar | Bannerton_SAT | 2012 | midday_max_cf | 0.05 | 0 | 3068 | 0.0 |
| solar | Bannerton_SAT | 2013 | midday_max_cf | 0.05 | 0 | 3068 | 0.0 |
| solar | Bannerton_SAT | 2014 | midday_max_cf | 0.05 | 0 | 3068 | 0.0 |
| solar | Bannerton_SAT | 2015 | midday_max_cf | 0.05 | 0 | 3068 | 0.0 |
| solar | Bannerton_SAT | 2016 | midday_max_cf | 0.05 | 0 | 3068 | 0.0 |
| solar | Bannerton_SAT | 2017 | midday_max_cf | 0.05 | 0 | 3068 | 0.0 |
| solar | Bannerton_SAT | 2018 | midday_max_cf | 0.05 | 0 | 3068 | 0.0 |
| solar | Bannerton_SAT | 2019 | midday_max_cf | 0.05 | 0 | 3068 | 0.0 |
| solar | Bannerton_SAT | 2020 | midday_max_cf | 0.05 | 0 | 3068 | 0.0 |
| solar | Bannerton_SAT | 2021 | midday_max_cf | 0.05 | 0 | 3068 | 0.0 |
| solar | Bannerton_SAT | 2022 | midday_max_cf | 0.05 | 0 | 3068 | 0.0 |
| solar | Bannerton_SAT | 2023 | midday_max_cf | 0.05 | 0 | 3068 | 0.0 |
| wind | DUNDWF1 | 2011 | daily_mean_cf | 0.05 | 195 | 3068 | 6.35593 |
| wind | DUNDWF1 | 2012 | daily_mean_cf | 0.05 | 15 | 3068 | 0.488918 |
| wind | DUNDWF1 | 2013 | daily_mean_cf | 0.05 | 68 | 3068 | 2.21643 |
| wind | DUNDWF1 | 2014 | daily_mean_cf | 0.05 | 5 | 3068 | 0.162973 |
| wind | DUNDWF1 | 2015 | daily_mean_cf | 0.05 | 26 | 3068 | 0.847458 |
| wind | DUNDWF1 | 2016 | daily_mean_cf | 0.05 | 34 | 3068 | 1.10821 |
| wind | DUNDWF1 | 2017 | daily_mean_cf | 0.05 | 165 | 3068 | 5.3781 |
| wind | DUNDWF1 | 2018 | daily_mean_cf | 0.05 | 0 | 3068 | 0.0 |
| wind | DUNDWF1 | 2019 | daily_mean_cf | 0.05 | 112 | 3068 | 3.65059 |
| wind | DUNDWF1 | 2020 | daily_mean_cf | 0.05 | 50 | 3068 | 1.62973 |
| wind | DUNDWF1 | 2021 | daily_mean_cf | 0.05 | 26 | 3068 | 0.847458 |
| wind | DUNDWF1 | 2022 | daily_mean_cf | 0.05 | 23 | 3068 | 0.749674 |
| wind | DUNDWF1 | 2023 | daily_mean_cf | 0.05 | 25 | 3068 | 0.814863 |


## How wide is the annual capacity-factor range?

The spread of annual mean capacity factor across the years uses the population standard deviation (dividing by `n`), and `std_cf` in the seasonal table uses the sample standard deviation (`n-1`).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
variability_rows = NamedTuple[]
for (tech, loc, hh_cols, data) in (
    ("solar", SOLAR_LOC, HH_COLS_SOL, sol_years),
    ("wind", WIND_LOC, HH_COLS_WIND, wind_years),
)
    vals = [mean(row_mean(data[yr], hh_cols)) for yr in sort(collect(keys(data)))]
    push!(
        variability_rows,
        (
            tech = tech,
            location = loc,
            mean_annual_cf = mean(vals),
            std_annual_cf = std(vals; corrected = false),
            min_annual_cf = minimum(vals),
            max_annual_cf = maximum(vals),
        ),
    )
end
annual_cf_variability_summary = DataFrame(variability_rows)
annual_cf_variability_summary
````

```@raw html
</details>
```

| tech | location | mean_annual_cf | std_annual_cf | min_annual_cf | max_annual_cf |
|:--|:--|--:|--:|--:|--:|
| solar | Bannerton_SAT | 0.282295 | 0.0104352 | 0.257362 | 0.297859 |
| wind | DUNDWF1 | 0.38675 | 0.019416 | 0.361648 | 0.421323 |


## Seasonal distributions by historical year

Each panel shows the daily mean capacity factor of one season and technology, one box per historical year.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
summer_cfs_sol = Dict()
summer_cfs_wind = Dict()
winter_cfs_sol = Dict()
winter_cfs_wind = Dict()

for yr in sort(collect(keys(sol_years)))
    df = sol_years[yr]
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    winter_mask = in.(df.Month, Ref((6, 7, 8)))
    if any(summer_mask)
        summer_cfs_sol[yr] =
            [mean(skipmissing(Vector(df[i, HH_COLS_SOL]))) for i in findall(summer_mask)]
    end
    if any(winter_mask)
        winter_cfs_sol[yr] =
            [mean(skipmissing(Vector(df[i, HH_COLS_SOL]))) for i in findall(winter_mask)]
    end
end

for yr in sort(collect(keys(wind_years)))
    df = wind_years[yr]
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    winter_mask = in.(df.Month, Ref((6, 7, 8)))
    if any(summer_mask)
        summer_cfs_wind[yr] =
            [mean(skipmissing(Vector(df[i, HH_COLS_WIND]))) for i in findall(summer_mask)]
    end
    if any(winter_mask)
        winter_cfs_wind[yr] =
            [mean(skipmissing(Vector(df[i, HH_COLS_WIND]))) for i in findall(winter_mask)]
    end
end

yrs_sol_summer = sort(collect(keys(summer_cfs_sol)))
yrs_wind_summer = sort(collect(keys(summer_cfs_wind)))
yrs_sol_winter = sort(collect(keys(winter_cfs_sol)))
yrs_wind_winter = sort(collect(keys(winter_cfs_wind)))

function long_form(cf_dict, years)
    labels = String[]
    values = Float64[]
    for yr in years
        for v in cf_dict[yr]
            push!(labels, string(yr))
            push!(values, v)
        end
    end
    return DataFrame(labels = labels, values = values)
end

p1 = @df long_form(summer_cfs_sol, yrs_sol_summer) boxplot(
    :labels,
    :values,
    legend = false,
    fillalpha = 0.3,
    color = :darkorange,
    title = "Solar $(SOLAR_LOC) — Summer Daily Mean CF by Year",
    ylabel = "Daily Mean Capacity Factor",
    ylim = (0, 1),
)
p2 = @df long_form(summer_cfs_wind, yrs_wind_summer) boxplot(
    :labels,
    :values,
    legend = false,
    fillalpha = 0.3,
    color = :steelblue,
    title = "Wind $(WIND_LOC) — Summer Daily Mean CF by Year",
    ylabel = "Daily Mean Capacity Factor",
    ylim = (0, 1),
)
p3 = @df long_form(winter_cfs_sol, yrs_sol_winter) boxplot(
    :labels,
    :values,
    legend = false,
    fillalpha = 0.3,
    color = :darkorange,
    title = "Solar $(SOLAR_LOC) — Winter Daily Mean CF by Year",
    ylabel = "Daily Mean Capacity Factor",
    ylim = (0, 1),
)
p4 = @df long_form(winter_cfs_wind, yrs_wind_winter) boxplot(
    :labels,
    :values,
    legend = false,
    fillalpha = 0.3,
    color = :steelblue,
    title = "Wind $(WIND_LOC) — Winter Daily Mean CF by Year",
    ylabel = "Daily Mean Capacity Factor",
    ylim = (0, 1),
)

plot(
    p1,
    p2,
    p3,
    p4,
    layout = (2, 2),
    size = (1400, 1000),
    left_margin = 8Plots.mm,
    bottom_margin = 8Plots.mm,
)
````

```@raw html
</details>
```

![](historical-trace-year-comparison-fig-1.png)

## Annual capacity factor across historical years

One point per historical year and technology.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
p_trend = plot(
    legend = true,
    size = (1200, 600),
    left_margin = 8Plots.mm,
    bottom_margin = 8Plots.mm,
)

annual_means_sol = []
yrs_list_sol = []
for yr in sort(collect(keys(sol_years)))
    df = sol_years[yr]
    daily = [mean(skipmissing(Vector(df[i, HH_COLS_SOL]))) for i = 1:nrow(df)]
    push!(annual_means_sol, mean(daily))
    push!(yrs_list_sol, yr)
end
plot!(
    p_trend,
    yrs_list_sol,
    annual_means_sol,
    marker = :circle,
    color = :darkorange,
    linewidth = 2,
    markersize = 8,
    label = "Solar $(SOLAR_LOC)",
)

annual_means_wind = []
yrs_list_wind = []
for yr in sort(collect(keys(wind_years)))
    df = wind_years[yr]
    daily = [mean(skipmissing(Vector(df[i, HH_COLS_WIND]))) for i = 1:nrow(df)]
    push!(annual_means_wind, mean(daily))
    push!(yrs_list_wind, yr)
end
plot!(
    p_trend,
    yrs_list_wind,
    annual_means_wind,
    marker = :square,
    color = :steelblue,
    linewidth = 2,
    markersize = 8,
    label = "Wind $(WIND_LOC)",
)

plot!(
    p_trend,
    xlabel = "Reference Year",
    ylabel = "Annual Mean Capacity Factor",
    title = "Annual Mean CF: Solar ($(SOLAR_LOC)) vs Wind ($(WIND_LOC))",
    grid = true,
    gridalpha = 0.3,
)
````

```@raw html
</details>
```

![](historical-trace-year-comparison-fig-2.png)

## Near-zero-output frequency by historical year

The low-output days above as a share of each year's summer days, labelled with the day count.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
sol_low = Dict()
wind_low = Dict()
sol_low_counts = Dict()
wind_low_counts = Dict()

for yr in sort(collect(keys(sol_years)))
    df = sol_years[yr]
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    if any(summer_mask)
        summer = df[summer_mask, :]
        midday_max =
            [maximum(skipmissing(Vector(summer[i, MIDDAY_COLS]))) for i = 1:nrow(summer)]
        n_low = count(<(0.05), midday_max)
        n_total = length(midday_max)
        sol_low[yr] = 100 * n_low / n_total
        sol_low_counts[yr] = n_low
    end
end

for yr in sort(collect(keys(wind_years)))
    df = wind_years[yr]
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    if any(summer_mask)
        summer = df[summer_mask, :]
        daily = [mean(skipmissing(Vector(summer[i, HH_COLS_WIND]))) for i = 1:nrow(summer)]
        n_low = count(<(0.05), daily)
        n_total = length(daily)
        wind_low[yr] = 100 * n_low / n_total
        wind_low_counts[yr] = n_low
    end
end

yrs_sol_low = sort(collect(keys(sol_low)))
yrs_wind_low = sort(collect(keys(wind_low)))
sol_low_values = [sol_low[yr] for yr in yrs_sol_low]
wind_low_values = [wind_low[yr] for yr in yrs_wind_low]
sol_label_offset = max(0.15, 0.025 * maximum(sol_low_values))
wind_label_offset = max(0.15, 0.025 * maximum(wind_low_values))

p_low1 = bar(
    string.(yrs_sol_low),
    sol_low_values,
    color = :darkorange,
    alpha = 0.7,
    legend = false,
    title = "Solar $(SOLAR_LOC) — % Summer Days with Midday Max CF < 0.05",
    ylabel = "% of Summer Days",
    ylim = (0, maximum(sol_low_values) + 2 * sol_label_offset),
)
p_low2 = bar(
    string.(yrs_wind_low),
    wind_low_values,
    color = :steelblue,
    alpha = 0.7,
    legend = false,
    title = "Wind $(WIND_LOC) — % Summer Days with Daily Mean CF < 0.05",
    ylabel = "% of Summer Days",
    ylim = (0, maximum(wind_low_values) + 2 * wind_label_offset),
)

for (idx, yr) in enumerate(yrs_sol_low)
    annotate!(
        p_low1,
        idx,
        sol_low_values[idx] + sol_label_offset,
        text(string(sol_low_counts[yr]), 8, :center),
    )
end
for (idx, yr) in enumerate(yrs_wind_low)
    annotate!(
        p_low2,
        idx,
        wind_low_values[idx] + wind_label_offset,
        text(string(wind_low_counts[yr]), 8, :center),
    )
end

plot(
    p_low1,
    p_low2,
    layout = (1, 2),
    size = (1800, 600),
    left_margin = 10Plots.mm,
    bottom_margin = 10Plots.mm,
    top_margin = 20Plots.mm,
)
````

```@raw html
</details>
```

![](historical-trace-year-comparison-fig-3.png)

## Findings

- Both locations have traces for all thirteen historical years.
- Annual mean solar capacity factor ranges from `0.257362` to `0.297859`, a spread of about `4.05` percentage points.
- Annual mean wind capacity factor ranges from `0.361648` to `0.421323`, a spread of about `5.97` percentage points.
- The low-output tables show adverse years that an all-year average hides, and [2024 ISP: Seasonal renewable extremes](@ref) gives the worst summer day of each year.

The choice of historical year changes a study's renewable availability.
A study sensitive to renewable droughts or extremes tests several historical years and reports the location and metric, and reference trace `4006` does not replace that test.

## Limitations

- Each technology has one Victorian location, so the results do not show geographic smoothing.
- The traces say nothing about dispatch, energy shortfall, or adequacy risk.
