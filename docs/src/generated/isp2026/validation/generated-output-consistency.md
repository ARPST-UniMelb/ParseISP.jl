```@meta
EditURL = "../../../../literate/isp2026/validation/generated_output_consistency.jl"
```

# 2026 ISP: Generated-output consistency

The optimal development path dataset stores assets in static tables and their time-varying values in annual schedules. The table and identifier comparisons use the 2030 schedules for reference year 2017.
For the POEs in the dataset, every table that a build writes is present, every schedule key has a row in its static table, and the utility-scale solar and wind capacity equals the Core outlook, apart from one solar station that ParseISP assigns to another subregion.
In planning year 2035, the demand schedules add up to AEMO's regional traces, except for rooftop PV, where AEMO's area traces and its regional trace differ by up to 2.3 MW.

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
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")

reference = "ref2017"
period = "schedule-2030"
schedule_dir = joinpath(dataset_root, "ODP", reference, period)
static_table(name) = ParseISP.read_table(dataset_root, name)
schedule_table(name) = ParseISP.read_table(schedule_dir, name)
````

```@raw html
</details>
```

## Tables in the build

A schedule that varies with POE has a separate table for each applicable POE.
The comparison counts each table name once across CSV and Arrow files and checks the names against what the build is expected to write.
It takes the POEs from the names of the files, so it does not show when every table of one POE is missing.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
table_names(folder) = unique!([
    splitext(file)[1] for
    file in readdir(folder) if lowercase(splitext(file)[2]) in (".csv", ".arrow")
])

static_names = table_names(dataset_root)
schedule_names = table_names(schedule_dir)
poe_matches = filter(!isnothing, match.(r"_poe(\d+)_sched$", schedule_names))
poes = sort!(unique!([parse(Int, found[1]) for found in poe_matches]))

schedule_fields = ParseISP._isp_request_tables(
    ISP26(),
    collect(fieldnames(ParseISP.ParseISPtimeVarying)),
    poes,
)
poe_fields = intersect(schedule_fields, ParseISP._POE_OUTPUT_FIELDS)
static_written = [
    ParseISP._output_filename(field, nothing) for
    field in ParseISP._isp_static_fields(ISP26())
]
schedules_written = vcat(
    [
        ParseISP._output_filename(field, nothing) for
        field in setdiff(schedule_fields, poe_fields)
    ],
    [
        ParseISP._output_filename(field, poe) for poe in poes for
        field in ParseISP._isp_poe_tables(ISP26(), poe, poe_fields)
    ],
)

differences =
    [symdiff(static_written, static_names), symdiff(schedules_written, schedule_names)]
DataFrame(
    "Tables" => ["Static tables", "Schedules of 2030"],
    "Written by a build" => [length(static_written), length(schedules_written)],
    "In the dataset" => [length(static_names), length(schedule_names)],
    "In only one of the two" =>
        [isempty(names) ? "None" : join(names, ", ") for names in differences],
)
````

```@raw html
</details>
```

| Tables | Written by a build | In the dataset | In only one of the two |
|:--|--:|--:|:--|
| Static tables | 13 | 13 | None |
| Schedules of 2030 | 32 | 32 | None |


## Schedule identifiers

A schedule key identifies its asset in the corresponding static table. Data centre schedules use the NEM area key, and the electrolyser energy schedule uses the hydrogen demand key.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
static = Dict(
    name => static_table(name) for name in (
        "Bus",
        "DER",
        "Demand",
        "ESS",
        "EVVPP",
        "Electrolyser",
        "GasOfftake",
        "Generator",
        "Line",
    )
)
rows = NamedTuple[]
schedule_stems = unique!(
    sort!([
        splitext(file)[1] for file in readdir(schedule_dir) if
        lowercase(splitext(file)[2]) in (".csv", ".arrow") &&
            endswith(splitext(file)[1], "_sched")
    ]),
)
for stem in schedule_stems
    asset = first(split(stem, '_'; limit = 2))
    table = schedule_table(stem)
    key = only(filter(name -> startswith(name, "id_"), names(table)))
    asset_ids = Set(skipmissing(static[asset == "DataCentre" ? "Bus" : asset][!, key]))
    schedule_ids = Set(table[!, key])
    push!(
        rows,
        (
            schedule = stem,
            key,
            assets = length(schedule_ids),
            unmatched = length(setdiff(schedule_ids, asset_ids)),
        ),
    )
