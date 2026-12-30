```@meta
EditURL = "../../../../literate/isp2026/analysis/solar_and_wind_by_reference_year.jl"
```

# 2026 ISP: Solar and wind by reference year

The solar and wind traces repeat the weather of past financial years, so the reference year of a study decides how much energy its solar and wind farms can produce.
With the weather of FY2010–11 (`reftrace = [2011]`), for example, the solar zones in Queensland have an average capacity factor of 24%, compared with 30% for FY2019–20 (`reftrace = [2020]`).
The reference year also decides how low this output falls for several days in a row: an equal mix of solar and wind in Victoria has an average capacity factor of 10% in the lowest 7 days of FY2016–17, compared with 19% in the lowest 7 days of FY2015–16.
Solar and wind output is also different on the hottest days of each summer, when many generators and lines have a lower limit.

AEMO publishes solar profiles for panels with single-axis tracking (`SAT`) and onshore wind profiles for the sites with the best wind (`WH`, or "Wind High" in the workbook) for its renewable energy zones (REZs) and for the areas outside the zones in NSW and VIC. The REZs include three distribution REZs in NSW: Dubbo, Yass, and Marulan ([`Renewable energy zones!B51:E53`](../reference/sources/inputs_and_assumptions/renewable-energy-zones.md)).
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
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")

REFERENCE_YEARS = 2011:2025
REGIONS = ["QLD", "NSW", "VIC", "SA", "TAS"]
REGION_OF_ZONE = Dict('Q' => "QLD", 'N' => "NSW", 'V' => "VIC", 'S' => "SA", 'T' => "TAS")
ZONE_PROFILE = Dict(
    "Solar" => r"^(REZ_[QNVST]\d+[a-z]?|Distribution_REZ)_.*_SAT$",
    "Wind" => r"^([QNVST]\d+[a-z]?_WH_|Distribution_REZ_.*_WH$)",
)
function region_of_profile(site)
    startswith(site, "Distribution_REZ_") && return "NSW"
    return REGION_OF_ZONE[first(replace(site, "REZ_" => ""))]
end
HALF_HOURS = [lpad(index, 2, '0') for index = 1:48]
````

```@raw html
</details>
```

## Annual output of each reference year

> "Capacity factors depend on the reference year modelled and are presented below for reference years where data is available." (2026 inputs workbook, [`Capacity Factors!B3`](../reference/sources/inputs_and_assumptions/capacity-factors.md))

The worksheet leaves out a zone where the build limit of the technology is 0 MW (`Capacity Factors!B5`), and the averages in the figure include these zones.
Each trace file repeats the weather of one reference year on the same dates of every financial year, so one financial year of each file is enough.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function regional_profiles(technology, reference_year)
    start = ParseISP._isp_timeslice_source_year(ISP26(), reference_year)
    trace = "$(lowercase(technology))_$(reference_year).parquet"
    table = ParseISP._read_trace_parquet(
        joinpath(download_root, "Traces", trace);
        target_years = [start, start + 1],
    )
    table.date = Date.(table.Year, table.Month, table.Day)
    zones = filter(
        [:site_id, :date] =>
            (site, date) ->
                occursin(ZONE_PROFILE[technology], site) &&
                Date(start, 7, 1) <= date <= Date(start + 1, 6, 30),
        table,
    )
    zones.region = region_of_profile.(zones.site_id)
    zones.reference_year .= reference_year
    return combine(
        groupby(zones, [:region, :reference_year, :date]),
        HALF_HOURS .=> mean .=> HALF_HOURS,
    )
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

