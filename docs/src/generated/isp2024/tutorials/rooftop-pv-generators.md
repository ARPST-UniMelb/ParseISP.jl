```@meta
EditURL = "../../../../literate/isp2024/tutorials/rooftop_pv_generators.jl"
```

# 2024 ISP: Rooftop PV in the Generator tables

Each of the 12 subregions has one row for rooftop PV in `Generator`, named `RTPV_<subregion>`.
Three files give its capacity and output:

| File | Values of each `RTPV` row | AEMO source |
|---|---|---|
| `Generator.csv` | One `capacity` and `pmax` for all scenarios and years (MW) | Core capacity outlook, Green Energy Exports, FY2023–24 |
| `Generator_capacity_sched.csv` | Installed capacity for each scenario and financial year (MW) | Core capacity outlook of each scenario |
| `Generator_pmax_sched.csv` | Available output for each scenario and schedule interval (MW) | `PV_TOT` trace of each scenario |

The demand schedules contain the load before PV is subtracted, and the `RTPV` rows supply part of this load ([Demand](../../../editions/isp2024.md#Demand)).
A model that combines the `RTPV` rows with a demand that is already reduced by PV, such as AEMO's `OPSO_MODELLING` trace, counts the same PV twice.

Read [Capacity, unit count, and seasonal pmax](capacity-unit-count-and-seasonal-pmax.md) first for how the capacity and pmax schedules differ.

## What this needs

| Source | Role |
|---|---|
| `Core` outlook workbooks | Core capacity outlook of each scenario |
| `Traces` demand folders | Half-hourly `PV_TOT` traces in MW |
| Built dataset | `Generator.csv` and the 2030 schedules for reference trace 2017 |

````julia
using DataFrames
using Dates
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")
dataset_root = joinpath(working_directory, "data", "ISP24", "pisp-datasets")
development_path = "ODP"
REFERENCE_YEAR = 2017
YEAR = 2030

isdir(dataset_root) || error(
    "2024 ISP dataset root does not exist: $(dataset_root). Build one with build_datasets(ISP24()).",
)

scenario_name(id) = ParseISP.ISP24_SCENARIO_NAME_BY_ID[id]
financial_year_label(start) = "$(start)-$(lpad(string((start + 1) % 100), 2, '0'))"
mw(value, digits = 3) = string(round(value; digits))

schedule_table(table) = ParseISP.read_table(
    joinpath(dataset_root, development_path, "ref$(REFERENCE_YEAR)", "schedule-$(YEAR)"),
    table,
)

generator_static = ParseISP.read_table(dataset_root, "Generator")
rooftop_static = filter(:name => name -> startswith(name, "RTPV_"), generator_static)
rooftop_static.subregion = chopprefix.(rooftop_static.name, "RTPV_")
````

## Rooftop PV and PVNSG are one category

AEMO forecasts distributed PV in two parts, rooftop PV and larger PV non-scheduled generation (PVNSG).
The Core capacity outlook gives their total under the technology "Distributed PV", and the `PV_TOT` demand trace component gives their total generation, as [2024 ISP: Source data](../reference/source-data.md#Model-and-trace-files) describes.
ParseISP reads capacity from the Core outlook and generation from `PV_TOT`, so the `RTPV` rows represent rooftop PV and PVNSG together.

The Core outlook has one row for each development path, and the build reads the rows of the optimal development path, `CDP14`.

````julia
core = vcat(
    [
        ParseISP.rooftop_pv_capacity_targets(
            filter(
                :CDP => ==("CDP14"),
                ParseISP._read_isp_core_outlook(ISP24(), download_root, :capacity, id),
            ),
            ParseISP.ISP24_ROOFTOP_PV_CORE_TECHNOLOGY,
        ) for id = 1:3
    ]...,
)
````

## The static rows in `Generator.csv`

AEMO gives the capacity for each scenario and year, but a static row has only one value.
ParseISP uses the Core capacity of FY2023–24 in Green Energy Exports for both `capacity` and `pmax`.
FY2023–24 is the first year of the Core outlook, and Green Energy Exports has the most rooftop PV and PVNSG in every year of the schedules.
Each row is the total of its subregion, so `n` is 1.

````julia
static_sources = filter(
    row ->
        row.scenario == ParseISP._ISP24_RTPV_STATIC_SCENARIO &&
        row.financial_year_start == ParseISP._ISP24_RTPV_STATIC_FINANCIAL_YEAR,
    core,
)
static_check = innerjoin(
    select(rooftop_static, :id_gen, :name, :subregion, :capacity, :pmax, :n),
    select(static_sources, :subregion, :capacity_mw => :core);
    on = :subregion,
)
DataFrame(
    "Name" => static_check.name,
    "capacity = pmax (MW)" => mw.(static_check.capacity),
    "Core, Green Energy Exports, 2023-24 (MW)" => mw.(static_check.core),
)
````

| Name | capacity = pmax (MW) | Core, Green Energy Exports, 2023-24 (MW) |
|:--|:--|:--|
| RTPV_NNSW | 1097.564 | 1097.564 |
| RTPV_CNSW | 715.563 | 715.563 |
| RTPV_SNW | 4123.607 | 4123.607 |
| RTPV_SNSW | 1125.789 | 1125.789 |
| RTPV_NQ | 705.241 | 705.241 |
| RTPV_GG | 67.984 | 67.984 |
| RTPV_CQ | 794.266 | 794.266 |
| RTPV_SQ | 4848.792 | 4848.792 |
| RTPV_VIC | 5170.134 | 5170.134 |
| RTPV_CSA | 2539.696 | 2539.696 |
| RTPV_SESA | 89.737 | 89.737 |
| RTPV_TAS | 306.167 | 306.167 |


The static values are for the year before the schedules start (1 July 2024), so they are not the capacity on any date of a schedule.
For example, `RTPV_NQ` has 705 MW in its static row, and `Generator_capacity_sched` gives 1,137 MW on 1 January 2030 in Step Change.

## `Generator_capacity_sched.csv`

The capacity schedule copies the Core value for each scenario, subregion, and financial year.
The Core outlook gives the capacity on 1 July, the start of the financial year (`Capacity!A2`), and ParseISP applies it from that date.
The inputs workbook gives almost the same values for 30 June, the end of the financial year (`Rooftop PV!B5`), so AEMO's two files do not agree on the date.
A calendar-year schedule has two steps for each generator and scenario, on 1 January (the second half of the earlier financial year) and on 1 July.
The rows for one subregion in the 2030 schedule are:

````julia
capacity_sched = innerjoin(
    schedule_table("Generator_capacity_sched"),
    select(rooftop_static, :id_gen, :subregion);
    on = :id_gen,
)
capacity_sched.financial_year_start =
    [month(date) >= 7 ? year(date) : year(date) - 1 for date in capacity_sched.date]
capacity_check = innerjoin(
    capacity_sched,
    rename(core, :capacity_mw => :core);
    on = [:scenario, :subregion, :financial_year_start],
)

DataFrame(
    "Scenario" => scenario_name.(capacity_check.scenario),
    "Date" => capacity_check.date,
    "Financial year" => financial_year_label.(capacity_check.financial_year_start),
    "RTPV_NQ capacity (MW)" => mw.(capacity_check.value),
)[
    capacity_check.subregion .== "NQ",
    :,
]
````

| Scenario | Date | Financial year | RTPV_NQ capacity (MW) |
|:--|:--|:--|:--|
| Progressive Change | 2030-01-01T00:00:00 | 2029-30 | 853.28 |
| Progressive Change | 2030-07-01T00:00:00 | 2030-31 | 886.355 |
| Step Change | 2030-01-01T00:00:00 | 2029-30 | 1137.478 |
| Step Change | 2030-07-01T00:00:00 | 2030-31 | 1212.188 |
| Green Energy Exports | 2030-01-01T00:00:00 | 2029-30 | 1333.303 |
| Green Energy Exports | 2030-07-01T00:00:00 | 2030-31 | 1476.675 |


## `Generator_pmax_sched.csv`

The pmax schedule is AEMO's `PV_TOT` trace in MW, and ParseISP does not calculate it from the capacity.
A study that changes the rooftop PV capacity therefore also has to scale this schedule.
`PV_TOT` is the same for POE10 and POE50, so one schedule for each reference trace is enough.
The table compares the Step Change schedule for 2030 with the trace:

````julia
EXAMPLE_SCENARIO = 2 # Step Change
pv_tot = ParseISP._isp2024_demand_profiles(
    joinpath(download_root, "Traces"),
    ParseISP.ISP24_DISTRIBUTED_PV_TRACE_SOURCE,
    REFERENCE_YEAR,
    10;
    rooftop = true,
    scenario_ids = [EXAMPLE_SCENARIO],
    target_years = [YEAR],
)
half_hours = ["hh$(lpad(string(column), 2, '0'))" for column = 1:48]

pmax_sched = innerjoin(
    filter(:scenario => ==(EXAMPLE_SCENARIO), schedule_table("Generator_pmax_sched")),
    select(rooftop_static, :id_gen, :subregion);
    on = :id_gen,
)

function trace_check(subregion)
    days = sort(filter(:subregion => ==(subregion), pv_tot), :date)
    trace = vec(permutedims(Matrix{Float64}(days[!, half_hours])))
    schedule = sort(filter(:subregion => ==(subregion), pmax_sched), :date).value
    return (
        subregion = subregion,
        intervals = length(schedule),
        max_difference_MW = maximum(abs.(trace .- schedule)),
        peak_MW = maximum(schedule),
        energy_GWh = sum(schedule) / 2 / 1000,
    )
end

pmax_check = DataFrame(trace_check.(rooftop_static.subregion))
DataFrame(
    "Subregion" => pmax_check.subregion,
    "Intervals" => pmax_check.intervals,
    "Largest difference from PV_TOT (MW)" => pmax_check.max_difference_MW,
    "Peak (MW)" => mw.(pmax_check.peak_MW, 1),
    "Energy (GWh)" => mw.(pmax_check.energy_GWh, 1),
)
````

| Subregion | Intervals | Largest difference from PV_TOT (MW) | Peak (MW) | Energy (GWh) |
|:--|--:|--:|:--|:--|
| NQ | 17520 | 5.0e-5 | 821.2 | 1617.0 |
| CQ | 17520 | 5.0e-5 | 869.4 | 1714.2 |
| GG | 17520 | 4.99985e-5 | 81.2 | 160.0 |
| SQ | 17520 | 5.0e-5 | 5724.2 | 11276.6 |
| NNSW | 17520 | 5.0e-5 | 1289.8 | 2244.4 |
| CNSW | 17520 | 5.0e-5 | 800.5 | 1390.5 |
| SNW | 17520 | 5.0e-5 | 5961.9 | 10329.5 |
| SNSW | 17520 | 5.0e-5 | 1392.0 | 2411.4 |
| VIC | 17520 | 5.0e-5 | 7202.2 | 11521.2 |
| TAS | 17520 | 4.99939e-5 | 464.2 | 696.3 |
| CSA | 17520 | 5.0e-5 | 3027.7 | 5239.8 |
| SESA | 17520 | 5.0e-5 | 124.4 | 214.1 |


The schedule matches the trace in every subregion and half-hour, and the small differences come from rounding to four decimal places.

## Where to go next

- [2024 ISP: Source data](../reference/source-data.md) lists the Core outlook and the trace folders.
- [2024 ISP: Solar and wind by reference year](../analyses/solar-and-wind-by-reference-year.md) shows how much solar and wind output changes between reference years.
