```@meta
EditURL = "../../../../literate/isp2024/analysis/solar_and_wind_by_reference_year.jl"
```

# 2024 ISP: Solar and wind by reference year

The solar and wind traces repeat the weather of past financial years, so the reference year of a study decides how much energy its solar and wind farms can produce.
With the weather of FY2010–11 (`reftrace = [2011]`), for example, the solar zones in Queensland have an average capacity factor of 24%, compared with 31% for FY2019–20 (`reftrace = [2020]`).
The reference year also decides how low this output falls for several days in a row: an equal mix of solar and wind in Victoria has an average capacity factor of 10% in the lowest 7 days of FY2016–17, compared with 16% in the lowest 7 days of FY2012–13.
Solar and wind output is also different on the hottest days of each summer, when many generators and lines have a lower limit.

AEMO publishes solar profiles for panels with single-axis tracking (`SAT`) and onshore wind profiles for the sites with the best wind (`WH`, or "Wind High" in the workbook) for its renewable energy zones (REZs), and for the areas outside the zones in NSW and VIC.
The results below are averages of all these profiles in a region, with the same weight for each one.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using ParseISP
using Plots
using Statistics

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")

REFERENCE_YEARS = 2011:2023
REGIONS = ["QLD", "NSW", "VIC", "SA", "TAS"]
REGION_OF_ZONE = Dict('Q' => "QLD", 'N' => "NSW", 'V' => "VIC", 'S' => "SA", 'T' => "TAS")
ZONE_PROFILE = Dict("Solar" => r"^REZ_([QNVST])\d+_.*_SAT$", "Wind" => r"^([QNVST])\d+_WH_")
HALF_HOURS = [lpad(index, 2, '0') for index = 1:48]
````

```@raw html
</details>
```

## Annual output of each reference year

> "Capacity factors depend on the reference year modelled and are presented below for reference years where data is available." (2024 inputs workbook, [`Capacity Factors!B3`](../reference/sources/inputs_and_assumptions/capacity-factors.md))

The worksheet leaves out a zone where the build limit of the technology is 0 MW (`Capacity Factors!B5`), and the averages in the figure include these zones.
AEMO's 2024 ISP traces move the days of a reference year to match the days of the week of each financial year ([Demand](../../../editions/isp2024.md#Demand)), so the average output of one reference year also changes between financial years.
The averages in this section therefore use all 28 financial years of the 2024 ISP schedules, FY2024–25 to FY2051–52.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
FINANCIAL_YEARS = 2024:2051
function regional_profiles(technology, reference_year)
    trace = "$(lowercase(technology))_$(reference_year).parquet"
    table = ParseISP._read_trace_parquet(
        joinpath(download_root, "Traces", trace);
        target_years = first(FINANCIAL_YEARS):(last(FINANCIAL_YEARS)+1),
    )
    zones = table[occursin.(ZONE_PROFILE[technology], table.site_id), :]
    zones.date = Date.(zones.Year, zones.Month, zones.Day)
    zones.region = map(zones.site_id) do site
        REGION_OF_ZONE[only(only(match(ZONE_PROFILE[technology], site).captures))]
    end
    regions = combine(groupby(zones, [:region, :date]), HALF_HOURS .=> mean .=> HALF_HOURS)
    regions.financial_year = ParseISP.financial_year_start_year.(DateTime.(regions.date))
    regions.reference_year .= reference_year
    return filter(:financial_year => in(FINANCIAL_YEARS), regions)
end

profiles = Dict(
    technology => reduce(vcat, regional_profiles.(technology, REFERENCE_YEARS)) for
    technology in ("Solar", "Wind")
)

function annual_capacity_factors(technology)
    table = profiles[technology]
    table.daily = 100 .* mean(eachcol(table[!, HALF_HOURS]))
    annual = combine(groupby(table, [:region, :reference_year]), :daily => mean => :value)
    return Dict(
        region => sort(annual[annual.region .== region, :], :reference_year).value for
        region in REGIONS
    )
end
annual = Dict(name => annual_capacity_factors(name) for name in ("Solar", "Wind"))

REGION_COLORS = Dict(REGIONS .=> ["#257de0", "#f47230", "#00b894", "#f2a600", "#ee7fac"])
function annual_panel(technology)
    panel = plot(;
        title = technology,
        titlefontsize = 11,
        ylabel = "Capacity factor (%)",
        xticks = REFERENCE_YEARS,
        legend = :outerright,
        foreground_color_legend = nothing,
        gridalpha = 0.08,
    )
    for region in REGIONS
        plot!(
            panel,
            REFERENCE_YEARS,
            annual[technology][region];
            color = REGION_COLORS[region],
            linewidth = 2,
            marker = :circle,
            markerstrokewidth = 0,
            label = region,
        )
    end
    return panel