The table gives the lowest and the highest reference year of each region, and compares 2011 with the average of all 15 reference years.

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
| Solar | QLD | 28.5 | 23.8 | 2011 | 30.5 | 2020 | -16 |
| Solar | NSW | 26.5 | 23.4 | 2011 | 27.9 | 2019 | -12 |
| Solar | VIC | 23.6 | 20.8 | 2011 | 25.7 | 2025 | -12 |
| Solar | SA | 26.9 | 23.8 | 2011 | 29.2 | 2025 | -11 |
| Solar | TAS | 21.2 | 19.0 | 2011 | 23.3 | 2024 | -10 |
| Wind | QLD | 39.3 | 37.5 | 2011 | 41.9 | 2019 | -4 |
| Wind | NSW | 35.9 | 32.9 | 2024 | 37.5 | 2018 | -1 |
| Wind | VIC | 40.4 | 37.4 | 2024 | 43.1 | 2014 | -5 |
| Wind | SA | 43.1 | 40.2 | 2017 | 45.4 | 2014 | -5 |
| Wind | TAS | 47.5 | 45.0 | 2024 | 50.9 | 2020 | 1 |


**Insights**

- **Solar:** reference year 2011 has the lowest output in all five regions, between 10% and 16% below the average.
- **Wind:** the year with the least sun is the year with the least wind only in QLD, where 2011, 2012, and 2023 are almost equal (37.5% to 37.7%). The lowest wind year is 2024 in NSW, VIC, and TAS, and 2017 in SA. In 2011, wind output is between 5% below and 1% above the average.
- **Comparing planning years:** the rolling trace `5000` gives each financial year the weather of one reference year ([Creating RefYear5000](../../../editions/isp2026-preprocessing.md#Creating-RefYear5000)). FY2026–27 has the weather of 2011, and FY2035–36 has the weather of 2020. Solar output in Queensland is therefore higher in FY2035–36 for the same capacity, and this increase is not a trend in the climate.

## Several days with little sun and wind

An annual average does not show how low solar and wind output falls for several days in a row.

> "Long dark and still conditions typically can last for hours or a whole day and are problematic for system operability when they persist for multiple days. These weather conditions are most likely to occur during winter and cause longer VRE lulls when lower solar generation coincides with still wind conditions." ([2026 ISP Appendix A4, p. 32](../../../../../data/ISP26/pisp-reports/a4-system-operability.pdf#page=32))

The upper panel gives the lowest average capacity factor of 1 to 30 days in a row in all 15 reference years, and the lower panel gives the lowest 7 days of each reference year.
Each value is the average of solar and wind, as in a region with the same MW of both. With another mix, the lowest days can be in another week or another reference year.
Each period is within one financial year, because the weather of a historical reference year starts again on 1 July.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
days = innerjoin(
    select(profiles["Solar"], :region, :reference_year, :date, :daily => :solar),
    select(profiles["Wind"], :region, :reference_year, :date, :daily => :wind);
    on = [:region, :reference_year, :date],
)
days.both = (days.solar .+ days.wind) ./ 2
sort!(days, :date)
days_of = groupby(days, [:region, :reference_year])

averages(values, count) =
    [mean(@view values[(last-count+1):last]) for last = count:length(values)]
lowest(region, reference_year, count) =
    minimum(averages(days_of[(; region, reference_year)].both, count))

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

The table gives the lowest 7 days of each region, with their first day in the rolling trace `5000`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rows = map(REGIONS) do region
    reference_year = REFERENCE_YEARS[argmin(lowest_by_year[region])]
    weather = days_of[(; region, reference_year)]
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
| QLD | 18.1 | 19.5 | 16.7 | 2037-06-11 | 2021 | 34.2 | 33.9 | 2013 |
| NSW | 10.6 | 14.1 | 7.1 | 2041-05-22 | 2025 | 31.5 | 31.2 | 2017 |
| VIC | 9.8 | 11.9 | 7.7 | 2033-06-13 | 2017 | 31.5 | 32.0 | 2011 |
| SA | 10.8 | 14.8 | 6.8 | 2026-07-01 | 2011 | 32.5 | 35.0 | 2017 |
| TAS | 10.8 | 6.6 | 15.1 | 2041-06-17 | 2025 | 35.1 | 34.3 | 2021 |


**Insights**

- **Length of the period:** the average of all reference years is between 31% and 35%. The lowest single day is between 3% (TAS) and 8% (QLD), the lowest 7 days are between 10% (VIC) and 18% (QLD), and the lowest 30 days are between 15% (VIC) and 25% (QLD).
- **Season:** the lowest 7 days start in May, June, or July in all five regions.
- **Lowest reference year:** it depends on the length of the period. In VIC, the annual average and the lowest single day are the lowest in 2011, and the lowest 7 days are in 2017, whose annual average is close to the average of all years (31.5% compared with 32.0%). In all five regions, the lowest single day and the lowest 7 days are in different reference years.
- **NSW and TAS:** their lowest 7 days are in reference year 2025, and AEMO's wind traces of this year repeat 2024 from April to June ([known issue](../reference/known-issues-in-aemo-inputs.md#April-to-June-of-reference-year-2025)). The solar traces of the two years are different, so the wind and the solar of these weeks are not from the same weather.
- **Effect on a study:** a study with one historical reference year contains only the lowest days of that year. In VIC, the lowest 7 days are 10% with `reftrace = [2017]` and 19% with `reftrace = [2016]`. The rolling trace `5000` has the weather of 2017 only in some financial years, so a study of 2033 contains the lowest 7 days of VIC, and a study of 2040 does not. [A winter week with little wind and sun](winter-energy-limits.md) compares wind and solar output with demand and storage.

## Solar and wind on Hot Days

AEMO's calendar gives each day a state in each region: Hot Day, Typical Summer, or Winter.

> "Summer peak ratings are applied to 'hot days', which are defined as any day which exceeds the POE10 reference temperature in each region (varies by region but usually ~35-40 degrees), or one of the top five hottest days for that year if there aren't five days exceeding the reference temperature." (2026 inputs workbook, [`Seasonal ratings!B7`](../reference/sources/inputs_and_assumptions/seasonal-ratings.md))

Every summer therefore has at least five Hot Days in QLD, NSW, VIC, and SA. The calendar gives Tasmania no Hot Day.
January has the most Hot Days in each of these regions, and solar output also depends on the length of the day, so the figure compares each Hot Day with the average Typical Summer day of the same month and reference year.
The solar times are Australian Eastern Standard Time, and AEMO does not state the time of the wind traces ([Trace coverage](../../../editions/trace-coverage.md#Trace-families)).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
calendar = ParseISP.timeslice_region_transitions(
    ParseISP.normalize_timeslice_trace(ParseISP.read_timeslice_trace(download_root, 2026)),
)
state_on(region, date) = ParseISP.step_value_at(calendar[region], DateTime(date), :winter)

average_profile(table) = [100 * mean(table[!, half_hour]) for half_hour in HALF_HOURS]
function summer_profiles(technology, region)
    days = filter(:region => ==(region), profiles[technology])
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
| Solar | QLD | 89 | 78 | 9 | 8 |
| Solar | NSW | 80 | 80 | 11 | 12 |
| Solar | VIC | 86 | 79 | 16 | 20 |
| Solar | SA | 91 | 84 | 25 | 28 |
| Wind | QLD | 15 | 22 | 38 | 46 |
| Wind | NSW | 41 | 22 | 44 | 38 |
| Wind | VIC | 41 | 27 | 48 | 46 |
| Wind | SA | 30 | 29 | 42 | 52 |


**Insights**

- **Solar around midday:** output is higher on Hot Days in QLD (89% compared with 78%), VIC (86% compared with 79%), and SA (91% compared with 84%), and the same in NSW (80%).
- **Wind in the evening:** output is lower on Hot Days in QLD (38% compared with 46%) and SA (42% compared with 52%), higher in NSW (44% compared with 38%), and almost the same in VIC (48% compared with 46%).
- **Effect on a study:** the Hot Day limits of generators and lines apply on the same dates ([Seasonal ratings and timeslices](../../../editions/seasonal-ratings-and-timeslices.md)). An average summer day therefore has too much evening wind in QLD and SA for the days when these limits are lower. The schedules of a ParseISP build contain both effects, because the traces and the calendar use the same reference year.
