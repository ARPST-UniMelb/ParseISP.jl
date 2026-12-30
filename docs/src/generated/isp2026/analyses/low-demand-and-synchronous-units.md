```@meta
EditURL = "../../../../literate/isp2026/analysis/low_demand_and_synchronous_units.jl"
```

# 2026 ISP: Minimum demand and synchronous units

Rooftop PV keeps growing, so on sunny, mild days the demand left for large generators falls, and in some regions it falls below zero.
At the same time, AEMO's planning assumptions keep a minimum number of coal or gas units online in each mainland region for power system security.

The demand comes from AEMO's regional traces for Step Change, POE50, and weather reference year 2017.
AEMO publishes one archive for each region, named `ISP-Demand-Traces-<region>-Step-Change-POE50` (for example [SA](https://www.aemo.com.au/2026-06-ISP-Demand-Traces/ISP-Demand-Traces-SA-Step-Change-POE50)).
The required unit counts come from the `Power System Security` worksheet of the 2026 ISP inputs and assumptions workbook.
`PV_TOT` is the output of rooftop PV and other small PV.
`OPSO` is operational demand after this PV is subtracted, and `OPSO_PVLITE = OPSO + PV_TOT` is demand before PV is subtracted.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using ParseISP
using Plots

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")

TRACES = joinpath(download_root, "Traces")
WORKBOOK = joinpath(download_root, "2026-isp-inputs-and-assumptions-workbook.xlsm")
REGIONS = ["QLD", "NSW", "VIC", "SA", "TAS"]
REGION_COLOURS = Dict(
    "QLD" => "#eb6834",
    "NSW" => "#2a78d6",
    "VIC" => "#1baf7a",
    "SA" => "#eda100",
    "TAS" => "#e87ba4",
)
FINANCIAL_YEARS = 2026:2050
HALF_HOURS = [lpad(string(index), 2, '0') for index = 1:48]

fy_label(fy) = "$(fy - 1)–$(lpad(string(fy % 100), 2, '0'))"

function read_component(region, component)
    path = joinpath(TRACES, "$(region)_RefYear_2017_STEP_CHANGE_POE50_$(component).csv")
    ParseISP._source_trace_present(path) || error(
        "Missing $(basename(path)); prepare the regional Step Change POE50 demand archives.",
    )
    table = sort(ParseISP._read_source_trace(path), [:Year, :Month, :Day])
    return Date.(table.Year, table.Month, table.Day), Matrix{Float64}(table[:, HALF_HOURS])
end

dates = Dict{String,Vector{Date}}()
opso = Dict{String,Matrix{Float64}}()
for region in REGIONS
    dates[region], opso[region] = read_component(region, "OPSO")
end
````

```@raw html
</details>
```

## Minimum demand falls below zero

The figure shows the lowest half-hour of `OPSO` in each financial year, and the number of hours in which `OPSO` is below zero.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
financial_year(date) = year(date) + (month(date) >= 7)

minimum_demand = DataFrame(
    region = String[],
    fy = Int[],
    minimum_mw = Float64[],
    negative_hours = Float64[],
)
for region in REGIONS
    years = financial_year.(dates[region])
    for fy in FINANCIAL_YEARS
        rows = opso[region][years .== fy, :]
        push!(minimum_demand, (region, fy, minimum(rows), count(<(0), rows) / 2))
    end
end

minimum_plot = plot(
    ylabel = "GW",
    title = "Lowest operational demand in the year",
    legend = :bottomleft,
)
negative_plot = plot(
    ylabel = "Hours",
    title = "Hours with operational demand below zero",
    legend = false,
)
for region in REGIONS
    rows = minimum_demand[minimum_demand.region .== region, :]
    plot!(
        minimum_plot,
        rows.fy,
        rows.minimum_mw ./ 1000;
        label = region,
        color = REGION_COLOURS[region],
        linewidth = 2,
    )
    plot!(
        negative_plot,
        rows.fy,
        rows.negative_hours;
        color = REGION_COLOURS[region],
        linewidth = 2,
    )
end
hline!(minimum_plot, [0]; color = :black, linestyle = :dash, label = false)
tick_years = 2026:4:2050
for panel in (minimum_plot, negative_plot)
    plot!(panel; xticks = (tick_years, fy_label.(tick_years)), xlabel = "Financial year")
end
plot(
    minimum_plot,
    negative_plot;
    layout = (1, 2),
    size = (1100, 430),
    left_margin = 5Plots.mm,
    bottom_margin = 6Plots.mm,
)
````

```@raw html
</details>
```

![](low-demand-and-synchronous-units-fig-1.png)

Operational demand below zero means rooftop PV and other small PV produce more than the region consumes.
The surplus must then be exported to another region, stored, or curtailed.
South Australia's hours below zero fall from 488 in FY2028–29 to 100 in FY2029–30, because average demand before PV at noon rises by 394 MW, and PV by only 83 MW.
They are between 251 and 282 from FY2030–31 to FY2033–34, and rise in every year after that.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
first_negative = combine(
    groupby(minimum_demand, :region),
    [:fy, :minimum_mw] =>
        (
            (fy, mw) -> any(<(0), mw) ? fy_label(fy[findfirst(<(0), mw)]) : "–"
        ) => "First year below zero",
    [:fy, :minimum_mw] =>
        ((fy, mw) -> round(Int, mw[fy .== 2030][1])) => "Lowest in FY2029–30 (MW)",
    [:fy, :minimum_mw] =>
        ((fy, mw) -> round(Int, mw[fy .== 2040][1])) => "Lowest in FY2039–40 (MW)",
    [:fy, :minimum_mw] =>
        ((fy, mw) -> round(Int, mw[fy .== 2050][1])) => "Lowest in FY2049–50 (MW)",
)
rename(first_negative, :region => "Region")
````

```@raw html
</details>
```

| Region | First year below zero | Lowest in FY2029–30 (MW) | Lowest in FY2039–40 (MW) | Lowest in FY2049–50 (MW) |
|:--|:--|--:|--:|--:|
| QLD | 2041–42 | 1324 | 562 | -3211 |
| NSW | 2038–39 | 1140 | -705 | -6257 |
| VIC | 2029–30 | -197 | -2019 | -7016 |
| SA | 2025–26 | -217 | -786 | -1909 |
| TAS | – | 780 | 610 | 260 |


`OPSO` does not include coordinated EV charging (`EVVPP`), which AEMO describes as "targeting low demand periods, helping to lift minimum demand" ([Electricity Demand Forecasting Methodology, p. 64](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64)).
AEMO's demand for market modelling, `OPSO_MODELLING`, adds this charging and leaves out interconnector losses.
The charging is small up to FY2029–30, so the two traces have almost the same minimum in these years.
By FY2049–50, the difference is large: QLD and NSW never fall below zero in `OPSO_MODELLING`, and VIC and SA have about half as many hours below zero as in `OPSO`.

## Units AEMO keeps online

The [`Power System Security`](../reference/sources/inputs_and_assumptions/power-system-security.md) worksheet gives the number of synchronous units that AEMO's market modelling keeps online in each region and financial year.
AEMO uses these numbers as "a proxy for the required contribution of these units towards meeting system security requirements in the initial years of the 2026 ISP modelling" ([2025 IASR, p. 200](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=200)).
One table covers Step Change and Slower Growth, and a second covers Accelerated Transition.
The QLD, NSW, and VIC columns count coal units and the SA column counts gas units.
The worksheet has these notes:

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
workbook = ParseISP.read_isp2026_inputs_workbook(WORKBOOK; tables = :all)
commitment_tables = (
    "Step Change and Slower Growth" =>
        :power_system_security_synchronous_unit_commitment_all_scenarios_except_accelerated_transition,
    "Accelerated Transition" =>
        :power_system_security_synchronous_unit_commitment_accelerated_transition,
)
commitment = DataFrame(
    scenarios = String[],
    region = String[],
    fy = Int[],
    units = Union{Missing,Int}[],
)
for (scenarios, id) in commitment_tables
    cells = workbook[id].cells
    header = replace.(string.(cells[1, :]), r"\d+$" => "")
    for row in eachrow(cells[2:end, :])
        fy = parse(Int, first(string(row[1]), 4)) + 1
        for (region, value) in zip(header[2:end], row[2:end])
            push!(commitment, (scenarios, region, fy, value == "-" ? missing : Int(value)))
        end
    end
end
notes = split(join(workbook[last(first(commitment_tables))].notes, "\n"), "\n")
foreach(println, filter(line -> occursin(r"^\d", line), notes))
````

```@raw html
</details>
```

````
1 . Numbers shown are high-level planning assumptions only, not operational advice. Comprehensive studies with detailed models will be required closer to these time periods as the power system evolves. However most up to date limits advice has been taken into account
2. Tasmania does not have any unit commitment constraints applied
3. When assessing system strength and inertia shortfalls, the requirement to always keep minimum units online is relaxed in market modelling in order to determine timing and size of potential shortfalls.
4. Future AEMO reports such as the System Strength and Inertia reports may test interim numbers of machines as part of their detailed studies and assessments.

````

The worksheet gives numbers of units, not a minimum output in MW.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
panels = []
for region in ["QLD", "NSW", "VIC", "SA"]
    panel = plot(
        title = region == "SA" ? "SA (gas units)" : "$(region) (coal units)",
        ylabel = "Units online",
        legend = false,
        yticks = 0:(region=="QLD" ? 2 : 1):11,
        xticks = (2026:2:2037, fy_label.(2026:2:2037)),
        xrotation = 30,
    )
    for ((scenarios, _), style) in zip(commitment_tables, (:solid, :dash))
        rows = sort(
            commitment[
                (commitment.scenarios .== scenarios) .& (commitment.region .== region),
                :,
            ],
            :fy,
        )
        plot!(
            panel,
            rows.fy,
            rows.units;
            seriestype = :steppost,
            label = scenarios,
            color = REGION_COLOURS[region],
            linestyle = style,
            linewidth = 2,
        )
    end
    push!(panels, panel)
end
plot(
    panels...;
    layout = (1, 4),
    size = (1100, 400),
    left_margin = 5Plots.mm,
    bottom_margin = 8Plots.mm,
    plot_title = "Solid: Step Change and Slower Growth.  Dashed: Accelerated Transition.",
    plot_titlefontsize = 11,
)
````

```@raw html
</details>
```

![](low-demand-and-synchronous-units-fig-2.png)

AEMO lowers the required number of coal units "as TNSPs progressively procure alternative solutions" for system strength, and requires two gas units in South Australia "until Project EnergyConnect Stage 2 is fully commissioned" ([2025 IASR, p. 200](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=200)).
Every mainland unit count is zero from FY2033–34 in Step Change and Slower Growth, and from FY2030–31 in Accelerated Transition.
South Australia has the same unit counts in both tables.

## Negative demand while units have to stay online

The colour of each cell shows the lowest operational demand of a region in a financial year, and the number is how many units AEMO keeps online in Step Change.
In a red cell with a number above zero, demand falls below zero in at least one half-hour while AEMO still keeps units online.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
overlap_years = 2026:2037
step_change = commitment[commitment.scenarios .== "Step Change and Slower Growth", :]
cell_mw = [
    only(
        minimum_demand.minimum_mw[(minimum_demand.region .== region) .& (minimum_demand.fy .== fy)],
    ) / 1000 for region in REGIONS, fy in overlap_years
]
limit = maximum(abs, cell_mw)
overlap_plot = heatmap(
    fy_label.(overlap_years),
    REGIONS,
    cell_mw;
    color = cgrad(["#c0392b", "#f4f4f2", "#2a78d6"]),
    clims = (-limit, limit),
    colorbar_title = "Lowest operational demand (GW)",
    xrotation = 30,
    yflip = true,
    size = (1100, 360),
    left_margin = 5Plots.mm,
    bottom_margin = 8Plots.mm,
    title = "Lowest operational demand and units kept online, Step Change",
)
for (row, region) in enumerate(REGIONS), (column, fy) in enumerate(overlap_years)
    units =
        only(step_change.units[(step_change.region .== region) .& (step_change.fy .== fy)])
    annotate!(
        overlap_plot,
        column - 0.5,
        row - 0.5,
        text(ismissing(units) ? "–" : string(units), 9, :black),
    )
end
overlap_plot
````

```@raw html
</details>
```

![](low-demand-and-synchronous-units-fig-3.png)

In South Australia, demand is below zero in some hours from FY2025–26, when two gas units have to stay online.
In Victoria, this starts in FY2029–30, when two coal units have to stay online.
These units produce at least their minimum stable output, which adds to the surplus that the region has to export, store, or curtail.

## The lowest day with units still online

The day below has the lowest half-hour of `OPSO` across all regions and years in which Step Change requires at least one unit online.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
candidates = innerjoin(
    minimum_demand,
    step_change[coalesce.(step_change.units, 0) .> 0, [:region, :fy, :units]];
    on = [:region, :fy],
)
event = candidates[argmin(candidates.minimum_mw), :]
region_dates = dates[event.region]
in_year = findall(==(event.fy), financial_year.(region_dates))
event_day =
    region_dates[in_year[argmin(vec(minimum(opso[event.region][in_year, :]; dims = 2)))]]
DataFrame(
    "Region" => event.region,
    "Day" => Dates.format(event_day, "d u yyyy"),
    "Financial year" => fy_label(event.fy),
    "Lowest OPSO (MW)" => round(Int, event.minimum_mw),
    "Units required" => event.units,
)
````

```@raw html
</details>
```

| Region | Day | Financial year | Lowest OPSO (MW) | Units required |
|:--|:--|:--|--:|--:|
| VIC | 3 Jan 2033 | 2032–33 | -572 | 1 |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
_, pv = read_component(event.region, "PV_TOT")
_, pvlite = read_component(event.region, "OPSO_PVLITE")
shown = findall(day -> abs(day - event_day) <= Day(1), region_dates)
times = [
    DateTime(day) + Minute(30 * (index - 1)) for day in region_dates[shown] for index = 1:48
]
series(matrix) = vec(permutedims(matrix[shown, :])) ./ 1000
day_plot = plot(
    times,
    series(pvlite);
    fillrange = series(opso[event.region]),
    fillcolor = "#eda100",
    fillalpha = 0.6,
    linewidth = 0,
    label = "Rooftop and other small PV",
    ylabel = "GW",
    title = "$(event.region) demand around $(Dates.format(event_day, "d u yyyy"))",
    legend = :outerright,
    size = (1100, 430),
    left_margin = 5Plots.mm,
    bottom_margin = 4Plots.mm,
)
plot!(
    day_plot,
    times,
    series(pvlite);
    label = "Demand before PV",
    color = :grey40,
    linewidth = 2,
)
plot!(
    day_plot,
    times,
    series(opso[event.region]);
    label = "Operational demand",
    color = :black,
    linewidth = 2,
)
hline!(day_plot, [0]; color = :black, linestyle = :dash, label = false)
day_plot
````

```@raw html
</details>
```

![](low-demand-and-synchronous-units-fig-4.png)

On 3 January, demand before PV is highest around midday, and PV turns this peak into the lowest demand of the day.
ParseISP's demand schedules contain demand before PV, and the PV is in the `RTPV_*` generators.
In a model that uses these tables, Victoria's demand therefore stays positive, and the surplus appears as PV that the model has to export, store, or curtail.
[ParseISP demand schedules](../../../editions/isp2026-demand-schedules.md) relates each schedule to AEMO's trace components.
