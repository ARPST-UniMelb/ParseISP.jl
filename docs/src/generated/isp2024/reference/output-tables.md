```@meta
EditURL = "../../../../literate/isp2024/reference/output_tables.jl"
```

# 2024 ISP: Output tables

ParseISP writes two kinds of table: static tables, which list the assets, and schedules, which give the values that change with the scenario and the date.
This page lists the tables and columns of the 2024 ISP and defines the main columns.
[Domain concepts](../../../concepts.md) explains what the rows represent, and the [2024 ISP overview](../../../editions/isp2024.md#Output-conventions) gives the differences from the 2026 ISP.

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
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")

include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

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
                primary_id = isempty(id_columns) ? "" : first(id_columns),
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
````

```@raw html
</details>
```

## Static asset tables

The primary ID identifies a row, and the relationship IDs connect it to rows of other tables.
For example, `Generator.id_bus` is the `id_bus` of a row in `Bus`.
`id_area` is a NEM region and has no table of its own.
The container field is the name of the table in ParseISP's Julia objects, `ParseISPtimeStatic` for the static tables and `ParseISPtimeVarying` for the schedules.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
static_tables = container_inventory(static_container, ParseISP._isp_static_fields(ISP24()))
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

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
ParseISPDocUtils.RawMarkdown(
    "`Bus` has one row for each of the $(length(ParseISP.COORDINATES_BY_BUS)) subregions in the " *
    "$(length(unique(values(ParseISP.AREA_BY_BUS)))) NEM regions, Queensland, " *
    "New South Wales, Victoria, Tasmania, and South Australia. Each `Line` row connects two subregions.",
)
````

```@raw html
</details>
```

`Bus` has one row for each of the 12 subregions in the 5 NEM regions, Queensland, New South Wales, Victoria, Tasmania, and South Australia. Each `Line` row connects two subregions.

## Schedule tables

Each schedule gives one quantity, such as the available output of the generators, for each scenario and date.
Only the demand schedule depends on the POE.
It has one file for each requested POE, with `_poe<poe>` before `_sched` in the name, such as `Demand_load_poe10_sched`.
The inventory gives the name without the POE.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
schedule_tables = container_inventory(
    schedule_container,
    ParseISP._isp_request_tables(
        ISP24(),
        collect(fieldnames(typeof(schedule_container))),
        [10],
    ),
)
ParseISPDocUtils.markdown_code_table(INVENTORY_HEADERS, schedule_tables)
````

```@raw html
</details>
```

| Output table | Container field | Primary ID | Relationship IDs | Columns |
| :--- | :--- | :--- | :--- | :--- |
| `Demand_load_sched` | `dem_load` | `id` | `id_dem` | `id`, `id_dem`, `scenario`, `date`, `value` |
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

## What each schedule value means

The `value` of a row applies from its `date` until the next row of the same asset and scenario, and [Reading schedules](../tutorials/reading-schedules.md) shows how to fill in the dates between rows.
"Replaces" means that a model uses the value in place of that static column.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
# Value meaning, unit, and overlay relationship for each 2024 ISP schedule.
SCHEDULE_SEMANTICS = Dict(
    "Demand_load_sched" => (
        "AEMO's subregional `OPSO_MODELLING_PVLITE` demand, from which rooftop PV and small non-scheduled PV are not subtracted.",
        "MW",
        "Replaces `Demand.load_`, which is always 0.",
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
        "Maximum transfer from `id_bus_from` to `id_bus_to`.",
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
| `Demand_load_sched` | AEMO's subregional `OPSO_MODELLING_PVLITE` demand, from which rooftop PV and small non-scheduled PV are not subtracted. | MW | Replaces `Demand.load_`, which is always 0. |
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
| `Line_fwcap_sched` | Maximum transfer from `id_bus_from` to `id_bus_to`. | MW | Replaces `Line.fwcap`. |
| `Line_rvcap_sched` | Maximum transfer from `id_bus_to` to `id_bus_from`. | MW | Replaces `Line.rvcap`. |
| `Line_n_tl_sched` | Number of parallel lines that cross the boundary between the two subregions. | lines | Replaces `Line.n_tl`, and changes only on dates when `Line_fwcap_sched` or `Line_rvcap_sched` changes. |
| `Line_n_cir_sched` | Number of parallel circuits on those lines. | circuits | Replaces `Line.n_cir`, and changes only on dates when `Line_fwcap_sched` or `Line_rvcap_sched` changes. |
| `DER_pred_sched` | Largest available demand reduction. | MW | Replaces `DER.pred_max`, which is always 0. |


The hydro inflow changes by month or by financial year, as in AEMO's input, and a gap in an inflow trace takes the previous value.
To get energy, multiply the inflow by the number of units and by the hours.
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
                "derived quantity `$quantity` references `$asset.$factor`, which is not a current column",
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


`emin` and `eini` are percentages of `emax`.
Both are 0 for batteries and 10 for pumped hydro.
ParseISP chose the 10%, because the tables of AEMO's inputs workbook give no minimum storage level for pumped hydro.
For example, Snowy 2.0 has `emax = 342720` MWh and `emin = 10`, so its minimum stored energy is 10 × 342,720 / 100 = 34,272 MWh.

## Main columns of the static tables

The inventory above lists every static column, and the tables below define the main ones.

Static `capacity` and `pmax` are the same whichever years a build covers.
For an existing unit with seasonal ratings, static `pmax` is the highest of AEMO's ratings for FY2024–25 (Summer Peak, Summer Typical, and Winter 2024).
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
# Core field meanings for each 2024 ISP static table.
static_columns =
    Dict(row.output_table => split(row.columns, ", ") for row in eachrow(static_tables))

FIELD_MEANINGS = Dict(
    "Bus" => [
        "id_bus" => "Bus ID.",
        "active" => "Whether a model uses the row; `true` in every row.",
        "id_area" => "NEM region: `1` QLD, `2` NSW, `3` VIC, `4` TAS, and `5` SA.",
        "ref" => "`true` for the bus that contains its region's [reference node](../../../editions/isp2024.md#Demand), which is SQ, SNW, VIC, CSA, or TAS.",
    ],
    "Demand" => [
        "id_dem" => "Demand ID.",
        "load_" => "Always 0, because `Demand_load_poe<poe>_sched` gives the load.",
        "id_bus" => "Connected bus.",
        "active" => "Whether a model uses the row; `true` in every row.",
        "controllable" => "`true` when `DER` rows can reduce the load. It is `true` in every row.",
        "voll" => "Value of lost load in `\$/MWh`, set to the value of customer reliability that AEMO uses for the region of the bus ([details](../../../editions/isp2024.md#Demand)).",
        "price_cap" => "NEM market price cap in `\$/MWh`, with the same value in every row ([details](../../../editions/isp2024.md#Demand)).",
        "icl" => "`false` in every row, because AEMO gives no separate trace of interconnector losses in the 2024 ISP.",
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
        "type" => "Duration class: `SHALLOW`, `MEDIUM`, or `DEEP`. Named batteries are `SHALLOW` whatever their duration.",
        "capacity" => "Installed power of one unit in MW. For pumped hydro, it is the larger of the generating and pumping capacities.",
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
        "fuel_backup" => "List of fuels that the unit can burn instead of `fuel`. It is empty in every row, because each generator in the 2024 ISP model has one fuel. CSV files have a blank cell.",
        "tech" => "Technology, such as `OCGT`.",
        "type" => "Kind of plant, such as `CCGT-GT` for the gas turbine of a combined-cycle station ([names of generators](../../../editions/isp2024.md#Names-of-generators)).",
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
        "cvar" => "Variable cost in `\$/MWh` (`cfuel × hrate + cvom`), not considering [auxiliary load](../../isp2026/reference/output-tables.md#Generator-auxiliary-load).",
        "cfuel" => "Fuel price in `\$/GJ`, [the same for all scenarios and years](../../../editions/isp2024.md#Output-conventions).",
        "cvom" => "Variable operation and maintenance cost in `\$/MWh`, [sent-out basis](../../isp2026/reference/output-tables.md#Generator-auxiliary-load).",
        "cfom" => "Fixed operation and maintenance cost in `\$/MW/yr`.",
        "co2" => "Scope 1 emissions intensity in kg CO₂-e/MWh, [the same for all scenarios and years](../../../assumptions.md#Fuel-prices-and-emissions), [as-generated basis](../../isp2026/reference/output-tables.md#Generator-auxiliary-load).",
        "hrate" => "Heat rate in GJ/MWh, [higher heating value (HHV)](../../isp2026/reference/output-tables.md#Generator-gas-consumption), [as-generated basis](../../isp2026/reference/output-tables.md#Generator-auxiliary-load).",
        "aux" => "[Auxiliary load](../../isp2026/reference/output-tables.md#Generator-auxiliary-load) in percent, from the IASR `Auxiliary` sheet, which labels it `% of nameplate capacity`. Existing units have the rate of their fuel type. New Entrants, and the wind and solar rows, have the new-entrant rate of their technology, and for wind and solar the two rates are equal. Rooftop PV has no rate in the IASR, so it has 0.",
        "pfrmax" => "Power for frequency response in MW. ParseISP sets it to 10% of `capacity`, and to 0 for wind, solar, and rooftop PV.",
        "ffr" => "Fast frequency response flag.",
        "pfr" => "Primary frequency response flag.",
        "res2" => "Secondary reserve flag.",
        "res3" => "Tertiary or regulation reserve flag.",
        "n" => "Number of existing units. Named units that are not in service yet and thermal New Entrants have 0. Each wind, solar, or rooftop PV row has 1, because it is the total of one subregion.",
        "down_time" => "Minimum down time in hours, with the same value as `up_time` in every row.",
        "up_time" => "Minimum up time in hours, from [AEMO's 2024 and 2019 workbooks](../../../editions/isp2024-preprocessing.md). Every New Entrant has 0, which sets no minimum time.",
        "start_up_cost" => "Cost of one start in dollars. For coal, ParseISP uses `4 × cvar × capacity`, the variable cost of four hours at full output. All other generators have 0.",
        "shut_down_cost" => "Shutdown cost in dollars, which is 0 in every row.",
        "start_up_time" => "Startup time in hours, which is 0 in every row.",
        "shut_down_time" => "Shutdown time in hours, which is 0 in every row.",
        "emax" => "Maximum stored energy per unit in MWh, which is 0 in every row.",
        "powerfactor" => "Power factor: 1 for wind, solar, and rooftop PV, and 0.85 for all other generators.",
        "contingency" => "Contingency flag, which is `false` for wind, solar, and rooftop PV, and `true` for all other generators.",
    ],
    "Line" => [
        "id_lin" => "Line ID.",
        "tech" => "`DC` in every row, including the AC corridors.",
        "capacity" => "The larger of `fwcap` and `rvcap`, in MW.",
        "id_bus_from" => "Bus where forward flow starts.",
        "id_bus_to" => "Bus where forward flow ends.",
        "investment" => "`true` for an option that a study may choose to build, and `false` for the corridors that are not options. The two options with `active = false` also have `false`.",
        "active" => "`true` when a model uses the row. `SQ-CQ Option 3` and `NNSW–SQ Option 3`, which are non-network options without an investment cost, have `false`.",
        "fwcap" => "Maximum transfer from `id_bus_from` to `id_bus_to` in MW. An option has its full rating here, and `Line_fwcap_sched` gives 0 until it is built.",
        "rvcap" => "Maximum transfer from `id_bus_to` to `id_bus_from` in MW, with the same rule for options.",
        "fullout" => "Unplanned full-outage rate of one credible contingency, as a fraction of time.",
        "mttrfull" => "Mean time to repair after the contingency, in hours.",
        "n" => "1 in every row, because `fwcap` and `rvcap` are the limits of the whole corridor or option.",
        "n_tl" => "Number of parallel transmission lines that cross the boundary between the two subregions ([counting rules](#Line-and-circuit-counts)).",
        "n_cir" => "Number of parallel circuits on those lines ([counting rules](#Line-and-circuit-counts)).",
    ],
)

function field_glossary(table)
    haskey(static_columns, table) || error("unknown static table `$table`")
    live = Set(static_columns[table])
    rows = Vector{String}[]
    for (field, meaning) in FIELD_MEANINGS[table]
        field in live || error("`$table.$field` is documented but is not a current column")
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
| `ref` | `true` for the bus that contains its region's [reference node](../../../editions/isp2024.md#Demand), which is SQ, SNW, VIC, CSA, or TAS. |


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
| `load_` | Always 0, because `Demand_load_poe<poe>_sched` gives the load. |
| `id_bus` | Connected bus. |
| `active` | Whether a model uses the row; `true` in every row. |
| `controllable` | `true` when `DER` rows can reduce the load. It is `true` in every row. |
| `voll` | Value of lost load in `$/MWh`, set to the value of customer reliability that AEMO uses for the region of the bus ([details](../../../editions/isp2024.md#Demand)). |
| `price_cap` | NEM market price cap in `$/MWh`, with the same value in every row ([details](../../../editions/isp2024.md#Demand)). |
| `icl` | `false` in every row, because AEMO gives no separate trace of interconnector losses in the 2024 ISP. |


### `DER`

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
| `type` | Duration class: `SHALLOW`, `MEDIUM`, or `DEEP`. Named batteries are `SHALLOW` whatever their duration. |
| `capacity` | Installed power of one unit in MW. For pumped hydro, it is the larger of the generating and pumping capacities. |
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
[Domain concepts](../../../concepts.md#Named-BESS-and-generic-new-entrant-storage) gives an example from the 2026 ISP.
The loss in each year comes from the `Annual degradation (utility)` row of the [Storage properties](sources/inputs_and_assumptions/storage-properties.md) worksheet.
The average comes from AEMO's 2024 ISP PLEXOS models, where `Battery.Capacity` divided by the energy when new gives the same fraction for every New Entrant battery.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
inputs_workbook = ParseISP.read_isp2024_inputs_workbook(
    joinpath(download_root, ParseISP.ISP24_INPUTS_WORKBOOK),
)
bess_contracts =
    ParseISP.read_isp2024_new_entrant_storage_properties(inputs_workbook).energy_contracts
ParseISPDocUtils.bess_derating_table([
    (duration_hours = duration, contract...) for (duration, contract) in bess_contracts
])
````

```@raw html
</details>
```

| Duration | Annual degradation | Constant reduction | Effective fraction |
| ---: | ---: | ---: | ---: |
| 1 h | 0.018 fraction/year | 0.16 | 0.84 |
| 2 h | 0.018 fraction/year | 0.16 | 0.84 |
| 4 h | 0.018 fraction/year | 0.16 | 0.84 |
| 8 h | 0.018 fraction/year | 0.16 | 0.84 |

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
| `fuel_backup` | List of fuels that the unit can burn instead of `fuel`. It is empty in every row, because each generator in the 2024 ISP model has one fuel. CSV files have a blank cell. |
| `tech` | Technology, such as `OCGT`. |
| `type` | Kind of plant, such as `CCGT-GT` for the gas turbine of a combined-cycle station ([names of generators](../../../editions/isp2024.md#Names-of-generators)). |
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
| `cvar` | Variable cost in `$/MWh` (`cfuel × hrate + cvom`), not considering [auxiliary load](../../isp2026/reference/output-tables.md#Generator-auxiliary-load). |
| `cfuel` | Fuel price in `$/GJ`, [the same for all scenarios and years](../../../editions/isp2024.md#Output-conventions). |
| `cvom` | Variable operation and maintenance cost in `$/MWh`, [sent-out basis](../../isp2026/reference/output-tables.md#Generator-auxiliary-load). |
| `cfom` | Fixed operation and maintenance cost in `$/MW/yr`. |
| `co2` | Scope 1 emissions intensity in kg CO₂-e/MWh, [the same for all scenarios and years](../../../assumptions.md#Fuel-prices-and-emissions), [as-generated basis](../../isp2026/reference/output-tables.md#Generator-auxiliary-load). |
| `hrate` | Heat rate in GJ/MWh, [higher heating value (HHV)](../../isp2026/reference/output-tables.md#Generator-gas-consumption), [as-generated basis](../../isp2026/reference/output-tables.md#Generator-auxiliary-load). |
| `aux` | [Auxiliary load](../../isp2026/reference/output-tables.md#Generator-auxiliary-load) in percent, from the IASR `Auxiliary` sheet, which labels it `% of nameplate capacity`. Existing units have the rate of their fuel type. New Entrants, and the wind and solar rows, have the new-entrant rate of their technology, and for wind and solar the two rates are equal. Rooftop PV has no rate in the IASR, so it has 0. |
| `pfrmax` | Power for frequency response in MW. ParseISP sets it to 10% of `capacity`, and to 0 for wind, solar, and rooftop PV. |
| `ffr` | Fast frequency response flag. |
| `pfr` | Primary frequency response flag. |
| `res2` | Secondary reserve flag. |
| `res3` | Tertiary or regulation reserve flag. |
| `n` | Number of existing units. Named units that are not in service yet and thermal New Entrants have 0. Each wind, solar, or rooftop PV row has 1, because it is the total of one subregion. |
| `down_time` | Minimum down time in hours, with the same value as `up_time` in every row. |
| `up_time` | Minimum up time in hours, from [AEMO's 2024 and 2019 workbooks](../../../editions/isp2024-preprocessing.md). Every New Entrant has 0, which sets no minimum time. |
| `start_up_cost` | Cost of one start in dollars. For coal, ParseISP uses `4 × cvar × capacity`, the variable cost of four hours at full output. All other generators have 0. |
| `shut_down_cost` | Shutdown cost in dollars, which is 0 in every row. |
| `start_up_time` | Startup time in hours, which is 0 in every row. |
| `shut_down_time` | Shutdown time in hours, which is 0 in every row. |
| `emax` | Maximum stored energy per unit in MWh, which is 0 in every row. |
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
| `tech` | `DC` in every row, including the AC corridors. |
| `capacity` | The larger of `fwcap` and `rvcap`, in MW. |
| `id_bus_from` | Bus where forward flow starts. |
| `id_bus_to` | Bus where forward flow ends. |
| `investment` | `true` for an option that a study may choose to build, and `false` for the corridors that are not options. The two options with `active = false` also have `false`. |
| `active` | `true` when a model uses the row. `SQ-CQ Option 3` and `NNSW–SQ Option 3`, which are non-network options without an investment cost, have `false`. |
| `fwcap` | Maximum transfer from `id_bus_from` to `id_bus_to` in MW. An option has its full rating here, and `Line_fwcap_sched` gives 0 until it is built. |
| `rvcap` | Maximum transfer from `id_bus_to` to `id_bus_from` in MW, with the same rule for options. |
| `fullout` | Unplanned full-outage rate of one credible contingency, as a fraction of time. |
| `mttrfull` | Mean time to repair after the contingency, in hours. |
| `n` | 1 in every row, because `fwcap` and `rvcap` are the limits of the whole corridor or option. |
| `n_tl` | Number of parallel transmission lines that cross the boundary between the two subregions ([counting rules](#Line-and-circuit-counts)). |
| `n_cir` | Number of parallel circuits on those lines ([counting rules](#Line-and-circuit-counts)). |


#### Line and circuit counts

`n_tl` and `n_cir` count the parallel lines and circuits that cross the boundary between two subregions.

For an existing corridor, they count the lines that AEMO lists for the flow path in the IASR [Network representation](sources/inputs_and_assumptions/network-representation.md) table `Network representation!B3:C17`, except the Singleton-Rothbury 132 kV circuit on CNSW-SNW, which AEMO marks as normally open.
For an augmentation option, they count the lines that the option adds across the boundary, less those that it removes, according to its `Augmentation Description` in the [Flow Path Augmentation options](sources/inputs_and_assumptions/flow-path-augmentation-options.md) table `Flow Path Augmentation options!B11:N94`.
The count of a corridor on a date is therefore its own count plus the counts of the options built on it.

- **Routes:** a route built in sections counts once. Work inside one subregion, transformers, and reactive plant add no line.
- **Circuits:** AEMO gives the number of circuits beside each existing line, as in "(2 circuits)". A line marked "(circuit)" without a number has one. A double-circuit or DCST line of an option has two circuits, and a single-circuit or SCST line has one. An option that strings a circuit on existing towers, or rebuilds a crossing single-circuit line as a double circuit, adds one circuit.
- **HVDC links:** an HVDC cable or link is one line with one circuit.

A count is empty where the description does not settle it.

## Using the output tables

- The ID columns connect the tables, and the order of the rows has no meaning.
- To get a value on a date, select the scenario, take the latest schedule row of the asset on or before that date, and use it in place of the static column that it replaces ([Joining schedules to static tables](../tutorials/joining-schedules-to-static-tables.md)).
- Where a schedule has no row for the asset, the static value applies, except for the installed power of coordinated customer storage, which is in `ESS_pmax_sched` and not in `ESS_capacity_sched`.
- Every schedule has `scenario` and `date` in its key, even when a file contains only one scenario.
- Power, transfer limits, and hydro inflow are in MW, the energy of storage is in MWh, and the schedules of units, lines, and circuits give counts.

!!! danger "Solar and wind availability"
    The capacity factor of solar and wind is the output divided by the capacity in `Generator_capacity_sched`.
    Static `Generator.pmax` gives the wrong capacity factor, because it leaves out solar and wind farms built later, and gives rooftop PV for only one scenario and one year ([Assumptions and scope](@ref)).
