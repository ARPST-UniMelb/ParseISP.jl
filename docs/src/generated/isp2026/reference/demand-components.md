```@meta
EditURL = "../../../../literate/isp2026/reference/demand_components.jl"
```

# 2026 ISP: AEMO demand components

AEMO publishes 13 half-hourly demand traces for each of the five NEM regions, and they overlap:

- **Eight traces are components.** Each one gives a single part of demand or PV generation, such as residential electrification or rooftop PV.
- **Five traces are totals.** Each one is calculated from several components, such as operational demand (`OPSO`). Adding a total to one of its components counts that component twice.

Two more components, small non-scheduled PV and the remainder, have no trace and are calculated from the others.
Together, the ten components count every load in the traces once.

[ParseISP demand schedules](../../../editions/isp2026-demand-schedules.md) shows which ParseISP output contains each component.

Unless a table states otherwise, the values are for Step Change, 50% probability of exceedance (POE50), and reference year 2017.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using ParseISP
using Plots
using StatsPlots
using XLSX

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")

inputs_workbook = ParseISP.read_isp2026_inputs_workbook(
    joinpath(download_root, "2026-isp-inputs-and-assumptions-workbook.xlsm"),
)
COMPONENT_SOURCE = ParseISP.source_spec(:regional_demand_component_trace, 2026)
SCENARIO = ParseISP.isp2026_scenario_id("Step Change")
REGIONS = ["NSW", "QLD", "VIC", "SA", "TAS"]
HALF_HOURS = [lpad(string(index), 2, '0') for index = 1:48]

function read_trace(region, component; reference_year = 2017)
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
    return sort!(table, [:Year, :Month, :Day])
end
````

```@raw html
</details>
```

## Demand components

> "AEMO prepares the traces with all the components such that they are modular, and the user could apply the components to calculate the desired demand definition." ([Electricity Demand Forecasting Methodology, p. 64](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64))