end
(
    frame ->
        rename(frame, Pair.(names(frame), ["Schedule", "Key", "Assets", "Unmatched keys"]))
)(
    DataFrame(rows),
)
````

```@raw html
</details>
```

| Schedule | Key | Assets | Unmatched keys |
|:--|:--|--:|--:|
| DER_pred_sched | id_der | 35 | 0 |
| DataCentre_energy_sched | id_area | 5 | 0 |
| Demand_furnace_sched | id_dem | 5 | 0 |
| Demand_icl_poe10_sched | id_dem | 5 | 0 |
| Demand_icl_poe50_sched | id_dem | 5 | 0 |
| Demand_load_modelling_poe10_sched | id_dem | 15 | 0 |
| Demand_load_modelling_poe50_sched | id_dem | 15 | 0 |
| Demand_load_modelling_poe90_sched | id_dem | 15 | 0 |
| Demand_load_poe10_sched | id_dem | 15 | 0 |
| Demand_load_poe50_sched | id_dem | 15 | 0 |
| ESS_capacity_sched | id_ess | 195 | 0 |
| ESS_emax_sched | id_ess | 210 | 0 |
| ESS_inflow_sched | id_ess | 7 | 0 |
| ESS_lmax_sched | id_ess | 210 | 0 |
| ESS_n_sched | id_ess | 164 | 0 |
| ESS_pmax_sched | id_ess | 211 | 0 |
| EVVPP_energy_sched | id_evvpp | 15 | 0 |
| EVVPP_lmax_sched | id_evvpp | 15 | 0 |
| EVVPP_load_poe10_sched | id_evvpp | 15 | 0 |
| EVVPP_load_poe50_sched | id_evvpp | 15 | 0 |
| Electrolyser_energy_sched | id_hdem | 21 | 0 |
| Electrolyser_lmax_sched | id_ely | 51 | 0 |
| Electrolyser_load_sched | id_ely | 26 | 0 |
| GasOfftake_limit_sched | id_goft | 11 | 0 |
| Generator_capacity_sched | id_gen | 334 | 0 |
| Generator_inflow_sched | id_gen | 93 | 0 |
| Generator_n_sched | id_gen | 182 | 0 |
| Generator_pmax_sched | id_gen | 334 | 0 |
| Line_fwcap_sched | id_lin | 77 | 0 |
| Line_n_cir_sched | id_lin | 74 | 0 |
| Line_n_tl_sched | id_lin | 77 | 0 |
| Line_rvcap_sched | id_lin | 77 | 0 |


## Demand schedules and AEMO's regional traces

For each region, the comparison sums the subregional POE50 schedules and measures how closely the totals match AEMO's regional traces.

| Sum of ParseISP schedules | AEMO regional trace |
| --- | --- |
| `Demand_load_modelling_poe50_sched.csv` | `OPSO_MODELLING_PVLITE` |
| `Demand_load_modelling` minus `Demand_load_poe50_sched.csv` | `EVVPP` |
| `Demand_icl_poe50_sched.csv`, on the reference-node subregion only | `ICL` |
| `Demand_load` plus `Demand_icl` | `OPSO_PVLITE` |
| `Demand_load_modelling` plus `Demand_icl` | `OPSO_PVLITE + EVVPP` |
| `RTPV_<subregion>` rows of `Generator_pmax_sched.csv` | `PV_TOT` |

