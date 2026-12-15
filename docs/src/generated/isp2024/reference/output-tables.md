```@meta
EditURL = "../../../../literate/isp2024/reference/output_tables.jl"
```

# 2024 ISP: Output tables

A build writes static asset tables once to the dataset root, shared by every reference trace and demand probability of exceedance (POE), and schedule tables to `ODP/ref<reftrace>/schedule-<tag>/`, where `<tag>` is a planning year or a date range.
CSV and Arrow files sit side by side.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using ParseISP
using DataFrames

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")
dataset_root = joinpath(working_directory, "data", "ISP24", "pisp-datasets")

include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

reftrace_tag = "ref4006"
schedule_tag = "schedule-2030"
SCHEDULE_DIR = joinpath(dataset_root, "ODP", reftrace_tag, schedule_tag)
DEMAND_LOAD_TABLE = "Demand_load_poe10_sched"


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

Static tables hold asset identity and time-invariant attributes.
Schedules join them through the relationship IDs.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
static_tables =
    container_inventory(static_container, ParseISP._isp_static_fields(Val(2024)))
ParseISPDocUtils.markdown_code_table(INVENTORY_HEADERS, static_tables)
````

```@raw html
</details>
```

| Output table | Container field | Primary ID | Relationship IDs | Columns |
| :--- | :--- | :--- | :--- | :--- |
| `Bus` | `bus` | `id_bus` | `id_area` | `id_bus`, `name`, `alias`, `active`, `latitude`, `longitude`, `id_area`, `ref` |
| `Demand` | `dem` | `id_dem` | `id_bus` | `id_dem`, `name`, `load_`, `id_bus`, `active`, `controllable`, `voll`, `contingency`, `icl` |
| `ESS` | `ess` | `id_ess` | `id_bus` | `id_ess`, `name`, `alias`, `tech`, `type`, `capacity`, `investment`, `active`, `id_bus`, `ch_eff`, `dch_eff`, `eini`, `emin`, `emax`, `emax_nom`, `emax_derating_ann`, `emax_derating_const`, `pmin`, `pmax`, `lmin`, `lmax`, `fullout`, `partialout`, `mttrfull`, `mttrpart`, `inertia`, `powerfactor`, `ffr`, `pfr`, `res2`, `res3`, `fr_db`, `fr_ad`, `fr_dt`, `fr_frt`, `fr_fr`, `longitude`, `latitude`, `n`, `contingency` |
| `Generator` | `gen` | `id_gen` | `id_bus` | `id_gen`, `name`, `alias`, `fuel`, `fuel_backup`, `tech`, `type`, `capacity`, `forate`, `fullout`, `partialout`, `derate`, `mttrfull`, `mttrpart`, `id_bus`, `pmin`, `pmax`, `rup`, `rdw`, `investment`, `active`, `cvar`, `cfuel`, `cvom`, `cfom`, `co2`, `slope`, `hrate`, `aux`, `pfrmax`, `g`, `inertia`, `ffr`, `pfr`, `res2`, `res3`, `powerfactor`, `latitude`, `longitude`, `n`, `contingency`, `down_time`, `up_time`, `last_state`, `last_state_period`, `last_state_output`, `start_up_cost`, `shut_down_cost`, `start_up_time`, `shut_down_time`, `emax` |
| `Line` | `line` | `id_lin` | `id_bus_from`, `id_bus_to` | `id_lin`, `name`, `alias`, `tech`, `capacity`, `id_bus_from`, `id_bus_to`, `investment`, `active`, `r`, `x`, `rvcap`, `fwcap`, `fullout`, `mttrfull`, `voltage`, `segments`, `latitude`, `longitude`, `length`, `n`, `contingency`, `n_tl`, `n_cir` |
| `DER` | `der` | `id_der` | `id_dem` | `id_der`, `name`, `tech`, `id_dem`, `active`, `investment`, `capacity`, `reduct`, `pred_max`, `cost_red`, `n` |

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
ParseISPDocUtils.RawMarkdown(
    "`Bus` holds $(length(ParseISP.COORDINATES_BY_BUS)) sub-regional nodes in the " *
    "$(length(unique(values(ParseISP.AREA_BY_BUS)))) NEM regions, Queensland, " *
    "New South Wales, Victoria, Tasmania, and South Australia, linked by `Line` rows.",
)
````