end
plot(
    annual_panel("Solar"),
    plot!(annual_panel("Wind"); xlabel = "Reference year (financial year ending)");
    layout = (2, 1),
    size = (1000, 800),
    left_margin = 6Plots.mm,
)
````

```@raw html
</details>
```

![](solar-and-wind-by-reference-year-fig-1.png)

The table gives the lowest and the highest reference year of each region, and compares 2011 with the average of all 13 reference years.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rows = NamedTuple[]
for technology in ("Solar", "Wind"), region in REGIONS
    values = annual[technology][region]
    push!(
        rows,
        (
            technology,
            region,
            average = round(mean(values); digits = 1),
            lowest = round(minimum(values); digits = 1),
            lowest_year = REFERENCE_YEARS[argmin(values)],
            highest = round(maximum(values); digits = 1),
            highest_year = REFERENCE_YEARS[argmax(values)],
            year_2011 = round(Int, 100 * (first(values) / mean(values) - 1)),
        ),
    )
end
annual_table = DataFrame(rows)
solar_table, wind_table = groupby(annual_table, :technology)
rename(
    annual_table,
    [
        "Technology",
        "Region",
        "Average (%)",
        "Lowest (%)",
        "Lowest year",
        "Highest (%)",
        "Highest year",
        "2011 compared with the average (%)",
    ],
)
````

```@raw html
</details>
```

| Technology | Region | Average (%) | Lowest (%) | Lowest year | Highest (%) | Highest year | 2011 compared with the average (%) |
|:--|:--|--:|--:|--:|--:|--:|--:|
| Solar | QLD | 28.5 | 24.0 | 2011 | 30.7 | 2020 | -16 |
| Solar | NSW | 26.1 | 23.1 | 2011 | 27.8 | 2019 | -12 |
| Solar | VIC | 23.2 | 20.8 | 2011 | 24.5 | 2019 | -10 |
| Solar | SA | 27.0 | 24.2 | 2011 | 28.8 | 2020 | -10 |
| Solar | TAS | 20.7 | 18.7 | 2011 | 21.9 | 2018 | -10 |
| Wind | QLD | 35.8 | 33.9 | 2023 | 38.8 | 2019 | -1 |
| Wind | NSW | 33.8 | 32.4 | 2012 | 34.8 | 2022 | 0 |
| Wind | VIC | 36.2 | 33.8 | 2011 | 38.7 | 2014 | -7 |
| Wind | SA | 35.6 | 33.6 | 2011 | 38.3 | 2014 | -6 |
| Wind | TAS | 47.9 | 45.3 | 2023 | 51.1 | 2020 | 1 |


**Insights**

