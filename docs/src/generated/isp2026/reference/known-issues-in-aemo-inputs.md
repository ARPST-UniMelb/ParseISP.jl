```@meta
EditURL = "../../../../literate/isp2026/reference/known_issues_in_aemo_inputs.jl"
```

# 2026 ISP: Known issues in AEMO inputs

AEMO's workbooks, PLEXOS models, traces, and reports for the 2026 ISP sometimes disagree, leave out a value, or contain a value that looks wrong.
The tables below say what ParseISP uses in each case, and where in its code.
[Assumptions and scope](../../../assumptions.md#Where-values-come-from) describes the other places output values come from.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using ParseISP
using DataFrames
using Dates
using Plots
using Statistics

sorted_entries(constant) = sort(collect(constant); by = first)

download_root =
    joinpath(get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd()), "data", "ISP26", "pisp-downloads")
````

```@raw html
</details>
```

## Demand

| Item | Problem | ParseISP uses | Where in ParseISP |
| --- | --- | --- | --- |
| Demand of South East South Australia (SESA) | SESA's demand is negative in some half-hours of AEMO's `OPSO_MODELLING_PVLITE` traces, such as 3,084 of the 17,520 half-hours of 2035 (Step Change, POE50, reference year 2017). AEMO's method allows negative subregional demand ([Electricity Demand Forecasting Methodology, p. 66](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=66)). The reports do not say why SESA has it | 0 MW in these half-hours, and less demand in CSA and NSA, so that the regional total stays the same ([South Australian negative demand](../analyses/negative-demand-reallocation.md)) | `ParseISP-2026demand.jl` |
| Subregional demand and rooftop PV | AEMO's subregional traces do not match AEMO's own equation, `OPSO_MODELLING_PVLITE = OPSO_MODELLING + PV_TOT` ([2026 ISP page](https://www.aemo.com.au/energy-systems/major-publications/integrated-system-plan-isp/2026-integrated-system-plan-isp), with the terms defined in the [Electricity Demand Forecasting Methodology, p. 64](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64)), except in Tasmania, which has only one subregion. The regional traces match it. In GG, the equation gives 1,374 MW and AEMO's `OPSO_MODELLING_PVLITE` is 1,674 MW (2035 average, Step Change, POE50, reference year 2017) | `OPSO_MODELLING_PVLITE` and `PV_TOT`, as in the PLEXOS models | `ParseISP-2026traces.jl` |
| Domestic hydrogen in GG and MEL | The workbook gives GG and MEL a demand, and the PLEXOS models have no electrolyser there | CQ and WNV, as in PLEXOS | `_ISP26_HYDROGEN_DOMESTIC_MERGE` |
| Hydrogen for green commodities in South Australia | The workbook gives the demand by subregion, and the PLEXOS models by REZ | PLEXOS shares: 10% in S1, 30% in S3, 50% in S5, and 10% in S7. AEMO gives the same shares for Accelerated Transition ([2026 ISP Consultation Summary Report, p. 32](../../../../../data/ISP26/pisp-reports/2026-isp-consultation-summary-report.pdf#page=32)) | `_ISP26_HYDROGEN_SA_REZ_SHARES` |
| Hydrogen baseload | PLEXOS rounds it up to the next 0.1 MW | 5.4% (`Other hydrogen assumptions!C35`) of the PLEXOS `Max Load` of the electrolysers in the same REZ, unrounded | `ParseISP-2026hydrogen.jl` |
| Arc-furnace load in leap years | PLEXOS divides by 8,784 h in the wrong years | Workbook energy over the true hours | `ParseISP-2026hydrogen.jl` |
| Electrolyser capacity (`lmax`) in Slower Growth | The PLEXOS `Max Load` of domestic electrolysers is higher than the Core total by up to 0.74 MW | PLEXOS `Max Load` | `ParseISP-2026hydrogen.jl` |
| S2 to NSA flexible electrolyser | The PLEXOS models have an electrolyser that the workbook does not list. Its `Max Load` is 0, and it is in no hydrogen demand | Left out | `ParseISP-2026hydrogen.jl` |
| DSP band costs | No price for each band in the workbook | PLEXOS `DSP Bid Price`, each band's upper price (500, 7,500, and 7,501 \$/MWh); reliability response at the AER 2025 NEM residential value of customer reliability (43,060 \$/MWh), where PLEXOS gives its generator a 20,300 \$/MWh `VO&M Charge` | `ISP26_DSP_PRICE_BANDS` |
| EV charging limit (`EVVPP.lmax`) | Not published | Financial-year maximum of the POE10/50 trace | `ParseISP-2026demand.jl` |
| NEM market price cap | Not published | [AEMC market price cap for 2026–27](https://www.aemc.gov.au/news-centre/media-releases/aemc-updates-market-price-cap-2026-27) | `_ISP26_MARKET_PRICE_CAP_PER_MWH` |

### Vehicle-to-home trace

AEMO's vehicle-to-home traces contain charging and are non-zero in all three scenarios, which does not match AEMO's description of them.

> "Contains half-hourly regional aggregate discharging from EVs to homes (only used in the Step Change scenario)." ([Electricity Demand Forecasting Methodology, p. 64](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64))

> "Their battery discharge profile when operating as such is included in this step similar to ESS, but the charging is excluded." ([p. 63](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=63))

Both sentences describe the vehicle-to-home trace (`VTOH`, filename token `RES_VTOH`), and the released regional traces follow neither.
They are non-zero in all three scenarios and, like `ESS`, are positive at midday and negative in the evening, so they include charging.
The table reads the NSW traces of reference year 2017, POE50, and averages the 12:00–13:00 and 18:00–20:00 half-hours over all days.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
component_source = ParseISP.source_spec(:regional_demand_component_trace, 2026)
function read_component(component, scenario_code; region = "NSW", reference_year = 2017)
    path = ParseISP.source_path(
        download_root,
        component_source;
        region,
        reference_year,
        scenario_code,
        poe = 50,
        component,
    )
    return ParseISP.read_csv_source(path, component_source; validate_columns = true)
end
half_hours(trace) = Matrix(trace[:, [lpad(string(index), 2, '0') for index = 1:48]])

vtoh = DataFrame([
    (
        component = component,
        scenario = scenario,
        minimum_mw = round(Int, minimum(values)),
        maximum_mw = round(Int, maximum(values)),
        midday_mw = round(Int, mean(values[:, 25:26])),
        evening_mw = round(Int, mean(values[:, 37:40])),
    ) for (component, scenario) in [
        ("RES_VTOH", "SLOWER_GROWTH"),
        ("RES_VTOH", "STEP_CHANGE"),
        ("RES_VTOH", "ACCELERATED_TRANSITION"),
        ("ESS", "STEP_CHANGE"),
    ] for values in (half_hours(read_component(component, scenario)),)
])
````

```@raw html
</details>
```

| component | scenario | minimum_mw | maximum_mw | midday_mw | evening_mw |
|:--|:--|--:|--:|--:|--:|
| RES_VTOH | SLOWER_GROWTH | -320 | 912 | 277 | -111 |
| RES_VTOH | STEP_CHANGE | -542 | 1544 | 475 | -190 |
| RES_VTOH | ACCELERATED_TRANSITION | -860 | 2449 | 867 | -347 |
| ESS | STEP_CHANGE | -1462 | 1831 | 655 | -546 |



ParseISP keeps `RES_VTOH` inside both demand schedules, as published.

### EV charging trace

The EV workbook and the `EV` trace both describe EV charging on static profiles, but their half-hourly values differ.
The workbook has one weekday and one weekend profile, in kW per vehicle, and says what they represent:

> "These values are indicative and for a weekday in January 2040 (Step Change). In practice half hourly EV profiles vary slightly over the forecast period by day of week, monthly variations in distance travelled, and yearly efficiency improvements over the forecast period." (`BEV_PHEV_Profile_kW (Weekday)!B3`)

The figure compares the two sources in NSW on a weekday in January 2040 and in May 2040.
The workbook line multiplies each static profile by the vehicle numbers and the charging share of FY2039–40.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
ev_workbook = ParseISP.read_isp2026_ev_workbook(download_root)
STATIC_PROFILES = [
    "Unscheduled Charging",
    "Off-peak and Solar Charging",
    "Public Charging",
    "TOU Grid Solar Charging",
]
step_change = ParseISP.isp2026_scenario_id("Step Change")
in_fy2039(row) = row.scenario == step_change && row.financial_year == 2039
ev_shares = filter(in_fy2039, ParseISP._isp2026_ev_charging_shares(ev_workbook))
ev_vehicles = combine(
    groupby(
        filter(in_fy2039, ParseISP._isp2026_ev_vehicle_numbers(ev_workbook)),
        [:state, :vehicle_type],
    ),
    :number => sum => :number,
)
static_charging = innerjoin(
    ParseISP._isp2026_ev_profiles(ev_workbook),
    ev_shares[:, [:state, :category, :charging_profile, :share]];
    on = [:state, :category, :charging_profile],
)
static_charging = innerjoin(static_charging, ev_vehicles; on = [:state, :vehicle_type])
filter!(row -> row.charging_profile in STATIC_PROFILES, static_charging)

function workbook_mw(region, day_type)
    rows = filter(row -> row.state == region && row.day_type == day_type, static_charging)
    kw = Matrix{Float64}(rows[:, ["hh$(lpad(string(index), 2, '0'))" for index = 1:48]])
    return vec(sum(kw .* rows.share .* rows.number; dims = 1)) ./ 1e3
end

ev_traces = Dict(
    region => read_component("EV", "STEP_CHANGE"; region) for
    region in ["NSW", "QLD", "VIC", "SA", "TAS"]
)
is_weekday(date) = dayofweek(date) <= 5
function trace_weekday_mw(region, month_start)
    date = first(Iterators.filter(is_weekday, month_start:Day(1):(month_start+Day(6))))
    trace = ev_traces[region]
    row = findfirst(Date.(trace.Year, trace.Month, trace.Day) .== date)
    return half_hours(trace)[row, :]
end

hours = 0:0.5:23.5
panels = map([Date(2040, 1, 1), Date(2040, 5, 1)]) do month_start
    plot(
        hours,
        [workbook_mw("NSW", :weekday) trace_weekday_mw("NSW", month_start)];
        color = ["#eda100" "#2a78d6"],
        linewidth = 2,
        label = ["EV workbook" "EV trace"],
        title = "NSW, weekday in $(monthname(month_start)) 2040",
        titlefontsize = 10,
        ylabel = "MW",
        ylims = (0, 1400),
        xticks = (0:6:24, ["$(lpad(hour, 2, '0')):00" for hour = 0:6:24]),
        legend = :bottomright,
    )
end
plot(panels...; layout = (1, 2), link = :y, size = (1100, 420), margin = 5Plots.mm)
````

```@raw html
</details>
```

![](known-issues-in-aemo-inputs-fig-1.png)

The table compares every region over FY2039–40.
The percentages give how much higher the daily or annual energy of the trace is than that of the workbook.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
FY2040_MONTHS = Date(2039, 7, 1):Month(1):Date(2040, 6, 1)
half_hours_later(workbook, trace) =
    argmax(shift -> cor(circshift(workbook, shift), trace), -4:4)
percent_above(trace, workbook) = round(100 * (sum(trace) / sum(workbook) - 1); digits = 1)

ev_comparison = DataFrame(
    "Region" => String[],
    "Months in which the trace is one hour later" => String[],
    "Weekday, January 2040 (%)" => Float64[],
    "Weekday, May 2040 (%)" => Float64[],
    "Whole year (%)" => Float64[],
)
for region in ["NSW", "QLD", "VIC", "SA", "TAS"]
    weekday, weekend = workbook_mw(region, :weekday), workbook_mw(region, :weekend)
    later = Dict(
        m => half_hours_later(weekday, trace_weekday_mw(region, m)) for m in FY2040_MONTHS
    )
    shifted = monthabbr.(sort(month.([m for m in FY2040_MONTHS if later[m] == 2])))

    trace = ev_traces[region]
    dates = Date.(trace.Year, trace.Month, trace.Day)
    in_year = Date(2039, 7, 1) .<= dates .<= Date(2040, 6, 30)
    workbook_year = [is_weekday(date) ? weekday : weekend for date in dates[in_year]]
    push!(
        ev_comparison,
        (
            region,
            isempty(shifted) ? "None" : join(shifted, ", "),
            percent_above(trace_weekday_mw(region, Date(2040, 1, 1)), weekday),
            percent_above(trace_weekday_mw(region, Date(2040, 5, 1)), weekday),
            percent_above(half_hours(trace[in_year, :]), sum(workbook_year)),
        ),
    )
end
ev_comparison
````

```@raw html
</details>
```

| Region | Months in which the trace is one hour later | Weekday, January 2040 (%) | Weekday, May 2040 (%) | Whole year (%) |
|:--|:--|--:|--:|--:|
| NSW | Apr, May, Jun, Jul, Aug, Sep | 1.7 | 20.7 | 11.0 |
| QLD | None | 0.8 | 18.7 | 9.5 |
| VIC | Apr, May, Jun, Jul, Aug, Sep | 0.6 | 18.2 | 9.0 |
| SA | Apr, May, Jun, Jul, Aug, Sep | 2.4 | 20.9 | 11.0 |
| TAS | Apr, May, Jun, Jul, Aug, Sep | -0.8 | 17.9 | 7.7 |


**Insights**

- **January 2040:** the workbook reproduces the trace, with the same hours and a daily energy within 3%.
- **Hour:** from April to September, the trace is one hour later than the workbook in NSW, VIC, SA, and TAS, and not in QLD. This matches daylight saving, which QLD does not have. The traces use Australian Eastern Standard Time all year, and the workbook profiles are for January, when daylight saving applies.
- **Monthly level:** the trace changes on the 1st of each month, and the workbook gives one level for the year. In May 2040, the daily energy of the trace is more than 15% higher in every region.
- **Annual energy:** using the workbook profiles for every day of FY2039–40 gives less energy than the trace, which is 7.7% to 11.0% higher. The `BEV_PHEV_Consumption (GWh)` sheet also gives less energy than the trace, because the trace includes [network losses](demand-components.md#Network-losses).
- **Vehicle-to-home and vehicle-to-grid:** the workbook also has profiles for these vehicles, and the trace does not include their charging.

ParseISP builds the `DEM_<subregion>_EV` rows of `DER_pred_sched` from the trace, so the rows have the same hours, monthly level, and network losses as the charging in demand ([EV charging by subregion](ev-charging-by-subregion.md)).

### Residential electrification trace

AEMO's residential electrification traces are exactly the same in some reference years, such as 2017 and 2025.

> "First, annual residential electrification is disaggregated into daily values using the proportion of daily gas consumption to annual gas consumption, based on daily tariff V gas consumption data from the reference year in each region." ([Electricity Demand Forecasting Methodology, p. 90](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=90))

In the released regional `ELECTRIFICATION_RES` traces, some reference years contain exactly the same trace.
The table lists them, with the number of region and scenario pairs in which they match at POE50.

Household gas use rises on cold days, so a trace should follow the demand of its own reference year.
The last column gives, for each listed reference year, the correlation between its electrification trace and the rest of its demand, in Victoria, Step Change, from May to September of FY2025–26.
Both are changes in daily mean MW from the day before, Tuesday to Friday.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
REFERENCE_YEARS = 2003:2025
function shared_reference_years(region, scenario_code)
    traces = map(REFERENCE_YEARS) do reference_year
        half_hours(read_component("ELECTRIFICATION_RES", scenario_code; region, reference_year))
    end
    first_match = [findfirst(==(trace), traces) for trace in traces]
    groups = [REFERENCE_YEARS[first_match .== index] for index in unique(first_match)]
    return filter(group -> length(group) > 1, groups)
end

function weekday_changes(dates, daily, in_period)
    days = filter(2:length(dates)) do day
        in_period(dates[day]) && dayofweek(dates[day]) in 2:5
    end
    return daily[days] .- daily[days .- 1]
end
daily_mean(values) = vec(mean(values; dims = 2))
in_heating_months(date) = date < Date(2026, 7, 1) && month(date) in 5:9
function demand_correlation(reference_year)
    electrification, demand = map(("ELECTRIFICATION_RES", "OPSO_PVLITE")) do component
        read_component(component, "STEP_CHANGE"; region = "VIC", reference_year)
    end
    dates = Date.(demand.Year, demand.Month, demand.Day)
    gas_shape = daily_mean(half_hours(electrification))
    other_demand = daily_mean(half_hours(demand)) .- gas_shape
    return round(
        cor(
            weekday_changes(dates, gas_shape, in_heating_months),
            weekday_changes(dates, other_demand, in_heating_months),
        );
        digits = 2,
    )
end

regions = ["NSW", "QLD", "VIC", "SA", "TAS"]
scenario_codes = ["SLOWER_GROWTH", "STEP_CHANGE", "ACCELERATED_TRANSITION"]
shared_traces = combine(
    groupby(
        DataFrame(
            reference_years = reduce(
                vcat,
                [shared_reference_years(r, s) for r in regions for s in scenario_codes],
            ),
        ),
        :reference_years;
        sort = false,
    ),
    nrow => :region_scenario_pairs,
)
shared_traces.demand_correlation =
    [demand_correlation.(years) for years in shared_traces.reference_years]
shared_traces
````

```@raw html
</details>
```

| reference_years | region_scenario_pairs | demand_correlation |
|:--|--:|:--|
| [2003, 2019] | 15 | [0.05, 0.62] |
| [2004, 2020] | 15 | [-0.03, 0.68] |
| [2005, 2021] | 15 | [-0.05, 0.71] |
| [2006, 2022] | 15 | [0.08, 0.67] |
| [2007, 2015] | 15 | [0.06, 0.79] |
| [2008, 2016] | 15 | [-0.12, 0.58] |
| [2009, 2017, 2025] | 15 | [-0.25, 0.57, -0.04] |
| [2010, 2018] | 15 | [-0.2, 0.51] |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
best_match = argmax.(shared_traces.demand_correlation)
followed_years = getindex.(shared_traces.reference_years, best_match)
repeating_years = setdiff(reduce(vcat, shared_traces.reference_years), followed_years)
DataFrame(
    trace_follows_own_demand = [sort(followed_years)],
    trace_follows_another_year = [sort(repeating_years)],
)
````

```@raw html
</details>
```

| trace_follows_own_demand | trace_follows_another_year |
|:--|:--|
| [2015, 2016, 2017, 2018, 2019, 2020, 2021, 2022] | [2003, 2004, 2005, 2006, 2007, 2008, 2009, 2010, 2025] |



In each group, the trace follows the demand of one year, between 2015 and 2022.
Reference years 2003–2010 and 2025 therefore appear to repeat the gas use of another year.
Of the historical reference years that ParseISP reads, 2011–2025, this affects only 2025, which repeats 2017. Within the 2026–2050 horizon, it also affects FY2040–41 of `RefYear5000`.
Residential electrification is part of `OPSO`, and ParseISP keeps the demand traces as published.

## Solar, wind, and hydro inflow

| Item | Problem | ParseISP uses | Where in ParseISP |
| --- | --- | --- | --- |
| Kuranda Weir inflow | No values from 1 July to 3 August 2041 | Value before the gap | `ParseISP-2026hydroschedule.jl` |
| Trevallyn annual energy limit | AEMO does not say how the separate summer and winter columns relate to the annual column | None of these columns, because the units have an inflow trace ([Annual energy limits](hydro-parameters-and-constants.md#Annual-energy-limits)) | `HYDRO2026_MAX_ENERGY_SEASONAL_SUFFIXES` |

### Wind availability at three sites

AEMO's `RefYear5000` wind traces of Bell Bay, Carmodys Hill, and Hexham do not match AEMO's single-year traces of these sites.

> "Consistent with the rolling reference years approach, these traces were obtained by combining time series of 16 historical weather years." ([2026 ISP PLEXOS Model Instructions, p. 5](../../../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=5))

For Bell Bay, Carmodys Hill, and Hexham, no ordering of the site's 15 published single-year traces, `RefYear2011` to `RefYear2025`, reproduces its published `RefYear5000` trace.
The `RefYear5000` trace follows the [Table 1 weather-year sequence](../../../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=6), but its half-hour values differ from the corresponding single-year traces in all 25 released years.
For the other 203 wind sites, joining the single-year traces in the Table 1 sequence gives the published `RefYear5000` traces within publication rounding.
The `RefYear5000` trace is the PLEXOS Generator `Rating` input, so ParseISP reads the three sites from it for every `reftrace`.
For a historical `reftrace`, ParseISP uses the first financial year of the trace with the weather of that reference year, on the same calendar dates. For example, `reftrace = [2017]` uses FY2032–33.
The trace repeats each weather year's block with identical values, so a `reftrace = [5000]` build reproduces the trace from 1 July 2026 to 30 June 2051.
On 29 February of a leap model year, a weather year without one repeats 28 February.

### April to June of reference year 2025

Reference year 2025 is FY2024–25, but its traces do not all use the weather of April to June 2025.
The historical weather data has an input vintage of April 2025 ([2025 IASR, p. 55](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=55)), before those three months ended.
The renewable resource data has a vintage of July 2025 and includes the 2024–25 reference year ([2025 IASR, p. 152](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=152)).
The table compares reference years 2025 and 2024 on the same dates of FY2030–31.
Demand (`OPSO_MODELLING_PVLITE`) and rooftop PV (`PV_TOT`) are the Step Change POE50 totals of all subregions; wind and utility solar are the totals of all sites.
`july_to_march` and `april_to_june` are the correlations between the two reference years, using the change in daily mean from the day before, Tuesday to Friday.
`identical_days_april_to_june` counts the days, of 91, on which both reference years have the same daily mean.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function financial_year_daily_mean(read_traces, reference_year)
    table = read_traces(reference_year)
    table.date = Date.(table.Year, table.Month, table.Day)
    filter!(:date => in(Date(2030, 7, 1):Day(1):Date(2031, 6, 30)), table)
    table.daily = daily_mean(half_hours(table))
    return sort!(combine(groupby(table, :date), :daily => sum => :daily), :date)
end

step_change = 2
target_years = [2030, 2031]
trace_readers = [
    "Demand" =>
        reference_year -> ParseISP.read_isp2026_operational_demand_traces(
            download_root,
            step_change;
            reference_year,
            poe = 50,
            target_years,
        ),
    "Rooftop PV" =>
        reference_year -> ParseISP.read_isp2026_distributed_pv_demand_traces(
            download_root,
            step_change;
            reference_year,
            poe = 50,
            target_years,
        ),
    "Wind" =>
        reference_year -> ParseISP.read_isp2026_wind_availability_traces(
            download_root;
            reference_year,
            target_years,
        ),
    "Utility solar" =>
        reference_year -> ParseISP.read_isp2026_solar_availability_traces(
            download_root;
            reference_year,
            target_years,
        ),
]

in_april_to_june(date) = month(date) in 4:6
same_weather = DataFrame(
    map(trace_readers) do (trace, read_traces)
        year_2024 = financial_year_daily_mean(read_traces, 2024)
        year_2025 = financial_year_daily_mean(read_traces, 2025)
        correlation(in_period) = round(
            cor(
                weekday_changes(year_2024.date, year_2024.daily, in_period),
                weekday_changes(year_2025.date, year_2025.daily, in_period),
            );
            digits = 2,
        )
        in_months = in_april_to_june.(year_2024.date)
        return (
            trace = trace,
            july_to_march = correlation(!in_april_to_june),
            april_to_june = correlation(in_april_to_june),
            identical_days_april_to_june = count(
                in_months .& (year_2024.daily .== year_2025.daily),
            ),
        )
    end,
)
````

```@raw html
</details>
```

| trace | july_to_march | april_to_june | identical_days_april_to_june |
|:--|--:|--:|--:|
| Demand | 0.2 | 0.98 | 0 |
| Rooftop PV | -0.11 | 0.98 | 89 |
| Wind | -0.2 | 0.94 | 91 |
| Utility solar | -0.19 | -0.19 | 0 |



In reference year 2025, wind is the same as in reference year 2024 on all 91 days from April to June, and rooftop PV on the 89 days from 3 April.
Demand follows the same weather. Utility solar does not, so in these three months it has different weather from the other three.
This affects `reftrace = [2025]` and FY2040–41 of `RefYear5000`, whose rooftop PV comes from [reference year 2018](../../../editions/isp2026-preprocessing.md#Creating-RefYear5000).
ParseISP keeps the traces as published.

### Climate change in hydro inflow

AEMO's reports disagree on whether hydro inflow is scaled for climate change, and the published inflow is not scaled.

> "To appreciate the effect of persistent drought and its potential impact on long-term hydro yield, AEMO also models water years representative of a severe water drought, and scales historical water inflows throughout the planning horizon in line with scenario definitions and projected trends in rainfall and hydro inflows." ([2025 ISP Methodology, p. 26](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=26))

> "The impact of reduced water inflows into schemes is considered through the use of a broad range of inflow patterns captured in the reference years, including a very dry year (2006-07)." ([2025 Inputs, Assumptions and Scenarios Report, p. 159](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=159))

The first document says that AEMO scales inflow over the horizon, and the second says that historical years, including a dry one, stand for the reduction.
The inputs workbook agrees with the second: it "Removed 'Hydro Climate Factor' worksheet (factors no longer used)" ([Change Log](sources/inputs_and_assumptions/change-log.md), `D543`).

The released `RefYear5000` traces are not scaled.
All three scenarios share them, and 2042–43 to 2050–51 use the same hydrological years as 2026–27 to 2034–35.
The table gives the mean inflow of each trace in both periods, in m³/s.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
inflow_paths = filter(
    path -> !startswith(basename(path), "MaxEnergyYear"),
    ParseISP.discover_isp2026_hydro_trace_files(download_root),
)
inflow_traces = map(inflow_paths) do path
    half_hourly = startswith(basename(path), "HalfHourly")
    trace =
        half_hourly ? ParseISP.read_isp2026_hydro_halfhourly_trace(path, step_change) :
        ParseISP.read_isp2026_hydro_daily_value_trace(path, step_change)
    return (
        name = first(trace.hydro_asset),
        dates = Date.(trace.Year, trace.Month, trace.Day),
        daily = half_hourly ? daily_mean(half_hours(trace)) : trace.value,
        lowest = half_hourly ? vec(minimum(half_hours(trace); dims = 2)) : trace.value,
    )
end
function inflow_in_both_periods((; name, dates, daily))
    period_mean(first_day, last_day) = mean(daily[first_day .<= dates .<= last_day])
    first_period = period_mean(Date(2026, 7, 1), Date(2035, 6, 30))
    repeat_period = period_mean(Date(2042, 7, 1), Date(2051, 6, 30))
    return (
        trace = name,
        mean_2026_27_to_2034_35 = round(first_period; digits = 2),
        mean_2042_43_to_2050_51 = round(repeat_period; digits = 2),
        change_percent = round(100 * (repeat_period / first_period - 1); digits = 2),
    )
end
repeated_inflow = DataFrame(inflow_in_both_periods.(inflow_traces))
````

```@raw html
</details>
```

| trace | mean_2026_27_to_2034_35 | mean_2042_43_to_2050_51 | change_percent |
|:--|--:|--:|--:|
| Blowering | 44.5 | 44.5 | 0.0 |
| Dartmouth | 21.51 | 21.51 | 0.0 |
| Eildon | 35.06 | 35.06 | 0.0 |
| Hume Dam | 127.2 | 127.2 | 0.0 |
| Koombaloomba Dam | 22.09 | 22.09 | 0.0 |
| Kuranda Weir | 22.46 | 22.46 | 0.0 |
| Geehi | 31.96 | 31.96 | 0.0 |
| Guthega | 8.54 | 8.54 | 0.0 |
| Talbingo | 3.73 | 3.73 | 0.0 |
| Tantangara | 7.03 | 7.03 | 0.0 |
| Tasmania | 290.7 | 290.16 | -0.19 |
| Tumut 2 | 0.71 | 0.71 | 0.0 |
| Tumut | 21.82 | 21.82 | 0.0 |



Every mainland trace has the same inflow 16 years later, so the 2026 ISP inflow has no climate change trend.
Tasmania changes slightly because its dates move by one day in each 16-year cycle, which moves some rain into another month.
Financial years differ only because they use different historical years, which gives variability but not a trend.

The 2024 ISP used the same dry year and also scaled its inflows. Its [`Hydro Climate Factor`](../../isp2024/reference/sources/inputs_and_assumptions/hydro-climate-factor.md) lowers inflow in southern Queensland, New South Wales, and Victoria by 3% to 7% between 2024–25 and 2051–52, depending on the scenario and year.
ParseISP keeps the 2026 inflows as published by default. For a study of climate change, [`climate_factor_hydro_inflow = true`](../../../api.md#Hydro-climate-factor) applies the 2024 factor to them, and [Hydro climate factor](../validation/hydro-climate-factor.md) shows the effect.

### Negative hydro inflow

AEMO's daily inflow traces for Tasmania and Tumut contain negative values.
AEMO's reports do not explain them, and none of the three PLEXOS models has a `Loss Rate` for a storage, which would represent evaporation or leakage.
The table gives the number of days with a negative value from 1 July 2026 to 30 June 2051, and the lowest value in m³/s.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
negative_inflow = DataFrame(
    map(inflow_traces) do (; name, dates, lowest)
        in_horizon = Date(2026, 7, 1) .<= dates .<= Date(2051, 6, 30)
        return (
            trace = name,
            negative_days = count(<(0), lowest[in_horizon]),
            days = count(in_horizon),
            lowest_inflow = minimum(lowest[in_horizon]),
        )
    end,
)
filter!(:negative_days => >(0), negative_inflow)
````

```@raw html
</details>
```

| trace | negative_days | days | lowest_inflow |
|:--|--:|--:|--:|
| Tasmania | 62 | 9131 | -7.1 |
| Tumut | 673 | 9131 | -11.361 |



In Tasmania, the negative days are all of January 2035 and January 2051.
By default, ParseISP offsets the negative values with the positive inflow around them, so the total volume stays the same ([Negative hydro inflow](../../../api.md#Negative-hydro-inflow)).

## Generation

| Item | Problem | ParseISP uses | Where in ParseISP |
| --- | --- | --- | --- |
| Glanmire Solar Farm subregion | `CSNW` in `Summary Mapping!G601`, which is not a subregion | `CNSW` | `ParseISP-2026core-static.jl` |
| Guthries Gap Solar Power Station subregion | The project's subregion does not match its REZ. `Summary Mapping!G657`, the PLEXOS models, and the Core outlook use `SQ`, and its REZ, Q6, is in CQ | `CQ`, so solar is 300 MW higher in CQ and 300 MW lower in SQ than in the Core outlook | `ParseISP-2026vre-accounting.jl` |
| Newport and Torrens Island B technology | The workbook's technology and maintenance category do not match. The technology is `CCGT - Steam Turbine` in `Summary Mapping!E127` and `E166:E169`, and the maintenance category in `O127` and `O166:O169` is a gas-powered steam turbine | Gas steam turbine | `_ISP26_STANDALONE_GAS_STEAM_IDS` |
| OsborneGT ramp-down rate | 0 MW/min in the workbook | Its ramp-up rate | `ParseISP-2026generation.jl` |
| Capacity of named solar and wind farms | The workbook and the PLEXOS models can differ, such as 106.6 MW and 106.0 MW for Bald Hills | PLEXOS units × max capacity, as in the Core outlook | `ParseISP-2026vre.jl` |
| Hydro Tas NS flexibility | All three PLEXOS models have a generator that the workbook does not list (50 MW from December 2030, `Mark-up` 1,000). In Step Change and Accelerated Transition, it also uses the water of `Hydro TAS` | Left out. The storage energy of `Hydro TAS` stays with the 45 built units | `HYDRO2026_UNBUILT_HEAD_GENERATORS` |
| Hydro category and turbine | The workbook gives only `Hydro` | ParseISP's station table for the 2024 ISP ([Hydro generator category and turbine](hydro-parameters-and-constants.md#Hydro-generator-category-and-turbine)) | `ISP24_STATION_BY_ISP26_HYDRO_STATION` |
| Minimum up and down times | Not in the 2026 workbook | 2024 and 2019 workbooks | `ParseISP-2026generation-sources.jl` |

### Dubbo Firming Power Station

AEMO's sources disagree on the capacity of Dubbo GT.

- `Maximum capacity!G651` gives 57 MW from 1 July 2025 (`I651`).
- The 2026 PLEXOS models give `Max Capacity` 180 MW and `Units` 1 from 1 July 2025.
- `Seasonal ratings` row 685 gives 0 MW through FY2027-28, 60 MW from FY2028-29, 120 MW in FY2031-32, and 180 MW from FY2032-33.
- The Core outlook counts 180 MW of CNSW `Flexible gas` from FY2026-27 (`Capacity` row 685 for CDP4).

ParseISP takes 180 MW from the PLEXOS models as `capacity` and the ratings in `Generator_pmax_sched`.
It is the only named thermal unit whose PLEXOS installed MW differs from `Maximum capacity`.
To size new thermal entrants, ParseISP subtracts the larger of installed power and the highest seasonal rating for each committed or anticipated unit, which for Dubbo GT is the Core value of 180 MW.

### Length of winter

The workbook and the Timeslice trace do not agree on the length of winter.
The notes of [`Seasonal ratings`](sources/inputs_and_assumptions/seasonal-ratings.md) (`B6`) give the winter ratings for June to August and the summer ratings for November to March, and do not say which rating applies in April, May, September, and October.
In the trace, winter is 1 April to 31 October in NSW, QLD, SA, and VIC, and 1 March to 30 November in TAS.
For the four mainland regions, the trace agrees with AEMO's method for the capacity outlook models, in which "summer ratings are applied between November to March and winter ratings between April to October" ([2025 ISP Methodology, p. 31, footnote 14](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=31)).
ParseISP follows the trace ([Seasonal ratings and timeslices](../../../editions/seasonal-ratings-and-timeslices.md#Workbook-seasons-and-model-calendars)).

Lockyer Valley GT in Queensland starts after the winter of the workbook, and before the winter of the trace ends.
The workbook commissions it on 1 September 2030 (`Maximum capacity!I607`), with ratings of 0 MW in winter 2030 (`Seasonal ratings!AE641`) and 116 MW in the summer of FY2030–31 (`K641` and `U641`).
`Generator_n_sched` adds the unit on 1 September 2030, but `Generator_pmax_sched` stays at 0 MW until the summer of the trace starts on 1 November 2030.

## Storage

| Item | Problem | ParseISP uses | Where in ParseISP |
| --- | --- | --- | --- |
| Kidston energy | AEMO gives three different values: 1,800 MWh in `Maximum capacity!H450:H451`, 1,500 MWh from 250 MW and 6 h in `Storage properties!C28:D28`, and 2,000 MWh in the Core outlook | 2,000 MWh in `ESS.emax` and to calculate [new storage](buildout-defaults.md#Utility-storage) | `_ISP26_CORE_SCHEME_ENERGY_OVERRIDES_MWH` |
| Wivenhoe energy | AEMO gives two different values: 3,000 MWh for each of the two units (6,000 MWh in total) in `Maximum capacity!H290:H291`, and 5,700 MWh in total from 570 MW and 10 h in `Storage properties!C26:D26` and in the Core outlook | 3,000 MWh for each unit in `ESS.emax`, and 5,700 MWh in total to calculate new storage | `_ISP26_CORE_SHARED_SCHEME_DURATION_OVERRIDES_HOURS` |
| Waratah Super Battery start | The workbook and the Core outlook give different start dates. The workbook gives 1 January 2025 (`Maximum capacity!I560`), and the Core outlook counts the battery only from FY2027–28 | FY2027–28 to calculate new storage | `_ISP26_CORE_ACCOUNTING_FIRST_FY_BY_ASSET` |
| Large-scale battery efficiency | 92% to 93% each way in the workbook, and 91.05% to 91.3% in PLEXOS, which subtracts the [auxiliary load](sources/inputs_and_assumptions/storage-properties.md#Battery-auxiliary-load) | Workbook values | `normalize_isp2026_ess_sources` |
| Pumped-hydro efficiency | PLEXOS has a lower round-trip efficiency than the workbook: 74.25% instead of 76% for Borumba, Phoenix, and new 10 h, 24 h, and 48 h pumped hydro, and 78.21% instead of 80% for Cethana ([Storage properties](sources/inputs_and_assumptions/storage-properties.md)) | Workbook round trip, split evenly into charge and discharge | `normalize_isp2026_ess_sources` |
| Pumped-hydro pump load | The workbook gives no pump load for Kidston, Wivenhoe, and Shoalhaven. For Snowy 2.0, it gives up to 2,200 MW (`Network capability!K16`), and PLEXOS gives 1,998 MW | PLEXOS `Pump Load`, which is 325 MW for Kidston, 480 MW for Wivenhoe, 240 MW for Shoalhaven, and 1,998 MW for Snowy 2.0 | `_ISP_PHES_PLEXOS_PUMP_UNITS` |
| Lower Tumut energy | No storage duration in the workbook | 60,000 MWh, a ParseISP assumption ([How `Generator.emax` is filled](hydro-storage-and-cascades.md#How-Generator.emax-is-filled)) | `_ISP26_LOWER_TUMUT_2024_EMAX_MWH` |
| Tumut 3 pump capacity | The workbook has no column for pump capacity, and gives this value only in a footnote | 600 MW, from footnote 2: "Tumut 3 only has 600MW of Pump Capacity (200MW x3 of 6 units)" ([Storage properties](sources/inputs_and_assumptions/storage-properties.md), `B33`) | `_ISP26_TUMUT3_PUMP_CAPACITY_MW` |
| Pumped-hydro `ESS.type` | Not published | ParseISP's pumped-storage table for the 2024 ISP | `_ISP26_PHES_2024_TYPE_KEYS` |

### Storage class of six assets

AEMO's Core outlook counts six storage assets in a class that matches neither AEMO's definition nor the hours in their technology label.

> "Shallow storage can dispatch electricity for less than four hours", "Medium storage can dispatch electricity for four to 12 hours", and "Deep storage can dispatch electricity for more than 12 hours" ([2026 Integrated System Plan, p. 84](../../../../../data/ISP26/pisp-reports/2026-integrated-system-plan.pdf#page=84))

The Core outlook gives the total storage of each class, and it counts most other batteries by their label.
Supernode BESS 1, for example, has the label `Battery storage (4hrs storage)`, stores 2.38 hours, and counts as medium.
For the six assets, the table compares the class from the energy and power in [Maximum capacity](sources/inputs_and_assumptions/maximum-capacity.md) with the class in the Core totals.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
capacity = ParseISP.read_isp2026_generator_maximum_capacity(
    ParseISP.ISP2026InputsWorkbook(
        ParseISP.read_xlsx_sources(
            joinpath(download_root, "2026-isp-inputs-and-assumptions-workbook.xlsm"),
            [ParseISP.source_spec(:generator_maximum_capacity, 2026)];
            tables = :all,
        ),
    ),
)
defined_depth(hours) = hours < 4 ? "shallow" : hours <= 12 ? "medium" : "deep"
core_classes = DataFrame(
    map(sorted_entries(ParseISP._ISP26_CORE_ACCOUNTING_DEPTH_BY_ASSET)) do (asset, depth)
        row = only(eachrow(capacity[capacity[!, "IASR ID"] .== asset, :]))
        hours = row["Storage Capacity (MWh)"] / row["Installed capacity (MW)"]
        return (
            asset = asset,
            technology_label = row["Technology"],
            hours = round(hours; digits = 2),
            class_by_definition = defined_depth(hours),
            class_in_core = string(depth),
        )
    end,
)
filter!(row -> row.class_by_definition != row.class_in_core, core_classes)
````

```@raw html
</details>
```

| asset | technology_label | hours | class_by_definition | class_in_core |
|:--|:--|--:|:--|:--|
| Eraring Big Battery 2 | Battery storage (4hrs storage) | 5.79 | medium | shallow |
| Liddell BESS | Battery storage (2hrs storage) | 2.0 | shallow | medium |
| Mortlake Energy Hub BESS | Battery storage (4hrs storage) | 4.56 | medium | shallow |
| Phoenix Pumped Hydro Project | Pumped Hydro (10hrs storage) | 12.0 | medium | deep |
| Punchs Creek Solar Farm BESS | Battery storage (1hr storage) | 1.0 | shallow | medium |
| Stanwell BESS | Battery storage (4hrs storage) | 4.0 | medium | shallow |



New storage in ParseISP is the Core total minus the named storage of the same class, so ParseISP uses the class in the Core totals for that calculation ([Utility storage](buildout-defaults.md#Utility-storage)).

## Network

| Item | Problem | ParseISP uses | Where in ParseISP |
| --- | --- | --- | --- |
| SQ-CQ Option 7 in winter | The workbook gives +685 MW in every season: "Same increase applies to all transfer limit conditions" ([Flow path augmentation options](sources/inputs_and_assumptions/flow-path-augmentation-options.md), `I26`). PLEXOS gives +250 MW in winter | +250 MW in winter, as in PLEXOS | `_ISP26_OPTION_SEASONAL_INCREASES` |
| Latrobe Valley reconfiguration (SEV–MEL) | The [workbook table](sources/inputs_and_assumptions/network-capability.md#Committed-project-transfer-capability-uplift) gives a reduction of 1,775 MW from SEV to MEL in every season (`M60`). Note 7 (`B70`) and [Appendix A5, p. 61](../../../../../data/ISP26/pisp-reports/a5-network-investments.pdf#page=61) give reductions of 1,175 MW at peak demand, 1,560 MW on a typical summer day and 2,000 MW in winter. | From 1 July 2028, ParseISP lowers the forward limit by 1,775 MW in every season, as all three PLEXOS models do. The reverse limit stays the same. | `_ISP26_LINE_CAPACITY_REVISIONS` |
| Waratah Super Battery | The workbook gives 250 MW for the southern CNSW-SNW limit twice, with the protection scheme SIPS (`E56`) and without it (`G56`), for the same network upgrade ([Network capability](sources/inputs_and_assumptions/network-capability.md)) | 250 MW once, from 1 July 2025. The 660 MW of SIPS (`E55`) applies from 1 August 2027 to 30 June 2030. The dates are from PLEXOS | `_ISP26_LINE_CAPACITY_REVISIONS` |
| Line reliability | The workbook gives outage rates for only four lines (`Transmission Reliability!B3`), and only for reliability forecasts (`B4`). The other 14 of the 18 flow paths have none | AEMO's rates for `NNSW-SQ`, `WNV-CSA (Murraylink)`, `TAS-SEV`, and `WNV-SESA`, and 0% outage and 1 h repair for every other line | `ParseISP-2026network.jl` |
| Circuit counts of augmentation options | The workbook describes the works of each option in words, and does not give the number of circuits between the two subregions | The count from the description, or a count that ParseISP sets for 26 of the 59 options. `n_cir` is missing for H-Newcastle, H-Dapto, and MEL-WNV Option 2, because AEMO does not state their circuits ([Line and circuit counts](output-tables.md#Line-and-circuit-counts)) | `_ISP26_OPTION_CIRCUIT_COUNTS` |

## ISP data that differ from real projects

Some ISP data differ from real-world sources such as contracts, planning consents, and project websites.
These include, but are not limited to, the energy of Wallgrove Grid Battery, which is 2,700 MWh in the 2026 ISP and 75 MWh on [Transgrid's website](https://www.transgrid.com.au/wallgrovebattery).
ParseISP keeps the ISP data.
