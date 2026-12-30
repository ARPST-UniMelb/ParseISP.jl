```@meta
EditURL = "../../../../literate/isp2026/reference/ev_charging_by_subregion.jl"
```

# 2026 ISP: EV charging by subregion

AEMO publishes half-hourly EV charging for each of the five NEM regions, but the 2026 ISP model has 15 subregions.
ParseISP therefore divides AEMO's two EV charging traces between the subregions of each region:

| AEMO trace | Charging in the trace | ParseISP output | How a model uses the output |
| --- | --- | --- | --- |
| `EV` | Static profiles: Unscheduled, Off-peak and Solar, TOU Grid Solar, and Public | `DEM_<subregion>_EV` rows in `DER_pred_sched.csv` | Reduces the subregion's demand by up to these MW. `Demand_load_poe<poe>_sched.csv` already contains the charging |
| `EVVPP` | Coordinated charging, on the TOU Dynamic profile | `EVVPP_load_poe<poe>_sched.csv` | Adds these MW to `Demand_load_poe<poe>_sched.csv`, which does not contain the charging |

The `EV` trace is the same in every reference year and POE. The `EVVPP` trace differs between them.

AEMO publishes no trace of the charging that vehicle-to-grid and vehicle-to-home cars use to drive ([EV charging available for reduction](../../../editions/isp2026-der.md#EV-charging-available-for-reduction)).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using ParseISP
using Plots
using StatsPlots

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")
REGIONS = ["NSW", "QLD", "VIC", "SA", "TAS"]
````

```@raw html
</details>
```

## Share of each subregion

The inputs workbook gives the EV energy of each subregion in every financial year ([`Battery & Plug-in EVs`](sources/inputs_and_assumptions/battery-plug-in-evs.md)).
ParseISP uses this energy for the split, as AEMO did in the 2024 ISP.
The 2024 workbook gave each subregion's percentage of the regional EV energy, and said how AEMO used these percentages:

> "This data represents the assumptions applied from consultant forecasts to the regional forecast outcomes, to convert and apply within the sub-regional Capacity Outlook model." (`Sub-regional demand allocation!B3`)

AEMO deleted this sheet from the 2026 workbook "as CER forecasts hereby provided at sub regional level" (`Change Log`), so the subregional energy replaces the percentages.

For subregion ``s`` in region ``r``, half-hour ``t``, and the financial year of ``t``:

```math
\mathrm{MW}_{s,t} = \mathrm{MW}_{r,t} \times \frac{\text{EV energy of } s}{\text{EV energy of all subregions of } r}
```

The table gives the shares in Step Change for FY2035–36.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
inputs_workbook = ParseISP.read_isp2026_inputs_workbook(
    joinpath(download_root, "2026-isp-inputs-and-assumptions-workbook.xlsm"),
)
ev_energy = ParseISP.normalize_isp2026_ev_subregional_energy(
    ParseISP.read_isp2026_ev_subregional_energy(inputs_workbook),
)
shares = ev_energy[
    (ev_energy.scenario .== "Step Change") .& (ev_energy.financial_year .== "2035-36") .& in.(
        ev_energy.region,
        Ref(REGIONS),
    ),
    :,
]
transform!(groupby(shares, :region), :value => (gwh -> 100 .* gwh ./ sum(gwh)) => :share)
sort!(shares, [:region, :subregion])
DataFrame(
    "Region" => shares.region,
    "Subregion" => shares.subregion,
    "EV energy (GWh)" => round.(shares.value; digits = 1),
    "Share of the region (%)" => round.(shares.share; digits = 1),
)
````

```@raw html
</details>
```

| Region | Subregion | EV energy (GWh) | Share of the region (%) |
|:--|:--|--:|--:|
| NSW | CNSW | 705.7 | 10.1 |
| NSW | NNSW | 798.1 | 11.4 |
| NSW | SNSW | 1134.9 | 16.2 |
| NSW | SNW | 4367.9 | 62.3 |
| QLD | CQ | 406.0 | 8.8 |
| QLD | GG | 61.8 | 1.3 |
| QLD | NQ | 595.9 | 13.0 |
| QLD | SQ | 3523.9 | 76.8 |
| SA | CSA | 871.8 | 88.7 |
| SA | NSA | 48.8 | 5.0 |
| SA | SESA | 61.8 | 6.3 |
| TAS | TAS | 227.4 | 100.0 |
| VIC | MEL | 3808.9 | 77.4 |
| VIC | SEV | 238.9 | 4.9 |
| VIC | WNV | 874.7 | 17.8 |


**Insights**

- The workbook gives one energy for all charging types together, so ParseISP uses the same share for `EV` and `EVVPP`.
- All subregions of a region charge in the same half-hours, and only the MW differ. AEMO publishes no half-hourly EV charging for a subregion.
- The share changes on 1 July, with the financial year.

## Subregions and AEMO's regional traces

The figure shows NSW from Monday 4 June to Sunday 10 June 2035, in Step Change, for POE50 and reference year 2017.
The areas are ParseISP's four NSW subregions, and the dashed line is AEMO's trace.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
schedule_dir = joinpath(dataset_root, "ODP", "ref2017", "schedule-2035")
bus = ParseISP.read_table(dataset_root, "Bus")
demand = ParseISP.read_table(dataset_root, "Demand")
der = ParseISP.read_table(dataset_root, "DER")
evvpp = ParseISP.read_table(dataset_root, "EVVPP")

region_by_area =
    Dict(ParseISP.AREA_ID_BY_NAME[Symbol(region)] => region for region in REGIONS)
subregions = DataFrame(
    id_bus = bus.id_bus,
    subregion = bus.name,
    region = [region_by_area[area] for area in bus.id_area],
)
ev_rows = innerjoin(
    der[der.tech .== "EV", [:id_der, :id_dem]],
    demand[:, [:id_dem, :id_bus]];
    on = :id_dem,
)
charging = Dict(
    "EV" => innerjoin(
        ParseISP.read_table(schedule_dir, "DER_pred_sched"),
        innerjoin(ev_rows, subregions; on = :id_bus);
        on = :id_der,
    ),
    "EVVPP" => innerjoin(
        ParseISP.read_table(schedule_dir, "EVVPP_load_poe50_sched"),
        innerjoin(evvpp[:, [:id_evvpp, :id_bus]], subregions; on = :id_bus);
        on = :id_evvpp,
    ),
)

TRACE_SOURCE = ParseISP.source_spec(:regional_demand_component_trace, 2026)
HALF_HOURS = [lpad(string(index), 2, '0') for index = 1:48]
function aemo_trace(trace, region, scenario)
    path = ParseISP.source_path(
        download_root,
        TRACE_SOURCE;
        region,
        reference_year = 2017,
        scenario_code = replace(uppercase(scenario), " " => "_"),
        poe = 50,
        component = trace,
    )
    days = ParseISP.read_csv_source(path, TRACE_SOURCE; validate_columns = true)
    days = days[days.Year .== 2035, :]
    midnight = DateTime.(days.Year, days.Month, days.Day)
    return DataFrame(
        date = vec(midnight .+ Minute.(30 .* (0:47)')),
        aemo = vec(Matrix{Float64}(days[:, HALF_HOURS])),
    )
end

STEP_CHANGE = ParseISP.isp2026_scenario_id("Step Change")
week = DateTime(2035, 6, 4):Minute(30):DateTime(2035, 6, 10, 23, 30)
panels = map([
    "EV" => "Static charging (EV)",
    "EVVPP" => "Coordinated charging (EVVPP)",
]) do (trace, title)
    rows = charging[trace]
    rows = rows[
        (rows.region .== "NSW") .& (rows.scenario .== STEP_CHANGE) .& in.(
            rows.date,
            Ref(week),
        ),
        :,
    ]
    by_subregion = sort!(unstack(rows, :date, :subregion, :value), :date)
    aemo =
        sort!(filter(:date => in(week), aemo_trace(trace, "NSW", "Step Change")), :date)
    names_nsw = ["SNW", "SNSW", "NNSW", "CNSW"]
    panel = areaplot(
        1:length(week),
        Matrix(by_subregion[:, names_nsw]);
        color = permutedims(["#257de0", "#f2a600", "#00b894", "#ee7fac"]),
        fillalpha = 0.75,
        linewidth = 0,
        label = permutedims("ParseISP " .* names_nsw),
        title,
        titlefontsize = 10,
        ylabel = "MW",
        xticks = (1:48:length(week), Dates.format.(week[1:48:end], "e d u")),
        legend = :outerbottom,
        legend_column = 5,
    )
    plot!(
        panel,
        1:length(week),
        aemo.aemo;
        color = :black,
        linestyle = :dash,
        linewidth = 1.5,
        label = "AEMO, NSW",
    )
end
plot(panels...; layout = (2, 1), size = (1100, 760), margin = 5Plots.mm)
````

```@raw html
</details>
```

![](ev-charging-by-subregion-fig-1.png)

The table compares the sum of the subregions with AEMO's trace in every half-hour of 2035.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
comparison = DataFrame(
    "Scenario" => String[],
    "Region" => String[],
    "Largest `EV` (MW)" => Float64[],
    "Largest difference from `EV` (MW)" => Float64[],
    "Largest `EVVPP` (MW)" => Float64[],
    "Largest difference from `EVVPP` (MW)" => Float64[],
)
for scenario in ["Slower Growth", "Step Change", "Accelerated Transition"],
    region in REGIONS

    scenario_id = ParseISP.isp2026_scenario_id(scenario)
    result = Dict{String,NamedTuple}()
    for trace in ["EV", "EVVPP"]
        rows = charging[trace]
        rows = rows[(rows.scenario .== scenario_id) .& (rows.region .== region), :]
        total = combine(groupby(rows, :date), :value => sum => :parseisp)
        both = innerjoin(total, aemo_trace(trace, region, scenario); on = :date)
        difference = maximum(abs.(both.parseisp .- both.aemo))
        rounding = trace == "EV" ? 0.0005 * length(unique(rows.subregion)) : 0.0
        result[trace] = (; largest = maximum(both.aemo), difference)
    end
    push!(
        comparison,
        (
            scenario,
            region,
            round(result["EV"].largest; digits = 1),
            round(result["EV"].difference; digits = 4),
            round(result["EVVPP"].largest; digits = 1),
            round(result["EVVPP"].difference; digits = 4),
        ),
    )
end
comparison
````

```@raw html
</details>
```

| Scenario | Region | Largest `EV` (MW) | Largest difference from `EV` (MW) | Largest `EVVPP` (MW) | Largest difference from `EVVPP` (MW) |
|:--|:--|--:|--:|--:|--:|
| Slower Growth | NSW | 808.1 | 0.0017 | 0.0 | 0.0 |
| Slower Growth | QLD | 586.7 | 0.0018 | 0.0 | 0.0 |
| Slower Growth | VIC | 696.1 | 0.0013 | 0.0 | 0.0 |
| Slower Growth | SA | 162.5 | 0.0013 | 0.0 | 0.0 |
| Slower Growth | TAS | 23.7 | 0.0005 | 0.0 | 0.0 |
| Step Change | NSW | 966.2 | 0.0017 | 1691.7 | 0.0 |
| Step Change | QLD | 663.2 | 0.0018 | 1129.7 | 0.0 |
| Step Change | VIC | 789.3 | 0.0014 | 1150.5 | 0.0 |
| Step Change | SA | 159.9 | 0.0013 | 347.1 | 0.0 |
| Step Change | TAS | 31.3 | 0.0005 | 89.0 | 0.0 |
| Accelerated Transition | NSW | 1374.2 | 0.0018 | 2067.5 | 0.0 |
| Accelerated Transition | QLD | 916.0 | 0.0017 | 1472.0 | 0.0 |
| Accelerated Transition | VIC | 1100.5 | 0.0015 | 1515.2 | 0.0 |
| Accelerated Transition | SA | 228.5 | 0.0013 | 482.0 | 0.0 |
| Accelerated Transition | TAS | 55.6 | 0.0005 | 129.8 | 0.0 |


**Insights**

- **`EV`:** the subregions add up to AEMO's trace in every region and scenario. The small differences come from the three decimals in `DER_pred_sched.csv`.
- **`EVVPP`:** the subregions add up to AEMO's trace in every region and scenario. ParseISP does not round this schedule.
- Slower Growth has no coordinated charging.

## Where to go next

- [2026 ISP: Demand reductions in `DER`](../../../editions/isp2026-der.md#EV-charging-available-for-reduction) explains how a model uses the `DEM_<subregion>_EV` rows and what they cost.
- [Coordinated EV charging (`EVVPP`) outputs](../../../editions/isp2026-demand-schedules.md#Coordinated-EV-charging-(EVVPP)-outputs) describes the energy and power limits for a model that optimises this charging.
- [EV charging trace](known-issues-in-aemo-inputs.md#EV-charging-trace) compares the `EV` trace with the charging profiles in the EV workbook.