- **Solar:** reference year 2011 has the lowest output in all five regions, between 10% and 16% below the average.
- **Wind:** reference year 2011 also has the lowest output in VIC and SA, 7% and 6% below the average. The lowest wind year is 2023 in QLD and TAS, and 2012 in NSW.
- **Comparing planning years:** the rolling trace `4006` gives each financial year the weather of one reference year ([Creating RefYear4006](../../../editions/isp2024-preprocessing.md#Creating-RefYear4006)). FY2030–31 has the weather of 2011, and FY2039–40 has the weather of 2020. Solar output in Queensland is therefore higher in FY2039–40 for the same capacity, and this increase is not a trend in the climate.

## Several days with little sun and wind

An annual average does not show how low solar and wind output falls for several days in a row.

> "Long, dark and still conditions typically can last for hours or a whole day but are problematic for system operability on the rare occasions they persist for multiple days. These weather conditions are most likely to occur during winter and cause longer VRE droughts when lower solar generation coincides with still wind conditions." ([2024 ISP Appendix 4, p. 23](../../../../../data/ISP24/pisp-reports/a4-system-operability.pdf#page=23))

The upper panel gives the lowest average capacity factor of 1 to 30 days in a row in all 13 reference years, and the lower panel gives the lowest 7 days of each reference year.
Each value is the average of solar and wind, as in a region with the same MW of both. With another mix, the lowest days can be in another week or another reference year.
Each period is within one financial year, because the weather of a historical reference year starts again on 1 July.
The values use all 28 financial years of the rolling trace `4006`, which has the weather of each reference year at least twice.
Most days of the 2024 ISP traces shift by up to three days ([Demand](../../../editions/isp2024.md#Demand)), and the shift changes between financial years, so the same weather can have different lowest days. The lowest 7 days of reference year 2021 in QLD, for example, are 17% in FY2026–27 and 18% in FY2040–41.
The dates in the table are the dates in the trace, and not those of the historical weather.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
same_weather(reference_year, financial_year) =
    ParseISP._isp_reftrace_row(ISP24(), financial_year).vre == reference_year
KEYS = [:region, :reference_year, :financial_year, :date]
rolling_days(technology) =
    filter([:reference_year, :financial_year] => same_weather, profiles[technology])
days = innerjoin(
    select(rolling_days("Solar"), KEYS, :daily => :solar),
    select(rolling_days("Wind"), KEYS, :daily => :wind);
    on = KEYS,
)
days.both = (days.solar .+ days.wind) ./ 2
sort!(days, :date)
days_of = groupby(days, [:region, :reference_year, :financial_year])
occurrences(region, reference_year) = [
    days_of[(; region, reference_year, financial_year)] for
    financial_year in FINANCIAL_YEARS if same_weather(reference_year, financial_year)
]

averages(values, count) =
    [mean(@view values[(last-count+1):last]) for last = count:length(values)]
lowest(weather, count) = minimum(averages(weather.both, count))
lowest(region, reference_year, count) =
    minimum(lowest(weather, count) for weather in occurrences(region, reference_year))

PERIODS = 1:30
lowest_by_length = Dict(
    region => [minimum(lowest.(region, REFERENCE_YEARS, count)) for count in PERIODS]
    for region in REGIONS
)
lowest_by_year = Dict(region => lowest.(region, REFERENCE_YEARS, 7) for region in REGIONS)

function lowest_panel(title, xlabel, x, y)
    panel = plot(;
        title,
        titlefontsize = 11,
        xlabel,
        ylabel = "Capacity factor (%)",
        ylims = (0, 30),
        legend = :outerright,
        foreground_color_legend = nothing,
        gridalpha = 0.08,
    )
    for region in REGIONS
        plot!(
            panel,
            x,
            y[region];
            color = REGION_COLORS[region],
            linewidth = 2,
            marker = :circle,
            markerstrokewidth = 0,
            label = region,
        )
    end
    return panel
end
plot(
    lowest_panel(
        "Lowest average of all reference years",
        "Number of days in a row",
        PERIODS,
        lowest_by_length,
    ),
    plot!(
        lowest_panel(
            "Lowest 7 days of each reference year",
            "Reference year (financial year ending)",
            REFERENCE_YEARS,
            lowest_by_year,
        );
        xticks = REFERENCE_YEARS,
    );
    layout = (2, 1),
    size = (1000, 800),
    left_margin = 6Plots.mm,
)
````

```@raw html
</details>
```

![](solar-and-wind-by-reference-year-fig-2.png)

The table gives the lowest 7 days of each region. When the rolling trace `4006` repeats them, the table gives the earliest date.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rows = map(REGIONS) do region
    reference_year = REFERENCE_YEARS[argmin(lowest_by_year[region])]
    weather = argmin(
        days -> round(lowest(days, 7); digits = 1),
        occurrences(region, reference_year),
    )
    start = argmin(averages(weather.both, 7))
    week = weather[start:(start+6), :]
    both = (annual["Solar"][region] .+ annual["Wind"][region]) ./ 2
    return (;
        region,
        lowest = round(mean(week.both); digits = 1),
        solar = round(mean(week.solar); digits = 1),
        wind = round(mean(week.wind); digits = 1),
        first_day = first(week.date),
        reference_year,
        same_year = round(both[REFERENCE_YEARS .== reference_year][1]; digits = 1),
        all_years = round(mean(both); digits = 1),
        lowest_day_year = REFERENCE_YEARS[argmin(lowest.(region, REFERENCE_YEARS, 1))],
    )
end
low_table = DataFrame(rows)
rename(
    low_table,
    [
        "Region",
        "Lowest 7 days (%)",
        "Solar in these days (%)",
        "Wind in these days (%)",
        "First day",
        "Reference year",
        "Average of this reference year (%)",
        "Average of all reference years (%)",
        "Reference year of the lowest single day",
    ],
)
````

```@raw html
</details>
```

| Region | Lowest 7 days (%) | Solar in these days (%) | Wind in these days (%) | First day | Reference year | Average of this reference year (%) | Average of all reference years (%) | Reference year of the lowest single day |
|:--|--:|--:|--:|:--|--:|--:|--:|--:|
| QLD | 16.7 | 19.6 | 13.8 | 2027-06-11 | 2021 | 32.3 | 32.2 | 2013 |
| NSW | 13.0 | 13.3 | 12.6 | 2030-05-26 | 2015 | 29.7 | 30.0 | 2017 |
| VIC | 9.9 | 12.2 | 7.7 | 2037-06-16 | 2017 | 29.4 | 29.7 | 2011 |
| SA | 11.0 | 15.0 | 7.0 | 2030-07-03 | 2011 | 28.9 | 31.3 | 2012 |
| TAS | 10.9 | 12.3 | 9.4 | 2029-07-22 | 2015 | 33.8 | 34.3 | 2015 |


**Insights**

- **Length of the period:** the average of all reference years is between 30% and 34%. The lowest single day is between 2% (TAS) and 8% (QLD), the lowest 7 days are between 10% (VIC) and 17% (QLD), and the lowest 30 days are between 14% (SA) and 24% (QLD).
- **Season:** the lowest 7 days start in May, June, or July in all five regions.
- **Lowest reference year:** it depends on the length of the period. In VIC, the annual average and the lowest single day are the lowest in 2011, and the lowest 7 days are in 2017, whose annual average is close to the average of all years (29.4% compared with 29.7%). In every region except TAS, the lowest single day and the lowest 7 days are in different reference years.
- **Effect on a study:** a study with one historical reference year contains only the lowest days of that year. In VIC, the lowest 7 days are 10% with `reftrace = [2017]` and 16% with `reftrace = [2013]`. The rolling trace `4006` has the weather of 2017 only in some financial years, so a study of 2037 contains the lowest 7 days of VIC, and a study of 2040 does not.

## Solar and wind on Hot Days

AEMO's calendar gives each day a state in each region: Hot Day, Typical Summer, or Winter.

> "Summer peak ratings are applied to 'hot days', which are defined as any day which exceeds the POE10 reference temperature in each region (varies by region but usually ~35-40 degrees), or one of the top five hottest days for that year if there aren't five days exceeding the reference temperature." (2024 inputs workbook, [`Seasonal ratings!B8`](../reference/sources/inputs_and_assumptions/seasonal-ratings.md))

Every summer therefore has at least five Hot Days in QLD, NSW, VIC, and SA. The calendar gives Tasmania no Hot Day.
January has the most Hot Days in each of these regions, and solar output also depends on the length of the day, so the figure compares each Hot Day with the average Typical Summer day of the same month and reference year.
For each reference year, the figure uses the financial year in which the calendar follows the same reference year, so the Hot Days and the weather of the traces are on the same dates.
The solar times are Australian Eastern Standard Time, and AEMO does not state the time of the wind traces ([Trace coverage](../../../editions/trace-coverage.md#Trace-families)).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
calendar = ParseISP.timeslice_region_transitions(
    ParseISP.normalize_timeslice_trace(
        ParseISP.read_timeslice_trace(joinpath(download_root, "Traces"), 2024),
    ),
)
state_on(region, date) = ParseISP.step_value_at(calendar[region], DateTime(date), :winter)

average_profile(table) = [100 * mean(table[!, half_hour]) for half_hour in HALF_HOURS]
function summer_profiles(technology, region)
    days = filter(
        row ->
            row.region == region &&
            row.financial_year ==
            ParseISP._isp_timeslice_source_year(ISP24(), row.reference_year),
        profiles[technology],
    )
    days.state = state_on.(region, days.date)
    days.month = month.(days.date)
    hot_days = filter(:state => ==(:peak), days)
    typical_days = combine(
        groupby(filter(:state => ==(:summer), days), [:reference_year, :month]),
        HALF_HOURS .=> mean .=> HALF_HOURS,
    )
    same_month = leftjoin(
        hot_days[:, [:reference_year, :month]],
        typical_days;
        on = [:reference_year, :month],
    )
    return (;
        count = nrow(hot_days),
        hot = average_profile(hot_days),
        typical = average_profile(same_month),
    )
end
HOT_REGIONS = ["QLD", "NSW", "VIC", "SA"]
summer = Dict(
    (technology, region) => summer_profiles(technology, region) for
    technology in ("Solar", "Wind") for region in HOT_REGIONS
)

HOT_STYLE = (color = "#f47230", linewidth = 2.5, label = "Hot Day")
TYPICAL_STYLE = (color = "#257de0", linewidth = 2.5, label = "Typical Summer, same month")
function summer_panel(technology, region)
    result = summer[(technology, region)]
    panel = plot(;
        title = "$region, $(lowercase(technology)), $(result.count) Hot Days",
        titlefontsize = 10,
        ylabel = region == first(HOT_REGIONS) ? "Capacity factor (%)" : "",
        ylims = technology == "Solar" ? (0, 100) : (0, 80),
        xticks = 0:6:24,
        xlims = (0, 24),
        legend = false,
        gridalpha = 0.08,
    )
    hours = 0.25:0.5:23.75
    plot!(panel, hours, result.typical; TYPICAL_STYLE...)
    plot!(panel, hours, result.hot; HOT_STYLE...)
    technology == "Wind" && plot!(panel; xlabel = "Hour of the day")
    return panel
end
key = plot(;
    legend = :top,
    legend_columns = 2,
    framestyle = :none,
    foreground_color_legend = nothing,
    legendfontsize = 10,
)
plot!(key, [NaN], [NaN]; HOT_STYLE...)
plot!(key, [NaN], [NaN]; TYPICAL_STYLE...)
plot(
    key,
    (summer_panel(name, region) for name in ("Solar", "Wind") for region in HOT_REGIONS)...;
    layout = @layout([a{0.06h}; grid(2, 4)]),
    size = (1300, 700),
    left_margin = 5Plots.mm,
    bottom_margin = 5Plots.mm,
)
````

```@raw html
</details>
```

![](solar-and-wind-by-reference-year-fig-3.png)

The table gives the average capacity factors around midday, and in the evening, when solar output falls to zero.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
period(profile, from, to) = round(Int, mean(profile[(2from+1):2to]))
summer_table = DataFrame([
    (;
        technology,
        region,
        midday_hot = period(summer[(technology, region)].hot, 10, 14),
        midday_typical = period(summer[(technology, region)].typical, 10, 14),
        evening_hot = period(summer[(technology, region)].hot, 17, 21),
        evening_typical = period(summer[(technology, region)].typical, 17, 21),
    ) for technology in ("Solar", "Wind") for region in HOT_REGIONS
])
solar_hot, wind_hot = groupby(summer_table, :technology)
rename(
    summer_table,
    [
        "Technology",
        "Region",
        "10:00–14:00, Hot Day (%)",
        "10:00–14:00, Typical Summer (%)",
        "17:00–21:00, Hot Day (%)",
        "17:00–21:00, Typical Summer (%)",
    ],
)
````

```@raw html
</details>
```

| Technology | Region | 10:00–14:00, Hot Day (%) | 10:00–14:00, Typical Summer (%) | 17:00–21:00, Hot Day (%) | 17:00–21:00, Typical Summer (%) |
|:--|:--|--:|--:|--:|--:|
| Solar | QLD | 88 | 78 | 9 | 8 |
| Solar | NSW | 79 | 79 | 11 | 12 |
| Solar | VIC | 88 | 77 | 16 | 19 |
| Solar | SA | 89 | 83 | 24 | 28 |
| Wind | QLD | 15 | 26 | 31 | 44 |
| Wind | NSW | 43 | 26 | 37 | 36 |
| Wind | VIC | 41 | 30 | 35 | 39 |
| Wind | SA | 29 | 28 | 33 | 45 |


**Insights**

- **Solar around midday:** output is higher on Hot Days in QLD (88% compared with 78%), VIC (88% compared with 77%), and SA (89% compared with 83%), and the same in NSW (79%).
- **Wind in the evening:** output is lower on Hot Days in QLD (31% compared with 44%), SA (33% compared with 45%), and VIC (35% compared with 39%), and almost the same in NSW (37% compared with 36%).
- **Effect on a study:** the Hot Day limits of generators and lines apply on the same dates ([Seasonal ratings and timeslices](../../../editions/seasonal-ratings-and-timeslices.md)). An average summer day therefore has too much evening wind in QLD, SA, and VIC for the days when these limits are lower. The schedules of a build with `reftrace = [4006]` contain both effects on the same dates. With a historical year, such as `reftrace = [2017]`, the Hot Day limits and the hot weather are on [different dates in most financial years](../../../editions/isp2024.md#Hot-Days).