```@raw html
</details>
```

`Bus` holds 12 sub-regional nodes in the 5 NEM regions, Queensland, New South Wales, Victoria, Tasmania, and South Australia, linked by `Line` rows.

## Schedule tables

Schedule tables hold scenario- and time-dependent values.
`Demand_load_sched` is the only POE-dependent table; it is written once per requested POE as `Demand_load_poe<poe>_sched`, and this page reads the POE10 table.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
schedule_tables = container_inventory(
    schedule_container,
    ParseISP._isp_request_tables(
        Val(2024),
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

## Built-output inventory

The build used for this page holds these tables, leaving out `Demand_load_poe<poe>_sched` tables of other POEs.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function output_table_names(path)
    isdir(path) || error("output directory not found: $(path)")
    return unique!(
        sort!([
            splitext(file)[1] for file in readdir(path) if isfile(joinpath(path, file)) &&
                lowercase(splitext(file)[2]) in (".csv", ".arrow")
        ]),
    )
end

is_other_demand_poe_variant(name) =
    name != DEMAND_LOAD_TABLE && occursin(r"^Demand_load_poe\d+_sched$", name)

expected_static = sort(static_tables.output_table)
expected_schedule =
    sort(replace(schedule_tables.output_table, "Demand_load_sched" => DEMAND_LOAD_TABLE))
observed_static = output_table_names(dataset_root)
observed_schedule = filter(!is_other_demand_poe_variant, output_table_names(SCHEDULE_DIR))

static_missing = setdiff(expected_static, observed_static)
static_unexpected = setdiff(observed_static, expected_static)
schedule_missing = setdiff(expected_schedule, observed_schedule)
schedule_unexpected = setdiff(observed_schedule, expected_schedule)

output_inventory = DataFrame(
    scope = ["Static tables", "Schedule tables"],
    directory = [".", "ODP/$(reftrace_tag)/$(schedule_tag)/"],
    expected = [length(expected_static), length(expected_schedule)],
    observed = [length(observed_static), length(observed_schedule)],
    missing = [
        isempty(static_missing) ? "None" : join(static_missing, ", "),
        isempty(schedule_missing) ? "None" : join(schedule_missing, ", "),
    ],
    unexpected = [
        isempty(static_unexpected) ? "None" : join(static_unexpected, ", "),
        isempty(schedule_unexpected) ? "None" : join(schedule_unexpected, ", "),
    ],
)

isempty(static_missing) &&
isempty(static_unexpected) &&
isempty(schedule_missing) &&
isempty(schedule_unexpected) ||
    error("the selected 2024 ISP output build does not match the current writer inventory")

output_inventory
````

```@raw html
</details>
```

| scope | directory | expected | observed | missing | unexpected |
|:--|:--|--:|--:|:--|:--|
| Static tables | . | 6 | 6 | None | None |
| Schedule tables | ODP/ref4006/schedule-2030/ | 16 | 16 | None | None |


## Schedule value semantics

A schedule row's `value` holds for one asset and scenario from its `date` until the next row for that asset and scenario.
"Overlays" means the value replaces that static field.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
# Value meaning, unit, and overlay relationship for each 2024 ISP schedule.
SCHEDULE_SEMANTICS = Dict(
    "Demand_load_sched" => ("Demand load.", "MW", "Overlays `Demand.load_`."),
    "ESS_capacity_sched" =>
        ("Intrinsic power capability.", "MW", "Overlays `ESS.capacity`."),
    "ESS_emax_sched" => ("Maximum stored energy.", "MWh", "Overlays `ESS.emax`."),
    "ESS_lmax_sched" => ("Maximum charging input.", "MW", "Overlays `ESS.lmax`."),
    "ESS_n_sched" => ("Installed units.", "count", "Overlays `ESS.n`."),
    "ESS_pmax_sched" => ("Maximum discharging output.", "MW", "Overlays `ESS.pmax`."),
    "ESS_inflow_sched" =>
        ("Hydro inflow rate of one unit.", "MW per unit", "Per unit of `ESS.n`."),
    "Generator_n_sched" => ("Installed units.", "count", "Overlays `Generator.n`."),
    "Generator_capacity_sched" =>
        ("Intrinsic power capability.", "MW", "Overlays `Generator.capacity`."),
    "Generator_pmax_sched" => ("Maximum output.", "MW", "Overlays `Generator.pmax`."),
    "Generator_inflow_sched" =>
        ("Hydro inflow rate of one unit.", "MW per unit", "Per unit of `Generator.n`."),
    "Line_fwcap_sched" => ("Maximum forward transfer.", "MW", "Overlays `Line.fwcap`."),
    "Line_rvcap_sched" => ("Maximum reverse transfer.", "MW", "Overlays `Line.rvcap`."),
    "Line_n_tl_sched" => (
        "Parallel lines crossing the flow-path boundary.",
        "lines",
        "Overlays `Line.n_tl` on dates when `Line_fwcap_sched` or `Line_rvcap_sched` changes.",
    ),
    "Line_n_cir_sched" => (
        "Parallel circuits on those lines.",
        "circuits",
        "Overlays `Line.n_cir` on dates when `Line_fwcap_sched` or `Line_rvcap_sched` changes.",
    ),
    "DER_pred_sched" =>
        ("Available demand reduction.", "MW", "Overlays `DER.pred_max`."),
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
        ["Schedule", "`value`", "Unit", "Static link"],
        rows,
    )
end
````

```@raw html
</details>
```

| Schedule | `value` | Unit | Static link |
|:--|:--|:--|:--|
| `Demand_load_sched` | Demand load. | MW | Overlays `Demand.load_`. |
| `ESS_capacity_sched` | Intrinsic power capability. | MW | Overlays `ESS.capacity`. |
| `ESS_emax_sched` | Maximum stored energy. | MWh | Overlays `ESS.emax`. |
| `ESS_lmax_sched` | Maximum charging input. | MW | Overlays `ESS.lmax`. |
| `ESS_n_sched` | Installed units. | count | Overlays `ESS.n`. |
| `ESS_pmax_sched` | Maximum discharging output. | MW | Overlays `ESS.pmax`. |
| `ESS_inflow_sched` | Hydro inflow rate of one unit. | MW per unit | Per unit of `ESS.n`. |
| `Generator_n_sched` | Installed units. | count | Overlays `Generator.n`. |
| `Generator_capacity_sched` | Intrinsic power capability. | MW | Overlays `Generator.capacity`. |
| `Generator_pmax_sched` | Maximum output. | MW | Overlays `Generator.pmax`. |
| `Generator_inflow_sched` | Hydro inflow rate of one unit. | MW per unit | Per unit of `Generator.n`. |
| `Line_fwcap_sched` | Maximum forward transfer. | MW | Overlays `Line.fwcap`. |
| `Line_rvcap_sched` | Maximum reverse transfer. | MW | Overlays `Line.rvcap`. |
| `Line_n_tl_sched` | Parallel lines crossing the flow-path boundary. | lines | Overlays `Line.n_tl` on dates when `Line_fwcap_sched` or `Line_rvcap_sched` changes. |
| `Line_n_cir_sched` | Parallel circuits on those lines. | circuits | Overlays `Line.n_cir` on dates when `Line_fwcap_sched` or `Line_rvcap_sched` changes. |
| `DER_pred_sched` | Available demand reduction. | MW | Overlays `DER.pred_max`. |


Inflow rows follow the source cadence (month or financial year), a gap in a source trace holds the previous value, and each window starts with the value in force at its first timestamp.
The energy over an interval is the value times the interval in hours, and the unit count gives the total over units.
[Output data model](../../../editions/output-data-model.md#Hydro-inflow-schedules) gives the conversion of each ISP input type to MW.

## Derived quantities

These quantities have no column.
Compute them from the static fields, after replacing each field with its schedule value where one applies.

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
For example, Snowy 2.0 has `emax = 342720` MWh and `emin = 10`, so its minimum stored energy is 10 × 342,720 / 100 = 34,272 MWh.

## Core static field meanings

The inventory above lists every static column; the tables below define the core fields.

Static `capacity` and `pmax` do not depend on the requested simulation years.
For a rated existing unit, static `pmax` is its highest IASR rating for FY2024-25 (Summer Peak, Summer Typical, and Winter 2024).
The IASR uses nameplate power for operating costs and seasonal ratings for dispatch, so `pmax` can exceed `capacity`.

For [named generators and storage](../../../concepts.md#Existing,-committed,-anticipated,-and-New-Entrant-assets), static `n` counts the units the IASR classifies as existing.
Committed, anticipated, and additional projects have static `n = 0`, even when the simulation starts after commissioning.
On a given scenario and date, use the latest `Generator_n_sched` or `ESS_n_sched` value on or before that date, or static `n` when none applies.
The scheduled count falls to 0 when the last unit retires.

!!! danger "Resource adequacy studies"
    Use `Generator_pmax_sched` and `ESS_pmax_sched` for the availability in each interval; both hold zero before commissioning.
    `Generator_capacity_sched` and `ESS_capacity_sched` record changes in installed power, such as partial retirements.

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
        "active" => "`true` when active.",
        "id_area" => "NEM market-area ID: `1` QLD, `2` NSW, `3` VIC, `4` TAS, and `5` SA.",
    ],
    "Demand" => [
        "id_dem" => "Demand ID.",
        "load_" => "Static load in MW; `Demand_load_sched` gives the time-varying load.",
        "id_bus" => "Connected bus.",
        "active" => "`true` when active.",
        "controllable" => "`true` when controllable.",
        "voll" => "Value of lost load in `\$/MWh` ([convention](../../../editions/output-data-model.md#Demand-VOLL-convention)).",
    ],
    "DER" => [
        "id_der" => "DER ID.",
        "name" => "DER name.",
        "tech" => "Technology or service, such as `DSP` (demand-side participation).",
        "id_dem" => "Attached demand row.",
        "active" => "`true` when active.",
        "capacity" => "Service capacity in MW.",
        "reduct" => "`true` when the service reduces load.",
        "pred_max" => "Maximum predicted load reduction in MW.",
        "cost_red" => "Load-reduction cost in `\$/MWh`.",
    ],
    "ESS" => [
        "id_ess" => "Storage ID.",
        "tech" => "Technology, such as `BESS` (battery) or `PS` (pumped storage).",
        "type" => "Duration category, such as shallow, medium, or deep.",
        "capacity" => "Rated power per unit in MW; pumped hydro uses the larger of its installed generating and pumping capacities.",
        "investment" => "`true` for a New Entrant whose build the development path decides.",
        "active" => "`true` when active.",
        "id_bus" => "Connected bus.",
        "ch_eff" => "Charging efficiency, as a fraction.",
        "dch_eff" => "Discharging efficiency, as a fraction.",
        "eini" => "Initial stored energy, in percent of `emax`.",
        "emin" => "Minimum stored energy, in percent of `emax`.",
        "emax" => "Maximum stored energy in MWh.",
        "emax_nom" => "Nominal stored energy in MWh before the generic BESS lifetime-average derating; 0 for New Entrant BESS, whose energy is in the schedules; empty without that derating.",
        "emax_derating_ann" => "AEMO annual energy degradation, as a fraction per year; empty without that derating.",
        "emax_derating_const" => "Constant lifetime-average energy derating, as a fraction, so `emax = emax_nom × (1 - emax_derating_const)`; empty without that derating.",
        "pmin" => "Minimum discharging power per unit in MW.",
        "pmax" => "Available discharging power per unit in MW; rated power for unrated and unbuilt units.",
        "lmin" => "Minimum charging power per unit in MW.",
        "lmax" => "Maximum charging power per unit in MW.",
        "fullout" => "Full forced-outage rate, as a fraction of time.",
        "partialout" => "Partial forced-outage rate, as a fraction of time.",
        "mttrfull" => "Mean time to repair a full outage, in hours.",
        "mttrpart" => "Mean time to repair a partial outage, in hours.",
        "n" => "Existing units of named storage; New Entrant and aggregate rows have 1, even at 0 MW.",
        "ffr" => "Fast frequency response flag.",
        "pfr" => "Primary frequency response flag.",
        "res2" => "Secondary reserve flag.",
        "res3" => "Tertiary or regulation reserve flag.",
        "powerfactor" => "Power factor.",
        "contingency" => "Contingency.",
    ],
    "Generator" => [
        "id_gen" => "Generator ID.",
        "fuel" => "Fuel category.",
        "fuel_backup" => "List of fuels burnt instead of `fuel`; always empty, because every 2024 ISP model generator has one fuel. CSV writes an empty list as a blank cell.",
        "tech" => "Technology.",
        "type" => "Type or planning classification.",
        "forate" => "Aggregate forced-outage parameter.",
        "fullout" => "Full forced-outage rate, as a fraction of time.",
        "partialout" => "Partial forced-outage rate, as a fraction of time.",
        "derate" => "Capacity lost in a partial outage, as a fraction of rating; `0.2` leaves 80%.",
        "mttrfull" => "Mean time to repair a full outage, in hours.",
        "mttrpart" => "Mean time to repair a partial outage, in hours.",
        "id_bus" => "Connected bus.",
        "capacity" => "Installed nameplate power per unit in MW (IASR `Maximum capacity` sheet for named generators).",
        "pmin" => "Minimum output per unit in MW.",
        "pmax" => "Available output per unit in MW; nameplate power for unrated and unbuilt units.",
        "rup" => "Ramp-up rate in MW/min.",
        "rdw" => "Ramp-down rate in MW/min.",
        "investment" => "`true` for a New Entrant whose build the development path decides.",
        "active" => "`true` when active.",
        "cvar" => "Variable cost in `\$/MWh`.",
        "cfuel" => "Fuel cost in `\$/GJ`.",
        "cvom" => "Variable operation and maintenance cost in `\$/MWh`.",
        "cfom" => "Fixed operation and maintenance cost in `\$/MW/yr`.",
        "co2" => "CO2 emissions intensity in kgCO2/MWh.",
        "hrate" => "Heat rate in GJ/MWh.",
        "aux" => "[Auxiliary load](../../isp2026/reference/output-tables.md#Generator-auxiliary-load) in percent, from the IASR `Auxiliary` sheet, labelled `% of nameplate capacity`. Existing units take their fuel type's value; candidates and the wind and solar aggregates take their technology's new-entrant value, as the IASR summary sheets look them up. For wind and solar the two values are equal. Rooftop PV has no IASR value and takes 0.",
        "pfrmax" => "Frequency-response headroom in MW.",
        "ffr" => "Fast frequency response flag.",
        "pfr" => "Primary frequency response flag.",
        "res2" => "Secondary reserve flag.",
        "res3" => "Tertiary or regulation reserve flag.",
        "n" => "Existing units of a named generator; thermal New Entrants have 0, and each wind, solar, or rooftop PV aggregate has 1.",
        "down_time" => "Minimum down time in hours.",
        "up_time" => "Minimum up time in hours.",
        "start_up_cost" => "Startup cost in dollars.",
        "shut_down_cost" => "Shutdown cost in dollars.",
        "start_up_time" => "Startup time in hours.",
        "shut_down_time" => "Shutdown time in hours.",
        "emax" => "Stored energy per unit in MWh; 0 in every 2024 row.",
        "powerfactor" => "Power factor.",
        "contingency" => "Contingency.",
    ],
    "Line" => [
        "id_lin" => "Line or transfer-corridor ID.",
        "tech" => "Technology.",
        "capacity" => "Maximum capacity in MW.",
        "id_bus_from" => "Forward origin bus.",
        "id_bus_to" => "Forward destination bus.",
        "investment" => "`true` for an investment record.",
        "active" => "`true` when active.",
        "fwcap" => "Maximum forward transfer per unit in MW.",
        "rvcap" => "Maximum reverse transfer per unit in MW.",
        "fullout" => "Unplanned full-outage rate of one credible contingency, as a fraction of time.",
        "mttrfull" => "Mean time to repair after the contingency, in hours.",
        "n" => "Maximum line units or parallel elements available.",
        "n_tl" => "Parallel transmission lines crossing the flow-path boundary ([counting rules](#Line-and-circuit-counts)).",
        "n_cir" => "Parallel circuits on those lines ([counting rules](#Line-and-circuit-counts)).",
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
| `active` | `true` when active. |
| `id_area` | NEM market-area ID: `1` QLD, `2` NSW, `3` VIC, `4` TAS, and `5` SA. |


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
| `load_` | Static load in MW; `Demand_load_sched` gives the time-varying load. |
| `id_bus` | Connected bus. |
| `active` | `true` when active. |
| `controllable` | `true` when controllable. |
| `voll` | Value of lost load in `$/MWh` ([convention](../../../editions/output-data-model.md#Demand-VOLL-convention)). |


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
| `name` | DER name. |
| `tech` | Technology or service, such as `DSP` (demand-side participation). |
| `id_dem` | Attached demand row. |
| `active` | `true` when active. |
| `capacity` | Service capacity in MW. |
| `reduct` | `true` when the service reduces load. |
| `pred_max` | Maximum predicted load reduction in MW. |
| `cost_red` | Load-reduction cost in `$/MWh`. |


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
| `tech` | Technology, such as `BESS` (battery) or `PS` (pumped storage). |
| `type` | Duration category, such as shallow, medium, or deep. |
| `capacity` | Rated power per unit in MW; pumped hydro uses the larger of its installed generating and pumping capacities. |
| `investment` | `true` for a New Entrant whose build the development path decides. |
| `active` | `true` when active. |
| `id_bus` | Connected bus. |
| `ch_eff` | Charging efficiency, as a fraction. |
| `dch_eff` | Discharging efficiency, as a fraction. |
| `eini` | Initial stored energy, in percent of `emax`. |
| `emin` | Minimum stored energy, in percent of `emax`. |
| `emax` | Maximum stored energy in MWh. |
| `emax_nom` | Nominal stored energy in MWh before the generic BESS lifetime-average derating; 0 for New Entrant BESS, whose energy is in the schedules; empty without that derating. |
| `emax_derating_ann` | AEMO annual energy degradation, as a fraction per year; empty without that derating. |
| `emax_derating_const` | Constant lifetime-average energy derating, as a fraction, so `emax = emax_nom × (1 - emax_derating_const)`; empty without that derating. |
| `pmin` | Minimum discharging power per unit in MW. |
| `pmax` | Available discharging power per unit in MW; rated power for unrated and unbuilt units. |
| `lmin` | Minimum charging power per unit in MW. |
| `lmax` | Maximum charging power per unit in MW. |
| `fullout` | Full forced-outage rate, as a fraction of time. |
| `partialout` | Partial forced-outage rate, as a fraction of time. |
| `mttrfull` | Mean time to repair a full outage, in hours. |
| `mttrpart` | Mean time to repair a partial outage, in hours. |
| `n` | Existing units of named storage; New Entrant and aggregate rows have 1, even at 0 MW. |
| `ffr` | Fast frequency response flag. |
| `pfr` | Primary frequency response flag. |
| `res2` | Secondary reserve flag. |
| `res3` | Tertiary or regulation reserve flag. |
| `powerfactor` | Power factor. |
| `contingency` | Contingency. |


#### Generic BESS energy derating

Generic New Entrant BESS rows have static `emax` and `emax_nom` of 0.
`ESS_emax_sched` holds AEMO's lifetime-average effective energy, and nominal energy on a date is `ESS_pmax_sched` × duration.
`emax_derating_ann` and `emax_derating_const` hold the factors by duration.
The annual degradation comes from the `Annual degradation (utility)` row of the [Storage properties](sources/inputs_and_assumptions/storage-properties.md) worksheet.
The effective fraction is `Battery.Capacity` divided by nominal energy in the released 2024 ISP PLEXOS models, and every generic BESS candidate has the same fraction.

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
| `fuel_backup` | List of fuels burnt instead of `fuel`; always empty, because every 2024 ISP model generator has one fuel. CSV writes an empty list as a blank cell. |
| `tech` | Technology. |
| `type` | Type or planning classification. |
| `forate` | Aggregate forced-outage parameter. |
| `fullout` | Full forced-outage rate, as a fraction of time. |
| `partialout` | Partial forced-outage rate, as a fraction of time. |
| `derate` | Capacity lost in a partial outage, as a fraction of rating; `0.2` leaves 80%. |
| `mttrfull` | Mean time to repair a full outage, in hours. |
| `mttrpart` | Mean time to repair a partial outage, in hours. |
| `id_bus` | Connected bus. |
| `capacity` | Installed nameplate power per unit in MW (IASR `Maximum capacity` sheet for named generators). |
| `pmin` | Minimum output per unit in MW. |
| `pmax` | Available output per unit in MW; nameplate power for unrated and unbuilt units. |
| `rup` | Ramp-up rate in MW/min. |
| `rdw` | Ramp-down rate in MW/min. |
| `investment` | `true` for a New Entrant whose build the development path decides. |
| `active` | `true` when active. |
| `cvar` | Variable cost in `$/MWh`. |
| `cfuel` | Fuel cost in `$/GJ`. |
| `cvom` | Variable operation and maintenance cost in `$/MWh`. |
| `cfom` | Fixed operation and maintenance cost in `$/MW/yr`. |
| `co2` | CO2 emissions intensity in kgCO2/MWh. |
| `hrate` | Heat rate in GJ/MWh. |
| `aux` | [Auxiliary load](../../isp2026/reference/output-tables.md#Generator-auxiliary-load) in percent, from the IASR `Auxiliary` sheet, labelled `% of nameplate capacity`. Existing units take their fuel type's value; candidates and the wind and solar aggregates take their technology's new-entrant value, as the IASR summary sheets look them up. For wind and solar the two values are equal. Rooftop PV has no IASR value and takes 0. |
| `pfrmax` | Frequency-response headroom in MW. |
| `ffr` | Fast frequency response flag. |
| `pfr` | Primary frequency response flag. |
| `res2` | Secondary reserve flag. |
| `res3` | Tertiary or regulation reserve flag. |
| `n` | Existing units of a named generator; thermal New Entrants have 0, and each wind, solar, or rooftop PV aggregate has 1. |
| `down_time` | Minimum down time in hours. |
| `up_time` | Minimum up time in hours. |
| `start_up_cost` | Startup cost in dollars. |
| `shut_down_cost` | Shutdown cost in dollars. |
| `start_up_time` | Startup time in hours. |
| `shut_down_time` | Shutdown time in hours. |
| `emax` | Stored energy per unit in MWh; 0 in every 2024 row. |
| `powerfactor` | Power factor. |
| `contingency` | Contingency. |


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
| `id_lin` | Line or transfer-corridor ID. |
| `tech` | Technology. |
| `capacity` | Maximum capacity in MW. |
| `id_bus_from` | Forward origin bus. |
| `id_bus_to` | Forward destination bus. |
| `investment` | `true` for an investment record. |
| `active` | `true` when active. |
| `fwcap` | Maximum forward transfer per unit in MW. |
| `rvcap` | Maximum reverse transfer per unit in MW. |
| `fullout` | Unplanned full-outage rate of one credible contingency, as a fraction of time. |
| `mttrfull` | Mean time to repair after the contingency, in hours. |
| `n` | Maximum line units or parallel elements available. |
| `n_tl` | Parallel transmission lines crossing the flow-path boundary ([counting rules](#Line-and-circuit-counts)). |
| `n_cir` | Parallel circuits on those lines ([counting rules](#Line-and-circuit-counts)). |


#### Line and circuit counts

`n_tl` starts from the lines the IASR [Network representation](sources/inputs_and_assumptions/network-representation.md) table `Network representation!B3:C17` lists for the flow path, without the circuit it marks normally open (Singleton-Rothbury 132 kV on CNSW-SNW).
An augmentation option adds the crossing lines in its `Augmentation Description` in the [Flow Path Augmentation options](sources/inputs_and_assumptions/flow-path-augmentation-options.md) table `Flow Path Augmentation options!B11:N94`, less those it removes, judged by the side of the boundary each named substation lies on.
A route built in sections counts once and an HVDC link as one line; works inside one sub-region, transformers, and reactive plant add none.
A corridor's count is its flow-path row plus each option built on it.

`n_cir` takes the "(N circuits)" count beside each flow-path line, a bare "(circuit)" counts as one, and an HVDC cable is one line and one circuit.
For an option, a double-circuit or DCST line gives two circuits, and a single-circuit or SCST line or an HVDC link one; stringing a circuit on existing towers, or rebuilding a crossing single-circuit line as a double circuit, adds one.
Both counts are empty where the description does not settle them.

A full outage removes the unit from service.
A partial outage leaves it at a reduced capability set by the partial-outage and derating fields.
Mean time to repair is the average restoration time after each outage state.

## Using the output tables

- A schedule overlays its static table. To rebuild a system state, select the scenario and timestamp, join the schedule to its static table, and replace only the scheduled quantity.
- ID columns, not row order, link the tables.
- `scenario` and `date` are part of every schedule key, even when an analysis shows one scenario or period.
- Power, transfer limits, and inflow rates are in MW, storage energy in MWh, and unit-count schedules in counts.

!!! danger "Solar and wind availability"
    Do not normalise solar and wind schedules by static `Generator.pmax` without the modelling convention in [Assumptions and scope](@ref).