The table gives the largest absolute difference in any half-hour of planning year 2035 for Step Change and reference year 2017.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
demand_schedule_dir = joinpath(dataset_root, "ODP", reference, "schedule-2035")
COMPONENT_SOURCE = ParseISP.source_spec(:regional_demand_component_trace, 2026)
STEP_CHANGE = ParseISP.isp2026_scenario_id("Step Change")
REGIONS = ["NSW", "QLD", "VIC", "SA", "TAS"]
HALF_HOURS = [lpad(string(index), 2, '0') for index = 1:48]

function aemo_trace(region, component)
    path = ParseISP.source_path(
        download_root,
        COMPONENT_SOURCE;
        region,
        reference_year = 2017,
        scenario_code = "STEP_CHANGE",
        poe = 50,
        component,
    )
    table = ParseISP.read_csv_source(path, COMPONENT_SOURCE; validate_columns = true)
    days = sort!(table[table.Year .== 2035, :], [:Month, :Day])
    return vec(permutedims(Matrix{Float64}(days[:, HALF_HOURS])))
end

area_of_bus = Dict(static["Bus"].id_bus .=> static["Bus"].id_area)
in_region(bus, region) = area_of_bus[bus] == ParseISP.AREA_ID_BY_NAME[Symbol(region)]
step_change_rows(name) =
    filter(:scenario => ==(STEP_CHANGE), ParseISP.read_table(demand_schedule_dir, name))
schedules = (
    modelling = step_change_rows("Demand_load_modelling_poe50_sched"),
    load = step_change_rows("Demand_load_poe50_sched"),
    icl = step_change_rows("Demand_icl_poe50_sched"),
    rtpv = step_change_rows("Generator_pmax_sched"),
)
region_sum(table, key, ids, name) = combine(
    groupby(filter(key => in(ids), table), :date; sort = true),
    :value => sum => name,
)

function region_comparison(region)
    demand = Set(static["Demand"].id_dem[in_region.(static["Demand"].id_bus, region)])
    rooftop = Set(
        row.id_gen for row in eachrow(static["Generator"]) if
        startswith(row.name, "RTPV_") && in_region(row.id_bus, region)
    )
    sums = [
        region_sum(schedules.modelling, :id_dem, demand, :modelling),
        region_sum(schedules.load, :id_dem, demand, :load),
        region_sum(schedules.icl, :id_dem, demand, :icl),
        region_sum(schedules.rtpv, :id_gen, rooftop, :rtpv),
    ]
    table = reduce((left, right) -> innerjoin(left, right; on = :date), sums)
    for component in
        ["OPSO", "OPSO_PVLITE", "OPSO_MODELLING_PVLITE", "EVVPP", "ICL", "PV_TOT"]
        table[!, component] = aemo_trace(region, component)
    end
    return table
end

demand_by_region = Dict(region => region_comparison(region) for region in REGIONS)
largest(a, b) = round(maximum(abs.(a .- b)); digits = 4)
demand_differences = DataFrame("Region" => REGIONS)
for (trace, difference) in [
    "OPSO_MODELLING_PVLITE" => t -> largest(t.modelling, t.OPSO_MODELLING_PVLITE),
    "EVVPP" => t -> largest(t.modelling .- t.load, t.EVVPP),
    "ICL" => t -> largest(t.icl, t.ICL),
    "OPSO_PVLITE" => t -> largest(t.load .+ t.icl, t.OPSO_PVLITE),
    "PV_TOT" => t -> largest(t.rtpv, t.PV_TOT),
]
    demand_differences[!, "`$(trace)` (MW)"] =
        [difference(demand_by_region[region]) for region in REGIONS]
end
for region in REGIONS
    t = demand_by_region[region]
end
demand_differences
````

```@raw html
</details>
```

