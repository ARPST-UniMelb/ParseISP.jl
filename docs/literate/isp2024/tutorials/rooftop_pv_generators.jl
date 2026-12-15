#src # NOTE: Purpose: Trace static and scheduled distributed PV capacity and availability to the 2024 ISP sources.
# # 2024 ISP: Rooftop PV in the Generator tables
#
# Each of the 12 subregions has one rooftop PV generator, represented as `RTPV_<subregion>` in ParseISP output.
# Three output files describe it:
#
# | File | What the `RTPV` rows hold |
# |---|---|
# | `Generator.csv` | One static `capacity` and `pmax` per subregion (MW) |
# | `Generator_capacity_sched.csv` | Installed capacity for each scenario and financial year (MW) |
# | `Generator_pmax_sched.csv` | Available output for each scenario and schedule interval (MW) |
#
# Read [Capacity, unit count, and seasonal pmax](capacity-unit-count-and-seasonal-pmax.md) first for how the capacity and pmax schedules differ.
#
# ## What this needs
#
# | Source | Role |
# |---|---|
# | `Core` outlook workbooks | Core capacity outlook of each scenario |
# | `Traces` demand folders | Half-hourly `PV_TOT` traces in MW |
# | Built dataset | `Generator.csv` and the 2030 schedules for reference trace 2017 |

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
    "2024 ISP dataset root does not exist: $(dataset_root). Build one with build_ISP24_datasets.",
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
nothing #hide

# ## Rooftop PV and PVNSG are one category
#
# AEMO forecasts distributed PV in two parts, rooftop PV and larger PV non-scheduled generation (PVNSG).
# The Core capacity outlook gives their total under the technology "Distributed PV", and the `PV_TOT` demand trace component gives their total generation, as [2024 ISP: Source data](../reference/source-data.md#Model-and-trace-files) describes.
# ParseISP reads capacity from the Core outlook and generation from `PV_TOT`, so the `RTPV` rows represent rooftop PV and PVNSG together.
#
# The Core outlook has one row for each development path, and the build reads the rows of the optimal development path, `CDP14`.

core = vcat(
    [
        ParseISP.rooftop_pv_capacity_targets(
            filter(
                :CDP => ==("CDP14"),
                ParseISP._read_isp_core_outlook(Val(2024), download_root, :capacity, id),
            ),
            ParseISP.ISP24_ROOFTOP_PV_CORE_TECHNOLOGY,
        ) for id = 1:3
    ]...,
)
nothing #hide

# ## The static rows in `Generator.csv`
#
# A static row has one value for all scenarios.
# The build takes it from one Core cell, Green Energy Exports in financial year 2023-24, and writes it to both `capacity` and `pmax`.
# Each `RTPV` row has `n = 1`.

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
@assert nrow(static_check) == nrow(rooftop_static) == 12 #hide
@assert all(isapprox.(static_check.capacity, static_check.core; atol = 1e-6)) #hide
@assert all(static_check.capacity .== static_check.pmax) #hide
@assert all(static_check.n .== 1) #hide
DataFrame(
    "Name" => static_check.name,
    "capacity = pmax (MW)" => mw.(static_check.capacity),
    "Core, Green Energy Exports, 2023-24 (MW)" => mw.(static_check.core),
)
#-

# Financial year 2023-24 is before the scheduled period, which starts on 1 July 2024, so no schedule uses this cell.
# Use the schedules, not the static row, for the capacity of any scenario or year.
#
# ## `Generator_capacity_sched.csv`
#
# The capacity schedule copies the Core value for each scenario, subregion, and financial year.
# A calendar-year schedule has two steps for each generator and scenario, on 1 January (the second half of the earlier financial year) and on 1 July.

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
@assert nrow(capacity_check) == nrow(capacity_sched) == 12 * 3 * 2 #hide
@assert all(isapprox.(capacity_check.value, capacity_check.core; atol = 1e-6)) #hide

DataFrame(
    "Scenario" => scenario_name.(capacity_check.scenario),
    "Date" => capacity_check.date,
    "Financial year" => financial_year_label.(capacity_check.financial_year_start),
    "RTPV_NQ capacity (MW)" => mw.(capacity_check.value),
)[
    capacity_check.subregion .== "NQ",
    :,
]
#-

# Every capacity row of every subregion equals its Core cell.
#
# ## `Generator_pmax_sched.csv`
#
# The pmax schedule is the `PV_TOT` trace itself, in MW.
# It is not the capacity multiplied by a normalised profile.
# The build reads `PV_TOT` from the demand folder of each subregion and scenario with the selected reference trace and the first requested POE.

EXAMPLE_SCENARIO = 2 # Step Change
pv_tot = ParseISP._isp2024_normalized_profiles(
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
@assert all(pmax_check.intervals .== Dates.daysinyear(YEAR) * 48) #hide
@assert maximum(pmax_check.max_difference_MW) < 1e-3 #hide
DataFrame(
    "Subregion" => pmax_check.subregion,
    "Intervals" => pmax_check.intervals,
    "Largest difference from PV_TOT (MW)" => pmax_check.max_difference_MW,
    "Peak (MW)" => mw.(pmax_check.peak_MW, 1),
    "Energy (GWh)" => mw.(pmax_check.energy_GWh, 1),
)
#-

# In every subregion the Step Change schedule for 2030 matches the POE10 `PV_TOT` trace in every half-hour interval, to the four decimal places the schedule keeps.
#
# ## Summary
#
# | Output | Source | Covers PVNSG |
# |---|---|---|
# | `Generator.csv` `capacity` and `pmax` | Core "Distributed PV", Green Energy Exports, 2023-24 | Yes |
# | `Generator_capacity_sched.csv` | Core "Distributed PV", each scenario and financial year | Yes |
# | `Generator_pmax_sched.csv` | `PV_TOT` trace in MW | Yes |
#
# ## Where to go next
#
# - [2024 ISP: Source data](../reference/source-data.md) lists the Core outlook and the trace folders.
# - [2024 ISP: Reference trace 4006](../analyses/reference-trace-4006.md) shows how the rolling reference trace reuses historical weather years.