| Component | AEMO trace | Contents | More detail in the workbooks |
| --- | --- | --- | --- |
| Rooftop PV | `PV` | Generation of rooftop PV | Capacity (MW) and annual energy (GWh) by subregion, in `Rooftop PV` |
| Small non-scheduled PV (PVNSG) | None; `PV_TOT - PV` | Generation of PV systems [between 100 kW and 30 MW](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=80) | Capacity (MW) and annual energy (GWh) by subregion, in `PVNSG` |
| Coordinated EV charging | `EVVPP` | EV charging on the TOU Dynamic profile, which targets low-demand periods | Annual energy of all EV charging together, by subregion in `Battery & Plug-in EVs` and by vehicle type in the EV workbook; share of TOU Dynamic charging, in the EV workbook |
| Other EV charging | `EV` | EV charging on static profiles | The same annual energy of all EV charging; share of each static charging type, in the EV workbook |
| Passive customer batteries | `ESS` | Charge minus discharge, so it is negative when the batteries discharge | Capacity (MW and MWh) by subregion: `Embedded energy storages` minus `Aggregated energy storages` |
| Vehicle-to-home | `RES_VTOH`, which AEMO's methodology calls `VTOH` | Battery flow of vehicle-to-home EVs, positive at midday and negative in the evening like `ESS` | Share of vehicle-to-home in residential EV charging, in the EV workbook |
| Business electrification | `ELECTRIFICATION_BUS` | Load added when businesses change from another fuel to electricity | Annual energy by region, as one sum with residential electrification, in `Electrification` |
| Residential electrification | `ELECTRIFICATION_RES` | Load added when households change from another fuel to electricity, [mainly from gas](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=66) | Annual energy by region, as one sum with business electrification, in `Electrification` |
| Interconnector losses | `ICL` | AEMO's [estimate of interconnector losses](#Interconnector-losses) | None |
| Remainder | None; equation below | [Homes, businesses, large industry, and data centres](#What-the-remainder-contains), including electric heating and cooling, but not EV charging or electrification | Annual energy of data centres by region, in `Data Centre Forecasts` |

Rooftop PV and small non-scheduled PV are generation, and the other components are load.
The remainder is what is left of operational demand before PV is subtracted (`OPSO_PVLITE`) after six other load components are removed:

```math
\begin{aligned}
\text{Remainder} = \mathrm{OPSO\_PVLITE} &- \mathrm{EV} - \mathrm{ESS} - \mathrm{RES\_VTOH} \\
&- \mathrm{ELECTRIFICATION\_BUS} - \mathrm{ELECTRIFICATION\_RES} \\
&- \mathrm{ICL}
\end{aligned}
```

AEMO publishes the component traces for the five regions only, so the traces do not show how much of each load component is in a subregion.

## Demand totals

| Trace | Contents | Calculation | Published for |
| --- | --- | --- | --- |
| `PV_TOT` | Generation of rooftop PV and small non-scheduled PV | Sum of the two PV components | 5 regions and 15 subregions |
| `OPSO_PVLITE` | Operational demand before PV is subtracted | Sum of all load components except coordinated EV charging | 5 regions |
| `OPSO` | Operational demand after PV is subtracted, so it is lower at midday and [can fall below zero](../analyses/low-demand-and-synchronous-units.md#Minimum-demand-falls-below-zero) | `OPSO_PVLITE - PV_TOT` | 5 regions |
| `OPSO_MODELLING_PVLITE` | [Demand in AEMO's market modelling before PV is subtracted](../analyses/sa-demand-evening-peak.md) | `OPSO_MODELLING + PV_TOT`, or `OPSO_PVLITE - ICL + EVVPP` | 5 regions and 15 subregions |
| `OPSO_MODELLING` | Demand in AEMO's market modelling after PV is subtracted | `OPSO - ICL + EVVPP` | 5 regions and 15 subregions |

AEMO publishes these two equations:

- `OPSO_MODELLING = OPSO - ICL + EVVPP`, in the [Electricity Demand Forecasting Methodology, p. 64](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64), which also defines `OPSO`, `OPSO_PVLITE`, and `PV_TOT`
- `OPSO_MODELLING_PVLITE = OPSO_MODELLING + PV_TOT`, on the [2026 ISP page](https://www.aemo.com.au/energy-systems/major-publications/integrated-system-plan-isp/2026-integrated-system-plan-isp)

AEMO's subregional traces do not match the second equation, except in Tasmania, which has only one subregion ([2026 ISP: Known issues in AEMO inputs](known-issues-in-aemo-inputs.md#Demand)).

AEMO also divides the subregional `PV_TOT` into PV areas.
Every subregion has an `Area1` trace, and MEL, SNSW, SNW, and WNV also have an `Area2` trace, so there are 19 PV area traces.

## Energy of each component and total

The table gives the energy in FY2035–36:

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function split_demand(region)
    trace(component) = Matrix{Float64}(read_trace(region, component)[:, HALF_HOURS])
    parts = [
        "Rooftop PV" => trace("PV"),
        "Small non-scheduled PV" => trace("PV_TOT") .- trace("PV"),
        "Coordinated EV charging" => trace("EVVPP"),
        "Other EV charging" => trace("EV"),
        "Passive customer batteries" => trace("ESS"),
        "Vehicle-to-home" => trace("RES_VTOH"),
        "Business electrification" => trace("ELECTRIFICATION_BUS"),
        "Residential electrification" => trace("ELECTRIFICATION_RES"),
        "Interconnector losses" => trace("ICL"),
    ]
    remainder = trace("OPSO_PVLITE") .- sum(last.(parts[4:9]))
    return [parts; "Remainder" => remainder]
end

TOTALS = ["PV_TOT", "OPSO_PVLITE", "OPSO", "OPSO_MODELLING_PVLITE", "OPSO_MODELLING"]
totals = Dict(
    (region, name) => Matrix{Float64}(read_trace(region, name)[:, HALF_HOURS]) for
    region in REGIONS for name in TOTALS
)
components = Dict(region => split_demand(region) for region in REGIONS)
for region in REGIONS
    s = last.(components[region])
    solar = s[1] .+ s[2]
    modelling_pvlite = s[3] .+ sum(s[4:8]) .+ s[10]
end

calendar = read_trace("NSW", "OPSO")
financial_year_start = calendar.Year .- (calendar.Month .< 7)
annual_twh(mw, fy) = sum(mw[financial_year_start .== fy, :]) / 2 / 1e6

energy = DataFrame(
    "Component or total" => [
        first.(components["NSW"])
        ["`$(name)`" for name in TOTALS]
    ],
)
for region in REGIONS
    energy[!, "$(region) (TWh)"] = round.(
        [
            [annual_twh(mw, 2035) for (_, mw) in components[region]]
            [annual_twh(totals[region, name], 2035) for name in TOTALS]
        ];
        digits = 2,
    )
end
energy
````

```@raw html
</details>
```

| Component or total | NSW (TWh) | QLD (TWh) | VIC (TWh) | SA (TWh) | TAS (TWh) |
|:--|--:|--:|--:|--:|--:|
| Rooftop PV | 19.53 | 16.53 | 12.9 | 5.61 | 0.84 |
| Small non-scheduled PV | 2.53 | 1.9 | 2.28 | 0.92 | 0.1 |
| Coordinated EV charging | 1.28 | 0.81 | 0.7 | 0.15 | 0.04 |
| Other EV charging | 5.9 | 3.83 | 4.27 | 0.85 | 0.19 |
| Passive customer batteries | 0.29 | 0.3 | 0.21 | 0.09 | 0.01 |
| Vehicle-to-home | 0.04 | 0.03 | 0.03 | 0.01 | 0.0 |
| Business electrification | 6.25 | 11.74 | 4.94 | 1.18 | 0.92 |
| Residential electrification | 1.09 | 0.29 | 3.25 | 0.21 | 0.03 |
| Interconnector losses | 0.34 | 0.1 | 0.3 | 0.05 | 0.02 |
| Remainder | 86.55 | 65.51 | 54.35 | 21.0 | 11.18 |
| `PV_TOT` | 22.07 | 18.43 | 15.18 | 6.53 | 0.94 |
| `OPSO_PVLITE` | 100.46 | 81.79 | 67.35 | 23.39 | 12.37 |
| `OPSO` | 78.39 | 63.36 | 52.17 | 16.86 | 11.43 |
| `OPSO_MODELLING_PVLITE` | 101.39 | 82.5 | 67.75 | 23.49 | 12.39 |
| `OPSO_MODELLING` | 79.33 | 64.07 | 52.57 | 16.96 | 11.44 |


**Insights**

- The remainder is the largest load component in every region.
- `EVVPP` is in the two `OPSO_MODELLING` totals only, and `ICL` is in `OPSO` and `OPSO_PVLITE` only.

### Growth of each component in NSW

The figure stacks the NSW load components by financial year.
The black line is `OPSO_PVLITE`, which does not include coordinated EV charging, so that part of each bar is above the line.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
FINANCIAL_YEARS = 2025:2054
nsw = Dict(
    name => [annual_twh(mw, fy) for fy in FINANCIAL_YEARS] for
    (name, mw) in components["NSW"]
)
STACK = [
    "Coordinated EV charging" => nsw["Coordinated EV charging"],
    "Other EV charging" => nsw["Other EV charging"],
    "Business electrification" => nsw["Business electrification"],
    "Residential electrification" => nsw["Residential electrification"],
    "Interconnector losses, passive batteries, and vehicle-to-home" =>
        nsw["Interconnector losses"] .+ nsw["Passive customer batteries"] .+
        nsw["Vehicle-to-home"],
    "Remainder" => nsw["Remainder"],
]
groupedbar(
    FINANCIAL_YEARS,
    reduce(hcat, last.(STACK));
    bar_position = :stack,
    label = permutedims(first.(STACK)),
    color = permutedims(["#257de0", "#f47230", "#00b894", "#f2a600", "#ee7fac", "#b8b8b8"]),
    linecolor = :white,
    title = "NSW load by component, Step Change, POE50, reference year 2017",
    titlefontsize = 11,
    ylabel = "TWh per financial year",
    xticks = (2025:5:2050, ["$(fy)–$(mod(fy + 1, 100))" for fy = 2025:5:2050]),
    legend = :outerbottom,
    legend_column = 2,
    grid = :y,
    size = (1100, 560),
    margin = 5Plots.mm,
)
nsw_opso_pvlite = [annual_twh(totals["NSW", "OPSO_PVLITE"], fy) for fy in FINANCIAL_YEARS]
plot!(
    FINANCIAL_YEARS,
    nsw_opso_pvlite;
    color = :black,
    linewidth = 2,
    label = "OPSO_PVLITE",
)
````

```@raw html
</details>
```

![](demand-components-fig-1.png)

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
growth(twh) = round(last(twh) - first(twh); digits = 1)
nsw_growth = DataFrame(
    "NSW component or total" =>
        ["`OPSO_PVLITE`", "Electrification and other EV charging", "Remainder"],
    "Growth from FY2025–26 to FY2054–55 (TWh)" =>
        growth.([nsw_opso_pvlite, sum(last.(STACK[2:4])), nsw["Remainder"]]),
)
nsw_growth
````

```@raw html
</details>
```

| NSW component or total | Growth from FY2025–26 to FY2054–55 (TWh) |
|:--|--:|
| `OPSO_PVLITE` | 49.4 |
| Electrification and other EV charging | 30.1 |
| Remainder | 18.5 |


**Insights**

- Electrification and other EV charging account for most of the growth in NSW `OPSO_PVLITE`.

### Demand with and without rooftop PV subtracted

> "OPSO: Contains half-hourly regional/ sub regional demand traces for operational demand (demand after the impact of rooftop PV and PVNSG)." ([Electricity Demand Forecasting Methodology, p. 64](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64))

Rooftop PV supplies part of what customers use, so AEMO publishes demand in two ways:

| Trace | Rooftop PV and small non-scheduled PV (`PV_TOT`) | Midday demand |
| --- | --- | --- |
| `OPSO` | Subtracted | Lower, because the grid supplies only what PV does not |
| `OPSO_PVLITE` | Not subtracted | Higher, because it also counts what PV supplies |

The figure shows both traces for Queensland on 4 June 2035.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
june4 = findfirst(Date.(calendar.Year, calendar.Month, calendar.Day) .== Date(2035, 6, 4))
qld_opso = totals["QLD", "OPSO"][june4, :]
qld_opso_pvlite = totals["QLD", "OPSO_PVLITE"][june4, :]
hours = 0:0.5:23.5
plot(
    hours,
    qld_opso;
    fillrange = qld_opso_pvlite,
    fillcolor = "#eda100",
    fillalpha = 0.3,
    linewidth = 0,
    label = "PV_TOT",
    title = "Queensland demand and rooftop PV, Step Change, POE50, 4 June 2035",
    titlefontsize = 10,
    ylabel = "MW",
    xticks = (0:3:24, ["$(lpad(hour, 2, '0')):00" for hour = 0:3:24]),
    legend = :outerbottom,
    legend_column = 3,
    size = (1100, 480),
    margin = 4Plots.mm,
)
plot!(
    hours,
    qld_opso_pvlite;
    color = :black,
    linewidth = 2,
    label = "OPSO_PVLITE (PV not subtracted)",
)
plot!(hours, qld_opso; color = "#2a78d6", linewidth = 2, label = "OPSO (PV subtracted)")
````

```@raw html
</details>
```

![](demand-components-fig-2.png)

## Trace files

The traces come from two sources:

| Source | Files | Reference years and POEs |
| --- | --- | --- |
| Demand trace archives | All component and total traces, such as `NSW_RefYear_2017_STEP_CHANGE_POE50_OPSO.csv` | Historical reference years ([Demand trace coverage](../validation/source-files.md#Demand-trace-coverage)) |
| 2026 ISP model bundle, `Traces/demand/*_OPSO_MODELLING_PVLITE.csv` | 15 files per scenario, one for each subregion, such as `CNSW_RefYear_5000_ACCELERATED_TRANSITION_POE10_OPSO_MODELLING_PVLITE.csv` | `RefYear_5000` and POE10 only |
| 2026 ISP model bundle, `Traces/rooftop PV/*_PV_TOT.csv` | 19 files per scenario, one for each PV area, such as `MEL_Area1` and `MEL_Area2` | `RefYear_5000` and POE10 only |

This page reads the regional files `<REGION>_RefYear_2017_STEP_CHANGE_POE50_<TRACE>.csv` in `download_root/Traces`, as CSV or as ParseISP's converted Parquet.

## How AEMO builds each component

AEMO calculates underlying demand, applies the consumer energy resources (CER), scales the result to its demand targets, and then adds electrification ([Electricity Demand Forecasting Methodology, pp. 62–63](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=62)).

| Component | How AEMO builds it | Source |
| --- | --- | --- |
| Rooftop PV, small non-scheduled PV, other EV charging, passive customer batteries, and vehicle-to-home | CER traces that use projections "such as installed capacities, vehicle numbers, and installation rates" | [Electricity Demand Forecasting Methodology, pp. 62–63](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=63) |
| Passive customer batteries | "not optimised but instead incorporated into the traces"; `OPSO - ESS` removes them | [2025 ISP Methodology, p. 35](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=35); [Electricity Demand Forecasting Methodology, p. 64](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64) |
| Vehicle-to-home | Discharge only, by the methodology; charging is optimised in AEMO's dispatch models. The published trace also contains charging ([Known issues in AEMO inputs](known-issues-in-aemo-inputs.md#Vehicle-to-home-trace)) | [Electricity Demand Forecasting Methodology, p. 63](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=63) |
| Coordinated EV charging | Not in `OPSO`, and added to form `OPSO_MODELLING`; "Dynamic charging profiles are optimised within AEMO's supply modelling assessments" | [Electricity Demand Forecasting Methodology, p. 64](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64); [2025 IASR, p. 97](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=97) |
| Business electrification | The annual forecast "is divided evenly by the total number of half-hours in the year" | [Electricity Demand Forecasting Methodology, p. 63](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=63) |
| Residential electrification | The annual forecast, allocated to days and half-hours in proportion to residential gas use | [Electricity Demand Forecasting Methodology, p. 63](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=63) |
| Interconnector losses | [AEMO's estimate](#Interconnector-losses), included in `OPSO` and subtracted to form `OPSO_MODELLING` | [Electricity Demand Forecasting Methodology, p. 64](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64) |
| Remainder | [Homes, businesses, large industry, and data centres](#What-the-remainder-contains) with their network losses, changed by the [scaling to the demand targets](#Peaks-across-reference-years) | [Electricity Demand Forecasting Methodology, pp. 14 and 62–63](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=14) |

The [2023 ISP Methodology, p. 35](../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=35) also says that EV charging from the grid and vehicle-to-home discharge are already accounted for in the demand traces.

### Calendar and growth of the traces

- Each regional and subregional trace of a historical reference year runs from 1 July 2025 to 30 June 2056, so one weather year repeats in all 31 financial years. The PV area traces end on 30 June 2055. Both spans cover the 2026 ISP horizon, which ends on 30 June 2050.
- Reference year `RefYear_<year>` uses the weather of the financial year that ends in that year, such as FY2016–17 for `RefYear_2017`.
- In demand, rooftop PV, utility solar, and wind, each date has the same weather in every financial year. The weekends and public holidays of demand follow the calendar of the forecast year, including each state's own holidays.
- Demand includes AEMO's projected warming as well as the weather of the reference year. Utility solar, wind, and seasonal-rated thermal generators and transmission lines follow only the reference-year weather and the repeating `Timeslice` calendar ([Future warming changes demand, but not solar and wind](../analyses/demand-trace-calendar.md#Future-warming-changes-demand,-but-not-solar-and-wind)).

| Trace | Repeats by | Changes between financial years |
| --- | --- | --- |
| `ELECTRIFICATION_BUS` | Neither; constant inside a financial year | On 1 July |
| `ELECTRIFICATION_RES` | Date | On 1 July |
| `ICL` | Date | Does not change |
| `PV`, `RES_VTOH` | Date | On the 1st of each month |
| `EV` | Day of the week, as a weekday or a weekend day | On the 1st of each month, with one ratio for weekdays and one for weekends |
| `EVVPP` | Day of the week for its daily energy, and date for most of its charging hours | On the 1st of each month, except on some days |
| `PV_TOT`, `ESS` | Date | From day to day |
| `OPSO*` | Date, with the forecast year's weekends and public holidays | From half-hour to half-hour, through AEMO's growth algorithm |

The remainder repeats like `OPSO*`, by date and with the forecast year's weekends and public holidays.

[Weather and day of the week in each trace](../analyses/demand-trace-calendar.md#Weather-and-day-of-the-week-in-each-trace) plots the evidence for demand and rooftop PV, [EV charging](../analyses/demand-trace-calendar.md#EV-charging) plots it for `EV` and `EVVPP`, and [When each component grows](../analyses/demand-trace-calendar.md#When-each-component-grows) gives it for the other traces. The same page gives the holidays of each region.

!!! warning "Reference years with the weather of another year"
    - **Residential electrification:** in reference years 2003–2010 and 2025, `ELECTRIFICATION_RES` appears to contain the trace of another year. The remainder then also contains the difference between the two years. [Known issues in AEMO inputs](known-issues-in-aemo-inputs.md#Residential-electrification-trace) lists the matching years.
    - **`RefYear_2025`:** from April to June, demand, rooftop PV, and wind repeat the weather of 2024, while utility solar does not ([April to June of reference year 2025](known-issues-in-aemo-inputs.md#April-to-June-of-reference-year-2025)).

### Interconnector losses

`ICL` is AEMO's estimate of the interconnector losses that `OPSO` includes.
AEMO publishes it "to allow netting off those if you are modelling interconnector losses in the market modelling" ([p. 64](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64)).
AEMO's own model calculates the losses:

> "interconnector losses are calculated dynamically as a function of interconnector flow and allocated between regions as additional demand within the model" ([2025 ISP Methodology, p. 94](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=94))

Each region has two `ICL` traces, one for the leap reference years (2004, 2008, 2012, 2016, 2020, and 2024) and one for all other historical reference years.
Both are the same for every scenario and POE.
The table uses reference years 2020 and 2017 for the two groups.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
icl_table = DataFrame(
    "Region" => String[],
    "Reference years" => String[],
    "Positive half-hours (%)" => Float64[],
    "Negative half-hours (%)" => Float64[],
    "Lowest (MW)" => Float64[],
    "Highest (MW)" => Float64[],
)
for region in REGIONS, (group, reference_year) in ["Leap" => 2020, "Other" => 2017]
    icl = Matrix{Float64}(read_trace(region, "ICL"; reference_year)[:, HALF_HOURS])
    share(condition) = round(100 * count(condition, icl) / length(icl); digits = 1)
    lowest, highest = round.(extrema(icl); digits = 2)
    push!(icl_table, (region, group, share(>(0)), share(<(0)), lowest, highest))
end
icl_table
````

```@raw html
</details>
```

| Region | Reference years | Positive half-hours (%) | Negative half-hours (%) | Lowest (MW) | Highest (MW) |
|:--|:--|--:|--:|--:|--:|
| NSW | Leap | 93.5 | 6.5 | -25.99 | 164.82 |
| NSW | Other | 96.0 | 4.0 | -21.53 | 265.73 |
| QLD | Leap | 86.0 | 14.0 | -10.65 | 76.97 |
| QLD | Other | 83.2 | 16.8 | -14.73 | 115.03 |
| VIC | Leap | 98.9 | 1.1 | -6.01 | 181.85 |
| VIC | Other | 98.9 | 1.1 | -6.7 | 147.18 |
| SA | Leap | 94.2 | 5.8 | -0.3 | 31.05 |
| SA | Other | 89.4 | 10.6 | -0.53 | 29.41 |
| TAS | Leap | 32.9 | 0.5 | -0.02 | 33.82 |
| TAS | Other | 33.8 | 1.7 | -0.03 | 20.38 |


**Insights**

- In NSW, QLD, VIC, and SA, `ICL` is positive in more than 80% of half-hours, so subtracting it from `OPSO` usually lowers demand.
- In TAS, `ICL` is zero in more than 60% of half-hours.
- Leave out `ICL` when the model calculates interconnector losses.

## What the remainder contains

The remainder is the electricity used by homes, businesses, large industry, and data centres, except for EV charging and electrification.
It includes electric heating and cooling, except for load converted from gas, which is electrification.
AEMO forecasts the remaining loads in four groups:

| Load | What it includes | Source |
| --- | --- | --- |
| Residential | Homes, with appliances such as refrigerators, televisions, and reverse-cycle air conditioners | [Electricity Demand Forecasting Methodology, pp. 9 and 40](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=40) |
| Large industrial loads (LIL) | Sites that use more than 10 MW for at least 10% of the year, such as aluminium smelters, coal mines, water treatment and pumping, and the coal-seam gas (CSG) fields that supply Queensland's liquefied natural gas (LNG) industry | [Electricity Demand Forecasting Methodology, pp. 16–17](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=16); [2025 IASR, pp. 106 and 108](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=106) |
| Data centres | Data storage, computation, and networking | [Electricity Demand Forecasting Methodology, p. 16](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=16) |
| Other businesses, which AEMO calls the business mass market | All other commercial and industrial customers, including hotels and boarding houses | [Electricity Demand Forecasting Methodology, p. 9](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=9) |

The load of the CSG fields is the electricity that they draw from the NEM, not their gas use.

> "Operational demand “sent out” is computed as the sum of residential and business customer electricity consumption plus distribution and transmission losses minus rooftop PV, PVNSG and ONSG." ([Electricity Demand Forecasting Methodology, p. 14](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=14))

The remainder is calculated from demand before PV is subtracted, so two more items of this definition are in it:

- **Network losses are added.** The remainder includes the transmission and distribution losses of supplying these four loads, except the interconnector losses in `ICL`. `EV` and the electrification traces [include their own network losses](#Network-losses).
- **Other non-scheduled generation (ONSG) is subtracted.** ONSG is generation under 30 MW that is not PV ([2025 IASR, p. 57](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=57)), and AEMO estimates its output from installed capacity and historical capacity factors ([p. 58](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=58)). A model that adds ONSG as generators counts its output twice. [Rooftop PV in the Generator tables](../tutorials/rooftop-pv-generators.md#Other-non-scheduled-generation-(ONSG)) explains why the 2026 ISP outputs have no ONSG generators.

ONSG that runs only at peak times is in AEMO's demand-side participation forecast instead ([p. 57](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=57)).

AEMO also forecasts EVs and hydrogen as business loads ([p. 9](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=9)), but neither is in the remainder.
EV charging is in `EV` and `EVVPP`, and AEMO's PLEXOS model adds electrolysers as [separate loads](#Loads-not-included-in-the-traces).

AEMO publishes no half-hourly trace of the four loads:

> "While annual consumption can reasonably be split into residential and business consumption, this cannot be done at the half-hourly level. Therefore, the maximum and minimum demand forecast considers only LIL (where half-hourly data is available) and the remainder of residential and business load into one segment." ([Electricity Demand Forecasting Methodology, p. 9](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=9))

The inputs workbook gives the annual energy of data centres by region, in `Data Centre Forecasts`.
The table compares it with the remainder in FY2035–36, and the last column is its average power.
Subtracting it from the remainder as a flat load is a modelling assumption, because the workbook and the traces give no data-centre profile.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
data_centres = ParseISP.read_isp2026_data_centre_forecasts(inputs_workbook)
hours_in(fy) = 24 * Dates.value(Date(fy + 1, 7, 1) - Date(fy, 7, 1))

centre_twh =
    [data_centres[SCENARIO, ParseISP.AREA_ID_BY_NAME[Symbol(r)], 2035] for r in REGIONS]
remainder_twh = [annual_twh(last(components[region][10]), 2035) for region in REGIONS]
centre_share = DataFrame(
    "Region" => REGIONS,
    "Remainder (TWh)" => round.(remainder_twh; digits = 2),
    "Data centres (TWh)" => round.(centre_twh; digits = 2),
    "Share of the remainder (%)" =>
        round.(100 .* centre_twh ./ remainder_twh; digits = 1),
    "Data centres, average (MW)" => round.(Int, centre_twh .* 1e6 ./ hours_in(2035)),
)
centre_share
````

```@raw html
</details>
```

| Region | Remainder (TWh) | Data centres (TWh) | Share of the remainder (%) | Data centres, average (MW) |
|:--|--:|--:|--:|--:|
| NSW | 86.55 | 12.41 | 14.3 | 1412 |
| QLD | 65.51 | 0.09 | 0.1 | 10 |
| VIC | 54.35 | 9.39 | 17.3 | 1069 |
| SA | 21.0 | 0.8 | 3.8 | 91 |
| TAS | 11.18 | 0.24 | 2.1 | 27 |


**Insights**

- Data centres are more than 10% of the remainder in NSW and VIC, and less than 4% in QLD, SA, and TAS.

### Growth, heating, and cooling

> "The half-hourly forecast process grows half-hourly demand by economic conditions such as price and GSP, demographic conditions such as connections growth, and technological conditions such as appliance uptake and energy efficiency, to derive a periodic growth index." ([Electricity Demand Forecasting Methodology, p. 56](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=56))

The workbook sheets `Connections Forecasts`, `Appliance Uptake Forecasts`, and `Energy Efficiency` are therefore drivers of the remainder, not loads to add or subtract.

> "the process distinguishes between the heating, base and cooling components and grows them using their respective indices." ([Electricity Demand Forecasting Methodology, p. 56](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=56))

AEMO uses the demand on a mild day as the base, and treats any demand above the base as heating or cooling, depending on the temperature.
AEMO publishes no trace of the heating, base, or cooling part, so a model has to separate them from the remainder.
The remainder does not include load converted from gas to electricity, which is in `ELECTRIFICATION_RES` and `ELECTRIFICATION_BUS`:

> "Residential electrification loads, on the other hand, vary by time of day and season, with higher demand observed in winter compared to summer." ([p. 63](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=63))

The table compares the remainder and residential electrification over FY2035–36.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
SEASONS = [
    "December to February" => (12, 1, 2),
    "April and October" => (4, 10),
    "June to August" => (6, 7, 8),
]
season_days(months) = (financial_year_start .== 2035) .& in(months).(calendar.Month)

seasonal = DataFrame([
    (;
        region,
        name = first(components[region][index]),
        mw = last(components[region][index]),
    ) for index in (10, 8) for region in REGIONS
])
season_mw = DataFrame("Region" => seasonal.region, "Component" => seasonal.name)
for (label, months) in SEASONS
    season_mw[!, "$(label), mean (MW)"] = [
        round(Int, sum(mw[season_days(months), :]) / 48 / count(season_days(months)))
        for mw in seasonal.mw
    ]
end
year_rows = findall(==(2035), financial_year_start)
year_peaks = [findmax(mw[year_rows, :]) for mw in seasonal.mw]
peak_days = [calendar[year_rows[index[1]], :] for (_, index) in year_peaks]
season_mw[!, "Highest in the year (MW)"] = round.(Int, first.(year_peaks))
season_mw[!, "Date of the highest"] = [Date(d.Year, d.Month, d.Day) for d in peak_days]
remainder_mw, residential_mw = season_mw[1:5, :], season_mw[6:10, :]
season_mw
````

```@raw html
</details>
```

| Region | Component | December to February, mean (MW) | April and October, mean (MW) | June to August, mean (MW) | Highest in the year (MW) | Date of the highest |
|:--|:--|--:|--:|--:|--:|:--|
| NSW | Remainder | 10314 | 9137 | 10282 | 16498 | 2036-01-11 |
| QLD | Remainder | 8257 | 7044 | 7016 | 11886 | 2036-02-12 |
| VIC | Remainder | 6191 | 5898 | 6469 | 11188 | 2035-12-28 |
| SA | Remainder | 2425 | 2275 | 2483 | 4335 | 2036-01-17 |
| TAS | Remainder | 1204 | 1243 | 1390 | 1867 | 2035-07-25 |
| NSW | Residential electrification | 68 | 111 | 196 | 416 | 2035-07-13 |
| QLD | Residential electrification | 26 | 33 | 40 | 80 | 2035-08-03 |
| VIC | Residential electrification | 141 | 332 | 664 | 1552 | 2035-07-13 |
| SA | Residential electrification | 12 | 20 | 38 | 86 | 2035-07-12 |
| TAS | Residential electrification | 3 | 3 | 6 | 10 | 2036-06-30 |


**Insights**

- The highest half-hour of the remainder is between December and February in NSW, QLD, VIC, and SA, and in July in TAS.
- In NSW, VIC, and SA, the mean of the remainder is lower in April and October than in the other two periods.
- April and October may contain more than the base: "Shoulder seasons may encompass both base and cooling, or base and heating" ([p. 56](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=56)).
- The mean of residential electrification is higher from June to August than from December to February in every region.

## Peaks across reference years

Before it adds electrification, AEMO scales `OPSO` of every reference year to the same summer maximum, winter maximum, and annual minimum:

> "the second pass of the process involves applying the growth algorithm described in Section 6.1 to ensure that the OPSO characteristics at a specific POE level are met, while keeping the CER technology components unchanged." ([Electricity Demand Forecasting Methodology, p. 63](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=63))

- **Remainder:** the scaling changes the remainder, because the CER components stay unchanged and AEMO adds electrification afterwards. On a hot or cold day, the remainder therefore includes both the response to the weather and the scaling to the demand targets.
- **`OPSO`:** with few exceptions, the reference year sets the date of the peak and not its size. Residential electrification differs between reference years, so later winter peaks do depend on the reference year.
- **`OPSO_PVLITE`:** this trace does not have rooftop PV subtracted, and its peak changes with the reference year. In Step Change, POE50, FY2025–26, its summer maximum differs by more than 1,300 MW between reference years in NSW, QLD, and VIC.

[Every reference year meets the same demand targets](../analyses/demand-trace-calendar.md#Every-reference-year-meets-the-same-demand-targets) gives the values for each region.

## Loads not included in the traces

The demand traces do not include the loads and resources below. AEMO models each of them separately.

| Load or resource | How AEMO models it | Source |
| --- | --- | --- |
| Hydrogen electrolysers | Flexible load that must use a set amount of energy over each period | [2025 ISP Methodology, p. 14](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=14) |
| Plants that convert hydrogen or make green commodities | Hydrogen demand plus an inflexible electricity load; existing industrial loads stay in the remainder | [2025 ISP Methodology, pp. 59–60](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=59) |
| Customer batteries in virtual power plants (VPPs) | Storage that the model charges and discharges, similar to large-scale batteries | [2025 ISP Methodology, p. 35](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=35) |
| EVs that discharge to the grid (V2G) | Storage that the model charges and discharges, similar to VPPs | [2025 ISP Methodology, p. 35](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=35) |
| Demand-side participation (DSP) | Customers' response to high prices or low reserves; the traces give the demand without this response | [2025 IASR, p. 117](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=117) |

`EV` and `EVVPP` do not include the charging of vehicle-to-home and vehicle-to-grid vehicles ([EV charging available for reduction](../../../editions/isp2026-der.md#EV-charging-available-for-reduction)).

### Hydrogen and green steel

> "AEMO models hydrogen loads (for export, domestic use, and green commodity manufacturing) as additional flexible demand that has to meet energy consumption targets over a specified time period." ([2025 ISP Methodology, p. 14](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=14))

Green commodities, such as green steel, are "both additional hydrogen demand and associated inflexible electricity demand" ([p. 60](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=60)).
The inputs workbook gives monthly or annual values for these loads, and no half-hourly trace exists:

| Load | Calculation | Time step |
| --- | --- | --- |
| Flexible electrolysers | Hydrogen (Mt) × electricity rate (kWh/kg) | Energy per month, dispatched by the model |
| Electrolyser baseload | 5.4% of electrolyser capacity, "assumed continuous load in addition to the hydrogen electricity demand" (`Other hydrogen assumptions!B33`) | Constant in a financial year |
| Green-steel arc furnaces | Workbook TWh ÷ hours in the financial year | Constant in a financial year |

[Electrolysers and arc furnaces](../../../editions/output-data-model.md#Electrolysers-and-arc-furnaces) describes the ParseISP schedules of these loads.

For a model that uses AEMO's `EVVPP` and calculates interconnector losses itself, the total load before PV is subtracted is:

```math
\mathrm{OPSO\_MODELLING\_PVLITE} + \text{electrolysers} + \text{arc furnaces}
```

The table gives the NEM electricity of the flexible electrolysers, by use of the hydrogen, and of the arc furnaces.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen = ParseISP.read_isp2026_hydrogen_inputs(inputs_workbook)
SCENARIOS = ["Slower Growth", "Step Change", "Accelerated Transition"]

function hydrogen_twh(scenario, use, fy)
    mt = sum(
        value for ((id, _, hydrogen_use, year), value) in hydrogen.hydrogen_mt if
        (id, hydrogen_use, year) == (scenario, use, fy)
    )
    return mt * hydrogen.kwh_per_kg[fy]
end
furnace_twh(scenario, fy) = sum(
    value for
    ((id, _, year), value) in hydrogen.green_steel_twh if (id, year) == (scenario, fy)
)

outside = DataFrame([
    (
        scenario = label,
        financial_year = "$(fy)–$(mod(fy + 1, 100))",
        domestic = round(hydrogen_twh(id, "Domestic", fy); digits = 2),
        green_commodities = round(hydrogen_twh(id, "Green Commodities", fy); digits = 2),
        arc_furnaces = round(furnace_twh(id, fy); digits = 2),
    ) for label in SCENARIOS for id in (ParseISP.isp2026_scenario_id(label),) for
    fy in (2035, 2049)
])
rename(
    outside,
    [
        "Scenario",
        "Financial year",
        "Domestic hydrogen (TWh)",
        "Green-commodities hydrogen (TWh)",
        "Arc furnaces (TWh)",
    ],
)
````

```@raw html
</details>
```

| Scenario | Financial year | Domestic hydrogen (TWh) | Green-commodities hydrogen (TWh) | Arc furnaces (TWh) |
|:--|:--|--:|--:|--:|
| Slower Growth | 2035–36 | 5.61 | 0.0 | 0.0 |
| Slower Growth | 2049–50 | 21.25 | 0.0 | 0.0 |
| Step Change | 2035–36 | 8.54 | 0.52 | 1.02 |
| Step Change | 2049–50 | 26.01 | 3.31 | 1.02 |
| Accelerated Transition | 2035–36 | 19.99 | 9.32 | 4.2 |
| Accelerated Transition | 2049–50 | 50.52 | 45.59 | 6.74 |


**Insights**

- Domestic hydrogen uses more electricity than green-commodities hydrogen or arc furnaces in every scenario and year shown.

## Losses and auxiliary load

### Network losses

> "To support converting delivered demand to operational demand, delivered demand is adjusted to account for these losses." ([Electricity Demand Forecasting Methodology, p. 47](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=47))

> "AEMO assumes the loss percentage for the latest financial year is a reasonable estimate for losses over the entire forecast period." ([2025 Forecast Accuracy Report, p. 26](https://www.aemo.com.au/-/media/files/electricity/nem/planning_and_forecasting/accuracy-report/2025-forecast-accuracy-report.pdf#page=26))

The traces of EV charging and electrification are higher than the annual energy in the workbooks.
The table compares the difference in FY2025–26 with the transmission and distribution loss factors that the same page of the report gives for 2024–25.
The workbook energy is:

- **Electrification:** the `Electrification` sheet.
- **`EV` and `EVVPP`:** `BEV_PHEV_Consumption (GWh)` multiplied by the charging shares in `BEV_PHEV_Charge_Type (%)`, both in the EV workbook.

The last column is the largest gap, in percentage points, between the sum of the loss factors and the difference for `EV` or electrification in any financial year to FY2054–55.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
LOSS_FACTORS = Dict(
    "NSW" => (3.5, 4.15),
    "QLD" => (2.38, 4.06),
    "VIC" => (2.63, 4.14),
    "SA" => (2.9, 6.06),
    "TAS" => (2.55, 3.42),
)

electrification_sheet = XLSX.readdata(
    joinpath(download_root, "2026-isp-inputs-and-assumptions-workbook.xlsm"),
    "Electrification",
    "B22:AF27",
)
SHEET_YEARS = [parse(Int, first(label, 4)) for label in electrification_sheet[1, 2:end]]
electrification_twh =
    Dict(row[1] => Float64.(row[2:end]) for row in eachrow(electrification_sheet[2:end, :]))

ev_workbook = ParseISP.read_isp2026_ev_workbook(download_root)
ev_consumption = ParseISP.ev_melt_vehicle_numbers_dataframe(
    ParseISP.ev_build_vehicle_numbers_dataframe(
        ev_workbook,
        ParseISP.source_spec(:isp2026_ev_consumption_gwh, 2026);
        scenario_id_by_name = ParseISP.ISP26_EV_SCENARIO_ID_BY_NAME,
        state_code_by_name = ParseISP.ISP26_EV_STATE_CODE_BY_NAME,
        value_type = Float64,
        value_transform = value -> Float64(value),
    ),
    :gwh,
)
ev_consumption.financial_year = ParseISP.ev_financial_year.(String.(ev_consumption.year))
ev_energy = innerjoin(
    ev_consumption[:, [:scenario, :state, :category, :financial_year, :gwh]],
    ParseISP._isp2026_ev_charging_shares(ev_workbook)[
        :,
        [:scenario, :state, :category, :financial_year, :charging_profile, :share],
    ];
    on = [:scenario, :state, :category, :financial_year],
)
is_dynamic(profile) = profile == "TOU Dynamic Charging"
is_static(profile) = !is_dynamic(profile) && !startswith(profile, "Vehicle to")
function ev_twh(region, in_component, fy)
    rows = filter(ev_energy) do row
        row.scenario == SCENARIO &&
            row.state == region &&
            row.financial_year == fy &&
            in_component(row.charging_profile)
    end
    return sum(rows.gwh .* rows.share) / 1e3
end

function above_workbook(region, numbers, workbook_twh)
    mw = sum(last(components[region][number]) for number in numbers)
    return [
        100 * (annual_twh(mw, fy) / twh - 1) for (fy, twh) in zip(SHEET_YEARS, workbook_twh)
    ]
end
losses = DataFrame(
    "Region" => String[],
    "Transmission (%)" => Float64[],
    "Distribution (%)" => Float64[],
    "Sum (%)" => Float64[],
    "Electrification (%)" => Float64[],
    "`EV` (%)" => Float64[],
    "`EVVPP` (%)" => Float64[],
    "Largest gap in any year" => Float64[],
)
for region in REGIONS
    transmission, distribution = LOSS_FACTORS[region]
    total = round(transmission + distribution; digits = 2)
    electrification = above_workbook(region, (7, 8), electrification_twh[region])
    ev = above_workbook(region, (4,), ev_twh.(region, is_static, SHEET_YEARS))
    evvpp = above_workbook(region, (3,), ev_twh.(region, is_dynamic, SHEET_YEARS))
    in_first_year = round.(first.((electrification, ev, evvpp)); digits = 2)
    gap = round(maximum(abs.([electrification; ev] .- total)); digits = 2)
    push!(losses, (region, transmission, distribution, total, in_first_year..., gap))
end
losses
````

```@raw html
</details>
```

| Region | Transmission (%) | Distribution (%) | Sum (%) | Electrification (%) | `EV` (%) | `EVVPP` (%) | Largest gap in any year |
|:--|--:|--:|--:|--:|--:|--:|--:|
| NSW | 3.5 | 4.15 | 7.65 | 7.65 | 7.65 | 0.45 | 0.14 |
| QLD | 2.38 | 4.06 | 6.44 | 6.44 | 6.44 | 0.55 | 0.15 |
| VIC | 2.63 | 4.14 | 6.77 | 6.77 | 6.77 | 0.47 | 0.14 |
| SA | 2.9 | 6.06 | 8.96 | 8.96 | 8.96 | 0.54 | 0.14 |
| TAS | 2.55 | 3.42 | 5.97 | 5.97 | 5.97 | -0.57 | 0.15 |


**Insights**

- In every region, `EV` and the electrification traces are higher than the workbooks by the sum of AEMO's two loss factors. These traces therefore include network losses, and the workbook energy does not.
- `EVVPP` is within 1% of the workbook energy, so it does not include network losses.
- Do not add network losses to `EV` or to the electrification traces. Before adding a load from the workbooks to these traces, such as extra EV charging, increase it by the sum of the loss factors in its region.

The hour and the monthly level of `EV` also differ from the EV workbook ([EV charging trace](known-issues-in-aemo-inputs.md#EV-charging-trace)).

### Storage losses

> "ESS stores energy for later use, but in so doing incurs electrical losses as indicated by a battery’s round-trip efficiency, as detailed in the IASR." ([Electricity Demand Forecasting Methodology, p. 75](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=75))

> "This lost energy is accounted for in business and residential delivered consumption forecasts" ([p. 75](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=75))

The table divides the discharge of `ESS` and `RES_VTOH` by their charge over all 31 financial years.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function round_trip(mw)
    charge, discharge = sum(max.(mw, 0)), -sum(min.(mw, 0))
    return round(100 * discharge / charge; digits = 1)
end
in_trace = DataFrame(
    "Region" => REGIONS,
    "`ESS` (%)" => [round_trip(last(components[region][5])) for region in REGIONS],
    "`RES_VTOH` (%)" => [round_trip(last(components[region][6])) for region in REGIONS],
)
in_trace
````

```@raw html
</details>
```

| Region | `ESS` (%) | `RES_VTOH` (%) |
|:--|--:|--:|
| NSW | 84.1 | 83.2 |
| QLD | 84.2 | 82.7 |
| VIC | 84.4 | 83.6 |
| SA | 84.7 | 83.5 |
| TAS | 86.8 | 83.5 |


**Insights**

- `ESS` charges more energy than it discharges in every region, so it already contains the losses of passive batteries.
- `RES_VTOH` does too, although AEMO says of vehicle-to-home that "the charging is excluded" ([p. 63](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=63)). [Known issues in AEMO inputs](known-issues-in-aemo-inputs.md#Vehicle-to-home-trace) compares the published trace with the method.

Every other storage loses energy when the model dispatches it, so no demand trace contains the loss.
[`Storage properties`](sources/inputs_and_assumptions/storage-properties.md) gives the efficiencies of batteries and pumped hydro.

### Auxiliary load

The traces do not include generator auxiliary load:

> "The demand profiles are on a “sent out” basis (rather than “as generated”), and auxiliary loads are subtracted off the gross generation before balancing loads at the node." ([2025 ISP Methodology, p. 40](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=40))

Auxiliary load depends on which generators run, so a model applies it to generation and not to demand.
[Operating cost from generated and sent-out energy](../tutorials/operating-cost.md) shows how to apply it.
[`Auxiliary`](sources/inputs_and_assumptions/auxiliary.md) gives the rates of existing units and new entrants.

!!! warning "Loads and losses that are easy to count twice"
    - **Passive batteries and vehicle-to-home:** do not apply a storage efficiency to `ESS` or `RES_VTOH`. The use of non-aggregated batteries is "'netted' off the operational demand forecasts" (`Embedded energy storages!B4`).
    - **Large-scale batteries:** the efficiencies in AEMO's PLEXOS model already include auxiliary load, and those in the workbook do not ([Battery auxiliary load](sources/inputs_and_assumptions/storage-properties.md#Battery-auxiliary-load)).
    - **Electrolysers:** AEMO's PLEXOS model adds the 5.4% baseload only, so do not add the 5% auxiliary load of `Alkaline Electrolyser` as well.
    - **Coordinated batteries:** `Coordinated CER storage` in the Core outlook equals the `Aggregated energy storages` sheet plus the `EV V2G` sheet, so do not add either sheet to it. AEMO uses `EV V2G` "in addition to the capacities listed in the 'Aggregated energy storages' tab" (`EV V2G!B4`).