| Region | `OPSO_MODELLING_PVLITE` (MW) | `EVVPP` (MW) | `ICL` (MW) | `OPSO_PVLITE` (MW) | `PV_TOT` (MW) |
|:--|--:|--:|--:|--:|--:|
| NSW | 0.0006 | 0.0 | 0.0 | 0.0006 | 2.3375 |
| QLD | 0.0006 | 0.0 | 0.0 | 0.0006 | 1.8013 |
| VIC | 0.0006 | 0.0 | 0.0 | 0.0006 | 2.2247 |
| SA | 0.0002 | 0.0 | 0.0 | 0.0002 | 1.4273 |
| TAS | 0.0001 | 0.0 | 0.0 | 0.0001 | 0.4999 |


`RTPV` differs from `PV_TOT` because ParseISP adds AEMO's PV area traces, and AEMO publishes the regional `PV_TOT` as a separate product.

The figure shows Queensland on 4 June 2035.
The solid lines show the ParseISP sums, and the dashed lines show the corresponding AEMO traces.
`EVVPP` is coordinated EV charging "targeting low demand periods, helping to lift minimum demand" ([Electricity Demand Forecasting Methodology, p. 64](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64)).
The `EVVPP` trace describes charging only.
In Queensland, `ICL` is mostly positive but can be negative.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
qld = demand_by_region["QLD"]
june4 = qld[Date.(qld.date) .== Date(2035, 6, 4), :]
hours = 0:0.5:23.5
aemo_style = (color = :black, linestyle = :dash, linewidth = 1)
panel(; kwargs...) = plot(;
    ylabel = "MW",
    xticks = (0:3:24, ["$(lpad(hour, 2, '0')):00" for hour = 0:3:24]),
    legend = :outerbottom,
    legend_column = 2,
    legendfontsize = 7,
    titlefontsize = 10,
    kwargs...,
)

demand_panel = panel(title = "Queensland demand, Step Change, POE50, 4 June 2035")
plot!(
    demand_panel,
    hours,
    june4.modelling;
    label = "ParseISP sum Demand_load_modelling",
    color = :darkorange,
    linewidth = 4,
    alpha = 0.6,
)
plot!(
    demand_panel,
    hours,
    june4.OPSO_MODELLING_PVLITE;
    label = "AEMO OPSO_MODELLING_PVLITE",
    aemo_style...,
)
plot!(
    demand_panel,
    hours,
    june4.load .+ june4.icl;
    label = "ParseISP sum Demand_load + Demand_icl",
    color = :seagreen,
    linewidth = 4,
    alpha = 0.6,
)
plot!(demand_panel, hours, june4.OPSO_PVLITE; label = "AEMO OPSO_PVLITE", aemo_style...)

difference_panel = panel(title = "EVVPP and ICL")
plot!(
    difference_panel,
    hours,
    june4.modelling .- june4.load;
    label = "ParseISP sum Demand_load_modelling - Demand_load",
    color = :darkorange,
    linewidth = 4,
    alpha = 0.6,
)
plot!(difference_panel, hours, june4.EVVPP; label = "AEMO EVVPP", aemo_style...)
plot!(
    difference_panel,
    hours,
    june4.icl;
    label = "ParseISP Demand_icl on SQ",
    color = :seagreen,
    linewidth = 4,
    alpha = 0.6,
)
plot!(difference_panel, hours, june4.ICL; label = "AEMO ICL", aemo_style...)
hline!(difference_panel, [0]; color = :gray, linestyle = :dot, label = false)

pv_panel = panel(title = "Rooftop PV and PVNSG")
plot!(
    pv_panel,
    hours,
    june4.rtpv;
    label = "ParseISP sum RTPV in Generator_pmax_sched",
    color = :goldenrod,
    linewidth = 4,
    alpha = 0.6,
)
plot!(pv_panel, hours, june4.PV_TOT; label = "AEMO PV_TOT", aemo_style...)

plot(
    demand_panel,
    difference_panel,
    pv_panel;
    layout = (3, 1),
    size = (1100, 1250),
    link = :x,
    margin = 4Plots.mm,
)
````

```@raw html
</details>
```

![](generated-output-consistency-fig-1.png)

