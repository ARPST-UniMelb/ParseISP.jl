```@meta
EditURL = "../../../../literate/isp2026/reference/output_tables.jl"
```

# 2026 ISP: Output tables

ParseISP writes two kinds of table: static tables, which list the assets, and schedules, which give the values that change with the scenario and the date.
This page lists the tables and columns of the 2026 ISP and defines the main columns.
[Domain concepts](../../../concepts.md) explains what the rows represent, and [Output data model](../../../editions/output-data-model.md) covers the conventions that are easy to misread.

The static tables are in the dataset root and are the same for every reference trace and demand probability of exceedance (POE).
The schedules are in `ODP/ref<reftrace>/schedule-<tag>/`, where `<tag>` is a planning year or a date range.
Each table is a CSV or an Arrow file, and a build that writes both formats puts the two files in the same folder.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using ParseISP
using DataFrames

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")

include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

isdir(dataset_root) || error(
    "2026 ISP dataset root does not exist: $(dataset_root). Build one with " *
    "build_datasets(ISP26()).",
)

COMPOSITE_KEYS = Dict(:gas_offtake => ["id_goft", "id_gen"])

function container_inventory(container, fields)
    rows = NamedTuple[]
    for field in fields
        table = getfield(container, field)
        table isa DataFrame || continue
        output_name = get(ParseISP.alt_names, field, string(field))
        columns = string.(names(table))
        id_columns = filter(name -> startswith(name, "id"), columns)
        relationship_ids = length(id_columns) > 1 ? id_columns[2:end] : String[]
        push!(
            rows,
            (
                output_table = output_name,
                container_field = string(field),
                primary_id = join(
                    get(
                        COMPOSITE_KEYS,
                        field,
                        isempty(id_columns) ? [] : [first(id_columns)],
                    ),
                    ", ",
                ),
                relationship_ids = join(relationship_ids, ", "),
                columns = join(columns, ", "),
            ),
        )
    end
    return DataFrame(rows)
end

INVENTORY_HEADERS =
    ["Output table", "Container field", "Primary ID", "Relationship IDs", "Columns"]

static_container = ParseISP.ParseISPtimeStatic()
schedule_container = ParseISP.ParseISPtimeVarying()
schedule_fields = ParseISP._isp_request_tables(
    ISP26(),
    collect(fieldnames(typeof(schedule_container))),
    [10],
)
````

```@raw html
</details>
```

## Static asset tables

The primary ID identifies a row, and the relationship IDs connect it to rows of other tables.
For example, `Generator.id_bus` is the `id_bus` of a row in `Bus`.
`GasOfftake` needs two primary IDs, because it has one row for each generator in each gas supply zone.
Some relationship IDs have no table of their own: `id_area`, `id_area_from`, and `id_area_to` are NEM regions or the Northern Territory, `id_rez` is a renewable energy zone, and `id_hdem` is a hydrogen demand.
The container field is the name of the table in ParseISP's Julia objects, `ParseISPtimeStatic` for the static tables and `ParseISPtimeVarying` for the schedules.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
static_tables = container_inventory(static_container, ParseISP._isp_static_fields(ISP26()))
ParseISPDocUtils.markdown_code_table(INVENTORY_HEADERS, static_tables)
````

```@raw html
</details>
```

| Output table | Container field | Primary ID | Relationship IDs | Columns |
| :--- | :--- | :--- | :--- | :--- |
| `Bus` | `bus` | `id_bus` | `id_area` | `id_bus`, `name`, `alias`, `active`, `latitude`, `longitude`, `id_area`, `ref` |
| `Demand` | `dem` | `id_dem` | `id_bus` | `id_dem`, `name`, `load_`, `id_bus`, `active`, `controllable`, `voll`, `price_cap`, `contingency`, `icl` |
| `ESS` | `ess` | `id_ess` | `id_bus` | `id_ess`, `name`, `alias`, `tech`, `type`, `capacity`, `investment`, `active`, `id_bus`, `ch_eff`, `dch_eff`, `eini`, `emin`, `emax`, `emax_nom`, `emax_derating_ann`, `emax_derating_const`, `pmin`, `pmax`, `lmin`, `lmax`, `fullout`, `partialout`, `mttrfull`, `mttrpart`, `inertia`, `powerfactor`, `ffr`, `pfr`, `res2`, `res3`, `fr_db`, `fr_ad`, `fr_dt`, `fr_frt`, `fr_fr`, `longitude`, `latitude`, `n`, `contingency` |
| `Generator` | `gen` | `id_gen` | `id_bus` | `id_gen`, `name`, `alias`, `fuel`, `fuel_backup`, `tech`, `type`, `capacity`, `forate`, `fullout`, `partialout`, `derate`, `mttrfull`, `mttrpart`, `id_bus`, `pmin`, `pmax`, `rup`, `rdw`, `investment`, `active`, `cvar`, `cfuel`, `cvom`, `cfom`, `co2`, `slope`, `hrate`, `aux`, `pfrmax`, `g`, `inertia`, `ffr`, `pfr`, `res2`, `res3`, `powerfactor`, `latitude`, `longitude`, `n`, `contingency`, `down_time`, `up_time`, `last_state`, `last_state_period`, `last_state_output`, `start_up_cost`, `shut_down_cost`, `start_up_time`, `shut_down_time`, `emax` |
| `Line` | `line` | `id_lin` | `id_bus_from`, `id_bus_to` | `id_lin`, `name`, `alias`, `tech`, `capacity`, `id_bus_from`, `id_bus_to`, `investment`, `active`, `r`, `x`, `rvcap`, `fwcap`, `fullout`, `mttrfull`, `voltage`, `segments`, `latitude`, `longitude`, `length`, `n`, `contingency`, `n_tl`, `n_cir` |
| `DER` | `der` | `id_der` | `id_dem` | `id_der`, `name`, `tech`, `id_dem`, `active`, `investment`, `capacity`, `reduct`, `pred_max`, `cost_red`, `n` |
| `EVVPP` | `evvpp` | `id_evvpp` | `id_bus` | `id_evvpp`, `name`, `id_bus`, `active`, `lmax`, `energy` |
| `GasPipeline` | `gas_pipeline` | `id_gpip` | `id_area`, `id_area_from`, `id_area_to` | `id_gpip`, `name`, `alias`, `status`, `id_area`, `area_name`, `id_area_from`, `id_area_to`, `fwcap`, `rvcap`, `fwdir`, `rvdir`, `cap_raw`, `fwcvar`, `rvcvar` |
| `GasProcessing` | `gas_processing` | `id_gprc` | `id_area`, `id_gbas` | `id_gprc`, `name`, `status`, `location`, `id_area`, `area_name`, `basin`, `id_gbas`, `capacity`, `capacity_raw` |
| `GasStorage` | `gas_storage` | `id_gsto` | `id_area` | `id_gsto`, `name`, `status`, `location`, `id_area`, `area_name`, `lmax`, `pmax`, `pmax_raw`, `emax`, `emax_raw` |
| `GasBasin` | `gas_basin` | `id_gbas` | — | `id_gbas`, `name`, `reserves_2p`, `resources_2c`, `cprod_2p`, `cprod_2c` |
| `GasOfftake` | `gas_offtake` | `id_goft`, `id_gen` | `id_gen` | `id_goft`, `name`, `id_gen` |
| `Electrolyser` | `electrolyser` | `id_ely` | `id_bus`, `id_rez`, `id_hdem` | `id_ely`, `name`, `type`, `id_bus`, `id_rez`, `id_hdem` |

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
let buses = ParseISP.ISP26_BUS_CONVENTION
    regions = unique(String(row.nem_region) for row in buses)
    region_list =
        join(regions[1:(end-1)], ", ") *
        (length(regions) > 2 ? "," : "") *
        " and " *
        regions[end]
    ParseISPDocUtils.RawMarkdown(
        "`Bus` has one row for each of the $(length(buses)) subregions in the $(length(regions)) " *
        "NEM regions, $(region_list). Each `Line` row connects two subregions.",
    )
end
````

```@raw html
</details>
```

`Bus` has one row for each of the 15 subregions in the 5 NEM regions, QLD, NSW, VIC, TAS, and SA. Each `Line` row connects two subregions.

## Schedule tables

Each schedule gives one quantity, such as the available output of the generators, for each scenario and date.
A schedule that depends on the POE has one file for each requested POE, with `_poe<poe>` before `_sched` in the name, such as `Demand_load_poe10_sched`.
The inventory gives the names without the POE.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
schedule_tables = container_inventory(schedule_container, schedule_fields)
ParseISPDocUtils.markdown_code_table(INVENTORY_HEADERS, schedule_tables)
````

```@raw html
</details>
```

| Output table | Container field | Primary ID | Relationship IDs | Columns |
| :--- | :--- | :--- | :--- | :--- |
| `Demand_load_sched` | `dem_load` | `id` | `id_dem` | `id`, `id_dem`, `scenario`, `date`, `value` |
| `Demand_load_modelling_sched` | `dem_load_modelling` | `id` | `id_dem` | `id`, `id_dem`, `scenario`, `date`, `value` |
| `Demand_icl_sched` | `dem_icl` | `id` | `id_dem` | `id`, `id_dem`, `scenario`, `date`, `value` |
| `ESS_capacity_sched` | `ess_capacity` | `id` | `id_ess` | `id`, `id_ess`, `scenario`, `date`, `value` |
| `ESS_emax_sched` | `ess_emax` | `id` | `id_ess` | `id`, `id_ess`, `scenario`, `date`, `value` |
| `ESS_lmax_sched` | `ess_lmax` | `id` | `id_ess` | `id`, `id_ess`, `scenario`, `date`, `value` |
| `ESS_n_sched` | `ess_n` | `id` | `id_ess` | `id`, `id_ess`, `scenario`, `date`, `value` |
| `ESS_pmax_sched` | `ess_pmax` | `id` | `id_ess` | `id`, `id_ess`, `scenario`, `date`, `value` |
| `ESS_inflow_sched` | `ess_inflow` | `id` | `id_ess` | `id`, `id_ess`, `scenario`, `date`, `value` |
| `Generator_n_sched` | `gen_n` | `id` | `id_gen` | `id`, `id_gen`, `scenario`, `date`, `value` |
| `Generator_capacity_sched` | `gen_capacity` | `id` | `id_gen` | `id`, `id_gen`, `scenario`, `date`, `value` |
| `Generator_pmax_sched` | `gen_pmax` | `id` | `id_gen` | `id`, `id_gen`, `scenario`, `date`, `value` |
| `Generator_inflow_sched` | `gen_inflow` | `id` | `id_gen` | `id`, `id_gen`, `scenario`, `date`, `value` |
| `Line_fwcap_sched` | `line_fwcap` | `id` | `id_lin` | `id`, `id_lin`, `scenario`, `date`, `value` |
| `Line_rvcap_sched` | `line_rvcap` | `id` | `id_lin` | `id`, `id_lin`, `scenario`, `date`, `value` |
| `Line_n_tl_sched` | `line_n_tl` | `id` | `id_lin` | `id`, `id_lin`, `scenario`, `date`, `value` |
| `Line_n_cir_sched` | `line_n_cir` | `id` | `id_lin` | `id`, `id_lin`, `scenario`, `date`, `value` |
| `DER_pred_sched` | `der_pred` | `id` | `id_der` | `id`, `id_der`, `scenario`, `date`, `value` |
| `EVVPP_load_sched` | `evvpp_load` | `id` | `id_evvpp` | `id`, `id_evvpp`, `scenario`, `date`, `value` |
| `EVVPP_energy_sched` | `evvpp_energy` | `id` | `id_evvpp` | `id`, `id_evvpp`, `scenario`, `date`, `value` |
| `EVVPP_lmax_sched` | `evvpp_lmax` | `id` | `id_evvpp` | `id`, `id_evvpp`, `scenario`, `date`, `value` |
| `DataCentre_energy_sched` | `data_centre_energy` | `id` | `id_area` | `id`, `id_area`, `scenario`, `date`, `value` |
| `GasOfftake_limit_sched` | `gas_offtake_limit` | `id` | `id_goft` | `id`, `id_goft`, `scenario`, `date`, `value` |
| `Demand_furnace_sched` | `dem_furnace` | `id` | `id_dem` | `id`, `id_dem`, `scenario`, `date`, `value` |
| `Electrolyser_lmax_sched` | `electrolyser_lmax` | `id` | `id_ely` | `id`, `id_ely`, `scenario`, `date`, `value` |
| `Electrolyser_load_sched` | `electrolyser_load` | `id` | `id_ely` | `id`, `id_ely`, `scenario`, `date`, `value` |
| `Electrolyser_energy_sched` | `electrolyser_energy` | `id` | `id_hdem` | `id`, `id_hdem`, `scenario`, `date`, `value` |

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
let poe_tables = [ParseISP.alt_names[field] for field in ParseISP._POE_OUTPUT_FIELDS]
    ParseISPDocUtils.RawMarkdown(
        "The POE-dependent tables are " *
        join("`" .* poe_tables[1:(end-1)] .* "`", ", ") *
        ", and `$(poe_tables[end])`.",
    )
