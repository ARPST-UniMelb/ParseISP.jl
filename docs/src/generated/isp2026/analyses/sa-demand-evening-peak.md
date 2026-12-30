```@meta
EditURL = "../../../../literate/isp2026/analysis/sa_demand_evening_peak.jl"
```

# 2026 ISP: South Australian demand and the evening peak

Before rooftop PV is subtracted, South Australia's winter evening peak weakens in later years of AEMO's [demand traces](https://www.aemo.com.au/2026-06-ISP-Demand-Traces/ISP-Demand-Traces-SA-Step-Change-POE50).
Customer batteries and EVs charge around midday, and batteries and vehicle-to-home EVs discharge in the evening; the profiles below measure how much of the change comes from those battery and EV flows.

ParseISP writes the subregional version of this demand, `OPSO_MODELLING_PVLITE`, to `Demand_load_modelling_poe<poe>_sched.csv`, so the sum of this schedule over South Australia has the same shape.
AEMO publishes the battery and EV traces (`ESS`, `RES_VTOH`, and `EVVPP`) for the five regions only, so the comparison is for the whole of SA and cannot be repeated for a subregion, such as SESA.

The files are `SA_RefYear_2025_STEP_CHANGE_POE50_<COMPONENT>.csv`, for Step Change, POE50, and reference year 2025.
They start on 1 July 2025 and end on 30 June 2056.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using Plots
using Statistics
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")

COMPONENT_SOURCE = ParseISP.source_spec(:regional_demand_component_trace, 2026)
HALF_HOURS = [lpad(string(index), 2, '0') for index = 1:48]
HOURS = collect(0.0:0.5:23.5)
YEARS = [2025, 2035, 2049]
SEASONS = [("Summer (DJF)", (12, 1, 2)), ("Winter (JJA)", (6, 7, 8))]

function read_component(component)
    path = ParseISP.source_path(
        download_root,
        COMPONENT_SOURCE;
        region = "SA",
        reference_year = 2025,
        scenario_code = "STEP_CHANGE",
        poe = 50,
        component,
    )
    table = ParseISP.read_csv_source(path, COMPONENT_SOURCE; validate_columns = true)
    return Date.(table.Year, table.Month, table.Day), Matrix{Float64}(table[:, HALF_HOURS])
end

dates, modelling_demand = read_component("OPSO_MODELLING_PVLITE")
values = Dict("OPSO_MODELLING_PVLITE" => modelling_demand)
for component in ("PV_TOT", "EVVPP", "ESS", "RES_VTOH")
    component_dates, matrix = read_component(component)
    values[component] = matrix
end
````

```@raw html
</details>
```

## What the modelling demand contains

[AEMO's demand forecasting methodology, p. 64](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64) defines `OPSO_MODELLING = OPSO - ICL + EVVPP`.
AEMO's [2026 ISP page](https://www.aemo.com.au/energy-systems/major-publications/integrated-system-plan-isp/2026-integrated-system-plan-isp) defines `OPSO_MODELLING_PVLITE = OPSO_MODELLING + PV_TOT`, and the regional traces match it.

`OPSO` is sent-out operational demand, and it already contains passive customer batteries (`ESS`, charging minus discharging) and the battery flow of vehicle-to-home EVs (`RES_VTOH`).
On average, both traces are positive around midday and negative in the evening, so they move demand from the evening to the solar hours.
`EVVPP` is coordinated EV charging, so it is never negative; it adds demand mainly around midday and is close to zero in the evening.
`OPSO_MODELLING_PVLITE` also includes the demand that rooftop and other small PV supplies, so it is higher than `OPSO_MODELLING` in daylight hours.
The table gives the lowest and highest half-hour of the three battery and EV traces, in MW.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
signs = DataFrame(
    component = ["EVVPP", "ESS", "RES_VTOH"],
    minimum_mw = [minimum(values[c]) for c in ("EVVPP", "ESS", "RES_VTOH")],
    maximum_mw = [maximum(values[c]) for c in ("EVVPP", "ESS", "RES_VTOH")],
)
signs
````

```@raw html
</details>
```

| component | minimum_mw | maximum_mw |
|:--|--:|--:|
| EVVPP | 0.0 | 2196.61 |
| ESS | -391.634 | 529.639 |
| RES_VTOH | -118.901 | 321.073 |


## Mean daily profiles

The dashed line is `OPSO_MODELLING_PVLITE` minus `ESS`, `RES_VTOH`, and `EVVPP`.
It only subtracts three of AEMO's traces, so it is not a forecast of demand without batteries and EVs, and it still includes all other EV charging (`EV`).
The traces start on 1 July 2025, so the 2025 panels show December only for summer, and July and August for winter.
The other summer panels show January, February, and December of the same calendar year.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
profile(component, selected) = vec(mean(values[component][selected, :]; dims = 1))

panels = []
for (season, months) in SEASONS, year in YEARS
    selected = findall(date -> Dates.year(date) == year && month(date) in months, dates)
    raw = profile("OPSO_MODELLING_PVLITE", selected)
    shifted =
        raw .- profile("ESS", selected) .- profile("RES_VTOH", selected) .-
        profile("EVVPP", selected)
    panel = plot(
        HOURS,
        raw;
        label = "OPSO_MODELLING_PVLITE",
        color = :darkorange,
        linewidth = 2,
        title = "$(year), $(season)",
        xlabel = "Hour starting",
        ylabel = "Mean MW",
        xticks = 0:3:21,
        legend = isempty(panels) ? :topleft : false,
        legendfontsize = 7,
        titlefontsize = 10,
    )
    plot!(
        panel,
        HOURS,
        shifted;
        label = "minus ESS, RES_VTOH, EVVPP",
        color = :black,
        linestyle = :dash,
        linewidth = 1.5,
    )
    push!(panels, panel)
end
plot(panels...; layout = (2, 3), size = (1350, 760), margin = 4Plots.mm)
````

```@raw html
</details>
```

![](sa-demand-evening-peak-fig-1.png)

## Winter noon and evening

The table gives winter means at 12:00 and 18:00, for July and August only in 2025.
In `OPSO_MODELLING_PVLITE`, demand at 18:00 is lower than at noon, by 566 MW in 2035 and 1,559 MW in 2049.
In 2049, the three components add about 1,350 MW at noon and take away about 220 MW at 18:00, so most of the difference comes from charging at midday.
Without them, noon and 18:00 differ by less than 50 MW in both years, and the dashed line in the figure has an evening peak again, slightly lower than its highest value before noon.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
winter = DataFrame(
    year = Int[],
    component = String[],
    noon_mw = Float64[],
    evening_mw = Float64[],
)
for year in YEARS
    selected = findall(date -> Dates.year(date) == year && month(date) in (6, 7, 8), dates)
    for component in ("OPSO_MODELLING_PVLITE", "PV_TOT", "ESS", "RES_VTOH", "EVVPP")
        series = profile(component, selected)
        push!(winter, (year, component, series[25], series[37]))
    end
end
winter
````

```@raw html
</details>
```

| year | component | noon_mw | evening_mw |
|--:|:--|--:|--:|
| 2025 | OPSO_MODELLING_PVLITE | 2200.86 | 2019.77 |
| 2025 | PV_TOT | 1317.8 | 1.3072 |
| 2025 | ESS | 76.4836 | -38.0157 |
| 2025 | RES_VTOH | 0.0 | 0.0 |
| 2025 | EVVPP | 0.0272434 | 0.0 |
| 2035 | OPSO_MODELLING_PVLITE | 3400.19 | 2834.69 |
| 2035 | PV_TOT | 1843.56 | 1.35456 |
| 2035 | ESS | 286.02 | -153.19 |
| 2035 | RES_VTOH | 20.4808 | -4.98651 |
| 2035 | EVVPP | 52.0816 | 0.0 |
| 2049 | OPSO_MODELLING_PVLITE | 5006.01 | 3446.57 |
| 2049 | PV_TOT | 3025.71 | 2.25971 |
| 2049 | ESS | 300.274 | -171.286 |
| 2049 | RES_VTOH | 214.157 | -52.1412 |
| 2049 | EVVPP | 835.177 | 0.182616 |


The weak evening peak is in AEMO's traces, and ParseISP does not create it.
This demand is before rooftop PV.
After `PV_TOT` is subtracted, demand at 18:00 is above noon in all three years, by 1,464 MW in 2049.
`OPSO_MODELLING_PVLITE` already contains the passive customer batteries and the battery flow of vehicle-to-home EVs, so a model that adds them as storage counts them twice.
`OPSO_MODELLING_PVLITE` does not contain the charging and discharging of the coordinated batteries and vehicle-to-grid EVs in the `VPP_CER_<subregion>` rows of `ESS.csv`, which AEMO's models optimise as storage.
[AEMO demand components](../reference/demand-components.md) lists every component, and [ParseISP demand schedules](../../../editions/isp2026-demand-schedules.md#Which-output-contains-each-component) shows which output contains it.