## Utility-scale solar and wind capacity

For utility-scale solar and wind, `Generator_capacity_sched.csv` takes installed capacity from the optimal development path rows in `Capacity!A3:AC7737` of the [AEMO Core scenario workbooks](https://www.aemo.com.au/-/media/files/major-publications/isp/2026/supporting-materials/2026-isp-generation-and-storage-outlook.zip?rev=b64eda28a46b4d3eb3e4b3cbafea3f84&sc_lang=en).
The wind schedule adds onshore and offshore capacity within each subregion. A January step uses the financial year that began the previous July.

ParseISP assigns Guthries Gap Solar Power Station to CQ, where the Fitzroy REZ (Q6) is located. AEMO's [Summary Mapping](../reference/sources/inputs_and_assumptions/summary-mapping.md) labels the station SQ and Q6. The comparison transfers the station's installed MW from SQ to CQ using [Maximum capacity](../reference/sources/inputs_and_assumptions/maximum-capacity.md).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
capacity = schedule_table("Generator_capacity_sched")
generators = static["Generator"]
vre = filter(
    :name => name -> startswith(name, "LSPV_") || startswith(name, "WIND_"),
    generators,
)
installed = innerjoin(capacity, select(vre, :id_gen, :name); on = :id_gen)

spec = ParseISP.source_spec(:core_capacity_outlook, 2026)
function core_capacity(scenario)
    path = ParseISP.source_path(
        download_root,
        spec;
        scenario = ParseISP.isp2026_scenario_label(scenario),
    )
    raw = ParseISP.read_xlsx_with_header(path, spec)
    outlook = ParseISP.select_isp2026_odp(dropmissing(raw, :CDP))
    return filter(
        :Technology => in(("Utility-scale solar", "Wind", "Offshore wind")),
        outlook,
    )
end

plant_spec = ParseISP.source_spec(:generator_maximum_capacity, 2026)
plants = ParseISP.read_xlsx_with_header(
    ParseISP.source_path(download_root, plant_spec),
    plant_spec,
)
guthries = only(
    eachrow(
        filter(
            "IASR ID" => ==("Guthries Gap Solar Power Station"),
            dropmissing(plants, "IASR ID"),
        ),
    ),
)

comparisons = NamedTuple[]
for group in groupby(installed, :scenario)
    outlook = core_capacity(only(unique(group.scenario)))
    outlook.asset = [
        (row.Technology == "Utility-scale solar" ? "LSPV_" : "WIND_") * row.Subregion
        for row in eachrow(outlook)
    ]
    by_asset = groupby(outlook, :asset)
    gaps = map(eachrow(group)) do row
        date = DateTime(row.date)
        fy = ParseISP.financial_year_start_year(date)
        fy_column = "$(fy)-$(lpad(string((fy + 1) % 100), 2, '0'))"
        expected = sum(by_asset[(row.name,)][!, fy_column])
        if Date(guthries["Commissioning date"]) <= Date(fy + 1, 6, 30)
            row.name == "LSPV_CQ" && (expected += guthries["Installed capacity (MW)"])
            row.name == "LSPV_SQ" && (expected -= guthries["Installed capacity (MW)"])
        end
        return abs(row.value - expected)
    end
    push!(
        comparisons,
        (
            scenario = ParseISP.isp2026_scenario_label(first(group.scenario)),
            compared_steps = length(gaps),
            maximum_difference_mw = maximum(gaps),
        ),
    )
end
(
    frame -> rename(
        frame,
        Pair.(names(frame), ["Core scenario", "Capacity steps", "Largest difference (MW)"]),
    )
)(
    DataFrame(comparisons),
)
````

```@raw html
</details>
```

| Core scenario | Capacity steps | Largest difference (MW) |
|:--|--:|--:|
| Slower Growth | 35 | 0.0 |
| Step Change | 39 | 0.0 |
| Accelerated Transition | 45 | 0.0 |