end
````

```@raw html
</details>
```

The POE-dependent tables are `Demand_load_sched`, `Demand_load_modelling_sched`, `Demand_icl_sched`, and `EVVPP_load_sched`.

!!! note "POE90"
    Of the demand and `EVVPP` schedules, a POE90 build writes only `Demand_load_modelling_poe90_sched`, because AEMO publishes no POE90 regional `EVVPP` or `ICL` traces.

[2026 ISP: ParseISP demand schedules](../../../editions/isp2026-demand-schedules.md) defines each demand and coordinated EV charging (`EVVPP`) schedule and the POEs it covers.

## What each schedule value means

The `value` of a row applies from its `date` until the next row of the same asset and scenario, and [Reading schedules](../tutorials/reading-schedules.md) shows how to fill in the dates between rows.
"Replaces" means that a model uses the value in place of that static column.
The unit shows which schedules give the energy of a whole day, month, or financial year, and [Energy for a day, month, or year](../../../editions/output-data-model.md#Energy-for-a-day,-month,-or-year) explains how to use them.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
# Value meaning, unit, and overlay relationship for each 2026 ISP schedule.
SCHEDULE_SEMANTICS = Dict(
    "Demand_load_sched" => (
        "Demand without coordinated EV charging (`EVVPP`) or interconnector losses (`ICL`).",
        "MW",
        "Replaces `Demand.load_`, which is always 0.",
    ),
    "Demand_load_modelling_sched" => (
        "AEMO's subregional `OPSO_MODELLING_PVLITE` demand, which includes `EVVPP`.",
        "MW",
        "Replaces `Demand.load_`, which is always 0.",
    ),
    "Demand_icl_sched" => (
        "AEMO's estimate of the interconnector losses of a region (`ICL`), on the demand row of the region's reference-node bus.",
        "MW",
        "`Demand` rows with `icl = true`.",
    ),
    "ESS_capacity_sched" =>
        ("Installed power of one unit.", "MW", "Replaces `ESS.capacity`."),
    "ESS_emax_sched" => ("Maximum stored energy.", "MWh", "Replaces `ESS.emax`."),
    "ESS_lmax_sched" =>
        ("Maximum charging power of one unit.", "MW", "Replaces `ESS.lmax`."),
    "ESS_n_sched" => ("Number of installed units.", "count", "Replaces `ESS.n`."),
    "ESS_pmax_sched" => (
        "Available discharging power of one unit, after seasonal ratings.",
        "MW",
        "Replaces `ESS.pmax`.",
    ),
    "ESS_inflow_sched" => (
        "Hydro inflow of one unit, given as power.",
        "MW per unit",
        "Multiply by the number of units for the whole row.",
    ),
    "Generator_n_sched" =>
        ("Number of installed units.", "count", "Replaces `Generator.n`."),
    "Generator_capacity_sched" =>
        ("Installed power of one unit.", "MW", "Replaces `Generator.capacity`."),
    "Generator_pmax_sched" => (
        "Available output of one unit, after seasonal ratings and weather.",
        "MW",
        "Replaces `Generator.pmax`.",
    ),
    "Generator_inflow_sched" => (
        "Hydro inflow of one unit, given as power.",
        "MW per unit",
        "Multiply by the number of units for the whole row.",
    ),
    "Line_fwcap_sched" => (
        "[Maximum transfer](../tutorials/reading-schedules.md#Line-transfer-limits) from `id_bus_from` to `id_bus_to`.",
        "MW",
        "Replaces `Line.fwcap`.",
    ),
    "Line_rvcap_sched" => (
        "Maximum transfer from `id_bus_to` to `id_bus_from`.",
        "MW",
        "Replaces `Line.rvcap`.",
    ),
    "Line_n_tl_sched" => (
        "Number of parallel lines that cross the boundary between the two subregions.",
        "lines",
        "Replaces `Line.n_tl`, and changes only on dates when `Line_fwcap_sched` or `Line_rvcap_sched` changes.",
    ),
    "Line_n_cir_sched" => (
        "Number of parallel circuits on those lines.",
        "circuits",
        "Replaces `Line.n_cir`, and changes only on dates when `Line_fwcap_sched` or `Line_rvcap_sched` changes.",
    ),
    "DER_pred_sched" => (
        "Largest available demand reduction.",
        "MW",
        "Replaces `DER.pred_max`, which is always 0.",
    ),
    "EVVPP_load_sched" => (
        "AEMO's regional `EVVPP` charging × the subregion's share of the region's EV energy.",
        "MW",
        "`EVVPP` rows.",
    ),
    "EVVPP_energy_sched" => (
        "Energy that coordinated EV charging needs in the financial year.",
        "MWh per financial year",
        "Replaces `EVVPP.energy`, which is always 0.",
    ),
    "EVVPP_lmax_sched" => (
        "Power limit of coordinated EV charging in the financial year, [chosen by ParseISP](../../../editions/isp2026-demand-schedules.md#Coordinated-EV-charging-(EVVPP)-outputs).",
        "MW",
        "Replaces `EVVPP.lmax`, which is always 0.",
    ),
    "Demand_furnace_sched" => (
        "Load of the arc furnaces that make green steel, spread evenly over the hours of the financial year.",
        "MW",
        "`Demand` rows. The load is not in the demand schedules.",
    ),
    "Electrolyser_lmax_sched" => (
        "Maximum load of a flexible electrolyser in the financial year.",
        "MW",
        "`Electrolyser` rows with `type` `DOMESTIC` or `COMMODITIES`.",
    ),
    "Electrolyser_load_sched" => (
        "Constant baseload of an electrolyser row in the financial year.",
        "MW",
        "`Electrolyser` rows with `type` `BASELOAD`.",
    ),
    "Electrolyser_energy_sched" => (
        "Energy that the flexible electrolysers of one hydrogen demand use together in the calendar month.",
        "MWh per month",
        "`Electrolyser` rows with the same `id_hdem`.",
    ),
    "DataCentre_energy_sched" => (
        "AEMO's forecast of the electricity use of data centres in a region, which the demand schedules already contain.",
        "TWh per financial year",
        "No static table. `id_area` is the region, as in `Bus.id_area`.",
    ),
    "GasOfftake_limit_sched" => (
        "Natural gas that all generators of one gas supply zone can use together in the day.",
        "GJ per day",
        "`GasOfftake` rows with the same `id_goft`.",
    ),
)

let live = schedule_tables.output_table
    stale = setdiff(Set(keys(SCHEDULE_SEMANTICS)), Set(live))
    isempty(stale) || error(
        "SCHEDULE_SEMANTICS documents schedules no longer produced: $(join(sort(collect(stale)), ", "))",
    )
    rows = Vector{String}[]
    for name in live
        haskey(SCHEDULE_SEMANTICS, name) || error(
            "schedule `$name` is produced by the build but has no documented value semantics",
        )
        meaning, unit, relationship = SCHEDULE_SEMANTICS[name]
        push!(rows, ["`$name`", meaning, unit, relationship])
    end
    (
        (headers, body) -> DataFrame([
            header => [row[index] for row in body] for (index, header) in enumerate(headers)
        ])
    )(
        ["Schedule", "`value`", "Unit", "Use with the static tables"],
        rows,
    )
end
````

```@raw html
</details>
```

| Schedule | `value` | Unit | Use with the static tables |
|:--|:--|:--|:--|
| `Demand_load_sched` | Demand without coordinated EV charging (`EVVPP`) or interconnector losses (`ICL`). | MW | Replaces `Demand.load_`, which is always 0. |
| `Demand_load_modelling_sched` | AEMO's subregional `OPSO_MODELLING_PVLITE` demand, which includes `EVVPP`. | MW | Replaces `Demand.load_`, which is always 0. |
| `Demand_icl_sched` | AEMO's estimate of the interconnector losses of a region (`ICL`), on the demand row of the region's reference-node bus. | MW | `Demand` rows with `icl = true`. |
| `ESS_capacity_sched` | Installed power of one unit. | MW | Replaces `ESS.capacity`. |
| `ESS_emax_sched` | Maximum stored energy. | MWh | Replaces `ESS.emax`. |
| `ESS_lmax_sched` | Maximum charging power of one unit. | MW | Replaces `ESS.lmax`. |
| `ESS_n_sched` | Number of installed units. | count | Replaces `ESS.n`. |
| `ESS_pmax_sched` | Available discharging power of one unit, after seasonal ratings. | MW | Replaces `ESS.pmax`. |
| `ESS_inflow_sched` | Hydro inflow of one unit, given as power. | MW per unit | Multiply by the number of units for the whole row. |
| `Generator_n_sched` | Number of installed units. | count | Replaces `Generator.n`. |
| `Generator_capacity_sched` | Installed power of one unit. | MW | Replaces `Generator.capacity`. |
| `Generator_pmax_sched` | Available output of one unit, after seasonal ratings and weather. | MW | Replaces `Generator.pmax`. |
| `Generator_inflow_sched` | Hydro inflow of one unit, given as power. | MW per unit | Multiply by the number of units for the whole row. |
| `Line_fwcap_sched` | [Maximum transfer](../tutorials/reading-schedules.md#Line-transfer-limits) from `id_bus_from` to `id_bus_to`. | MW | Replaces `Line.fwcap`. |
| `Line_rvcap_sched` | Maximum transfer from `id_bus_to` to `id_bus_from`. | MW | Replaces `Line.rvcap`. |
| `Line_n_tl_sched` | Number of parallel lines that cross the boundary between the two subregions. | lines | Replaces `Line.n_tl`, and changes only on dates when `Line_fwcap_sched` or `Line_rvcap_sched` changes. |
| `Line_n_cir_sched` | Number of parallel circuits on those lines. | circuits | Replaces `Line.n_cir`, and changes only on dates when `Line_fwcap_sched` or `Line_rvcap_sched` changes. |
| `DER_pred_sched` | Largest available demand reduction. | MW | Replaces `DER.pred_max`, which is always 0. |
| `EVVPP_load_sched` | AEMO's regional `EVVPP` charging × the subregion's share of the region's EV energy. | MW | `EVVPP` rows. |
| `EVVPP_energy_sched` | Energy that coordinated EV charging needs in the financial year. | MWh per financial year | Replaces `EVVPP.energy`, which is always 0. |
| `EVVPP_lmax_sched` | Power limit of coordinated EV charging in the financial year, [chosen by ParseISP](../../../editions/isp2026-demand-schedules.md#Coordinated-EV-charging-(EVVPP)-outputs). | MW | Replaces `EVVPP.lmax`, which is always 0. |
| `DataCentre_energy_sched` | AEMO's forecast of the electricity use of data centres in a region, which the demand schedules already contain. | TWh per financial year | No static table. `id_area` is the region, as in `Bus.id_area`. |
| `GasOfftake_limit_sched` | Natural gas that all generators of one gas supply zone can use together in the day. | GJ per day | `GasOfftake` rows with the same `id_goft`. |
| `Demand_furnace_sched` | Load of the arc furnaces that make green steel, spread evenly over the hours of the financial year. | MW | `Demand` rows. The load is not in the demand schedules. |
| `Electrolyser_lmax_sched` | Maximum load of a flexible electrolyser in the financial year. | MW | `Electrolyser` rows with `type` `DOMESTIC` or `COMMODITIES`. |
| `Electrolyser_load_sched` | Constant baseload of an electrolyser row in the financial year. | MW | `Electrolyser` rows with `type` `BASELOAD`. |
| `Electrolyser_energy_sched` | Energy that the flexible electrolysers of one hydrogen demand use together in the calendar month. | MWh per month | `Electrolyser` rows with the same `id_hdem`. |


[2026 ISP: ParseISP demand schedules](../../../editions/isp2026-demand-schedules.md) shows which demand and `EVVPP` schedules each kind of model reads.
[Output data model](../../../editions/output-data-model.md#Hydro-inflow-schedules) explains how ParseISP converts AEMO's hydro inflow to MW.

## Derived quantities

The tables give power for one unit and minimum and initial storage energy as percentages of `emax`, so a model calculates whole-row power and storage energy in MWh from these columns.
Where a schedule has a row for the asset on or before the date, its latest value replaces the static column.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
# Per-unit static fields used to reconstruct derived capacities.
DERIVED_QUANTITIES = [
    ("Generator", "Maximum generation output", ["pmax", "n"], "MW"),
    ("Generator", "Minimum generation output", ["pmin", "n"], "MW"),
    ("ESS", "Maximum discharging output", ["pmax", "n"], "MW"),
    ("ESS", "Maximum charging input", ["lmax", "n"], "MW"),
    ("ESS", "Minimum discharging output", ["pmin", "n"], "MW"),
    ("ESS", "Minimum charging input", ["lmin", "n"], "MW"),
    ("ESS", "Minimum stored energy", ["emin", "emax"], "MWh after dividing by 100"),
    (
        "ESS",
        "Initial stored energy at the first time step",
        ["eini", "emax"],
        "MWh after dividing by 100",
    ),
    ("Line", "Maximum forward transfer capacity", ["fwcap", "n"], "MW"),
    ("Line", "Maximum reverse transfer capacity", ["rvcap", "n"], "MW"),
]

let asset_columns = Dict(
        row.output_table => Set(split(row.columns, ", ")) for row in eachrow(static_tables)
    )
    rows = Vector{String}[]
    for (asset, quantity, factors, unit) in DERIVED_QUANTITIES
        haskey(asset_columns, asset) ||
            error("derived quantity references unknown static table `$asset`")
        for factor in factors
            factor in asset_columns[asset] || error(
                "derived quantity `$quantity` references `$asset.$factor`, which is not a column",
            )
        end
        expression = "`" * join(factors, " × ") * "`"
        push!(rows, [asset, quantity, expression, unit])
    end
    (
        (headers, body) -> DataFrame([
            header => [row[index] for row in body] for (index, header) in enumerate(headers)
        ])
    )(
        ["Asset", "Quantity", "Expression", "Unit"],
        rows,
    )
end
````

```@raw html
</details>
```

| Asset | Quantity | Expression | Unit |
|:--|:--|:--|:--|
| Generator | Maximum generation output | `pmax × n` | MW |
| Generator | Minimum generation output | `pmin × n` | MW |
| ESS | Maximum discharging output | `pmax × n` | MW |
| ESS | Maximum charging input | `lmax × n` | MW |
| ESS | Minimum discharging output | `pmin × n` | MW |
| ESS | Minimum charging input | `lmin × n` | MW |
| ESS | Minimum stored energy | `emin × emax` | MWh after dividing by 100 |
| ESS | Initial stored energy at the first time step | `eini × emax` | MWh after dividing by 100 |
| Line | Maximum forward transfer capacity | `fwcap × n` | MW |
| Line | Maximum reverse transfer capacity | `rvcap × n` | MW |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
let ess = ParseISP.read_table(dataset_root, "ESS"),
    fmt = x -> isinteger(x) ? string(Int(x)) : string(x)

    example = first(sort(filter(row -> row.tech == "PS", ess), :id_ess))
    minimum_energy = example.emin * example.emax / 100
    ParseISPDocUtils.RawMarkdown(
        "`emin` and `eini` are percentages of `emax`. Both are 0 for batteries and 10 for pumped hydro. ParseISP chose the 10%, because the tables of AEMO's inputs workbook give no minimum storage level for pumped hydro. For example, the `ESS` row " *
        "`$(example.alias)` has `emax = $(fmt(example.emax))` MWh and " *
        "`emin = $(fmt(example.emin))`, so its minimum stored energy is " *
        "$(fmt(example.emin)) × $(fmt(example.emax)) / 100 = " *
        "$(fmt(minimum_energy)) MWh.",
    )
end
````

```@raw html
</details>
```

`emin` and `eini` are percentages of `emax`. Both are 0 for batteries and 10 for pumped hydro. ParseISP chose the 10%, because the tables of AEMO's inputs workbook give no minimum storage level for pumped hydro. For example, the `ESS` row `Borumba Pumped Hydro` has `emax = 48000` MWh and `emin = 10`, so its minimum stored energy is 10 × 48000 / 100 = 4800 MWh.

## Static gas tables

Five static tables describe the gas system.
`GasPipeline`, `GasProcessing`, `GasStorage`, and `GasBasin` contain the data of AEMO's [Gas System Properties](sources/inputs_and_assumptions/gas-system-properties.md) worksheet: 38 pipelines, 50 processing facilities, nine storage facilities, and ten basins with their reserves and production costs.
`GasPipeline` has 40 rows, because each of the three segments of the Darling Downs Pipeline (DDP) has its own row.
Facilities and tariffs come from AEMO's 2026 Gas Statement of Opportunities (GSOO), and basin reserves and resources come from the Gas Bulletin Board through that GSOO.
`GasOfftake` connects the gas generators to AEMO's daily gas limits, and it is the only one of the five tables that a schedule uses.

!!! warning "Not a gas network model"
    The tables do not say which pipelines, processing facilities, and storage facilities connect to each other, and a pipeline has only the state at each end.
    They also give no initial gas in storage and no limit for the hours of highest demand, so they cannot show whether gas reaches a generator.

!!! note "Coverage"
    The lists cover central and eastern Australia, including the Northern Territory, but they are not complete.
    AEMO says that the pipeline list "only includes pipelines for which AEMO has been provided data by proponents" (`Gas System Properties!B9`), and the lists of facilities have a similar note.
    The reserves and resources are those of February 2026, and AEMO gives no values for later years.

ParseISP converts AEMO's TJ per day to GJ/day and PJ to GJ.
In `GasProcessing` and `GasStorage`, a numeric column has a value only when AEMO's cell is one number.
When the cell has a range, a condition, or text such as `Commercial in confidence`, the numeric column is empty and the column that ends in `_raw` gives AEMO's text.
In `GasPipeline`, `cap_raw` gives AEMO's text for every row.
In `GasBasin`, a value is empty where AEMO's table has a dash.
An empty value is a blank cell in CSV and a null in Arrow.

!!! danger "Gas units are GJ, not MW"
    Gas rates are in GJ/day, and stored gas, reserves, and resources are in GJ, the energy unit of `Generator.hrate` (GJ/MWh), `Generator.cfuel`, and basin production costs (per GJ).
    The gas columns with the same names as electricity columns (`capacity`, `fwcap`, `rvcap`, `lmax`, `pmax`, and `emax`) are therefore not in MW or MWh.

### `GasPipeline`

| Column | Type | Source | Example | Unit |
| --- | --- | --- | --- | --- |
| `id_gpip` | Integer | Generated ID | | |
| `name` | Text | Pipelines: `Name`, plus the segment for DDP | `Berwyndale Wallumbilla Pipeline (“BWP”)`; `Darling Downs Pipeline (“DDP”) DDP90` | |
| `alias` | Nullable text | Abbreviation in `Name`, or the DDP segment, matched to Tariffs: `Pipeline` | `BWP`; `DDP90` | |
| `status` | Text | Pipelines: `Status` | `Online` | |
| `id_area` | Integer vector | Areas named in `Location` | `[6]` Amadeus; `[6, 1]` NGP | |
| `area_name` | Text vector | Names paired with `id_area` | `["Northern Territory"]`; `["Northern Territory", "Queensland"]` | |
| `id_area_from` | Integer | Area where forward flow starts | `6` for NGP | |
| `id_area_to` | Integer | Area where forward flow ends | `1` for NGP | |
| `fwcap` | Nullable real | Pipelines: `Capacity (TJ per day)` × 1,000, from `id_area_from` to `id_area_to` | 365,000 for SWQP (`365 East`) | GJ/day |
| `rvcap` | Nullable real | Same cell × 1,000, from `id_area_to` to `id_area_from` | 512,000 for SWQP (`512 West`) | GJ/day |
| `fwdir` | Nullable text | Forward label, from the capacity cell or else the first directional tariff | `East` SWQP; `forward` LMP | |
| `rvdir` | Nullable text | Reverse label, where the capacity cell names it | `West` SWQP | |
| `cap_raw` | Nullable text | Capacity cell text | `350 (Summer)` then `362 (Winter)` for EGP | TJ/day where numerical |
| `fwcvar` | Nullable real | Tariffs: `Tariff` whose `Direction` matches `fwdir`, or `Both directions` | `1.5265` SWQP `Eastern flow` | |
| `rvcvar` | Nullable real | Same, matching `rvdir` | `1.5265` SWQP `Western flow` | |

### `GasProcessing`

| Column | Type | Source | Example | Unit |
| --- | --- | --- | --- | --- |
| `id_gprc` | Integer | Generated ID | | |
| `name` | Text | Processing facilities: `Name` | `Wallumbilla Gas Plant` | |
| `status` | Text | `Status` | `Online` | |
| `location` | Text | `Location` | `QLD` | |
| `id_area` | Integer vector | Areas named in `Location` | `[1]` Wallumbilla | |
| `area_name` | Text vector | Names paired with `id_area` | `["Queensland"]` | |
| `basin` | Text | `Basin` label | `Surat` | |
| `id_gbas` | Nullable integer | Row of `GasBasin` with the reserves of the plant's basin | `Surat` → `Bowen/Surat` | |
| `capacity` | Nullable real | `Capacity (TJ per day)` × 1,000, when the cell is one number | 36,000 for Wallumbilla (`36`) | GJ/day |
| `capacity_raw` | Nullable text | Text of the capacity cell, when it is not one number | `Commercial in confidence` for Narrabri | TJ/day where numerical |

### `GasStorage`

| Column | Type | Source | Example | Unit |
| --- | --- | --- | --- | --- |
| `id_gsto` | Integer | Generated ID | | |
| `name` | Text | `Storage Facility Name` | `Newcastle Gas Storage Facility` | |
| `status` | Text | `Status` | `Online` | |
| `location` | Text | `Location` | `Tomago NSW` | |
| `id_area` | Integer vector | Areas named in `Location` | `[2]` Newcastle | |
| `area_name` | Text vector | Names paired with `id_area` | `["New South Wales"]` | |
| `lmax` | Real | `Injection Rate into Storage (TJ/day)` × 1,000 | 11,000 for Newcastle (`11`) | GJ/day |
| `pmax` | Nullable real | `Withdrawl Rate from Storage (TJ/day)` × 1,000, when the cell is one number | 120,000 for Newcastle (`120`) | GJ/day |
| `pmax_raw` | Nullable text | Text of the withdrawal cell, when it is not one number | `87*` Dandenong; `10-120` Moomba | TJ/day where numerical |
| `emax` | Nullable real | `Storage Capacity (PJ)` × 1,000,000, when the cell is one number | 1,600,000 for Newcastle (`1.6`) | GJ |
| `emax_raw` | Nullable text | Text of the capacity cell, when it is not one number | `Up to a maximum of 24.4` for Iona | PJ where numerical |

### `GasBasin`

| Column | Type | Source | Example | Unit |
| --- | --- | --- | --- | --- |
| `id_gbas` | Integer | Generated ID | | |
| `name` | Text | Basin reserves: `Basin (1,2)`, matched to Production costs: `Basin` | `Bass` | |
| `reserves_2p` | Nullable real | Basin reserves: `2P` × 1,000,000, empty when AEMO gives a dash | 18,910,000 for Bass (`18.91`) | GJ |
| `resources_2c` | Real | Basin reserves: `2C (3)` × 1,000,000 | 135,400,000 for Bass (`135.4`) | GJ |
| `cprod_2p` | Nullable real | Production costs: `2P`, empty when AEMO gives a dash | `5.72` for Bass | |
| `cprod_2c` | Nullable real | Production costs: `2C` | `15.82` for Bass | |

### Gas area membership

`id_area` and `area_name` are lists, because a pipeline can cross a state border.
CSV files join the entries with `;`, so NGP has `6;1` and `Northern Territory;Queensland`, and Arrow files contain lists.
The areas are 1 QLD, 2 NSW, 3 VIC, 4 TAS, 5 SA, and 6 NT, and the first five are the regions of `Bus.id_area`.
The Northern Territory is only in the gas tables, because it is not part of the NEM.
`GasBasin` has no area, because AEMO's table of basins gives no location.
AEMO gives the location of the proposed Outer Harbor LNG terminal as `Outer Harbour, Adelaide`, which ParseISP reads as South Australia ([project operator](https://veniceenergy.com/outer-harbor-lng-project/)).

`id_area_from` and `id_area_to` give the direction of forward flow, which `fwcap`, `fwdir`, and `fwcvar` describe.
A pipeline inside one state has the same area in both columns.
For the seven pipelines that cross a state border, the direction label says where the gas flows to:

| Pipeline | Forward label | From → to | Basis |
| --- | --- | --- | --- |
| MSP | South | SA → NSW | Moomba-to-Sydney route; capacity `565 South` listed first |
| VNI | South | NSW → VIC | [APA VTS route: Wollert–Culcairn](https://www.aer.gov.au/system/files/2025-12/APA%20VTS%202028-32%20-%20Reference%20service%20proposal%20-%2027%20November%202025.pdf); capacity `195 South` listed first |
| SWQP | East | SA → QLD | Capacity `365 East` listed first; [APA: Wallumbilla–Moomba](https://www.apa.com.au/operations-and-projects/gas/gas-transmission/south-west-queensland-pipeline-swqp) |
| PCA | West | VIC → SA | Sole tariff `Western flow`; Port Campbell–Adelaide route |
| EGP | North | VIC → NSW | Sole tariff `Northern flow`; AEMO's location names Victoria and New South Wales |
| NGP | South-east | NT → QLD | Sole tariff `South-eastern flow`; [Jemena: Tennant Creek–Mount Isa](https://www.jemena.com.au/gas/pipelines/Northern-Gas-Pipeline/) |
| TGP | South | VIC → TAS | Sole tariff `Southern flow`; AEMO's location names Victoria and Tasmania |

The order of the areas in `id_area` is the order in AEMO's text, and not the direction of flow.
VNI has `[3, 2]`, but its forward flow of up to 195,000 GJ/day goes south from 2 to 3.
PCA has `[5, 3]`, and its forward flow goes from 3 to 5.

### Pipeline capacity, tariffs, and basins

AEMO writes the capacity of a pipeline in five ways, and ParseISP reads them as follows:

| Capacity cell | `fwcap` | `rvcap` | Example |
| --- | --- | --- | --- |
| Two labelled directions | First value | Second value | BWP `164 West`, `276 East` |
| One number | The number | The number | PCA `250` |
| Summer and winter values | Larger value | Larger value | EGP `362` |
| DDP segment with one direction | The value | `0` | DDP90 `Southern 155` |
| No clear capacity | Missing | Missing | Atlas `Commercial in confidence`; EO4 receipt points |

The worksheet does not say whether a single number is the capacity in one direction or in both, so ParseISP uses it for both.
EGP has 350 TJ per day in summer and 362 TJ per day in winter, and ParseISP uses the winter value for the whole year.
Forward is the first direction in the cell, and LMP and Mortlake have the words `forward` and `reverse` instead of a compass direction.
When the cell gives no direction, `fwdir` is the direction of the tariff, if the tariff has only one, and `rvdir` is empty.

`fwcvar` and `rvcvar` are AEMO's transmission tariffs, and the worksheet gives no unit for them.

> "The 2026 GSOO applies these tariffs as a flat rate over time, and does not consider tariff increases or decreases over the forecast horizon." (`Gas System Properties!B147`)

A tariff for both directions fills both columns.
Four names in the tariff table differ from the names in the pipeline table:

| Tariff | Pipelines |
| --- | --- |
| `AGP` | Amadeus Gas Pipeline ([AEMO's Transportation Service Point Register, section 19](https://www.aemo.com.au/-/media/files/gas/pipeline-capacity/2025/tsp-register-v111.pdf?la=en#page=81)) |
| `MAP` | `MAPS`, from Moomba to Adelaide |
| `DDP` | The three segments `DDP90`, `DDP133`, and `DDP134`, each with the full tariff |
| `DTS*`, one average tariff for the Victorian Declared Transmission System | `VNI`, `SWP`, and `LMP`, each with the full tariff ([AEMO's DWGM Technical Guide, section 1.6](https://aemo.com.au/-/media/files/gas/dwgm/dwgm-technical-guide.pdf?la=en)) |

!!! warning "Production costs are not fuel prices"
    `cprod_2p` and `cprod_2c` are costs per GJ of sales gas where it enters the transmission pipeline, so they leave out transport.
    AEMO says that "they are not intended to reflect gas sale prices, only the marginal cost of actually supplying the gas" (`Gas System Properties!B185`), so they do not replace the delivered price in `Generator.cfuel`.
    The worksheet gives no currency for them, and ParseISP copies the values as they are.

The production cost of Gunnedah comes from EnergyQuest, and the costs of the other nine basins come from Rystad Energy and earlier GSOO inputs.

`GasProcessing.basin` gives AEMO's label, and `id_gbas` is the row of `GasBasin` for that basin, even where the spelling differs, such as `Cooper Eromanga Basin` and `Cooper/Eromanga`.
AEMO gives the reserves and production costs of the Bowen and Surat basins together, in one row, so every plant in either basin has the `id_gbas` of `Bowen/Surat`.
The four proposed LNG regasification terminals have the label `N/A` and no `id_gbas`.

In `GasStorage`, `lmax` is the injection rate, `pmax` is the withdrawal rate, and `emax` is the gas that the facility can store.
Four cells of AEMO's table are not plain numbers, so the numeric columns are empty and the `_raw` columns give the text: the withdrawal rates of Dandenong (`87*`) and Moomba (`10-120`), and the storage capacities of Iona (`Up to a maximum of 24.4`) and HUGS (`Up to 3`).
The asterisk of Dandenong refers to AEMO's note that the storage "can supply up to 237 TJ/day for short periods of time, but that is non-firm supply and not able to be supported across a 24-hour period" (`Gas System Properties!B122`).
HUGS has an injection rate of 0.

### `GasOfftake` and `GasOfftake_limit_sched`

AEMO limits the gas that generators can use in a day:

> "A daily gas limit was determined for each zone, reflecting the capability for GPG to operate given gas supply, storage and pipeline capacity constraints, and considering the residential, commercial and industrial gas demand that exists or is forecast within these zones." ([2026 ISP Appendix A10, p. 15, note 17](https://www.aemo.com.au/-/media/files/major-publications/isp/2026/appendices/a10-gas-development-projections.pdf?rev=e204886dac1c4f01a471e239723fb054&sc_lang=en#page=15))

AEMO's PLEXOS models have a limit for 11 gas supply zones: Colongra, Gippsland, Gladstone, Kurri Kurri, Melbourne, Moomba, Newcastle, Northern, NQGP, Port Campbell, and Southern.
`GasOfftake` has one row for each generator in each zone, so a row has two IDs, `id_goft` for the zone (the gas offtake site) and `id_gen` for the generator.
`GasOfftake_limit_sched` gives the limit of each zone on each day.

A generator can be in several zones, and its gas then counts toward the limit of each one.
The units of the Colongra station, for example, are in the zones Colongra, Newcastle, and Southern.
The limits of different zones are therefore not separate supplies, and their sum counts some gas more than once.
Northern and Southern are "aggregate areas that may include multiple supply or pipeline zones" ([Appendix A10, p. 15, Table 2](https://www.aemo.com.au/-/media/files/major-publications/isp/2026/appendices/a10-gas-development-projections.pdf?rev=e204886dac1c4f01a471e239723fb054&sc_lang=en#page=15)), so Northern is not the Northern Territory.
The generators of each zone are the same in AEMO's models of the three scenarios.

| Column | Source | Type | Unit or example |
| --- | --- | --- | --- |
| `GasOfftake.id_goft` | ID of the zone, repeated for each of its generators | Integer | |
| `GasOfftake.name` | Name of the zone, as in the name of AEMO's trace file | Text | `Melbourne` |
| `GasOfftake.id_gen` | `Generator.id_gen` of a generator in the zone | Integer | Includes New Entrants with `n = 0` |
| `GasOfftake_limit_sched.id` | ID of the schedule row | Integer | |
| `GasOfftake_limit_sched.id_goft` | `GasOfftake.id_goft` | Integer | |
| `GasOfftake_limit_sched.scenario` | Scenario ID | Integer | Step Change = 2 |
| `GasOfftake_limit_sched.date` | `Year`, `Month`, and `Day` in AEMO's trace | DateTime | `2026-07-01T00:00:00` |
| `GasOfftake_limit_sched.value` | `Value` in AEMO's trace (TJ) × 1,000 | Real | 567,840 GJ for that day, Step Change Melbourne on 1 July 2026 (567.84 TJ) |

The limits count natural gas, and not MW.
A unit with a backup fuel counts only the natural gas that it burns, and the gas turbine and steam turbine rows of a combined-cycle station both count, each with its own `hrate`.
Every generator in `GasOfftake` has `fuel = Gas`.
The generators in the table below also burn gas, but AEMO's models give them no limit, which does not mean that their gas is unlimited:

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
let generators = ParseISP.read_table(dataset_root, "Generator"),
    offtake = ParseISP.read_table(dataset_root, "GasOfftake")

    gas = filter(row -> row.fuel == "Gas", generators)
    members = unique(offtake.id_gen)
    (
        (headers, body) -> DataFrame([
            header => [row[index] for row in body] for (index, header) in enumerate(headers)
        ])
    )(
        ["`id_gen`", "`name`", "`alias`"],
        [
            [string(row.id_gen), row.name, row.alias] for
            row in eachrow(filter(row -> !(row.id_gen in members), gas))
        ],
    )
end
````

```@raw html
</details>
```

| `id_gen` | `name` | `alias` |
|:--|:--|:--|
| 3 | Yarwun Cogen | YARWUN_1 |
| 184 | Brigalow GT | Kogan Gas |


!!! danger "One budget per day, not per interval"
    The limit applies to the natural gas that all generators of the zone use in the whole day.
    In Melbourne on 1 July 2026 in Step Change, their sum must be at most 567,840 GJ.
    Applying 567,840 GJ in each half-hour allows 48 times as much gas, and dividing it by 48 adds a half-hourly limit that AEMO does not have.

AEMO's trace gives only the date of each limit, so it does not say at which hour the gas day starts or how the gas can be used within the day.
AEMO publishes one file for each zone and scenario, `GPG_Limit_<scenario-token>__<gas-region>_GPG_Limit_TJ_5000_POE10.csv`, and only for reference year 5000 and POE10.

!!! note "One gas path for every weather year"
    ParseISP uses these limits for every `reftrace` and `poe`, so a study with a cold or still weather year has the same gas as any other.
    Differences between weather years therefore do not include a change in the gas that is available.

A build without `:Gas` in `assets` writes no gas schedule, but it still writes the static gas tables.
A limit applies to each day until the next row, so consecutive days with the same limit share one row, and a [daily GJ budget](../analyses/winter-energy-limits.md#Gas:-a-daily-budget-for-each-group-of-generators) stays a daily budget in an hourly or half-hourly model.
The gas trace has no value for 29 February 2048, so the limit of 28 February also applies on that day, 1,525,300 GJ for Melbourne in Step Change.

### Generator gas consumption

`Generator.hrate` is the IASR average heat rate in GJ/MWh, on an [as-generated](#Generator-auxiliary-load) and higher heating value (HHV) basis ([2024](../../isp2024/reference/sources/inputs_and_assumptions/heat-rates.md) and [2026 Heat rates worksheets](sources/inputs_and_assumptions/heat-rates.md), cell `B3`).
HHV includes the heat in the water vapour from combustion, and lower heating value (LHV) excludes it.
To convert a natural gas heat rate from LHV to HHV, multiply it by 1.107 ([Aurecon 2024, p. 18](../../../../../data/ISP26/pisp-reports/aurecon-2024-energy-technology-cost-technical-parameter-review-report.pdf#page=18)).

A generator that burns only natural gas uses on day `d`:

```text
Q[g, d] = hrate[g] × Σ_{t ∈ d} P[g, t] × Δt[t]        GJ = GJ/MWh × MW × h
```

`P` is generated power in MW and `Δt` the interval length in hours; drop `Δt` when output is in MWh.
Convert sent-out power to generated power with `aux`, the auxiliary load in percent of generation:

```text
P_generated[g, t] = P_sent_out[g, t] / (1 − aux[g] / 100)
```

!!! danger "Count each MWh once"
    - When `P` already covers all `n` units of a row, do not multiply by `n` again. Grouped rows share `hrate`, `aux`, and `fuel_backup`, so one rate fits every member.
    - CCGT gas-turbine and steam-turbine rows each have their own average `hrate`. Count each row's output once at its own rate; do not add a whole-plant output or set the steam row's gas use to zero.

!!! warning "Heat rates that change with output are not yet supported"
    `hrate` is currently one average value for every output level, so it underestimates the gas use of a generator at low output ([2025 ISP Methodology, p. 65](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=65)).
    The [Affine Heat rates](sources/inputs_and_assumptions/affine-heat-rates.md) worksheet gives the no-load and marginal heat rates, and [Operating cost](../tutorials/operating-cost.md) shows how to use them.

Only generation from natural gas counts toward the limits in `GasOfftake_limit_sched`.
A unit with a `fuel_backup` can burn that fuel instead, and the model decides how much of each fuel it uses.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
let generators = ParseISP.read_table(dataset_root, "Generator"),
    fmt = x -> string(round(x; digits = 4))

    example = only(eachrow(filter(row -> row.alias == "CG1", generators)))
    sent_out = example.hrate / (1 - example.aux / 100)
    ParseISPDocUtils.RawMarkdown(
        "For example, `CG1` ($(example.name)) has " *
        "`hrate = $(fmt(example.hrate))` GJ/MWh and `aux = $(fmt(example.aux))`. " *
        "One MWh generated uses $(fmt(example.hrate)) GJ of natural gas, and one MWh sent out uses " *
        "$(fmt(example.hrate)) / (1 − $(fmt(example.aux)) / 100) = $(fmt(sent_out)) GJ.",
    )
end
````

```@raw html
</details>
```

For example, `CG1` (Colongra) has `hrate = 11.2581` GJ/MWh and `aux = 0.8175`. One MWh generated uses 11.2581 GJ of natural gas, and one MWh sent out uses 11.2581 / (1 − 0.8175 / 100) = 11.3509 GJ.

## Generator auxiliary load

`Generator.aux` is the auxiliary load, the electricity that a station uses on site, in percent of generation, from the IASR `Auxiliary` sheet.
AEMO's demand does not include this electricity:

> "The demand profiles are on a “sent out” basis (rather than “as generated”), and auxiliary loads are subtracted off the gross generation before balancing loads at the node." ([2025 ISP Methodology, p. 40](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=40))

A model that uses generated power to meet the demand schedules therefore overstates the supply.
The power that meets demand is `P_sent_out = P_generated × (1 − aux / 100)`, and energy converts in the same way.
For example, 100 MW generated by a small new-entrant OCGT with `aux = 1.5` sends out 98.5 MW ([2026 Auxiliary worksheet](sources/inputs_and_assumptions/auxiliary.md#New-entrant-auxiliary-load), cells `G7:H7`).
A named unit has the rate that AEMO gives for that unit, and a New Entrant has the rate of its technology.

`pmax` is generated power. `hrate` and `co2` are on an as-generated basis (per MWh generated), and `cvom` is on a sent-out basis (per MWh sent out).
`cvar` is the IASR short-run marginal cost, `cfuel × hrate + cvom`, which adds an as-generated fuel cost to a sent-out `cvom` without considering auxiliary load.
On a sent-out basis, the variable cost is `cfuel × hrate / (1 − aux / 100) + cvom` in `$/MWh`.
[Operating cost from generated and sent-out energy](../tutorials/operating-cost.md) shows the calculation for one unit.

!!! note "2024 and 2026 bases"
    The [2024 Auxiliary worksheet](../../isp2024/reference/sources/inputs_and_assumptions/auxiliary.md) labels its rates as a percentage of nameplate capacity, and the [2026 Auxiliary worksheet](sources/inputs_and_assumptions/auxiliary.md) as a percentage of generation.
    Both released PLEXOS models use them as Generator `Aux Incr`, the auxiliary use per unit of generation, so apply them to generated power in either edition.
    AEMO describes the conversion in the [2023 ISP Methodology, p. 39](../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=39) and [2025 ISP Methodology, p. 40](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=40).
    The summary worksheets in both workbooks label the heat rate `HHV s.o.` (higher heating value, sent out), but copy it unchanged from the `Heat rates` worksheet, which labels it `as-gen` (as generated) in cell `B3`. The labels are in `Existing Gen Data Summary!O10` and `New Entrant Data Summary!T9` for 2024, and in `Existing Gen Data Summary!AL10` and `New Entrant Data Summary!AM9` for 2026.

### Wind and utility-scale solar

AEMO's PLEXOS models use the wind and solar traces as the `Rating` of a generator, which is the power available for dispatch, and subtract the auxiliary load (`Aux Incr`) from the power that it generates.
The wind and solar rows of `Generator_pmax_sched` are therefore also an upper limit on generated power.
For example, 100 MW of wind at a capacity factor of 0.5 generates up to 50 MW, and with `aux = 3` it sends out 48.5 MW, or 38.8 MW when it is curtailed to 40 MW.
Dispatch results that are already sent out need no conversion.
AEMO's instructions for the models do not say how the traces of single farms are adjusted for metering and losses ([2024 ISP PLEXOS Model Instructions](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=1) and [2026 ISP PLEXOS Model Instructions, Table 2](../../../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=7)).

The wind rows have AEMO's rate for new onshore wind, 3%, and the utility-scale solar rows have the rate for new large-scale solar, 2.9%.
ParseISP uses the new-entrant rates because new capacity outgrows the existing farms over the planning horizon.
A row has one rate for its whole subregion, so the rate also applies to existing farms, for which the worksheet gives 0.891% (wind) and 0.374% (solar), and to offshore wind, whose own new-entrant rate is 4%.
See the [2026 Auxiliary worksheet](sources/inputs_and_assumptions/auxiliary.md) for the named and new-entrant rates.

### Rooftop PV and small embedded solar

Rooftop PV has `aux = 0`, because the IASR gives no rate for it.
AEMO's 2026 Step Change model does the same: its generators for rooftop PV and small non-scheduled PV (PVNSG) have the `PV_TOT` trace as their rating and no `Aux Incr`.
AEMO defines `PV_TOT` as the generation of both:

> "Contains half hourly regional generation traces for all embedded PV, including rooftop PV and PVNSG." ([Electricity Demand Forecasting Methodology, p. 64](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64))

The definition does not say that auxiliary load or the owner's own use is subtracted.
The 2.9% that the worksheet gives for Distributed Resources Solar applies to the distributed solar candidates, which are in the utility-scale solar rows.

!!! danger "Count embedded PV once"
    The [rooftop PV generators](../tutorials/rooftop-pv-generators.md) belong with a demand from which PV is not subtracted, such as `Demand_load` or `Demand_load_modelling`.
    With a demand that is already reduced by PV, such as AEMO's `OPSO`, the same generation counts twice.

## Main columns of the static tables

The inventory above lists every static column, and the tables below define the main ones.

Static `capacity` and `pmax` are the same whichever years a build covers.
For an existing unit with seasonal ratings, static `pmax` is the highest of AEMO's ratings for FY2026–27 (Summer Peak, Summer Typical, and Winter 2026).
AEMO uses the nameplate power for operating costs and the seasonal ratings for dispatch, so `pmax` can be higher or lower than `capacity`.

For [named generators and storage](../../../concepts.md#Existing,-committed,-anticipated,-and-New-Entrant-assets), static `n` counts the units that the IASR lists as existing.
Committed, anticipated, and additional projects therefore have static `n = 0`, even in a build for years after their commissioning.
The number of units on a date is the latest value of `Generator_n_sched` or `ESS_n_sched` on or before that date, in the same scenario, or static `n` where there is no such value.

!!! danger "Resource adequacy studies"
    A resource adequacy study needs `Generator_pmax_sched` and `ESS_pmax_sched`, which give the available power in each interval and are 0 before commissioning.
    `Generator_capacity_sched` and `ESS_capacity_sched` give the installed power of one unit, so the installed power of a row is this value × its number of units.
    When only some of the units in a thermal row retire, only the number of units changes.
    Coordinated customer storage has no rows in `ESS_capacity_sched`, and its power is in `ESS_pmax_sched`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
# Core field meanings for each 2026 ISP static table.
AREA_ID_TEXT =
    let areas = sort(
            unique([
                (row.nem_region, row.id_area) for row in ParseISP.ISP26_BUS_CONVENTION
            ]);
            by = last,
        )
        labels = ["`$(id)` $(area)" for (area, id) in areas]
        join(labels[1:(end-1)], ", ") * ", and " * labels[end]
    end
static_columns =
    Dict(row.output_table => split(row.columns, ", ") for row in eachrow(static_tables))

FIELD_MEANINGS = Dict(
    "Bus" => [
        "id_bus" => "Bus ID.",
        "active" => "Whether a model uses the row; `true` in every row.",
        "id_area" => "NEM region: $(AREA_ID_TEXT).",
        "ref" => "`true` for the bus that contains its region's [reference node](../../../editions/output-data-model.md#Reference-nodes).",
    ],
    "Demand" => [
        "id_dem" => "Demand ID.",
        "load_" => "Always 0, because the demand schedules give the load.",
        "id_bus" => "Connected bus.",
        "active" => "Whether a model uses the row; `true` in every row.",
        "controllable" => "`true` when `DER` rows can reduce the load. It is `true` in every row.",
        "voll" => "Value of lost load in `\$/MWh`, set to the value of customer reliability that AEMO uses for the region of the bus ([details](../../../editions/output-data-model.md#Value-of-lost-load)).",
        "price_cap" => "NEM market price cap in `\$/MWh`, with the same value in every row ([details](../../../editions/output-data-model.md#Value-of-lost-load)).",
        "icl" => "`true` for the demand row of each region's reference-node bus. `Demand_icl_poe<poe>_sched` has values for these rows only.",
    ],
    "DER" => [
        "id_der" => "DER ID.",
        "name" => "Name of the row, such as `DEM_SQ_DSP_BAND1` or `DEM_SQ_EV`.",
        "tech" => "`DSP` for demand-side participation, or `EV` for EV charging that can be reduced.",
        "id_dem" => "Demand row that the reduction applies to.",
        "active" => "Whether a model uses the row; `true` in every row.",
        "capacity" => "Always 0, because `DER_pred_sched` gives the MW.",
        "reduct" => "`true` when the row reduces demand. It is `true` in every row.",
        "pred_max" => "Always 0, because `DER_pred_sched` gives the MW.",
        "cost_red" => "Cost of the reduction in `\$/MWh`.",
    ],
    "ESS" => [
        "id_ess" => "Storage ID.",
        "tech" => "`BESS` for a battery or coordinated customer storage, or `PS` for pumped hydro.",
        "type" => "Duration class: `SHALLOW`, `MEDIUM`, or `DEEP`.",
        "capacity" => "Installed discharging power of one unit in MW. Pumped hydro can have a higher charging power, `lmax`.",
        "investment" => "`true` for a New Entrant, whose size and timing an investment model may choose.",
        "active" => "Whether a model uses the row; `true` in every row.",
        "id_bus" => "Connected bus.",
        "ch_eff" => "Charging efficiency, as a fraction.",
        "dch_eff" => "Discharging efficiency, as a fraction.",
        "eini" => "Initial stored energy, in percent of `emax`.",
        "emin" => "Minimum stored energy, in percent of `emax`.",
        "emax" => "Maximum stored energy in MWh.",
        "emax_nom" => "Energy in MWh when new, before the average loss from ageing: 0 for New Entrant batteries (whose energy is in the schedules) and empty for all other storage.",
        "emax_derating_ann" => "Share of the energy that a New Entrant battery loses each year, as a fraction. It is empty for all other storage.",
        "emax_derating_const" => "Average loss of a New Entrant battery over its life, as a fraction, so `emax = emax_nom × (1 - emax_derating_const)`. It is empty for all other storage.",
        "pmin" => "Minimum discharging power of one unit in MW, which is 0 in every row.",
        "pmax" => "Available discharging power of one unit in MW. Units that have no rating or are not built yet have their installed discharging power.",
        "lmin" => "Minimum charging power of one unit in MW, which is 0 in every row.",
        "lmax" => "Maximum charging power of one unit in MW.",
        "fullout" => "Full forced-outage rate, as a fraction of time.",
        "partialout" => "Partial forced-outage rate, which is 0 in every row.",
        "mttrfull" => "Mean time to repair a full outage, in hours.",
        "mttrpart" => "Mean time to repair a partial outage, in hours.",
        "n" => "Number of existing units. Named storage that is not in service yet has 0. New Entrants and coordinated customer storage have 1, even at 0 MW.",
        "ffr" => "Fast frequency response flag.",
        "pfr" => "Primary frequency response flag.",
        "res2" => "Secondary reserve flag.",
        "res3" => "Tertiary or regulation reserve flag.",
        "powerfactor" => "Power factor: 0.85 for pumped hydro and 1 for batteries.",
        "contingency" => "Contingency flag, which is `false` in every row.",
    ],
    "Generator" => [
        "id_gen" => "Generator ID.",
        "fuel" => "Fuel category.",
        "fuel_backup" => "List of fuels that the unit can burn instead of `fuel`, empty when there is none. The gas limits in `GasOfftake_limit_sched` count natural gas only, and no table limits the liquid fuel.",
        "tech" => "Technology, such as `OCGT`.",
        "type" => "Kind of plant, such as `CCGT-GT` for the gas turbine of a combined-cycle station ([`tech` and `type` of gas and steam generators](../../../editions/output-data-model.md#Gas-and-steam-generators)).",
        "forate" => "Calculated from `fullout`, `partialout`, and `derate`. It is 1 for a generator without outages, so it is not an outage rate.",
        "fullout" => "Full forced-outage rate, as a fraction of time.",
        "partialout" => "Partial forced-outage rate, as a fraction of time.",
        "derate" => "Capacity lost in a partial outage, as a fraction of the rating. With `0.2`, 80% is left.",
        "mttrfull" => "Mean time to repair a full outage, in hours.",
        "mttrpart" => "Mean time to repair a partial outage, in hours.",
        "id_bus" => "Connected bus.",
        "capacity" => "Installed nameplate power per unit in MW (IASR `Maximum capacity` sheet for named generators).",
        "pmin" => "Minimum output per unit in MW.",
        "pmax" => "Available output per unit in MW. Units that have no rating or are not built yet have their nameplate power.",
        "rup" => "Ramp-up rate in MW/min. A rate of 9999 does not limit the output.",
        "rdw" => "Ramp-down rate in MW/min. A rate of 9999 does not limit the output.",
        "investment" => "`true` for a New Entrant, whose size and timing an investment model may choose. The wind and utility-scale solar rows have `false`, although they include New Entrant farms.",
        "active" => "Whether a model uses the row; `true` in every row.",
        "cvar" => "Variable cost in `\$/MWh` (`cfuel × hrate + cvom`), not considering [auxiliary load](#Generator-auxiliary-load).",
        "cfuel" => "Fuel price in `\$/GJ`, [the same for all scenarios and years](../../../assumptions.md#Fuel-prices-and-emissions).",
        "cvom" => "Variable operation and maintenance cost in `\$/MWh`, [sent-out basis](#Generator-auxiliary-load).",
        "cfom" => "Fixed operation and maintenance cost in `\$/MW/yr`.",
        "co2" => "Scope 1 emissions intensity in kg CO₂-e/MWh, [the same for all scenarios and years](../../../assumptions.md#Fuel-prices-and-emissions), [as-generated basis](#Generator-auxiliary-load).",
        "hrate" => "Heat rate in GJ/MWh, [higher heating value (HHV)](#Generator-gas-consumption), [as-generated basis](#Generator-auxiliary-load).",
        "aux" => "[Auxiliary load](#Generator-auxiliary-load) in percent of generation.",
        "pfrmax" => "Power for frequency response in MW. ParseISP sets it to 10% of `capacity`, and to 0 for wind, solar, and rooftop PV.",
        "ffr" => "Fast frequency response flag.",
        "pfr" => "Primary frequency response flag.",
        "res2" => "Secondary reserve flag.",
        "res3" => "Tertiary or regulation reserve flag.",
        "n" => "Number of existing units. Named units that are not in service yet and thermal New Entrants have 0. Each wind, solar, or rooftop PV row has 1, because it is the total of one subregion.",
        "down_time" => "Minimum down time in hours, with the same value as `up_time` in every row.",
        "up_time" => "Minimum up time in hours, from [AEMO's 2024 and 2019 workbooks](../../../editions/isp2026-preprocessing.md). Every New Entrant has 0, which sets no minimum time.",
        "start_up_cost" => "Cost of one start in dollars. For coal, ParseISP uses `4 × cvar × capacity`, the variable cost of four hours at full output. All other generators have 0.",
        "shut_down_cost" => "Shutdown cost in dollars, which is 0 in every row.",
        "start_up_time" => "Startup time in hours, which is 0 in every row.",
        "shut_down_time" => "Shutdown time in hours, which is 0 in every row.",
        "emax" => "Maximum stored energy per unit in MWh for hydro, and 0 for all other generators ([how it is filled](hydro-storage-and-cascades.md#How-Generator.emax-is-filled)).",
        "powerfactor" => "Power factor: 1 for wind, solar, and rooftop PV, and 0.85 for all other generators.",
        "contingency" => "Contingency flag, which is `false` for wind, solar, and rooftop PV, and `true` for all other generators.",
    ],
    "Line" => [
        "id_lin" => "Line ID.",
        "tech" => "`AC` or `DC`.",
        "capacity" => "The larger of `fwcap` and `rvcap`, in MW.",
        "id_bus_from" => "[Bus where forward flow starts](../analyses/network-map.md#Line-endpoint-coordinates).",
        "id_bus_to" => "Bus where forward flow ends.",
        "investment" => "`true` for an option that a study may choose to build, and `false` for existing corridors and committed or anticipated projects.",
        "active" => "Whether a model uses the row; `true` in every row.",
        "fwcap" => "[Maximum transfer](sources/inputs_and_assumptions/network-capability.md#Flow-path-transfer-capability) from `id_bus_from` to `id_bus_to` in MW. An option has its full rating here, and `Line_fwcap_sched` gives 0 until it is built.",
        "rvcap" => "Maximum transfer from `id_bus_to` to `id_bus_from` in MW, with the same rule for options.",
        "fullout" => "[Unplanned full-outage rate](sources/inputs_and_assumptions/transmission-reliability.md#Transmission-unplanned-outage-rates) of one credible contingency, as a fraction of time.",
        "mttrfull" => "Mean time to repair after the contingency, in hours.",
        "n" => "1 in every row, because `fwcap` and `rvcap` are the limits of the whole corridor or option.",
        "n_tl" => "Number of parallel transmission lines that cross the boundary between the two subregions ([counting rules](#Line-and-circuit-counts)).",
        "n_cir" => "Number of parallel circuits on those lines ([counting rules](#Line-and-circuit-counts)).",
    ],
    "EVVPP" => [
        "id_evvpp" => "Coordinated EV charging ID.",
        "name" => "`EVVPP_<subregion>`, one row per bus.",
        "id_bus" => "Charging bus.",
        "active" => "Whether a model uses the row; `true` in every row.",
        "lmax" => "Always 0, because `EVVPP_lmax_sched` gives the power limit in MW.",
        "energy" => "Always 0, because `EVVPP_energy_sched` gives the energy in MWh.",
    ],
    "Electrolyser" => [
        "id_ely" => "Electrolyser ID.",
        "name" => "`Purchaser` name in the 2026 ISP PLEXOS models.",
        "type" => "`DOMESTIC` or `COMMODITIES` for a flexible electrolyser that makes hydrogen for domestic use or for green commodities, and `BASELOAD` for the constant load of the rest of the plant.",
        "id_bus" => "Bus that supplies the electrolyser.",
        "id_rez" => "Renewable energy zone, such as `N3`.",
        "id_hdem" => "Hydrogen demand that a flexible electrolyser serves. The electrolysers with the same ID serve it together, and baseload rows have no value.",
    ],
)

function field_glossary(table)
    haskey(static_columns, table) || error("unknown static table `$table`")
    live = Set(static_columns[table])
    rows = Vector{String}[]
    for (field, meaning) in FIELD_MEANINGS[table]
        field in live || error("`$table.$field` is documented but is not a column")
        push!(rows, ["`$field`", meaning])
    end
    (
        (headers, body) -> DataFrame([
            header => [row[index] for row in body] for (index, header) in enumerate(headers)
        ])
    )(
        ["Field", "Meaning"],
        rows,
    )
end
````

```@raw html
</details>
```

### `Bus`

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
field_glossary("Bus")
````

```@raw html
</details>
```

| Field | Meaning |
|:--|:--|
| `id_bus` | Bus ID. |
| `active` | Whether a model uses the row; `true` in every row. |
| `id_area` | NEM region: `1` QLD, `2` NSW, `3` VIC, `4` TAS, and `5` SA. |
| `ref` | `true` for the bus that contains its region's [reference node](../../../editions/output-data-model.md#Reference-nodes). |


### `Demand`

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
field_glossary("Demand")
````

```@raw html
</details>
```

| Field | Meaning |
|:--|:--|
| `id_dem` | Demand ID. |
| `load_` | Always 0, because the demand schedules give the load. |
| `id_bus` | Connected bus. |
| `active` | Whether a model uses the row; `true` in every row. |
| `controllable` | `true` when `DER` rows can reduce the load. It is `true` in every row. |
| `voll` | Value of lost load in `$/MWh`, set to the value of customer reliability that AEMO uses for the region of the bus ([details](../../../editions/output-data-model.md#Value-of-lost-load)). |
| `price_cap` | NEM market price cap in `$/MWh`, with the same value in every row ([details](../../../editions/output-data-model.md#Value-of-lost-load)). |
| `icl` | `true` for the demand row of each region's reference-node bus. `Demand_icl_poe<poe>_sched` has values for these rows only. |


### `DER`

[2026 ISP: Demand reductions in `DER`](../../../editions/isp2026-der.md) explains the DSP and EV rows and how a model uses them.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
field_glossary("DER")
````

```@raw html
</details>
```

| Field | Meaning |
|:--|:--|
| `id_der` | DER ID. |
| `name` | Name of the row, such as `DEM_SQ_DSP_BAND1` or `DEM_SQ_EV`. |
| `tech` | `DSP` for demand-side participation, or `EV` for EV charging that can be reduced. |
| `id_dem` | Demand row that the reduction applies to. |
| `active` | Whether a model uses the row; `true` in every row. |
| `capacity` | Always 0, because `DER_pred_sched` gives the MW. |
| `reduct` | `true` when the row reduces demand. It is `true` in every row. |
| `pred_max` | Always 0, because `DER_pred_sched` gives the MW. |
| `cost_red` | Cost of the reduction in `$/MWh`. |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
let der = ParseISP.read_table(dataset_root, "DER")
    response = der.cost_red[endswith.(der.name, "_DSP_BANDRR")]
    ev = der.cost_red[der.tech .== "EV"]
    price = only(unique(vcat(response, ev)))
    ParseISPDocUtils.RawMarkdown(
        "The $(length(response)) regional reliability response rows and $(length(ev)) " *
        "subregional EV rows share a `cost_red` of $(Int(price)) AUD/MWh.",
    )
end
````

```@raw html
</details>
```

The 5 regional reliability response rows and 15 subregional EV rows share a `cost_red` of 43060 AUD/MWh.

### `ESS`

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
field_glossary("ESS")
````

```@raw html
</details>
```

| Field | Meaning |
|:--|:--|
| `id_ess` | Storage ID. |
| `tech` | `BESS` for a battery or coordinated customer storage, or `PS` for pumped hydro. |
| `type` | Duration class: `SHALLOW`, `MEDIUM`, or `DEEP`. |
| `capacity` | Installed discharging power of one unit in MW. Pumped hydro can have a higher charging power, `lmax`. |
| `investment` | `true` for a New Entrant, whose size and timing an investment model may choose. |
| `active` | Whether a model uses the row; `true` in every row. |
| `id_bus` | Connected bus. |
| `ch_eff` | Charging efficiency, as a fraction. |
| `dch_eff` | Discharging efficiency, as a fraction. |
| `eini` | Initial stored energy, in percent of `emax`. |
| `emin` | Minimum stored energy, in percent of `emax`. |
| `emax` | Maximum stored energy in MWh. |
| `emax_nom` | Energy in MWh when new, before the average loss from ageing: 0 for New Entrant batteries (whose energy is in the schedules) and empty for all other storage. |
| `emax_derating_ann` | Share of the energy that a New Entrant battery loses each year, as a fraction. It is empty for all other storage. |
| `emax_derating_const` | Average loss of a New Entrant battery over its life, as a fraction, so `emax = emax_nom × (1 - emax_derating_const)`. It is empty for all other storage. |
| `pmin` | Minimum discharging power of one unit in MW, which is 0 in every row. |
| `pmax` | Available discharging power of one unit in MW. Units that have no rating or are not built yet have their installed discharging power. |
| `lmin` | Minimum charging power of one unit in MW, which is 0 in every row. |
| `lmax` | Maximum charging power of one unit in MW. |
| `fullout` | Full forced-outage rate, as a fraction of time. |
| `partialout` | Partial forced-outage rate, which is 0 in every row. |
| `mttrfull` | Mean time to repair a full outage, in hours. |
| `mttrpart` | Mean time to repair a partial outage, in hours. |
| `n` | Number of existing units. Named storage that is not in service yet has 0. New Entrants and coordinated customer storage have 1, even at 0 MW. |
| `ffr` | Fast frequency response flag. |
| `pfr` | Primary frequency response flag. |
| `res2` | Secondary reserve flag. |
| `res3` | Tertiary or regulation reserve flag. |
| `powerfactor` | Power factor: 0.85 for pumped hydro and 1 for batteries. |
| `contingency` | Contingency flag, which is `false` in every row. |


#### Generic BESS energy derating

Batteries lose energy capacity as they age, and `ESS_emax_sched` already gives the average energy of a New Entrant battery over its life.
The static `emax` and `emax_nom` of these batteries are 0.
On each date, their energy without ageing is `ESS_capacity_sched` × duration.
`emax_derating_const` is the reduction from this energy to the average, and `emax_derating_ann` is the loss in each year, which no schedule applies.
[Domain concepts](../../../concepts.md#Named-BESS-and-generic-new-entrant-storage) gives an example with numbers.
The loss in each year comes from the `Annual degradation` column of the [Storage properties](sources/inputs_and_assumptions/storage-properties.md) worksheet.
The reduction to the average comes from the [2025 Inputs, Assumptions and Scenarios Report, p. 143](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=143), and AEMO's 2026 PLEXOS model has the same reduction.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
ParseISPDocUtils.bess_derating_table(ParseISP._ISP26_NEW_ENTRANT_BESS_ENERGY_CONTRACT)
````

```@raw html
</details>
```

| Duration | Annual degradation | Constant reduction | Effective fraction |
| ---: | ---: | ---: | ---: |
| 1 h | 0.018 fraction/year | 0.18 | 0.82 |
| 2 h | 0.018 fraction/year | 0.18 | 0.82 |
| 4 h | 0.014 fraction/year | 0.14 | 0.86 |
| 8 h | 0.012 fraction/year | 0.12 | 0.88 |

### `Generator`

To calculate fuel use, emissions, and variable cost from these columns, see [Operating cost from generated and sent-out energy](../tutorials/operating-cost.md).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
field_glossary("Generator")
````

```@raw html
</details>
```

| Field | Meaning |
|:--|:--|
| `id_gen` | Generator ID. |
| `fuel` | Fuel category. |
| `fuel_backup` | List of fuels that the unit can burn instead of `fuel`, empty when there is none. The gas limits in `GasOfftake_limit_sched` count natural gas only, and no table limits the liquid fuel. |
| `tech` | Technology, such as `OCGT`. |
| `type` | Kind of plant, such as `CCGT-GT` for the gas turbine of a combined-cycle station ([`tech` and `type` of gas and steam generators](../../../editions/output-data-model.md#Gas-and-steam-generators)). |
| `forate` | Calculated from `fullout`, `partialout`, and `derate`. It is 1 for a generator without outages, so it is not an outage rate. |
| `fullout` | Full forced-outage rate, as a fraction of time. |
| `partialout` | Partial forced-outage rate, as a fraction of time. |
| `derate` | Capacity lost in a partial outage, as a fraction of the rating. With `0.2`, 80% is left. |
| `mttrfull` | Mean time to repair a full outage, in hours. |
| `mttrpart` | Mean time to repair a partial outage, in hours. |
| `id_bus` | Connected bus. |
| `capacity` | Installed nameplate power per unit in MW (IASR `Maximum capacity` sheet for named generators). |
| `pmin` | Minimum output per unit in MW. |
| `pmax` | Available output per unit in MW. Units that have no rating or are not built yet have their nameplate power. |
| `rup` | Ramp-up rate in MW/min. A rate of 9999 does not limit the output. |
| `rdw` | Ramp-down rate in MW/min. A rate of 9999 does not limit the output. |
| `investment` | `true` for a New Entrant, whose size and timing an investment model may choose. The wind and utility-scale solar rows have `false`, although they include New Entrant farms. |
| `active` | Whether a model uses the row; `true` in every row. |
| `cvar` | Variable cost in `$/MWh` (`cfuel × hrate + cvom`), not considering [auxiliary load](#Generator-auxiliary-load). |
| `cfuel` | Fuel price in `$/GJ`, [the same for all scenarios and years](../../../assumptions.md#Fuel-prices-and-emissions). |
| `cvom` | Variable operation and maintenance cost in `$/MWh`, [sent-out basis](#Generator-auxiliary-load). |
| `cfom` | Fixed operation and maintenance cost in `$/MW/yr`. |
| `co2` | Scope 1 emissions intensity in kg CO₂-e/MWh, [the same for all scenarios and years](../../../assumptions.md#Fuel-prices-and-emissions), [as-generated basis](#Generator-auxiliary-load). |
| `hrate` | Heat rate in GJ/MWh, [higher heating value (HHV)](#Generator-gas-consumption), [as-generated basis](#Generator-auxiliary-load). |
| `aux` | [Auxiliary load](#Generator-auxiliary-load) in percent of generation. |
| `pfrmax` | Power for frequency response in MW. ParseISP sets it to 10% of `capacity`, and to 0 for wind, solar, and rooftop PV. |
| `ffr` | Fast frequency response flag. |
| `pfr` | Primary frequency response flag. |
| `res2` | Secondary reserve flag. |
| `res3` | Tertiary or regulation reserve flag. |
| `n` | Number of existing units. Named units that are not in service yet and thermal New Entrants have 0. Each wind, solar, or rooftop PV row has 1, because it is the total of one subregion. |
| `down_time` | Minimum down time in hours, with the same value as `up_time` in every row. |
| `up_time` | Minimum up time in hours, from [AEMO's 2024 and 2019 workbooks](../../../editions/isp2026-preprocessing.md). Every New Entrant has 0, which sets no minimum time. |
| `start_up_cost` | Cost of one start in dollars. For coal, ParseISP uses `4 × cvar × capacity`, the variable cost of four hours at full output. All other generators have 0. |
| `shut_down_cost` | Shutdown cost in dollars, which is 0 in every row. |
| `start_up_time` | Startup time in hours, which is 0 in every row. |
| `shut_down_time` | Shutdown time in hours, which is 0 in every row. |
| `emax` | Maximum stored energy per unit in MWh for hydro, and 0 for all other generators ([how it is filled](hydro-storage-and-cascades.md#How-Generator.emax-is-filled)). |
| `powerfactor` | Power factor: 1 for wind, solar, and rooftop PV, and 0.85 for all other generators. |
| `contingency` | Contingency flag, which is `false` for wind, solar, and rooftop PV, and `true` for all other generators. |


### `Line`

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
field_glossary("Line")
````

```@raw html
</details>
```

| Field | Meaning |
|:--|:--|
| `id_lin` | Line ID. |
| `tech` | `AC` or `DC`. |
| `capacity` | The larger of `fwcap` and `rvcap`, in MW. |
| `id_bus_from` | [Bus where forward flow starts](../analyses/network-map.md#Line-endpoint-coordinates). |
| `id_bus_to` | Bus where forward flow ends. |
| `investment` | `true` for an option that a study may choose to build, and `false` for existing corridors and committed or anticipated projects. |
| `active` | Whether a model uses the row; `true` in every row. |
| `fwcap` | [Maximum transfer](sources/inputs_and_assumptions/network-capability.md#Flow-path-transfer-capability) from `id_bus_from` to `id_bus_to` in MW. An option has its full rating here, and `Line_fwcap_sched` gives 0 until it is built. |
| `rvcap` | Maximum transfer from `id_bus_to` to `id_bus_from` in MW, with the same rule for options. |
| `fullout` | [Unplanned full-outage rate](sources/inputs_and_assumptions/transmission-reliability.md#Transmission-unplanned-outage-rates) of one credible contingency, as a fraction of time. |
| `mttrfull` | Mean time to repair after the contingency, in hours. |
| `n` | 1 in every row, because `fwcap` and `rvcap` are the limits of the whole corridor or option. |
| `n_tl` | Number of parallel transmission lines that cross the boundary between the two subregions ([counting rules](#Line-and-circuit-counts)). |
| `n_cir` | Number of parallel circuits on those lines ([counting rules](#Line-and-circuit-counts)). |


#### Line and circuit counts

`n_tl` and `n_cir` count the parallel lines and circuits that cross the boundary between two subregions.

For an existing corridor, they count the lines that AEMO lists for the flow path in the IASR [Network representation](sources/inputs_and_assumptions/network-representation.md#Sub-regional-flow-path-representation) table `Network representation!B5:C22`, except the Singleton-Rothbury 132 kV circuit on CNSW-SNW, which AEMO marks as normally open.
For an augmentation option, they count the lines that the option adds across the boundary, less those that it removes, according to its `Augmentation description` in the [Flow path augmentation options](sources/inputs_and_assumptions/flow-path-augmentation-options.md) table `Flow path augmentation options!B11:Q127`.
The count of a corridor on a date is therefore its own count plus the counts of the options built on it.
A count can be negative: CQ-NQ Option 4 replaces two crossing single-circuit lines with one double-circuit line, so its `n_tl` is -1.

- **Lines of committed projects:** AEMO marks the Sydenham-Bulgana 500 kV line as "-post" Western Renewables Link, so it joins the counts on the commissioning date of that project. AEMO lists no HumeLink line for SNSW-CNSW, so ParseISP adds HumeLink's two crossing circuits, Maragle-Bannaby and Gugaa-Bannaby, on its commissioning date. `Line_n_tl_sched` and `Line_n_cir_sched` give both changes.
- **Routes:** a route built in sections counts once. Work inside one subregion, transformers, and reactive plant add no line.
- **Circuits:** AEMO gives the number of circuits beside each existing line, as in "(2 circuits)". A double-circuit or DCST line of an option has two circuits, and a single-circuit or SCST line has one. An option that strings a circuit on existing towers, or rebuilds a crossing single-circuit line as a double circuit, adds one circuit.
- **HVDC links:** an HVDC cable or link is one line with one circuit.

`n_cir` is empty where the description does not give the number of circuits.

### `EVVPP`

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
field_glossary("EVVPP")
````

```@raw html
</details>
```

| Field | Meaning |
|:--|:--|
| `id_evvpp` | Coordinated EV charging ID. |
| `name` | `EVVPP_<subregion>`, one row per bus. |
| `id_bus` | Charging bus. |
| `active` | Whether a model uses the row; `true` in every row. |
| `lmax` | Always 0, because `EVVPP_lmax_sched` gives the power limit in MW. |
| `energy` | Always 0, because `EVVPP_energy_sched` gives the energy in MWh. |


### `Electrolyser`

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
field_glossary("Electrolyser")
````

```@raw html
</details>
```

| Field | Meaning |
|:--|:--|
| `id_ely` | Electrolyser ID. |
| `name` | `Purchaser` name in the 2026 ISP PLEXOS models. |
| `type` | `DOMESTIC` or `COMMODITIES` for a flexible electrolyser that makes hydrogen for domestic use or for green commodities, and `BASELOAD` for the constant load of the rest of the plant. |
| `id_bus` | Bus that supplies the electrolyser. |
| `id_rez` | Renewable energy zone, such as `N3`. |
| `id_hdem` | Hydrogen demand that a flexible electrolyser serves. The electrolysers with the same ID serve it together, and baseload rows have no value. |


[Output data model](../../../editions/output-data-model.md#Electrolysers-and-arc-furnaces) explains how a model uses the `Electrolyser` schedules.

## Using the output tables

- The ID columns connect the tables, and the order of the rows has no meaning.
- To get a value on a date, select the scenario, take the latest schedule row of the asset on or before that date, and use it in place of the static column that it replaces ([Joining schedules to static tables](../tutorials/joining-schedules-to-static-tables.md)).
- Where a schedule has no row for the asset, the static value applies, except for the installed power of coordinated customer storage, which is in `ESS_pmax_sched` and not in `ESS_capacity_sched`.
- Every schedule has `scenario` and `date` in its key, even when a file contains only one scenario.
- Power, transfer limits, and hydro inflow are in MW. The energy of storage, EV charging, and electrolysers is in MWh, gas is in GJ, and the energy of data centres is in TWh. The schedules of units, lines, and circuits give counts.

!!! danger "Solar and wind availability"
    The capacity factor of solar and wind is the output divided by the capacity in `Generator_capacity_sched`.
    Static `Generator.pmax` gives the wrong capacity factor, because it leaves out solar and wind farms built later, and gives rooftop PV for only one scenario and one year ([Assumptions and scope](@ref)).
