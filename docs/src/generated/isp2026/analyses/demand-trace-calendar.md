```@meta
EditURL = "../../../../literate/isp2026/analysis/demand_trace_calendar.jl"
```

# 2026 ISP: Calendar and growth of the demand traces

AEMO publishes a set of regional demand traces for each historical reference year, and each set repeats the weather of that year in all 31 financial years, from FY2025–26 to FY2055–56.
This page shows what stays the same and what changes when that weather year repeats.

In NSW with reference year 2017, 6 July is a Sunday in 2025 and a Monday in 2026:

- **The weather keeps its date.** Rooftop PV, solar, and wind have the same half-hourly shape on 6 July of both years.
- **Demand is calculated for the day of the week.** Demand on 6 July is higher in 2026, because the date is a Monday.
- **Demand also grows and includes future warming.** Utility solar and wind do not include warming.

A cold day with little wind in the reference year therefore affects demand and wind on the same date in every forecast year.
Demand already has the right day of the week, so its days need no shift, and it already includes AEMO's warming, so a second warming trend would count warming twice.
Some dates are exceptions, such as [29 February](#Reference-years-and-leap-days) and [April to June of reference year 2025](../reference/known-issues-in-aemo-inputs.md#April-to-June-of-reference-year-2025).

The page uses AEMO's regional traces `<REGION>_RefYear_<year>_STEP_CHANGE_POE50_<COMPONENT>.csv` in `download_root/Traces`, as CSV or as ParseISP's converted Parquet, and the utility solar and wind traces of some reference years.
[AEMO demand components](../reference/demand-components.md) defines each trace.

!!! warning "The 2024 ISP uses a different method"
    This page covers the 2026 ISP only.
    The 2024 ISP traces start from measured demand and shift whole days, so that almost every forecast date takes a historical date with the same day of the week.
    Most dates shift by up to three days. Dates around Easter shift further, because Easter takes the Easter of the reference year, and so do some dates near other public holidays.
    Rooftop PV, solar, and wind shift with demand, so on a shifted day none of them has the weather of the same date in the reference year.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using Plots
using Printf
using Statistics
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")

COMPONENT_SOURCE = ParseISP.source_spec(:regional_demand_component_trace, 2026)
REGIONS = ["NSW", "QLD", "VIC", "SA", "TAS"]
REFERENCE_YEARS = 2003:2025
HALF_HOURS = [lpad(string(index), 2, '0') for index = 1:48]

function read_trace(component; region = "NSW", reference_year = 2017)
    path = ParseISP.source_path(
        download_root,
        COMPONENT_SOURCE;
        region,
        reference_year,
        scenario_code = "STEP_CHANGE",
        poe = 50,
        component,
    )
    table = ParseISP.read_csv_source(path, COMPONENT_SOURCE; validate_columns = true)
    table.date = Date.(table.Year, table.Month, table.Day)
    return table
end

half_hours_by_date(table) = Dict(zip(table.date, eachrow(Matrix(table[:, HALF_HOURS]))))

function daily_mean(component; kwargs...)
    table = read_trace(component; kwargs...)
    return Dict(zip(table.date, vec(mean(Matrix(table[:, HALF_HOURS]); dims = 2))))
end

function easter_sunday(year)
    a, b, c = year % 19, div(year, 100), year % 100
    h = (19a + b - div(b, 4) - div(b - div(b + 8, 25) + 1, 3) + 15) % 30
    l = (32 + 2 * (b % 4) + 2 * div(c, 4) - h - c % 4) % 7
    m = div(a + 11h + 22l, 451)
    return Date(year, div(h + l - 7m + 114, 31), (h + l - 7m + 114) % 31 + 1)
end

nth_weekday(year, month, weekday, n) =
    tonext(day -> dayofweek(day) == weekday, Date(year, month, 1) - Day(1)) + Week(n - 1)
````

```@raw html
</details>
```

## Weather and day of the week in each trace

On this page, *day of the week* means Monday to Sunday, *weekday* means Monday to Friday, and *weekend day* means Saturday or Sunday.
Demand, rooftop PV, and the other demand components are those of NSW in reference year 2017 unless the text or a table names another region or reference year.

In the 2026 ISP traces, each forecast date keeps the weather of the same date in the reference year, and demand on that date is [calculated](#How-demand-on-one-date-is-calculated) for its day of the week in the forecast year; AEMO [neither shifts nor replaces days](#Shift,-replace,-or-calculate).

To check both rules in the NSW reference year 2017 traces, the figure below compares 6 July (Sunday in 2025, Monday in 2026) and 8 July (Tuesday in 2025, Wednesday in 2026).
For this comparison, the code divides 2026 demand and rooftop PV by their growth from 2025; solar and wind are plotted as shares of capacity.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
SITE_READERS = Dict(
    "Utility solar" => ParseISP.read_isp2026_solar_availability_traces,
    "Wind" => ParseISP.read_isp2026_wind_availability_traces,
)
function read_sites(trace; target_years = [2025:2028; 2035:2037])
    table = SITE_READERS[trace](download_root; reference_year = 2017, target_years)
    table.date = Date.(table.Year, table.Month, table.Day)
    return sort!(table, [:source_file, :date])
end
sites = Dict(trace => read_sites(trace) for trace in keys(SITE_READERS))

site_mean(table) = combine(groupby(table, :date), HALF_HOURS .=> mean .=> HALF_HOURS)
one_site(table, name) = filter(:source_file => startswith(name), table)

DATE_TRACES = ["PV", "PV_TOT", "Utility solar", "Wind", "OPSO_PVLITE", "EVVPP", "EV"]
half_hours = Dict(
    trace => half_hours_by_date(
        haskey(sites, trace) ? site_mean(sites[trace]) : read_trace(trace),
    ) for trace in DATE_TRACES
)

TWO_WEEKS = Date(2025, 7, 1):Day(1):Date(2025, 7, 14)
FIRST_COLOR, SECOND_COLOR = "#2a78d6", "#eb6834"
WEATHER_TRACES = [
    "Rooftop PV" => half_hours["PV"],
    "Solar, REZ N3" => half_hours_by_date(
        one_site(sites["Utility solar"], "REZ_N3_Central-West_Orana_SAT"),
    ),
    "Wind, REZ N3" =>
        half_hours_by_date(one_site(sites["Wind"], "N3_WH_Central-West_Orana")),
]

is_weekend(day) = dayofweek(day) >= Saturday
both_weekdays = filter(day -> !is_weekend(day) && !is_weekend(day + Year(1)), TWO_WEEKS)
day_type_changes = filter(day -> is_weekend(day) != is_weekend(day + Year(1)), TWO_WEEKS)
growth_to_2026(profiles) =
    median(mean(profiles[day+Year(1)]) / mean(profiles[day]) for day in both_weekdays)

demand_gap(profiles, day, offset) = mean(
    abs,
    profiles[day+Year(1)+Day(offset)] ./ growth_to_2026(profiles) .- profiles[day],
)

solar_n3, wind_n3 = last.(WEATHER_TRACES[2:3])
CASE_TRACES = [
    "Demand (MW)" => half_hours["OPSO_PVLITE"],
    "Rooftop PV (MW)" => half_hours["PV"],
    "Solar, REZ N3" => solar_n3,
    "Wind, REZ N3" => wind_n3,
]
CASE_DATES = [Date(2025, 7, 6), Date(2025, 7, 8)]
scaled_2026(profiles, date) = profiles[date+Year(1)] ./ growth_to_2026(profiles)

function case_panel(name, profiles, date)
    later = date + Year(1)
    values = [profiles[date] scaled_2026(profiles, date)]
    panel = plot(;
        title = "$(day(date)) July: $name",
        titlefontsize = 10,
        legend = startswith(name, "Demand") ? :bottomright : false,
        foreground_color_legend = nothing,
        xticks = 0:6:24,
        xlabel = "Hour",
        gridalpha = 0.08,
    )
    labels = ["$(dayname(date)), 2025" "$(dayname(later)), 2026"]
    plot!(
        panel,
        0.5:0.5:24,
        values;
        color = [FIRST_COLOR SECOND_COLOR],
        linewidth = [5 1.5],
        alpha = [0.45 1],
        label = labels,
    )
    return panel
end
plot(
    [
        case_panel(name, profiles, date) for date in CASE_DATES for
        (name, profiles) in CASE_TRACES
    ]...;
    layout = (2, 4),
    size = (1400, 640),
    left_margin = 4Plots.mm,
    bottom_margin = 6Plots.mm,
)
````

```@raw html
</details>
```

![](demand-trace-calendar-fig-1.png)

The mean change of demand from 2025 to 2026 in the figure, in MW, is:

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
demand = half_hours["OPSO_PVLITE"]
demand_change = DataFrame(
    date = [Dates.format(date, "d U") for date in CASE_DATES],
    from = dayname.(CASE_DATES),
    to = dayname.(CASE_DATES .+ Year(1)),
    change = [round(mean(scaled_2026(demand, day) .- demand[day])) for day in CASE_DATES],
)
````

```@raw html
</details>
```

| date | from | to | change |
|:--|:--|:--|--:|
| 6 July | Sunday | Monday | 588.0 |
| 8 July | Tuesday | Wednesday | -8.0 |



- **6 July, Sunday and then Monday:** rooftop PV, solar, and wind are the same in both years, because the weather is the same. Demand is higher in 2026, because it is calculated for a Monday.
- **8 July, Tuesday and then Wednesday:** the weather is the same and both days are weekdays, so demand is nearly the same too.

If AEMO moved whole days to put Mondays on Mondays, rooftop PV, solar, and wind would also change on 6 July. They do not.

The table summarises what the checks on this page find for each trace:

| Trace | Uses the weather of the date | Uses the day of the week in the forecast year |
| --- | --- | --- |
| Demand (`OPSO_PVLITE`) | Yes | Yes, each day of the week and public holidays |
| Rooftop PV (`PV`, `PV_TOT`) | Yes | No |
| Demand minus rooftop PV (`OPSO`) | Yes | Only through its demand part |
| Utility solar and wind, including REZ profiles | Yes | No |
| Uncoordinated EV charging (`EV`) | No | Only whether it is a weekday or a weekend day; a public holiday from Monday to Friday counts as a weekday |
| Coordinated EV charging (`EVVPP`) | Yes, because it charges in low-demand hours | Only whether it is a weekday or a weekend day, for its daily energy; those hours also follow demand |

## Demand uses the day of the week, and rooftop PV does not

Operational demand (`OPSO`) is demand minus rooftop PV: [`OPSO = OPSO_PVLITE - PV_TOT`](../reference/demand-components.md#Demand-with-and-without-rooftop-PV-subtracted).
It therefore combines one part that uses the day of the week with one part that does not.

To check this decomposition on 6 July (a Sunday in 2025 and a Monday in 2026), the figure below separates demand and rooftop PV.
For this comparison, the code divides 2026 demand and rooftop PV by their growth from 2025 before subtracting PV from demand.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
pvlite_half_hours = half_hours["OPSO_PVLITE"]
pv_half_hours = half_hours["PV_TOT"]
opso_half_hours = half_hours_by_date(read_trace("OPSO"))
join_days(profiles, days) = reduce(vcat, profiles[day] for day in days)

sunday, monday = CASE_DATES[1], CASE_DATES[1] + Year(1)
demand_parts = [
    pvlite_half_hours[sunday] pvlite_half_hours[monday] ./
                              growth_to_2026(pvlite_half_hours)
]
pv_parts = [pv_half_hours[sunday] pv_half_hours[monday] ./ growth_to_2026(pv_half_hours)]
combined = demand_parts .- pv_parts

function part_panel(title, values; kwargs...)
    return plot(
        0.5:0.5:24,
        values;
        title,
        titlefontsize = 10,
        color = [FIRST_COLOR SECOND_COLOR],
        linewidth = [5 1.5],
        alpha = [0.45 1],
        label = ["Sunday, 2025" "Monday, 2026"],
        foreground_color_legend = nothing,
        background_color_legend = nothing,
        xticks = 0:6:24,
        xlabel = "Hour",
        ylims = (-500, 12500),
        yformatter = :plain,
        gridalpha = 0.08,
        kwargs...,
    )
end
change_panel = plot(
    0.5:0.5:24,
    demand_parts[:, 2] .- demand_parts[:, 1];
    title = "Monday minus Sunday",
    titlefontsize = 10,
    color = "#1a1a1a",
    linewidth = 5,
    alpha = 0.3,
    label = "Demand",
    foreground_color_legend = nothing,
    background_color_legend = nothing,
    legend = :topright,
    xticks = 0:6:24,
    xlabel = "Hour",
    ylims = (-500, 3000),
    gridalpha = 0.08,
)
plot!(
    change_panel,
    0.5:0.5:24,
    combined[:, 2] .- combined[:, 1];
    color = "#1a1a1a",
    linewidth = 1.2,
    label = "Combined",
)
plot!(
    change_panel,
    0.5:0.5:24,
    pv_parts[:, 2] .- pv_parts[:, 1];
    color = "#eda100",
    linewidth = 2,
    label = "Rooftop PV",
)
plot(
    part_panel(
        "Demand: uses the day of the week",
        demand_parts;
        ylabel = "MW",
        legend = :bottomright,
    ),
    part_panel("Rooftop PV: does not", pv_parts; legend = false),
    part_panel("Combined: demand minus rooftop PV", combined; legend = false),
    change_panel;
    layout = (1, 4),
    size = (1500, 380),
    left_margin = 6Plots.mm,
    bottom_margin = 8Plots.mm,
)
````

```@raw html
</details>
```

![](demand-trace-calendar-fig-2.png)

The largest change in any half-hour from Sunday to Monday, in MW, is:

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
largest_change = (
    demand = round(maximum(abs, demand_parts[:, 2] .- demand_parts[:, 1])),
    rooftop_pv = round(maximum(abs, pv_parts[:, 2] .- pv_parts[:, 1])),
    combined = round(maximum(abs, combined[:, 2] .- combined[:, 1])),
)
````

```@raw html
</details>
```

````
(demand = 1715.0, rooftop_pv = 2.0, combined = 1715.0)
````


- Demand changes from Sunday to Monday, and rooftop PV does not.
- The combined trace changes with demand, so the effect of the day of the week in `OPSO` comes from demand.
- Moving a whole day of `OPSO` to another date would move its rooftop PV as well, so the two parts have to be handled separately. ParseISP keeps them apart, as the demand schedules and the `RTPV_*` generators.

Rooftop PV does not use the day of the week, so the rest of this page takes it out of the comparison: demand is `OPSO_PVLITE`, the higher trace, which does not have rooftop PV subtracted.
[Demand with and without rooftop PV subtracted](../reference/demand-components.md#Demand-with-and-without-rooftop-PV-subtracted) explains the demand trace, the PV trace, and the two combined.

## Weather keeps its date

> "The financial year dates from the historical weather year are mapped to the financial year dates of the forecast year." ([Electricity Demand Forecasting Methodology, p. 62](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=62))

The demand traces start on 1 July 2025, a Tuesday; 1 July 2026 is a Wednesday.

### Rooftop PV, solar, and wind

To check whether weather traces stay on the same calendar date or shift to match days of the week, the figure below compares 1–14 July of 2025 and 2026 half-hour by half-hour, dividing each trace by its two-week mean to remove growth.
The left panels align both years by calendar date; the right panels shift 2026 back by one day to align days of the week.
The bars under the curves mark each year's weekends, and solar and wind use the Central-West Orana REZ (N3) profiles.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function two_week_panel(name, profiles, offset)
    same_dates = TWO_WEEKS .+ Year(1)
    first_curve = reduce(vcat, profiles[day] for day in TWO_WEEKS)
    second_curve = reduce(vcat, profiles[day+Day(offset)] for day in same_dates)
    first_curve = first_curve ./ mean(first_curve)
    second_curve = second_curve ./ mean(reduce(vcat, profiles[day] for day in same_dates))
    second_curve[1:(-48*offset)] .= NaN
    low, high = extrema(filter(!isnan, [first_curve; second_curve]))
    step = 0.09 * (high - low)
    panel = plot(;
        title = offset == 0 ? "$name: same date" : "$name: same day of the week",
        titlefontsize = 10,
        legend = false,
        xticks = 1:14,
        xlims = (1, 15),
        ylims = (low - 3step, high + step),
        yformatter = value -> value < 0 ? "" : @sprintf("%g", value),
        gridalpha = 0.08,
    )
    hours = range(1; step = 1 / 48, length = length(first_curve))
    plot!(panel, hours, first_curve; color = FIRST_COLOR, linewidth = 4, alpha = 0.45)
    plot!(panel, hours, second_curve; color = SECOND_COLOR, linewidth = 1.2)
    for (days, color, level) in
        ((TWO_WEEKS, FIRST_COLOR, 1.2), (same_dates .+ Day(offset), SECOND_COLOR, 2.2))
        for (index, day) in enumerate(days)
            dayofweek(day) >= Saturday || continue
            height = low - level * step
            plot!(panel, [index, index + 1], [height, height]; color, linewidth = 4)
        end
    end
    return panel
end

function two_week_figure(traces)
    key_panel = plot(;
        legend = :top,
        legend_columns = 2,
        framestyle = :none,
        foreground_color_legend = nothing,
        legendfontsize = 10,
    )
    first_style = (color = FIRST_COLOR, linewidth = 4, alpha = 0.45, label = "2025")
    plot!(key_panel, [NaN], [NaN]; first_style...)
    plot!(key_panel, [NaN], [NaN]; color = SECOND_COLOR, linewidth = 1.2, label = "2026")
    panels = [
        two_week_panel(name, profiles, offset) for (name, profiles) in traces for
        offset in (0, -1)
    ]
    plot!(panels[end-1]; xlabel = "Day of July 2025 and of July 2026")
    plot!(panels[end]; xlabel = "Day of July 2025; 2026 is moved by one day")
    return plot(
        key_panel,
        panels...;
        layout = @layout([a{0.06h}; grid(length(traces), 2)]),
        size = (1200, 60 + 240 * length(traces)),
        left_margin = 4Plots.mm,
        bottom_margin = 3Plots.mm,
    )
end
two_week_figure(WEATHER_TRACES)
````

```@raw html
</details>
```

![](demand-trace-calendar-fig-3.png)

### Demand

> "The half-hourly model aims to describe the relationship between underlying demand and key explanatory variables, including calendar effects such as public holidays, day of the week, and month in the year, as well as weather effects such as dry temperature, wet bulb temperature, and heat index." ([p. 54](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=54))

To test demand on the same two weeks, the next figure divides 2026 by its median growth on dates that are weekdays in both years.
The x-axis labels show the day of the week in 2025 and 2026, and grey bands mark dates that are a weekday in one year and a weekend day in the other.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function demand_panel(title, profiles; offset = 0)
    later_days = TWO_WEEKS .+ Year(1) .+ Day(offset)
    first_curve = join_days(profiles, TWO_WEEKS)
    second_curve = join_days(profiles, later_days) ./ growth_to_2026(profiles)
    second_curve[1:(-48*offset)] .= NaN
    labels = [
        "$(day(date))\n$(dayabbr(date)), $(dayabbr(later))" for
        (date, later) in zip(TWO_WEEKS, later_days)
    ]
    panel = plot(;
        title,
        titlefontsize = 11,
        legend = false,
        xticks = (1.5:14.5, labels),
        xlims = (1, 15),
        ylabel = "MW",
        gridalpha = 0.08,
    )
    for (index, (date, later)) in enumerate(zip(TWO_WEEKS, later_days))
        is_weekend(date) == is_weekend(later) && continue
        vspan!(panel, [index, index + 1]; color = "#d9d8d4", alpha = 0.7, linewidth = 0)
    end
    hours = range(1; step = 1 / 48, length = length(first_curve))
    plot!(panel, hours, first_curve; color = FIRST_COLOR, linewidth = 4, alpha = 0.45)
    plot!(panel, hours, second_curve; color = SECOND_COLOR, linewidth = 1.4)
    return panel
end

demand_key =
    plot(; legend = :top, legend_columns = 3, framestyle = :none, legendfontsize = 10)
plot!(
    demand_key,
    [NaN],
    [NaN];
    color = FIRST_COLOR,
    linewidth = 4,
    alpha = 0.45,
    label = "2025",
)
plot!(
    demand_key,
    [NaN],
    [NaN];
    color = SECOND_COLOR,
    linewidth = 1.4,
    label = "2026, growth removed",
)
plot!(
    demand_key,
    [NaN],
    [NaN];
    color = "#d9d8d4",
    linewidth = 10,
    label = "Weekday against weekend day",
)
plot!(demand_key; foreground_color_legend = nothing)
plot(
    demand_key,
    demand_panel("Demand (OPSO_PVLITE), same date", pvlite_half_hours),
    demand_panel(
        "Demand (OPSO_PVLITE), if 2026 is moved by one day to line up the days of the week",
        pvlite_half_hours;
        offset = -1,
    );
    layout = @layout([a{0.06h}; grid(2, 1)]),
    size = (1200, 720),
    left_margin = 6Plots.mm,
    bottom_margin = 4Plots.mm,
)
````

```@raw html
</details>
```

![](demand-trace-calendar-fig-4.png)

For this check, the table gives the mean absolute difference between 2025 and growth-adjusted 2026 on each date, in MW.
The last column shifts 2026 back by one day, matching the bottom panel.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
changes = in.(TWO_WEEKS, Ref(day_type_changes))
demand_days = DataFrame(
    date = [Dates.format(day, "d u") for day in TWO_WEEKS],
    day_2025 = dayabbr.(TWO_WEEKS),
    day_2026 = dayabbr.(TWO_WEEKS .+ Year(1)),
    weekday_and_weekend_day = changes,
    OPSO_PVLITE = [round(demand_gap(pvlite_half_hours, day, 0)) for day in TWO_WEEKS],
    OPSO_PVLITE_moved = [
        day == first(TWO_WEEKS) ? missing : round(demand_gap(pvlite_half_hours, day, -1)) for day in TWO_WEEKS
    ],
)
````

```@raw html
</details>
```

| date | day_2025 | day_2026 | weekday_and_weekend_day | OPSO_PVLITE | OPSO_PVLITE_moved |
|:--|:--|:--|:--|--:|--:|
| 1 Jul | Tue | Wed | false | 74.0 | missing |
| 2 Jul | Wed | Thu | false | 71.0 | 165.0 |
| 3 Jul | Thu | Fri | false | 133.0 | 316.0 |
| 4 Jul | Fri | Sat | true | 570.0 | 281.0 |
| 5 Jul | Sat | Sun | false | 247.0 | 498.0 |
| 6 Jul | Sun | Mon | true | 610.0 | 389.0 |
| 7 Jul | Mon | Tue | false | 152.0 | 463.0 |
| 8 Jul | Tue | Wed | false | 59.0 | 99.0 |
| 9 Jul | Wed | Thu | false | 71.0 | 241.0 |
| 10 Jul | Thu | Fri | false | 123.0 | 248.0 |
| 11 Jul | Fri | Sat | true | 373.0 | 182.0 |
| 12 Jul | Sat | Sun | false | 165.0 | 227.0 |
| 13 Jul | Sun | Mon | true | 682.0 | 755.0 |
| 14 Jul | Mon | Tue | false | 183.0 | 348.0 |



### How demand on one date is calculated

> "For any historical weather year, the half-hourly model described in Section 5.3 is used to generate a 'synthetic' time series for underlying demand for each combination of region (or sub-region), forecast year, and scenario." ([p. 62](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=62))

These are AEMO's steps for 6 July in reference year 2017, whose July is July 2016:

| Step | 6 July 2025 | 6 July 2026 | Source |
| --- | --- | --- | --- |
| 1. Take the weather of the same date in the reference year, with temperatures [adjusted for future warming](#Future-warming-changes-demand,-but-not-solar-and-wind) | 6 July 2016 | 6 July 2016 | [p. 62](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=62) |
| 2. Take the calendar of the forecast date | Sunday | Monday | [p. 54](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=54) |
| 3. Calculate underlying demand for each half-hour from steps 1 and 2 with AEMO's half-hourly model, and add large industrial loads, which are modelled separately | Sunday demand in the weather of 6 July 2016 | Monday demand in the weather of 6 July 2016 | [p. 54](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=54) and [p. 62](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=62) |
| 4. Add the effect of rooftop PV, non-scheduled solar, batteries, EV charging, vehicle-to-home, and other non-scheduled generation, which gives `OPSO` | Rooftop PV in the weather of 6 July 2016 | Rooftop PV in the weather of 6 July 2016 | [pp. 62–63](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=62) |
| 5. Scale `OPSO` to the year's maximum, minimum, and energy targets | FY2025–26 targets | FY2026–27 targets | [p. 63](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=63) |
| 6. Add electrification | FY2025–26 | FY2026–27 | [p. 63](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=63) |

The traces are therefore model results on every date, also on dates whose day of the week matches the reference year.
Measured demand enters through the data that the model is fitted to, which include ["Historical underlying demand"](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=52).
The method is new in this issue of the methodology, which lists "Updates to the half-hourly demand trace method (Section 6) to include a new synthetic trace development method" ([p. 15](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=15)).

#### Machine learning fits the model, and the model gives a fixed result

> "AEMO uses a selection of Machine Learning algorithms to derive a model with good fit and strong predictive power." ([p. 54](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=54))

AEMO uses these algorithms, such as LASSO, gradient boosting regression, and random forests ([p. 54](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=54)), to learn how demand depends on the weather and the calendar.
They do not forecast the weather.

| Part | How AEMO makes it | Machine learning |
| --- | --- | --- |
| Weather of the reference year | Weather station observations ([2025 IASR, p. 55](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=55)) | No |
| Warming to the forecast year | A "quantile-to-quantile matching algorithm" that scales temperatures to climate model projections ([p. 70](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=70)) | No |
| Underlying demand | The half-hourly model, from the weather, public holidays, day of the week, month ([p. 54](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=54)), and hour ([p. 53](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=53)) | Yes, to fit the model |
| Growth of demand | "long-term growth indices based on economic conditions such as price and GSP, demographic conditions such as connections growth, and technological conditions such as appliance uptake and energy efficiency improvements" ([p. 54](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=54)) | Not named |
| Wind | "an empirical machine learning model to estimate generator output as a function of wind speed and temperature" ([2025 IASR, p. 153](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=153)) | Yes |
| Utility solar | "resource-to-power conversion models" ([2025 IASR, p. 153](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=153)) | Not named |

Once it is fitted, the model is a fixed function, so the same weather and the same calendar give the same demand in the same forecast year.
AEMO adds randomness where it simulates the probability-of-exceedance targets, with "25 or more distinct in-sample residual traces" ([p. 55](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=55)).

To test whether AEMO's fitted model is deterministic for the same weather and calendar, the check below uses the fact that reference year 2025 [repeats the weather of 2024 from April to June](../reference/known-issues-in-aemo-inputs.md#April-to-June-of-reference-year-2025).
Because AEMO scales each reference year's `OPSO` to its own annual targets, this check fits one linear scale and shift to align reference years 2024 and 2023 to 2025, adds rooftop PV back so the comparison is before PV subtraction, and leaves out June (where AEMO scales the highest winter demand days separately, [p. 87](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=87)).
The figure compares the resulting NSW demand before electrification over two weeks of May 2026 in reference years 2025, 2024, and 2023.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
SAME_WEATHER_DAYS = Date(2026, 4, 5):Day(1):Date(2026, 5, 31)
function demand_before_electrification(region, reference_year)
    opso, business, residential = (
        half_hours_by_date(read_trace(component; region, reference_year)) for
        component in ("OPSO", "ELECTRIFICATION_BUS", "ELECTRIFICATION_RES")
    )
    return Dict(
        day => opso[day] .- business[day] .- residential[day] for day in SAME_WEATHER_DAYS
    )
end
function fitted_to_2025(region, reference_year)
    rooftop_pv(year) = join_days(
        half_hours_by_date(read_trace("PV_TOT"; region, reference_year = year)),
        SAME_WEATHER_DAYS,
    )
    target = join_days(demand_before_electrification(region, 2025), SAME_WEATHER_DAYS)
    source =
        join_days(demand_before_electrification(region, reference_year), SAME_WEATHER_DAYS)
    inputs = [source ones(length(source))]
    return target .+ rooftop_pv(2025),
    inputs * (inputs \ target) .+ rooftop_pv(reference_year)
end
error_percent(actual, predicted) = 100 * mean(abs, actual .- predicted) / mean(actual)
repeat_error(region, reference_year) =
    round(error_percent(fitted_to_2025(region, reference_year)...); digits = 2)

nsw_2025, nsw_2024 = fitted_to_2025("NSW", 2024)
_, nsw_2023 = fitted_to_2025("NSW", 2023)
may_days = Date(2026, 5, 4):Day(1):Date(2026, 5, 17)
may_half_hours =
    (48*Dates.value(first(may_days)-first(SAME_WEATHER_DAYS))) .+ (1:(48*length(may_days)))
may_hours = range(4; step = 1 / 48, length = length(may_half_hours))
plot(
    may_hours,
    nsw_2025[may_half_hours];
    color = FIRST_COLOR,
    linewidth = 5,
    alpha = 0.45,
    label = "RefYear 2025",
    legend = :outertop,
    legend_columns = 3,
    foreground_color_legend = nothing,
    xticks = 4:17,
    xlims = (4, 18),
    xlabel = "Day of May 2026",
    ylabel = "MW",
    yformatter = :plain,
    size = (1200, 420),
    left_margin = 6Plots.mm,
    bottom_margin = 6Plots.mm,
    gridalpha = 0.08,
)
plot!(
    may_hours,
    nsw_2023[may_half_hours];
    color = "#898781",
    linewidth = 1.2,
    label = "RefYear 2023, other weather",
)
plot!(
    may_hours,
    nsw_2024[may_half_hours];
    color = SECOND_COLOR,
    linewidth = 1.4,
    label = "RefYear 2024, same weather",
)
````

```@raw html
</details>
```

![](demand-trace-calendar-fig-5.png)

The table gives the mean absolute difference from reference year 2025 from 5 April to 31 May 2026, in percent of demand.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
repeat_table = DataFrame(
    region = REGIONS,
    same_weather_2024 = repeat_error.(REGIONS, 2024),
    other_weather_2023 = repeat_error.(REGIONS, 2023),
)
````

```@raw html
</details>
```

| region | same_weather_2024 | other_weather_2023 |
|:--|--:|--:|
| NSW | 0.22 | 4.02 |
| QLD | 0.18 | 4.86 |
| VIC | 0.25 | 4.44 |
| SA | 0.4 | 5.99 |
| TAS | 0.06 | 3.93 |



In every region, reference years 2025 and 2024 (same April–May weather and forecast calendar) give nearly the same demand, as expected if AEMO's fitted model has no random part.

#### The day of the week in the reference year does not matter

6 July 2016 was a Wednesday, and 10 July 2016 was a Sunday.
AEMO maps the dates of the reference year to the forecast year, and not its days of the week ([p. 62](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=62)), so only the weather of 6 July and 10 July 2016 should matter.

To test this in the published traces, the first two panels compare each date as a forecast Wednesday and as a forecast Sunday, averaged across FY2025–26 to FY2044–45 and scaled to July 2033.
The third panel extends this check to every date of FY2016–17, grouped by its historical day of the week in 2016–17, dividing its forecast-Sunday demand by its forecast midweek (Tuesday–Thursday) demand.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
DAY_NAMES = dayabbr.(Date(2016, 7, 4):Day(1):Date(2016, 7, 10))
function without_holidays(day)
    holiday_mondays =
        (nth_weekday(year(day), 10, Monday, 1), nth_weekday(year(day), 6, Monday, 2))
    return !(month(day) in (12, 1)) &&
           abs(day - easter_sunday(year(day))) > Day(3) &&
           !(monthday(day) in ((4, 25), (4, 26), (4, 27))) &&
           !(day in holiday_mondays)
end
mean_day(profiles, days) = mean(profiles[day] for day in days)
FORECAST_DAYS = filter(without_holidays, Date(2025, 7, 1):Day(1):Date(2045, 6, 30))
is_midweek(day) = dayofweek(day) in (Tuesday, Wednesday, Thursday)
month_days(day) = firstdayofmonth(day):Day(1):lastdayofmonth(day)
historical_days(reference_year) =
    Date(reference_year-1, 7, 1):Day(1):Date(reference_year, 6, 30)

function sunday_ratios(reference_year)
    level = daily_mean("OPSO_PVLITE"; reference_year)
    monthly = Dict(
        day => mean(level[other] for other in month_days(day) if is_midweek(other)) for
        day in unique(firstdayofmonth.(FORECAST_DAYS))
    )
    relative(days) = mean(level[day] / monthly[firstdayofmonth(day)] for day in days)
    ratios =
        DataFrame(date = Date[], historical_day = Int[], sunday_over_midweek = Float64[])
    by_date = Dict{Tuple{Int,Int},Vector{Date}}()
    foreach(day -> push!(get!(by_date, monthday(day), Date[]), day), FORECAST_DAYS)
    for date in historical_days(reference_year)
        days = get(by_date, monthday(date), Date[])
        sundays, midweek =
            filter(d -> dayofweek(d) == Sunday, days), filter(is_midweek, days)
        (isempty(sundays) || isempty(midweek)) && continue
        push!(ratios, (date, dayofweek(date), relative(sundays) / relative(midweek)))
    end
    return ratios
end
ratios_2017 = sunday_ratios(2017)
ratios_all = reduce(vcat, sunday_ratios.(REFERENCE_YEARS))
mean_by_day(ratios) = [
    round(mean(ratios.sunday_over_midweek[ratios.historical_day .== day]); digits = 3)
    for day = 1:7
]
historical_day_table = DataFrame(
    day_in_reference_year = DAY_NAMES,
    dates_2017 = [count(==(day), ratios_2017.historical_day) for day = 1:7],
    ratio_2017 = mean_by_day(ratios_2017),
    dates_all_years = [count(==(day), ratios_all.historical_day) for day = 1:7],
    ratio_all_years = mean_by_day(ratios_all),
)

function scaled_day(date, day_of_week)
    days = filter(
        d -> monthday(d) == monthday(date) && dayofweek(d) == day_of_week,
        FORECAST_DAYS,
    )
    midweek_mean(day) = mean_day(pvlite_half_hours, filter(is_midweek, month_days(day)))
    return mean(pvlite_half_hours[day] ./ midweek_mean(day) for day in days) .*
           midweek_mean(Date(2033, 7, 1))
end
function historical_day_panel(date)
    panel = plot(;
        title = "$(day(date)) July, a $(dayname(date)) in 2016",
        titlefontsize = 11,
        xticks = 0:4:24,
        xlabel = "Hour",
        ylabel = "MW",
        ylims = (7500, 15500),
        yformatter = :plain,
        legend = :bottomright,
        foreground_color_legend = nothing,
        background_color_legend = nothing,
        gridalpha = 0.08,
    )
    hours = 0.5:0.5:24
    for (day_of_week, color) in ((Wednesday, SECOND_COLOR), (Sunday, FIRST_COLOR))
        label = "As a forecast $(dayname(day_of_week))"
        plot!(panel, hours, scaled_day(date, day_of_week); color, linewidth = 2, label)
    end
    return panel
end
ratio_panel = scatter(
    ratios_2017.historical_day,
    ratios_2017.sunday_over_midweek;
    color = "#898781",
    alpha = 0.35,
    markersize = 3,
    markerstrokewidth = 0,
    label = "One date",
    title = "Sunday over midweek demand",
    titlefontsize = 11,
    xticks = (1:7, DAY_NAMES),
    xlabel = "Day of the week in FY2016–17",
    ylims = (0.8, 1.1),
    legend = :topleft,
    foreground_color_legend = nothing,
    background_color_legend = nothing,
    gridalpha = 0.08,
)
scatter!(
    ratio_panel,
    1:7,
    historical_day_table.ratio_2017;
    color = FIRST_COLOR,
    markersize = 7,
    markerstrokewidth = 0,
    label = "Mean",
)
plot(
    historical_day_panel(Date(2016, 7, 6)),
    historical_day_panel(Date(2016, 7, 10)),
    ratio_panel;
    layout = (1, 3),
    size = (1500, 430),
    left_margin = 7Plots.mm,
    bottom_margin = 8Plots.mm,
)
````

```@raw html
</details>
```

![](demand-trace-calendar-fig-6.png)

The table gives the mean of the third panel, for reference year 2017 and for all 23 reference years.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
historical_day_table
````

```@raw html
</details>
```

| day_in_reference_year | dates_2017 | ratio_2017 | dates_all_years | ratio_all_years |
|:--|--:|--:|--:|--:|
| Mon | 43 | 0.948 | 983 | 0.946 |
| Tue | 42 | 0.945 | 983 | 0.946 |
| Wed | 43 | 0.946 | 984 | 0.944 |
| Thu | 42 | 0.945 | 983 | 0.944 |
| Fri | 43 | 0.944 | 983 | 0.944 |
| Sat | 43 | 0.944 | 984 | 0.946 |
| Sun | 43 | 0.953 | 983 | 0.947 |



In NSW, a forecast Sunday has about 5% less demand than midweek, whatever day of the week the date was in the reference year.
This agrees with p. 62: 6 July 2016 gives its weather, and not that it was a Wednesday.
The ratios do not identify the method on their own, because demand that is shifted or adjusted from measured days can give equal ratios too.
The next section compares the methods.

#### Shift, replace, or calculate

Three candidate methods could align days of the week across forecast years: shifting whole days, replacing a date's demand with a neighbouring day that has the right day of the week, or calculating demand for the new day of the week on the same date's weather.
To test which one AEMO uses in the 2026 ISP traces, FY2033–34 provides a direct baseline, because every date has the same day of the week as in the reference year, so there is nothing to shift or replace.
Reference year 2017 starts on 1 July 2016 and reference year 2023 on 1 July 2022, both Fridays.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
financial_year_label(year) = "FY$(year)–$(lpad((year + 1) % 100, 2, '0'))"
forecast_date(date, financial_year) =
    Date(financial_year + (month(date) < 7), month(date), day(date))
function matching_dates(reference_year, financial_year)
    return count(historical_days(reference_year)) do date
        dayofweek(date) == dayofweek(forecast_date(date, financial_year))
    end
end
calendars = DataFrame(
    financial_year = financial_year_label.(2033:2035),
    first_day = [dayname(Date(year, 7, 1)) for year = 2033:2035],
    dates_matching_2017 = [matching_dates(2017, year) for year = 2033:2035],
    dates_matching_2023 = [matching_dates(2023, year) for year = 2033:2035],
)
````

```@raw html
</details>
```

| financial_year | first_day | dates_matching_2017 | dates_matching_2023 |
|:--|:--|--:|--:|
| FY2033–34 | Friday | 365 | 365 |
| FY2034–35 | Saturday | 0 | 0 |
| FY2035–36 | Sunday | 0 | 0 |



In FY2033–34, all 365 dates match both reference years. In FY2034–35, every date is one day of the week later.
10 July was a Sunday in 2016 and in 2022. It is a Sunday again in 2033, a Monday in 2034, and a Tuesday in 2035.

To illustrate how day of the week and weather act separately in AEMO's traces, the left panel holds the weather fixed (10 July 2016) while changing the forecast day of the week (with growth from FY2033–34 divided out), and the right panel holds the forecast day fixed (Sunday 10 July 2033) while changing the reference-year weather.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
demand_by_reference_year = Dict(
    2017 => pvlite_half_hours,
    2023 => half_hours_by_date(read_trace("OPSO_PVLITE"; reference_year = 2023)),
)
BASE_DAYS = Date(2033, 7, 1):Day(1):Date(2034, 6, 30)
STUDY_DAYS =
    filter(day -> all(without_holidays, (day, day + Day(1), day + Year(1))), BASE_DAYS)
function growth_from_2033(profiles, month_number, years)
    midweek = filter(STUDY_DAYS) do day
        month(day) == month_number && dayofweek(day) in (Tuesday, Wednesday)
    end
    return mean_day(profiles, midweek .+ Year(years)) ./ mean_day(profiles, midweek)
end

one_date = Date(2033, 7, 10)
one_input_style = (
    titlefontsize = 11,
    xticks = 0:4:24,
    xlabel = "Hour",
    ylims = (7500, 14500),
    yformatter = :plain,
    legend = :bottomright,
    foreground_color_legend = nothing,
    background_color_legend = nothing,
    gridalpha = 0.08,
)
same_weather_panel = plot(;
    title = "10 July, weather of 10 July 2016 in all three years",
    ylabel = "MW",
    one_input_style...,
)
for (years, color) in ((0, FIRST_COLOR), (1, SECOND_COLOR), (2, "#1baf7a"))
    later = one_date + Year(years)
    growth = years == 0 ? 1 : growth_from_2033(pvlite_half_hours, 7, years)
    label = "$(dayname(later)), $(year(later))"
    plot!(
        same_weather_panel,
        0.5:0.5:24,
        pvlite_half_hours[later] ./ growth;
        color,
        linewidth = 2,
        label,
    )
end
same_day_panel = plot(; title = "10 July 2033, a Sunday in both", one_input_style...)
for (reference_year, color) in ((2017, FIRST_COLOR), (2023, "#6a4ce2"))
    plot!(
        same_day_panel,
        0.5:0.5:24,
        demand_by_reference_year[reference_year][one_date];
        color,
        linewidth = 2,
        label = "Weather of 10 July $(reference_year - 1)",
    )
end
plot(
    same_weather_panel,
    same_day_panel;
    layout = (1, 2),
    size = (1200, 430),
    left_margin = 6Plots.mm,
    bottom_margin = 6Plots.mm,
)
````

```@raw html
</details>
```

![](demand-trace-calendar-fig-7.png)

To test which of these three candidate methods AEMO uses, the table sets out what each one would produce for Monday 10 July 2034 in reference year 2017 (where 10 July 2016 and 10 July 2033 are Sundays):

| Candidate method | Expected demand on Monday 10 July 2034 |
| --- | --- |
| Shift: move whole days until the days of the week match | Would take demand of Monday 11 July 2033, with the weather of 11 July 2016. Solar, wind, and rooftop PV would also come from 11 July 2016. |
| Replace: copy a day that has the right day of the week | Would take demand of Monday 11 July 2033, with the weather of 11 July 2016. Solar, wind, and rooftop PV would stay on 10 July 2016. |
| Calculate: run the demand model for the new day of the week | Would calculate Monday demand with the weather of 10 July 2016. Solar, wind, and rooftop PV would stay on 10 July 2016. |

The figure draws AEMO's trace for four dates of July 2034 that change between a weekday and a weekend day, with the demand that each method predicts from FY2033–34.
For *shift* and *replace*, the prediction is the demand of the next date of July 2033, which has the right day of the week.
For *calculate*, it is the demand of the same date of 2033, multiplied by the average change of the other dates within six weeks that change in the same way, such as from Sunday to Monday.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
changes_type(day) = is_weekend(day) != is_weekend(day + Year(1))
CHANGED_DAYS = filter(changes_type, STUDY_DAYS)
KEPT_DAYS = filter(!changes_type, STUDY_DAYS)
aemo_demand(profiles, day) =
    profiles[day+Year(1)] ./ growth_from_2033(profiles, month(day), 1)
copied_demand(profiles, day) = profiles[day+Day(1)]
function calculated_demand(profiles, day)
    peers = filter(CHANGED_DAYS) do peer
        peer != day && dayofweek(peer) == dayofweek(day) && abs(peer - day) <= Day(42)
    end
    change =
        mean(aemo_demand(profiles, peer) for peer in peers) ./ mean_day(profiles, peers)
    return profiles[day] .* change
end

function method_panel(reference_year, day)
    profiles = demand_by_reference_year[reference_year]
    later = day + Year(1)
    panel = plot(;
        title = "$(dayname(later)) $(Dates.day(later)) July 2034, RefYear $(reference_year)",
        titlefontsize = 9,
        legend = false,
        xticks = 0:6:24,
        xlabel = "Hour",
        ylabel = "MW",
        ylims = (8000, 16000),
        yformatter = :plain,
        gridalpha = 0.08,
    )
    hours = 0.5:0.5:24
    plot!(
        panel,
        hours,
        aemo_demand(profiles, day);
        color = "#1a1a1a",
        linewidth = 5,
        alpha = 0.3,
    )
    plot!(panel, hours, copied_demand(profiles, day); color = SECOND_COLOR, linewidth = 1.5)
    plot!(
        panel,
        hours,
        calculated_demand(profiles, day);
        color = FIRST_COLOR,
        linewidth = 1.5,
    )
    return panel
end
method_key = plot(;
    legend = :top,
    legend_columns = 3,
    framestyle = :none,
    legendfontsize = 9,
    foreground_color_legend = nothing,
)
plot!(
    method_key,
    [NaN],
    [NaN];
    color = "#1a1a1a",
    linewidth = 5,
    alpha = 0.3,
    label = "AEMO's trace",
)
plot!(
    method_key,
    [NaN],
    [NaN];
    color = SECOND_COLOR,
    linewidth = 1.5,
    label = "If shifted or replaced",
)
plot!(
    method_key,
    [NaN],
    [NaN];
    color = FIRST_COLOR,
    linewidth = 1.5,
    label = "If calculated",
)
METHOD_DATES = [Date(2033, 7, day) for day in (8, 10, 15, 17)]
plot(
    method_key,
    [method_panel(year, date) for year in (2017, 2023) for date in METHOD_DATES]...;
    layout = @layout([a{0.07h}; grid(2, 4)]),
    size = (1400, 640),
    left_margin = 4Plots.mm,
    bottom_margin = 6Plots.mm,
)
````

```@raw html
</details>
```

![](demand-trace-calendar-fig-8.png)

To score the candidate methods across the full year, the table gives the mean absolute error of each prediction against AEMO's FY2034–35 trace, in percent of demand, split into dates that switch between weekday and weekend and dates that do not.
On the dates that do not switch, `other_if_shifted` predicts demand from the next date of FY2033–34, and `other_if_kept` from the same date, which has the same weather.
This check excludes December, January, Easter, Anzac Day, Labour Day, and King's Birthday to avoid holiday effects.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function mean_error(reference_year, days, prediction)
    profiles = demand_by_reference_year[reference_year]
    errors = [
        error_percent(aemo_demand(profiles, day), prediction(profiles, day)) for day in days
    ]
    return round(mean(errors); digits = 2)
end
same_date_demand(profiles, day) = profiles[day]
method_errors = DataFrame(
    reference_year = [2017, 2023],
    changed_dates = length(CHANGED_DAYS),
    changed_if_shifted_or_replaced = [
        mean_error(y, CHANGED_DAYS, copied_demand) for y in (2017, 2023)
    ],
    changed_if_calculated = [
        mean_error(y, CHANGED_DAYS, calculated_demand) for y in (2017, 2023)
    ],
    other_dates = length(KEPT_DAYS),
    other_if_shifted = [mean_error(y, KEPT_DAYS, copied_demand) for y in (2017, 2023)],
    other_if_kept = [mean_error(y, KEPT_DAYS, same_date_demand) for y in (2017, 2023)],
)
````

```@raw html
</details>
```

| reference_year | changed_dates | changed_if_shifted_or_replaced | changed_if_calculated | other_dates | other_if_shifted | other_if_kept |
|--:|--:|--:|--:|--:|--:|--:|
| 2017 | 81 | 3.18 | 0.99 | 198 | 3.0 | 0.77 |
| 2023 | 81 | 2.84 | 0.9 | 198 | 2.68 | 0.8 |



These errors rule out *shift* and *replace*: demand keeps the weather of the same date and changes with the new day of the week.
That is the result that the calculation on [p. 62](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=62) gives.

### EV charging

The two EV charging traces are drawn in the same way as rooftop PV, solar, and wind.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
two_week_figure([
    "Uncoordinated (EV)" => half_hours["EV"],
    "Coordinated (EVVPP)" => half_hours["EVVPP"],
])
````

```@raw html
</details>
```

![](demand-trace-calendar-fig-9.png)

### Every day and every year

The figures above show 1–14 July.
The next table compares every day of FY2025–26 with the same date one year later, and with the dates up to three days before and after it.
Rooftop PV, demand, and EV charging grow from one year to the next, so each day is first divided by its daily mean, which leaves the shape of the day.
Each cell is the mean absolute difference between the two shapes over the financial year, in percent.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
OFFSETS = -3:3

function shape_difference(profiles, financial_year, offset; level = mean)
    shape(values) = values ./ level(values)
    differences = Float64[]
    for day = Date(financial_year, 7, 1):Day(1):Date(financial_year+1, 6, 30)
        later = day + Year(1) + Day(offset)
        haskey(profiles, later) || continue
        push!(differences, mean(abs, shape(profiles[later]) .- shape(profiles[day])))
    end
    return 100 * mean(differences)
end

function best_offset(trace, financial_year)
    return OFFSETS[argmin([
        shape_difference(half_hours[trace], financial_year, offset) for offset in OFFSETS
    ])]
end

shape_table = DataFrame(trace = DATE_TRACES)
for offset in OFFSETS
    shape_table[!, @sprintf("%+d days", offset)] = [
        round(shape_difference(half_hours[trace], 2025, offset); digits = 2) for
        trace in DATE_TRACES
    ]
end
shape_table.best_offset = [best_offset(trace, 2025) for trace in DATE_TRACES]
shape_table
````

```@raw html
</details>
```

| trace | -3 days | -2 days | -1 days | +0 days | +1 days | +2 days | +3 days | best_offset |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|
| PV | 11.88 | 11.98 | 11.31 | 0.0 | 11.31 | 11.98 | 11.88 | 0 |
| PV_TOT | 12.02 | 12.26 | 11.6 | 0.05 | 11.6 | 12.26 | 12.02 | 0 |
| Utility solar | 10.27 | 9.91 | 8.89 | 0.0 | 8.89 | 9.91 | 10.27 | 0 |
| Wind | 23.43 | 23.48 | 21.53 | 0.0 | 21.53 | 23.48 | 23.43 | 0 |
| OPSO_PVLITE | 4.45 | 4.08 | 3.21 | 1.59 | 3.96 | 4.41 | 4.52 | 0 |
| EVVPP | 133.73 | 130.44 | 125.53 | 37.43 | 122.4 | 130.18 | 131.03 | 0 |
| EV | 5.66 | 3.44 | 1.24 | 3.35 | 5.56 | 5.61 | 5.64 | -1 |



The next table compares each utility solar and wind site with itself, half-hour by half-hour, on the same dates of FY2025–26 and FY2026–27.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
is_rez(file) = occursin(r"^(Distribution_REZ|(REZ_)?[NQSTV][1-9]\d*[a-z]?)_", file)
function site_match(trace)
    table = sites[trace]
    in_year(year) = filter(:date => in(Date(year, 7, 1):Day(1):Date(year+1, 6, 30)), table)
    first_values, second_values = (Matrix(in_year(y)[:, HALF_HOURS]) for y in (2025, 2026))
    files = in_year(2025).source_file
    same = combine(
        groupby(
            DataFrame(
                file = files,
                same = vec(all(first_values .== second_values; dims = 2)),
            ),
            :file,
        ),
        :same => all => :same,
    )
    return (;
        trace,
        sites = nrow(same),
        rez_profiles = count(is_rez, same.file),
        identical_sites = count(same.same),
        identical_rez_profiles = count(is_rez.(same.file) .& same.same),
    )
end
site_matches = DataFrame([site_match("Utility solar"), site_match("Wind")])
````

```@raw html
</details>
```

| trace | sites | rez_profiles | identical_sites | identical_rez_profiles |
|:--|--:|--:|--:|--:|
| Utility solar | 248 | 83 | 248 | 83 |
| Wind | 206 | 93 | 206 | 93 |



The next check repeats that year-on-year shape comparison across the full horizon up to FY2054–55 vs FY2055–56, listing in the last column the starting years of pairs that share each best offset.
For this check, utility solar and wind are read for FY2025–26, FY2026–27, and FY2035–36 only.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
SITE_YEARS = [2025, 2026, 2035]
later_years = DataFrame(
    (trace = trace, best_offset = best_offset(trace, year), year = year) for
    trace in ["PV_TOT", "Utility solar", "Wind", "OPSO_PVLITE", "EVVPP", "EV"] for
    year in (haskey(SITE_READERS, trace) ? SITE_YEARS : 2025:2054)
)
offsets_by_year = combine(
    groupby(later_years, [:trace, :best_offset]; sort = false),
    :year => length => :pairs,
    :year => (years -> join(years, ", ")) => :first_year_starts,
)
````

```@raw html
</details>
```

| trace | best_offset | pairs | first_year_starts |
|:--|--:|--:|:--|
| PV_TOT | 0 | 30 | 2025, 2026, 2027, 2028, 2029, 2030, 2031, 2032, 2033, 2034, 2035, 2036, 2037, 2038, 2039, 2040, 2041, 2042, 2043, 2044, 2045, 2046, 2047, 2048, 2049, 2050, 2051, 2052, 2053, 2054 |
| Utility solar | 0 | 3 | 2025, 2026, 2035 |
| Wind | 0 | 3 | 2025, 2026, 2035 |
| OPSO_PVLITE | 0 | 30 | 2025, 2026, 2027, 2028, 2029, 2030, 2031, 2032, 2033, 2034, 2035, 2036, 2037, 2038, 2039, 2040, 2041, 2042, 2043, 2044, 2045, 2046, 2047, 2048, 2049, 2050, 2051, 2052, 2053, 2054 |
| EVVPP | 0 | 30 | 2025, 2026, 2027, 2028, 2029, 2030, 2031, 2032, 2033, 2034, 2035, 2036, 2037, 2038, 2039, 2040, 2041, 2042, 2043, 2044, 2045, 2046, 2047, 2048, 2049, 2050, 2051, 2052, 2053, 2054 |
| EV | -1 | 23 | 2025, 2026, 2028, 2029, 2030, 2032, 2033, 2034, 2036, 2037, 2038, 2040, 2041, 2042, 2044, 2045, 2046, 2048, 2049, 2050, 2052, 2053, 2054 |
| EV | -2 | 7 | 2027, 2031, 2035, 2039, 2043, 2047, 2051 |



Coordinated EV charging puts most of its energy into a few half-hours.
The next result is the share of the days of FY2025–26 on which `EVVPP` peaks in the same half-hour one year later, on the same date and on the same day of the week.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function same_peak_share(profiles, offset)
    days = Date(2025, 7, 1):Day(1):Date(2026, 6, 30)
    same =
        [argmax(profiles[day]) == argmax(profiles[day+Year(1)+Day(offset)]) for day in days]
    return round(mean(same); digits = 2)
end
evvpp_peaks = (
    same_date = same_peak_share(half_hours["EVVPP"], 0),
    same_day_of_week = same_peak_share(half_hours["EVVPP"], -1),
)
````

```@raw html
</details>
```

````
(same_date = 0.74, same_day_of_week = 0.17)
````


The last table gives the lowest and highest daily mean of the two EV charging traces in July 2026, in MW, on weekdays and on weekends.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function july_levels(trace)
    levels = daily_mean(trace)
    days = Date(2026, 7, 1):Day(1):Date(2026, 7, 31)
    weekdays = [levels[day] for day in days if dayofweek(day) <= Friday]
    weekends = [levels[day] for day in days if dayofweek(day) >= Saturday]
    lowest(values) = round(minimum(values); digits = 4)
    highest(values) = round(maximum(values); digits = 4)
    return (;
        trace,
        weekday_lowest = lowest(weekdays),
        weekday_highest = highest(weekdays),
        weekend_lowest = lowest(weekends),
        weekend_highest = highest(weekends),
    )
end
ev_levels = DataFrame(july_levels.(["EV", "EVVPP"]))
````

```@raw html
</details>
```

| trace | weekday_lowest | weekday_highest | weekend_lowest | weekend_highest |
|:--|--:|--:|--:|--:|
| EV | 52.5722 | 52.5722 | 58.2747 | 58.2747 |
| EVVPP | 0.2018 | 0.2018 | 0.2277 | 0.2277 |



**Insights**

- Rooftop PV, solar, and wind have the same shape on the same date, whatever the day of the week. After a shift of one day to match the days of the week, they no longer agree.
- Demand uses the weather of the same date in the reference year and changes with the day of the week, mostly between weekdays and weekend days. On the ten dates of 1–14 July that are weekdays in both years, or weekend days in both, it is nearly the same.
- On 4, 6, 11, and 13 July, a weekday in one year is a weekend day in the other. The weather is the same, and demand is different.
- The traces show that AEMO [neither shifts nor replaces days](#Shift,-replace,-or-calculate). For every date of a forecast year, it [calculates demand](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=62) from the weather of the same date in the reference year and the day of the week of the forecast date. It does not take the weather or the demand of a historical date that had that day of the week.
- Moving 2026 by one day puts Mondays on Mondays but pairs different weather. Nine of the ten dates can still be compared, and all nine then match worse.
- On 4, 6, and 11 July, the moved trace matches better, because the change between a weekday and a weekend day is larger there than the change from one day of weather to the next.
- `EV` matches on the same day of the week and not on the same date. The match is one day back, or two days back when the first financial year has a 29 February.
- `EVVPP` charges in the same hours on most dates, while its daily energy has one value for weekdays and one for weekends in the month. AEMO describes it as "targeting low demand periods" ([p. 64](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64)), and low demand depends on both the weather and the day of the week.
- These results apply in every financial year to FY2055–56 for demand, rooftop PV, and `EVVPP`, and in the three pairs read for utility solar and wind, including FY2035–36.
- [April to June of reference year 2025](../reference/known-issues-in-aemo-inputs.md#April-to-June-of-reference-year-2025) is an exception, because utility solar there has different weather from demand, rooftop PV, and wind.
- The weather is not shifted by days. The shift "between -3 and 3 days" on [p. 55](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=55) applies to the simulations that set the probability-of-exceedance targets.

## Future warming changes demand, but not solar and wind

> "For demand, AEMO adjusts historical weather outcomes to apply in future years based on the outcomes projected by forecast climate models." ([2025 Inputs, Assumptions and Scenarios Report, p. 160](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=160))

Demand comes from AEMO's internal demand model, which uses both the weather sequence of the reference year and AEMO's climate-change temperature adjustments (input vintage "January 2019 (CMIP5)", [2025 IASR, p. 160](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=160)):

- The inputs of the half-hourly model include "Projected climate change adjusted dry temperature" ([p. 52](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=52)).
- The adjustment is made for each reference year and forecast year: "Scale up each historical half-hour for each historical weather year to match each projected weather year" ([p. 72](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=72)).
- The targets to which AEMO scales the traces also include future warming: "AEMO incorporates climate change into its minimum and maximum demand forecast as well as its annual consumption forecast" ([p. 70](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=70)).

The next comparisons use FY2033–34 and FY2050–51, in which every date has the same day of the week and the same reference-year weather.

### Solar and wind do not change

Demand includes future warming. The solar, wind, rooftop PV, and mainland hydro traces and the seasonal ratings of the 2026 ISP do not:

- **Utility solar, wind, and rooftop PV:** AEMO builds solar and wind traces from historical weather, such as reanalysis wind speeds ([2025 IASR, p. 152](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=152)) and "solar irradiance data from Solcast" ([p. 153](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=153)), and rooftop PV from "estimates of historical half-hourly normalised generation" ([Electricity Demand Forecasting Methodology, p. 73](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=73)).
- **Hydro inflows:** The `RefYear5000` traces are the same for all three scenarios, and the mainland traces repeat every 16 years ([Climate change in hydro inflow](../reference/known-issues-in-aemo-inputs.md#Climate-change-in-hydro-inflow)).
- **Transmission lines and thermal generators:** In AEMO's capacity outlook model and in ParseISP, lines have seasonal notional transfer limits ([2025 ISP Methodology, p. 15](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=15)) and thermal generators have seasonal ratings ([p. 31](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=31)). Both follow the `Timeslice` calendar, which repeats every 16 years ([Seasonal ratings and timeslices](../../../editions/seasonal-ratings-and-timeslices.md)). AEMO uses climate factors for "transmission line thermal ratings in forecasting models where constraints are applied", but "At present, AEMO applies seasonal ratings for most regions", "except for Victoria where forecast dynamic line ratings are available for some transmission lines for application in the reliability forecasting models." ([2025 IASR, p. 160](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=160))

The table compares every half-hour of every utility solar and wind site between the two years, and the figure draws the first two weeks of January for the Central-West Orana REZ (N3).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
WARMING_YEARS = (2033, 2050)
in_financial_year(date, year) = Date(year, 7, 1) <= date <= Date(year + 1, 6, 30)
function two_climates(trace)
    table = read_sites(trace; target_years = [2033, 2034, 2050, 2051])
    return Tuple(
        filter(:date => date -> in_financial_year(date, year), table) for
        year in WARMING_YEARS
    )
end
site_climates = Dict(trace => two_climates(trace) for trace in ("Utility solar", "Wind"))
function identical_site_days(trace)
    first_table, last_table = site_climates[trace]
    same = all(
        Matrix(first_table[:, HALF_HOURS]) .== Matrix(last_table[:, HALF_HOURS]);
        dims = 2,
    )
    return (; trace, site_days = length(same), identical = count(same))
end
climate_matches = DataFrame(identical_site_days.(["Utility solar", "Wind"]))
````

```@raw html
</details>
```

| trace | site_days | identical |
|:--|--:|--:|
| Utility solar | 90520 | 90520 |
| Wind | 75190 | 75190 |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia

function climate_panel(title, trace, site; kwargs...)
    first_profiles, last_profiles =
        (half_hours_by_date(one_site(table, site)) for table in site_climates[trace])
    first_days = Date(2034, 1, 1):Day(1):Date(2034, 1, 14)
    hours = range(1; step = 1 / 48, length = 48 * length(first_days))
    panel = plot(;
        title,
        titlefontsize = 11,
        xticks = 1:14,
        xlims = (1, 15),
        ylabel = "Share of capacity",
        gridalpha = 0.08,
        foreground_color_legend = nothing,
        kwargs...,
    )
    plot!(
        panel,
        hours,
        join_days(first_profiles, first_days);
        color = FIRST_COLOR,
        linewidth = 4,
        alpha = 0.45,
        label = "January 2034",
    )
    plot!(
        panel,
        hours,
        join_days(last_profiles, first_days .+ Year(17));
        color = SECOND_COLOR,
        linewidth = 1.2,
        label = "January 2051",
    )
    return panel
end
plot(
    climate_panel(
        "Solar, REZ N3",
        "Utility solar",
        "REZ_N3_Central-West_Orana_SAT";
        legend = :outertop,
        legend_columns = 2,
    ),
    climate_panel(
        "Wind, REZ N3",
        "Wind",
        "N3_WH_Central-West_Orana";
        legend = false,
        xlabel = "Day of January",
    );
    layout = (2, 1),
    size = (1100, 560),
    left_margin = 6Plots.mm,
    bottom_margin = 4Plots.mm,
)
````

```@raw html
</details>
```

![](demand-trace-calendar-fig-10.png)

### Demand grows more in warm months

For homes, AEMO expects "milder winters and warmer summers which, as a result, reduce heating load while increasing cooling load" ([p. 41](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=41)).
It makes the same adjustment for business demand outside large industrial loads ([p. 33](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=33)).
To check whether that seasonal shift appears in the published traces, the code below subtracts EV charging, customer batteries, vehicle-to-home, and electrification from `OPSO_PVLITE` and plots the remaining monthly growth from FY2033–34 to FY2050–51.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
ADDED_COMPONENTS = ["EV", "ESS", "RES_VTOH", "ELECTRIFICATION_BUS", "ELECTRIFICATION_RES"]
FINANCIAL_YEAR_MONTHS = [7:12; 1:6]
function monthly_growth(region)
    level = daily_mean("OPSO_PVLITE"; region)
    added = [daily_mean(component; region) for component in ADDED_COMPONENTS]
    remaining(day) = level[day] - sum(component[day] for component in added)
    month_mean(year, month_number) = mean(
        remaining(day) for
        day = Date(year, 7, 1):Day(1):Date(year+1, 6, 30) if month(day) == month_number
    )
    return [
        100 * (month_mean(2050, m) / month_mean(2033, m) - 1) for m in FINANCIAL_YEAR_MONTHS
    ]
end
growth_by_month = Dict(region => monthly_growth(region) for region in REGIONS)
REGION_COLORS = ["#2a78d6", "#eb6834", "#1baf7a", "#eda100", "#e87ba4"]
growth_figure = plot(;
    xticks = (1:12, monthabbr.(FINANCIAL_YEAR_MONTHS)),
    xlims = (0.2, 12.4),
    ylabel = "Growth (%)",
    legend = false,
    gridalpha = 0.08,
    size = (1000, 430),
    left_margin = 5Plots.mm,
    bottom_margin = 4Plots.mm,
)
hline!(growth_figure, [0]; color = :black, linewidth = 1)
for (region, color) in zip(REGIONS, REGION_COLORS)
    values = growth_by_month[region]
    plot!(
        growth_figure,
        1:12,
        values;
        color,
        linewidth = 2,
        marker = :circle,
        markersize = 5,
        markerstrokewidth = 0,
    )
    annotate!(growth_figure, 0.8, values[1], text(region, 9, :right))
end
growth_figure
````

```@raw html
</details>
```

![](demand-trace-calendar-fig-11.png)

The table gives the mean growth of June to August and of November to March, in percent.
The last two columns give the smallest and largest growth of residential electrification over all half-hours of the year, as a ratio.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
season_growth(region, months) =
    round(mean(growth_by_month[region][in(months).(FINANCIAL_YEAR_MONTHS)]); digits = 1)
function electrification_ratios(region)
    residential = half_hours_by_date(read_trace("ELECTRIFICATION_RES"; region))
    ratios = [residential[day+Year(17)] ./ residential[day] for day in BASE_DAYS]
    return extrema(reduce(vcat, ratios))
end
warming_table = DataFrame(
    region = REGIONS,
    june_to_august = season_growth.(REGIONS, Ref((6, 7, 8))),
    november_to_march = season_growth.(REGIONS, Ref((11, 12, 1, 2, 3))),
    electrification_lowest = [
        round(first(electrification_ratios(r)); digits = 3) for r in REGIONS
    ],
    electrification_highest = [
        round(last(electrification_ratios(r)); digits = 3) for r in REGIONS
    ],
)
````

```@raw html
</details>
```

| region | june_to_august | november_to_march | electrification_lowest | electrification_highest |
|:--|--:|--:|--:|--:|
| NSW | 5.6 | 10.3 | 3.594 | 3.594 |
| QLD | 3.7 | 6.6 | 3.784 | 3.784 |
| VIC | 6.3 | 11.4 | 3.026 | 3.026 |
| SA | 1.8 | 3.1 | 3.483 | 3.483 |
| TAS | -3.6 | -4.2 | 3.291 | 3.291 |



**Insights**

- Demand uses the weather of the reference year after AEMO adjusts it for projected warming.
- Utility solar and wind are the same in FY2033–34 and FY2050–51, so they include no warming between those years. Rooftop PV (`PV`) [keeps one growth ratio inside each month](#When-each-component-grows), so its days keep the same shape too.
- In NSW, QLD, VIC, and SA, demand grows more from November to March than from June to August, as warming would cause. Growth in cooling appliances has the same effect, so the traces do not show how much of the difference is warming. Tasmania does not show it.
- Residential electrification (`ELECTRIFICATION_RES`) grows by one ratio in every half-hour of the year, so its winter shape is not adjusted for milder winters.
- Solar, wind, the seasonal ratings of thermal generators and transmission lines, and the shape of residential electrification include no future warming. Demand already includes AEMO's warming, so a study that adds its own climate projection to this demand would count warming twice.

## Reference years and leap days

[2026 ISP PLEXOS Model Instructions, Table 1, p. 6](../../../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=6) names each reference year by its financial year, such as 2016-17.
A financial year contains a 29 February only when its ending calendar year is a leap year.
To check how AEMO fills 29 February in forecast leap years (2028 to 2056), the first table counts, for each reference year of NSW `PV_TOT`, how many leap forecast years repeat 28 February on 29 February.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function day_values(table, day)
    return collect(table[only(findall(==(day), table.date)), HALF_HOURS])
end

LEAP_FORECAST_YEARS = filter(isleapyear, 2028:2056)
function leap_years_repeating(reference_year)
    trace = read_trace("PV_TOT"; reference_year)
    return count(LEAP_FORECAST_YEARS) do year
        day_values(trace, Date(year, 2, 29)) == day_values(trace, Date(year, 2, 28))
    end
end
leap_days = combine(
    groupby(
        DataFrame(
            reference_year = REFERENCE_YEARS,
            leap_years_repeating = leap_years_repeating.(REFERENCE_YEARS),
        ),
        :leap_years_repeating,
    ),
    :reference_year => (years -> [collect(years)]) => :reference_years,
)
````

```@raw html
</details>
```

| leap_years_repeating | reference_years |
|--:|:--|
| 0 | [2004, 2008, 2012, 2016, 2020, 2024] |
| 8 | [2003, 2005, 2006, 2007, 2009, 2010, 2011, 2013, 2014, 2015, 2017, 2018, 2019, 2021, 2022, 2023, 2025] |



Conversely, FY2025–26 has no 29 February, so a leap reference year such as 2020 must drop 29 February in that forecast year.
To test whether dropping 29 February shifts 1 March, the second table compares 1 March 2026 of reference year 2020 against 28 February, 29 February, and 1 March 2028.
Because `ELECTRIFICATION_RES` scales uniformly across all 48 half-hours outside February, two dates with the same weather have zero spread across their 48 half-hourly ratios; this check reports that spread (maximum minus minimum ratio).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
electrification_2020 = read_trace("ELECTRIFICATION_RES"; reference_year = 2020)
march_2026 = day_values(electrification_2020, Date(2026, 3, 1))
leap_match = DataFrame(day_in_2028 = Date(2028, 2, 28):Day(1):Date(2028, 3, 1))
function ratio_spread(day)
    ratios = march_2026 ./ day_values(electrification_2020, day)
    return round(maximum(ratios) - minimum(ratios); digits = 4)
end
leap_match.ratio_spread = ratio_spread.(leap_match.day_in_2028)
leap_match
````

```@raw html
</details>
```

| day_in_2028 | ratio_spread |
|:--|--:|
| 2028-02-28 | 0.0101 |
| 2028-02-29 | 0.0109 |
| 2028-03-01 | 0.0 |



To check whether utility solar and wind handle 29 February the same way as rooftop PV, the third table counts how many traces repeat 28 February 2028 on 29 February 2028 (comparing half-hours `01` to `47`) across reference year 2017 (no 29 February) and four leap reference years.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function repeats_28_february(table)
    days = [
        filter(row -> row.Month == 2 && row.Day == day, table; view = true) for
        day in (28, 29)
    ]
    first_day, second_day = [Matrix(day[:, HALF_HOURS[1:47]]) for day in days]
    return [first_day[row, :] == second_day[row, :] for row in axes(first_day, 1)]
end

function traces_in_2028(trace, reference_year)
    trace == "PV_TOT" && return filter(:Year => ==(2028), read_trace(trace; reference_year))
    table = SITE_READERS[trace](download_root; reference_year, target_years = [2028])
    return sort(table, [:source_file, :Month, :Day])
end

leap_day_weather = DataFrame(
    map(
        Iterators.product(["PV_TOT", "Utility solar", "Wind"], [[2017], 2012:4:2024]),
    ) do (trace, reference_years)
        repeats = reduce(
            vcat,
            repeats_28_february(traces_in_2028(trace, y)) for y in reference_years
        )
        (
            reference_years = join(reference_years, ", "),
            trace,
            traces = length(repeats),
            repeating_28_february = count(repeats),
        )
    end |> vec,
)
````

```@raw html
</details>
```

| reference_years | trace | traces | repeating_28_february |
|:--|:--|--:|--:|
| 2017 | PV_TOT | 1 | 1 |
| 2017 | Utility solar | 248 | 248 |
| 2017 | Wind | 206 | 206 |
| 2012, 2016, 2020, 2024 | PV_TOT | 4 | 0 |
| 2012, 2016, 2020, 2024 | Utility solar | 992 | 984 |
| 2012, 2016, 2020, 2024 | Wind | 824 | 0 |



**Insights**

- Reference year `RefYear_2017` uses the weather of FY2016–17: July to December 2016 and January to June 2017, on the same dates in every forecast year.
- The regional `ELECTRIFICATION_RES` traces of reference years 2003–2010 and 2025 are an exception, because they [appear to contain the trace of another year](../reference/demand-components.md#Calendar-and-growth-of-the-traces).
- In every leap forecast year, a reference year without 29 February repeats 28 February's `PV_TOT` on 29 February.
- Reference year 2020 drops 29 February in FY2025–26, which has none, and 1 March keeps its own weather.
- On 29 February 2028, rooftop PV and wind of the leap reference years use their own 29 February, while almost every utility solar site repeats 28 February. On that date, utility solar is one day behind them.

## Weekends follow the forecast year

To check across multiple forecast years that weekends follow the forecast calendar rather than the historical reference year, the code below divides each day of NSW demand (`OPSO_PVLITE`) by its centred seven-day mean and compares weekends against weekdays.
The first column uses each forecast year's actual weekends; the second is a placebo check using the dates that were weekends three years earlier (now weekdays).
For FY2025–26, this check starts on 4 July so the centred seven-day window has three preceding days.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
opso = daily_mean("OPSO_PVLITE")

function weekend_ratio(daily, financial_year; years_earlier = 0)
    first_day = max(Date(financial_year, 7, 1), minimum(keys(daily)) + Day(3))
    days = first_day:Day(1):Date(financial_year+1, 6, 30)
    level = [daily[day] / mean(daily[day+Day(k)] for k = -3:3) for day in days]
    weekend = [dayofweek(day - Year(years_earlier)) >= Saturday for day in days]
    return mean(level[weekend]) / mean(level[.!weekend])
end

weekends = DataFrame(
    financial_year = financial_year_label.(2025:2027),
    own_weekends = [round(weekend_ratio(opso, year); digits = 3) for year = 2025:2027],
    weekends_three_years_earlier = [
        round(weekend_ratio(opso, year; years_earlier = 3); digits = 3) for year = 2025:2027
    ],
)
````

```@raw html
</details>
```

| financial_year | own_weekends | weekends_three_years_earlier |
|:--|--:|--:|
| FY2025–26 | 0.945 | 1.026 |
| FY2026–27 | 0.947 | 1.034 |
| FY2027–28 | 0.938 | 1.027 |



**Insights**

- Demand is lower on the forecast year's own weekends and not on the dates that were weekends three years earlier, so AEMO applies the forecast year's calendar to the historical weather.

## Weekend demand still follows the weather

To check whether weekend demand varies with weather rather than using a fixed weekend profile, the first table lists the daily means of the June 2026 weekends for demand, rooftop PV, and EV charging.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
pv_tot = daily_mean("PV_TOT")
ev_daily = daily_mean("EV")
june_2026 = Date(2026, 6, 1):Day(1):Date(2026, 6, 30)
june_weekends = DataFrame(date = filter(day -> dayofweek(day) >= Saturday, june_2026))
june_weekends.OPSO_PVLITE = [round(opso[day]) for day in june_weekends.date]
june_weekends.PV_TOT = [round(pv_tot[day]) for day in june_weekends.date]
june_weekends.EV = [round(ev_daily[day]; digits = 1) for day in june_weekends.date]
june_weekends
````

```@raw html
</details>
```

| date | OPSO_PVLITE | PV_TOT | EV |
|:--|--:|--:|--:|
| 2026-06-06 | 9290.0 | 1113.0 | 54.0 |
| 2026-06-07 | 9229.0 | 688.0 | 54.0 |
| 2026-06-13 | 8906.0 | 1111.0 | 54.0 |
| 2026-06-14 | 8560.0 | 1012.0 | 54.0 |
| 2026-06-20 | 8681.0 | 1036.0 | 54.0 |
| 2026-06-21 | 8725.0 | 1236.0 | 54.0 |
| 2026-06-27 | 9807.0 | 725.0 | 54.0 |
| 2026-06-28 | 9559.0 | 429.0 | 54.0 |



To measure the increase in demand from Sunday to Monday in identical weather, the second table pairs each June 2026 Sunday with the same calendar date in June 2027 (an ordinary Monday), excluding King's Birthday (the second Monday in June).
For this comparison, the code divides each 2027 value by the median growth of ordinary June weekdays from 2026 to 2027.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
kings_birthday = [nth_weekday(year, 6, Monday, 2) for year in (2026, 2027)]
ordinary_weekday(day) = dayofweek(day) <= Friday && !(day in kings_birthday)
june_growth = median(
    opso[day+Year(1)] / opso[day] for
    day in june_2026 if ordinary_weekday(day) && ordinary_weekday(day + Year(1))
)
same_weather = DataFrame(
    date = [
        day for day in june_2026 if
        dayofweek(day) >= Saturday && ordinary_weekday(day + Year(1))
    ],
)
same_weather.weekend_2026 = [round(opso[day]) for day in same_weather.date]
same_weather.weekday_2027 =
    [round(opso[day+Year(1)] / june_growth) for day in same_weather.date]
same_weather.weekend_over_weekday = [
    round(opso[day] / (opso[day+Year(1)] / june_growth); digits = 3) for
    day in same_weather.date
]
same_weather
````

```@raw html
</details>
```

| date | weekend_2026 | weekday_2027 | weekend_over_weekday |
|:--|--:|--:|--:|
| 2026-06-07 | 9229.0 | 9781.0 | 0.944 |
| 2026-06-21 | 8725.0 | 9420.0 | 0.926 |
| 2026-06-28 | 9559.0 | 10208.0 | 0.936 |



The figure compares the half-hourly profiles of those paired dates in MW, with 2027 divided by the same weekday growth factor.
The top row pairs each Sunday with the following year's Monday, and the bottom row pairs the Tuesday two days later with the following year's Wednesday.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
demand = half_hours["OPSO_PVLITE"]
later_demand(date) = demand[date+Year(1)] ./ june_growth
function day_panel(date)
    later = date + Year(1)
    panel = plot(;
        title = "$(day(date)) June: $(dayname(date)) 2026, $(dayname(later)) 2027",
        titlefontsize = 9,
        legend = :topleft,
        foreground_color_legend = nothing,
        background_color_legend = nothing,
        xticks = 0:4:24,
        ylims = (6000, 14000),
        gridalpha = 0.08,
    )
    hours = 0.5:0.5:24
    plot!(
        panel,
        hours,
        demand[date];
        color = FIRST_COLOR,
        linewidth = 4,
        alpha = 0.45,
        label = "2026",
    )
    plot!(
        panel,
        hours,
        later_demand(date);
        color = SECOND_COLOR,
        linewidth = 1.5,
        label = "2027",
    )
    return panel
end
weekday_pairs = same_weather.date .+ Day(2)
plot(
    day_panel.([same_weather.date; weekday_pairs])...;
    layout = (2, 3),
    size = (1200, 650),
    xlabel = ["" "" "" "Hour" "Hour" "Hour"],
    ylabel = ["MW" "" "" "MW" "" ""],
    left_margin = 5Plots.mm,
    bottom_margin = 5Plots.mm,
)
````

```@raw html
</details>
```

![](demand-trace-calendar-fig-12.png)


**Insights**

- Weekend demand differs from weekend to weekend, because each weekend keeps its date's weather; rooftop PV differs with it.
- `EV` charging is the same on every weekend day of June 2026 and does not follow the weather.
- With the same weather, two weekdays have almost the same half-hours. A Sunday rises later in the morning than a Monday and stays lower through the day.
- The gap between a weekend day and a weekday differs from date to date.

## Public holidays

> "Calendar/seasonal variables, including weekday/weekend and public holiday Boolean (true/false) variables." ([p. 53](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=53))

To detect which national and state public holidays AEMO's model flags in each region, the check below measures the demand drop on candidate holiday dates directly from the published traces.
Within one reference year, every forecast year repeats the same calendar-date weather (apart from [gradual warming](#Future-warming-changes-demand,-but-not-solar-and-wind)), so comparing the same calendar date across forecast years cancels out weather effects.
For this check, the code defines each day's regional deviation as its log demand minus the median log demand of the same weekday one to three weeks earlier and later, averaged across all 23 reference years (2003 to 2025).
It then computes a holiday signal by comparing candidate holiday occurrences against non-holiday occurrences of the same calendar dates:

- **Fixed-date holidays** (such as 25 December): compares forecast years where the date falls on a weekday against years where it falls on a weekend.
- **Moving holidays** (such as Easter Monday): compares forecast years where the holiday falls on that date against years where the same date is an ordinary weekday.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
FORECAST_YEARS = 2026:2055

function weekday_deviation(region)
    total = Dict{Date,Float64}()
    for reference_year in REFERENCE_YEARS
        daily = daily_mean("OPSO_PVLITE"; region, reference_year)
        for (day, value) in daily
            neighbours = [
                daily[day+Week(k)] for
                k in (-3, -2, -1, 1, 2, 3) if haskey(daily, day + Week(k))
            ]
            deviation = (log(value) - median(log.(neighbours))) / length(REFERENCE_YEARS)
            total[day] = get(total, day, 0.0) + deviation
        end
    end
    return total
end

after_weekend(month, day, substitute) =
    year -> dayofweek(Date(year, month, day)) >= Saturday ? substitute(year) : nothing
next_monday(month, day) =
    year -> tonext(d -> dayofweek(d) == Monday, Date(year, month, day))

function fixed_date_signal(deviation, month, day)
    dates = [Date(year, month, day) for year in FORECAST_YEARS]
    weekday = dayofweek.(dates) .<= Friday
    values = [deviation[date] for date in dates]
    return mean(values[weekday]) - mean(values[.!weekday])
end

function moving_signal(deviation, rule)
    hits = Dict{Tuple{Int,Int},Vector{Int}}()
    for year in FORECAST_YEARS
        date = rule(year)
        (isnothing(date) || dayofweek(date) > Friday) && continue
        push!(get!(hits, (month(date), day(date)), Int[]), year)
    end
    differences = Float64[]
    for ((month_number, day_number), years) in hits
        others = [
            deviation[Date(year, month_number, day_number)] for
            year in FORECAST_YEARS if !(year in years) &&
                dayofweek(Date(year, month_number, day_number)) <= Friday
        ]
        holidays = [deviation[Date(year, month_number, day_number)] for year in years]
        append!(differences, holidays .- mean(others))
    end
    return mean(differences)
end

deviations = Dict(region => weekday_deviation(region) for region in REGIONS)
````

```@raw html
</details>
```

The table reports each diagnostic signal in percent; a modelled holiday shows as a clear negative drop in the regions that observe it.
For a baseline of normal noise, the last row gives the most negative signal among ordinary non-holiday weekday rules (the first to fourth Monday–Friday of February and May–November, excluding the holiday rules above).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
FIXED_HOLIDAYS = [
    ("1 January", "New Year's Day", 1, 1),
    ("26 January", "Australia Day", 1, 26),
    ("25 April", "Anzac Day", 4, 25),
    ("25 December", "Christmas Day", 12, 25),
    ("26 December", "Boxing Day", 12, 26),
]
NATIONAL_MOVING = [
    ("Easter Sunday − 2 days", "Good Friday", year -> easter_sunday(year) - Day(2)),
    ("Easter Sunday + 1 day", "Easter Monday", year -> easter_sunday(year) + Day(1)),
    (
        "Monday after a weekend 1 January",
        "New Year's Day",
        after_weekend(1, 1, next_monday(1, 1)),
    ),
    (
        "Monday after a weekend 26 January",
        "Australia Day",
        after_weekend(1, 26, next_monday(1, 26)),
    ),
    (
        "27 December after a weekend 25 December",
        "Christmas Day",
        after_weekend(12, 25, year -> Date(year, 12, 27)),
    ),
    (
        "28 December after a weekend 26 December",
        "Boxing Day",
        after_weekend(12, 26, year -> Date(year, 12, 28)),
    ),
]
STATE_HOLIDAYS = [
    (
        "26 April after a Sunday 25 April",
        "Anzac Day",
        year -> dayofweek(Date(year, 4, 25)) == Sunday ? Date(year, 4, 26) : nothing,
        ["SA"],
    ),
    (
        "Second Monday in March",
        "Labour Day (VIC), Adelaide Cup (SA), Eight Hours Day (TAS)",
        year -> nth_weekday(year, 3, Monday, 2),
        ["VIC", "SA", "TAS"],
    ),
    (
        "First Monday in May",
        "Labour Day (QLD)",
        year -> nth_weekday(year, 5, Monday, 1),
        ["QLD"],
    ),
    (
        "Second Monday in June",
        "King's Birthday (NSW, VIC, SA, TAS)",
        year -> nth_weekday(year, 6, Monday, 2),
        ["NSW", "VIC", "SA", "TAS"],
    ),
    (
        "First Monday in October",
        "Labour Day (NSW, SA), King's Birthday (QLD)",
        year -> nth_weekday(year, 10, Monday, 1),
        ["NSW", "QLD", "SA"],
    ),
    (
        "First Tuesday in November",
        "Melbourne Cup (VIC)",
        year -> nth_weekday(year, 11, Tuesday, 1),
        ["VIC"],
    ),
    (
        "Second Monday in February",
        "Royal Hobart Regatta (TAS)",
        year -> nth_weekday(year, 2, Monday, 2),
        ["TAS"],
    ),
]
NOT_OBSERVED = [(
    "First Monday in August",
    "Bank Holiday (NSW)",
    year -> nth_weekday(year, 8, Monday, 1),
)]
HOLIDAY_RULES = [
    (3, Monday, 2),
    (5, Monday, 1),
    (6, Monday, 2),
    (10, Monday, 1),
    (11, Tuesday, 1),
    (2, Monday, 2),
    (8, Monday, 1),
]
ORDINARY_RULES = [
    (month, weekday, n) for month in [2; 5:11] for weekday = Monday:Friday for
    n = 1:4 if !((month, weekday, n) in HOLIDAY_RULES)
]
percent(value) = round(100 * value; digits = 1)
signals(rule) = [percent(moving_signal(deviations[region], rule)) for region in REGIONS]

ordinary = [
    percent(
        minimum(
            moving_signal(deviations[region], year -> nth_weekday(year, rule...)) for
            rule in ORDINARY_RULES
        ),
    ) for region in REGIONS
]
holidays = DataFrame(rule = String[], holiday = String[], observed_in = String[])
foreach(region -> holidays[!, region] = Float64[], REGIONS)
for (rule, name, month_number, day_number) in FIXED_HOLIDAYS
    values = [
        percent(fixed_date_signal(deviations[region], month_number, day_number)) for
        region in REGIONS
    ]
    push!(holidays, (rule, name, "all", values...))
end
for (rule, name, dates) in NATIONAL_MOVING
    values = signals(dates)
    push!(holidays, (rule, name, "all", values...))
end
for (rule, name, dates, observed) in STATE_HOLIDAYS
    values = signals(dates)
    observes = in(observed).(REGIONS)
    push!(holidays, (rule, name, join(REGIONS[observes], ", "), values...))
end
for (rule, name, dates) in NOT_OBSERVED
    values = signals(dates)
    push!(holidays, (rule, name, "none", values...))
end
push!(
    holidays,
    ("$(length(ORDINARY_RULES)) ordinary rules", "most negative", "none", ordinary...),
)
holidays
````

```@raw html
</details>
```

| rule | holiday | observed_in | NSW | QLD | VIC | SA | TAS |
|:--|:--|:--|--:|--:|--:|--:|--:|
| 1 January | New Year's Day | all | -5.3 | -4.2 | -5.3 | -3.6 | -3.3 |
| 26 January | Australia Day | all | -4.4 | -3.8 | -5.9 | -4.0 | -2.3 |
| 25 April | Anzac Day | all | -3.7 | -3.5 | -5.7 | -4.4 | -2.3 |
| 25 December | Christmas Day | all | -4.4 | -4.1 | -5.4 | -3.6 | -3.7 |
| 26 December | Boxing Day | all | -4.7 | -4.2 | -5.6 | -4.0 | -3.9 |
| Easter Sunday − 2 days | Good Friday | all | -4.8 | -4.8 | -6.8 | -5.3 | -3.5 |
| Easter Sunday + 1 day | Easter Monday | all | -4.7 | -4.6 | -6.4 | -5.4 | -3.5 |
| Monday after a weekend 1 January | New Year's Day | all | -3.5 | -3.0 | -2.9 | -3.2 | -2.6 |
| Monday after a weekend 26 January | Australia Day | all | -3.9 | -3.1 | -4.6 | -4.5 | -2.4 |
| 27 December after a weekend 25 December | Christmas Day | all | -2.8 | -2.2 | -2.4 | -1.5 | -2.5 |
| 28 December after a weekend 26 December | Boxing Day | all | -3.3 | -2.6 | -3.1 | -1.7 | -2.8 |
| 26 April after a Sunday 25 April | Anzac Day | SA | -1.1 | -0.7 | -1.2 | -5.5 | -0.7 |
| Second Monday in March | Labour Day (VIC), Adelaide Cup (SA), Eight Hours Day (TAS) | VIC, SA, TAS | 0.1 | 0.1 | -5.7 | -5.3 | -3.1 |
| First Monday in May | Labour Day (QLD) | QLD | 0.0 | -5.2 | 0.2 | 0.3 | 0.1 |
| Second Monday in June | King's Birthday (NSW, VIC, SA, TAS) | NSW, VIC, SA, TAS | -3.9 | -0.1 | -6.6 | -5.2 | -3.5 |
| First Monday in October | Labour Day (NSW, SA), King's Birthday (QLD) | NSW, QLD, SA | -4.1 | -4.1 | 0.1 | -4.0 | 0.0 |
| First Tuesday in November | Melbourne Cup (VIC) | VIC | -0.1 | -0.1 | -5.3 | 0.0 | 0.1 |
| Second Monday in February | Royal Hobart Regatta (TAS) | TAS | 0.2 | 0.1 | 0.1 | 0.3 | -1.7 |
| First Monday in August | Bank Holiday (NSW) | none | -0.1 | 0.0 | -0.0 | 0.2 | -0.1 |
| 154 ordinary rules | most negative | none | -0.4 | -0.4 | -1.0 | -0.5 | -0.4 |



To check whether uncoordinated EV charging (`EV`) responds to public holidays, the last table compares NSW `EV` half-hours on four FY2025–26 holidays against the same day of the week one week away in the same month.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
ev = read_trace("EV")
ev_half_hours(day) = Vector(ev[findfirst(==(day), ev.date), HALF_HOURS])
ev_holidays = DataFrame(
    holiday = ["Labour Day", "Boxing Day", "Good Friday", "Easter Monday"],
    date = [
        nth_weekday(2025, 10, Monday, 1),
        Date(2025, 12, 26),
        easter_sunday(2026) - Day(2),
        easter_sunday(2026) + Day(1),
    ],
    ordinary_day = [
        Date(2025, 10, 13),
        Date(2025, 12, 19),
        Date(2026, 4, 10),
        Date(2026, 4, 13),
    ],
)
ev_holidays.same_half_hours =
    ev_half_hours.(ev_holidays.date) .== ev_half_hours.(ev_holidays.ordinary_day)
ev_holidays
````

```@raw html
</details>
```

| holiday | date | ordinary_day | same_half_hours |
|:--|:--|:--|:--|
| Labour Day | 2025-10-06 | 2025-10-13 | true |
| Boxing Day | 2025-12-26 | 2025-12-19 | true |
| Good Friday | 2026-04-03 | 2026-04-10 | true |
| Easter Monday | 2026-04-06 | 2026-04-13 | true |



**Insights**

- The traces of all five regions include New Year's Day, Australia Day, Good Friday, Easter Monday, Anzac Day, Christmas Day, and Boxing Day.
- New Year's Day, Australia Day, Christmas Day, and Boxing Day move to the next weekday when they fall on a weekend; only South Australia moves Anzac Day, to the Monday after a Sunday 25 April.
- Each region has its own Labour Day and King's Birthday. Victoria also has Melbourne Cup day, South Australia has Adelaide Cup day, and Tasmania has Royal Hobart Regatta day.
- The NSW Bank Holiday is not in the traces.
- On the four NSW holidays in the last table, `EV` charging equals the ordinary weekday's, half-hour by half-hour.

## When each component grows

> "The traces are prepared on a financial year basis" ([p. 61](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=61)), and "the annual business electrification forecast is divided evenly by the total number of half-hours in the year" ([p. 63](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=63)).

> "The algorithm finds scaling factors for each half-hour which minimises the difference between the adjusted demand and the targets, such that seasonality, as well as any weekly and intra-day demand patterns are preserved." ([p. 62](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=62))

Batteries (`ESS`), vehicle-to-home (`RES_VTOH`), residential electrification (`ELECTRIFICATION_RES`), and interconnector losses (`ICL`) also repeat by date.
The table compares the first financial year of each trace with the next one, on the same date and on the date one day earlier, as the mean absolute difference between the shapes of the two days, in percent.
`ESS`, `RES_VTOH`, and `ICL` are negative in some half-hours, so each day is divided by its mean absolute value instead of its daily mean.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function repeat_by_date(trace)
    profiles = half_hours_by_date(read_trace(trace))
    starts = minimum(day for (day, values) in profiles if any(!iszero, values))
    difference(offset) = round(
        shape_difference(profiles, year(starts), offset; level = day -> mean(abs, day));
        digits = 2,
    )
    return (; trace, starts, same_date = difference(0), one_day_earlier = difference(-1))
end
other_shapes = DataFrame(repeat_by_date.(["ESS", "RES_VTOH", "ELECTRIFICATION_RES", "ICL"]))
````

```@raw html
</details>
```

| trace | starts | same_date | one_day_earlier |
|:--|:--|--:|--:|
| ESS | 2025-07-01 | 2.95 | 21.86 |
| RES_VTOH | 2030-07-01 | 0.0 | 0.18 |
| ELECTRIFICATION_RES | 2025-07-01 | 0.0 | 0.23 |
| ICL | 2025-07-01 | 0.0 | 65.79 |



To check when each component steps up (on 1 July, on 1 January, monthly, or daily), the check below takes the six-year ratio (`2039–40 / 2033–34`) from 1 June 2033 to 31 January 2034.
Every date in that window falls on the same day of the week six years later, so day-of-week effects cancel out and the ratio isolates growth; both years are also after vehicle-to-home starts.
For each NSW component in reference year 2017, the table reports the median June weekday ratio, the daily ratio spread from July to January inside FY2033–34, the largest within-month spread for weekdays and weekends, and the median January weekday and weekend ratios.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
GROWTH_COMPONENTS = [
    "ELECTRIFICATION_BUS",
    "ELECTRIFICATION_RES",
    "ICL",
    "PV",
    "RES_VTOH",
    "EV",
    "EVVPP",
    "PV_TOT",
    "ESS",
    "OPSO_PVLITE",
]
GROWTH_DAYS = Date(2033, 6, 1):Day(1):Date(2034, 1, 31)

function growth_ratios(component)
    daily = daily_mean(component)
    return DataFrame(
        date = collect(GROWTH_DAYS),
        mw = [daily[day] for day in GROWTH_DAYS],
        ratio = [daily[day+Year(6)] / daily[day] for day in GROWTH_DAYS],
    )
end

spread(values) = isempty(values) ? 0.0 : maximum(values) - minimum(values)
july_to_january_spread(ratios) =
    spread(filter(row -> row.date >= Date(2033, 7, 1), ratios).ratio)
function within_month(ratios, weekend)
    rows = filter(row -> (dayofweek(row.date) >= Saturday) == weekend, ratios)
    by_month = groupby(transform(rows, :date => ByRow(month) => :month), :month)
    return maximum(spread(group.ratio) for group in by_month)
end

function month_median(ratios, month_number, weekend)
    rows = filter(ratios) do row
        month(row.date) == month_number && (dayofweek(row.date) >= Saturday) == weekend
    end
    return round(median(rows.ratio); digits = 4)
end

ratios = Dict(component => growth_ratios(component) for component in GROWTH_COMPONENTS)
shown(value) = round(value; sigdigits = 2)
growth = DataFrame(
    component = GROWTH_COMPONENTS,
    june_weekdays = [month_median(ratios[c], 6, false) for c in GROWTH_COMPONENTS],
    july_to_january = [shown(july_to_january_spread(ratios[c])) for c in GROWTH_COMPONENTS],
    weekdays_in_month = [shown(within_month(ratios[c], false)) for c in GROWTH_COMPONENTS],
    weekends_in_month = [shown(within_month(ratios[c], true)) for c in GROWTH_COMPONENTS],
    january_weekdays = [month_median(ratios[c], 1, false) for c in GROWTH_COMPONENTS],
    january_weekends = [month_median(ratios[c], 1, true) for c in GROWTH_COMPONENTS],
)
````

```@raw html
</details>
```

| component | june_weekdays | july_to_january | weekdays_in_month | weekends_in_month | january_weekdays | january_weekends |
|:--|--:|--:|--:|--:|--:|--:|
| ELECTRIFICATION_BUS | 3.004 | 0.0 | 0.0 | 0.0 | 2.3641 | 2.3641 |
| ELECTRIFICATION_RES | 1.919 | 3.8e-15 | 3.3e-15 | 3.8e-15 | 1.811 | 1.811 |
| ICL | 1.0 | 0.0 | 0.0 | 0.0 | 1.0 | 1.0 |
| PV | 1.2901 | 0.0066 | 3.1e-15 | 2.2e-15 | 1.2977 | 1.2977 |
| RES_VTOH | 6.0794 | 0.11 | 0.0 | 0.0 | 4.9461 | 4.9461 |
| EV | 1.8405 | 0.052 | 0.0 | 0.0 | 1.7826 | 1.7955 |
| EVVPP | 5.8628 | 0.24 | 0.063 | 0.067 | 4.8293 | 4.8247 |
| PV_TOT | 1.3212 | 0.041 | 0.037 | 0.02 | 1.3271 | 1.3276 |
| ESS | 1.2823 | 5.2 | 6.4 | 0.44 | 1.2503 | 1.2892 |
| OPSO_PVLITE | 1.1336 | 0.098 | 0.092 | 0.032 | 1.1313 | 1.1469 |



To test whether `EVVPP` keeps a single ratio across a month, the code below counts how many December weekdays have a ratio different from the month's median.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
december =
    filter(row -> month(row.date) == 12 && dayofweek(row.date) <= Friday, ratios["EVVPP"])
(weekdays = nrow(december), differing = count(!≈(median(december.ratio)), december.ratio))
````

```@raw html
</details>
```

````
(weekdays = 22, differing = 3)
````


The figure plots the six-year ratio on the left axis and the 2033–34 daily mean MW on the right axis for four components, from 1 June 2033 to 31 January 2034; the dashed lines mark 1 July and 1 January.
A ratio above 1 is growth; a downward step in the ratio means the six-year multiple is smaller on the higher base, not that MW is falling.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
PLOTTED = ["ELECTRIFICATION_BUS", "PV", "EV", "OPSO_PVLITE"]
growth_key = plot(;
    legend = :top,
    legend_columns = 2,
    framestyle = :none,
    legendfontsize = 9,
    foreground_color_legend = nothing,
)
plot!(
    growth_key,
    [NaN],
    [NaN];
    color = "#1a1a1a",
    linewidth = 2,
    label = "6-year ratio, 2039–40 / 2033–34 (left)",
)
plot!(
    growth_key,
    [NaN],
    [NaN];
    color = FIRST_COLOR,
    linewidth = 1.5,
    alpha = 0.65,
    label = "2033–34 daily mean MW (right)",
)

function growth_panel(component, show_xlabel)
    table = ratios[component]
    panel = plot(
        table.date,
        table.ratio;
        title = component,
        titlefontsize = 10,
        legend = false,
        color = "#1a1a1a",
        linewidth = 2,
        ylabel = "6-year ratio",
        xlabel = show_xlabel ? "Date in 2033–34" : "",
        gridalpha = 0.08,
        left_margin = 6Plots.mm,
        right_margin = 18Plots.mm,
    )
    vline!(
        panel,
        [Date(2033, 7, 1), Date(2034, 1, 1)];
        color = :gray,
        linestyle = :dash,
        linewidth = 1,
    )
    right = twinx(panel)
    plot!(
        right,
        table.date,
        table.mw;
        color = FIRST_COLOR,
        linewidth = 1.4,
        alpha = 0.65,
        legend = false,
        ylabel = "MW",
        yformatter = :plain,
    )
    return panel
end

plot(
    growth_key,
    [growth_panel(component, component == last(PLOTTED)) for component in PLOTTED]...;
    layout = @layout([a{0.05h}; grid(length(PLOTTED), 1)]),
    size = (950, 980),
)
````

```@raw html
</details>
```

![](demand-trace-calendar-fig-13.png)

**Insights**

- Batteries, vehicle-to-home, residential electrification, and interconnector losses match better on the same date than one day earlier, so they repeat by date.
- Business and residential electrification step on 1 July between financial years, then keep one ratio for every day from July to January, with no step on 1 January.
- Interconnector losses (`ICL`) do not grow: June and July to January repeat six years later with ratio 1.
- Rooftop PV (`PV`), vehicle-to-home (`RES_VTOH`), and `EV` keep one ratio inside each month and step on the 1st of each month, with no separate jump on 1 January; `EV` has one ratio for weekdays and one for weekends.
- `EVVPP` keeps one ratio on most days of a month, but not on all.
- `PV_TOT`, `ESS`, and demand change from day to day inside a month.

## Every reference year meets the same demand targets

> "the maximum OPSO target is obtained by simulating the distribution of maximum demand based on possible weather outcomes for the future year, whereas the maximum demand in the unreconciled OPSO trace will be representative of the maximum demand distribution of the actual weather from a historical year." ([p. 63](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=63))

AEMO therefore scales operational demand (`OPSO`) of every reference year to the same summer maximum, winter maximum, and annual minimum, and [adds electrification afterwards](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=63).
[AEMO's summer](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=51) is November to March, or December to February in Tasmania, and its winter is June to August.
To verify whether every reference year hits the same annual targets in the published traces, the code below subtracts electrification from `OPSO` and extracts the summer maximum, winter maximum, and annual minimum for each region, reference year, and financial year.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
ELECTRIFICATION = ["ELECTRIFICATION_BUS", "ELECTRIFICATION_RES"]
summer_months(region) = region == "TAS" ? (12, 1, 2) : (11, 12, 1, 2, 3)

function demand_targets(region, reference_year)
    opso_trace = read_trace("OPSO"; region, reference_year)
    scaled = Matrix(opso_trace[:, HALF_HOURS])
    for component in ELECTRIFICATION
        scaled -= Matrix(read_trace(component; region, reference_year)[:, HALF_HOURS])
    end
    before_pv = Matrix(read_trace("OPSO_PVLITE"; region, reference_year)[:, HALF_HOURS])
    electrified = Matrix(opso_trace[:, HALF_HOURS])
    days = DataFrame(
        date = opso_trace.date,
        financial_year = opso_trace.Year .- (opso_trace.Month .< 7),
        summer = in.(opso_trace.Month, Ref(summer_months(region))),
        winter = in.(opso_trace.Month, Ref((6, 7, 8))),
        high = vec(maximum(scaled; dims = 2)),
        low = vec(minimum(scaled; dims = 2)),
        high_before_pv = vec(maximum(before_pv; dims = 2)),
        high_electrified = vec(maximum(electrified; dims = 2)),
    )
    return combine(groupby(days, :financial_year)) do year
        summer = year[year.summer, :]
        (;
            region,
            reference_year,
            summer_maximum = maximum(summer.high),
            summer_date = summer.date[argmax(summer.high)],
            summer_before_pv = maximum(summer.high_before_pv),
            winter_maximum = maximum(year.high[year.winter]),
            winter_electrified = maximum(year.high_electrified[year.winter]),
            annual_minimum = minimum(year.low),
        )
    end
end

targets = reduce(
    vcat,
    demand_targets(region, reference_year) for region in REGIONS for
    reference_year in REFERENCE_YEARS
)
````

```@raw html
</details>
```

The first table gives the FY2025–26 summer maximum in MW, its spread over the 23 reference years, and the number of dates on which it falls.
The last column is the spread of the summer maximum of `OPSO_PVLITE`, which does not have rooftop PV subtracted.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
first_year_targets = combine(
    groupby(filter(:financial_year => ==(2025), targets), :region; sort = false),
    :summer_maximum => (values -> round(median(values); digits = 1)) => :summer_maximum,
    :summer_maximum => (values -> round(spread(values); digits = 1)) => :spread,
    :summer_date => (length ∘ unique) => :different_dates,
    :summer_before_pv => (v -> round(spread(v); digits = 1)) => :spread_OPSO_PVLITE,
)
````

```@raw html
</details>
```

| region | summer_maximum | spread | different_dates | spread_OPSO_PVLITE |
|:--|--:|--:|--:|--:|
| NSW | 13097.8 | 0.0 | 21 | 1357.5 |
| QLD | 10407.7 | 0.0 | 22 | 1404.3 |
| VIC | 9606.1 | 0.0 | 21 | 1566.5 |
| SA | 3200.1 | 0.0 | 22 | 256.0 |
| TAS | 1297.5 | 0.0 | 19 | 73.2 |



The second table counts, over all 31 financial years and 23 reference years, the values that differ from the median reference year by 0.01 MW or more.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
differing(values) = count(abs.(values .- median(values)) .>= 0.01)
TARGETS = [:summer_maximum, :winter_maximum, :annual_minimum]
by_year = combine(
    groupby(targets, [:region, :financial_year]; sort = false),
    :reference_year => length => :values_per_target,
    TARGETS .=> differing .=> TARGETS,
)
missed_targets = combine(
    groupby(by_year, :region; sort = false),
    [:values_per_target; TARGETS] .=> sum .=> [:values_per_target; TARGETS],
)
````

```@raw html
</details>
```

| region | values_per_target | summer_maximum | winter_maximum | annual_minimum |
|:--|--:|--:|--:|--:|
| NSW | 713 | 0 | 0 | 0 |
| QLD | 713 | 0 | 8 | 0 |
| VIC | 713 | 0 | 0 | 0 |
| SA | 713 | 0 | 0 | 1 |
| TAS | 713 | 3 | 0 | 0 |



The third table gives the winter maximum of FY2049–50 in MW: its spread over the reference years before electrification, and its lowest and highest value in `OPSO`, after electrification is added.
The two electrification traces differ in this respect: business electrification is the same in every reference year, and residential electrification follows the "daily tariff V gas consumption data from the reference year" ([p. 90](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=90)), although [some reference years share one trace](../reference/known-issues-in-aemo-inputs.md#Residential-electrification-trace).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
winter_maxima = combine(
    groupby(filter(:financial_year => ==(2049), targets), :region; sort = false),
    :winter_maximum =>
        (values -> round(spread(values); digits = 1)) => :spread_before_electrification,
    :winter_electrified => (values -> round(minimum(values))) => :lowest_OPSO,
    :winter_electrified => (values -> round(maximum(values))) => :highest_OPSO,
)
````

```@raw html
</details>
```

| region | spread_before_electrification | lowest_OPSO | highest_OPSO |
|:--|--:|--:|--:|
| NSW | 0.0 | 16306.0 | 16672.0 |
| QLD | 0.0 | 11220.0 | 11351.0 |
| VIC | 0.0 | 12550.0 | 14133.0 |
| SA | 0.0 | 3949.0 | 4021.0 |
| TAS | 0.0 | 1891.0 | 1902.0 |



**Insights**

- In FY2025–26, operational demand without electrification has the same summer maximum in every reference year; only its date changes.
- The summer maximum of `OPSO_PVLITE`, which does not have rooftop PV subtracted, differs between reference years. AEMO scales demand "while keeping the CER technology components unchanged" ([p. 63](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=63)), and rooftop PV is one of them, so the [peak](../reference/demand-components.md#Peaks-across-reference-years) of [ParseISP's demand schedules](../../../editions/isp2026-demand-schedules.md), which do not have it subtracted either, changes with `reftrace`.
- Over all financial years, 12 of 10,695 values differ from the other reference years, in QLD, SA, and TAS.
- By FY2049–50, the winter maximum of `OPSO` depends on the reference year, because AEMO adds residential electrification after it scales demand. The difference is largest in VIC, at more than 1,500 MW.
