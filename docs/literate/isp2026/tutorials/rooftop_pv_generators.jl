#src # NOTE: Purpose: Trace the static and scheduled rooftop PV values to the Core outlook and the published generation traces.
# # 2026 ISP: Rooftop PV in the Generator tables
#
# Each of the 15 subregions has one row for rooftop PV in `Generator`, named `RTPV_<subregion>`.
# Three files give its capacity and output:
#
# | File | Values of each `RTPV` row | AEMO source |
# |---|---|---|
# | `Generator.csv` | One `capacity` and `pmax` for all scenarios and years (MW) | Core capacity outlook, Accelerated Transition, FY2025–26 |
# | `Generator_capacity_sched.csv` | Installed capacity for each scenario and financial year (MW) | Core capacity outlook of each scenario |
# | `Generator_pmax_sched.csv` | Available output for each scenario and schedule interval (MW) | `PV_TOT` trace of each scenario |
#
# Both schedules cover rooftop PV and PV non-scheduled generation (PVNSG) together.
# The static rows in `Generator.csv` do too, except in the four subregions where the Core capacity is less than rooftop PV plus PVNSG.
#
# The demand schedules contain the load before PV is subtracted, and the `RTPV` rows supply part of this load ([Choosing demand schedules](../../../editions/isp2026-demand-schedules.md#Choosing-demand-schedules)).
# A model that combines the `RTPV` rows with a demand that is already reduced by PV, such as AEMO's `OPSO_MODELLING` trace, counts the same PV twice.
#
# Read [Capacity, unit count, and seasonal pmax](capacity-unit-count-and-seasonal-pmax.md) first for how the capacity and pmax schedules differ.
#
# ## What this needs
#
# | Source | Role |
# |---|---|
# | Inputs workbook `Rooftop PV` and `PVNSG` sheets | AEMO's capacity (MW) and energy (GWh) forecasts for each component |
# | `Auxiliary/CapacityOutlook2026` | Core capacity outlook, which a ParseISP build converts from the `Core scenarios` workbooks |
# | `Traces` demand archives | Half-hourly `PV_TOT` traces in MW |
# | Built dataset | `Generator.csv` and the 2040 and 2041 schedules for both reference traces |

using DataFrames
using Dates
using Markdown
using ParseISP
using Statistics
using XLSX

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
workbook = joinpath(download_root, "2026-isp-inputs-and-assumptions-workbook.xlsm")
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")
development_path = "ODP"
reftrace_tags = ["ref2017", "ref5000"]

isfile(workbook) || error("2026 ISP inputs workbook not found: $(workbook)")
isdir(dataset_root) || error(
    "2026 ISP dataset root does not exist: $(dataset_root). Build one with build_datasets(ISP26()).",
)

scenario_name(id) = ParseISP.isp2026_scenario_label(id)
scenario_id(name) = only(id for id = 1:3 if scenario_name(id) == name)
financial_year_start(label) = parse(Int, first(label, 4))
financial_year_label(start) = "$(start)-$(lpad(string((start + 1) % 100), 2, '0'))"
financial_year_start(date::DateTime) = month(date) >= 7 ? year(date) : year(date) - 1
mw(value, digits = 3) = string(round(value; digits))

schedule_table(reftrace, year, table) = ParseISP.read_table(
    joinpath(dataset_root, development_path, reftrace, "schedule-$(year)"),
    table,
)
nothing #hide

# ## Rooftop PV and PVNSG are one category
#
# AEMO forecasts distributed PV in two parts.
# Rooftop PV is residential and commercial systems below 100 kW.
# PVNSG is "larger PV systems (between 100 kW and 30 MW, referred to as PV non-scheduled generation or PVNSG)" ([2025 IASR, p. 80](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=80)).
# The IASR states that the two "together make up total distributed PV" ([p. 82](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=82)), and the inputs workbook gives each part its own sheet.
#
# The other AEMO sources give only the total for each subregion:
#
# - The Core capacity outlook uses the technology "Rooftop and other small-scale solar". The 2026 ISP states that this technology "includes forecast residential and commercial photovoltaic (PV) systems as well as larger distributed PV systems referred to as PV non-scheduled generation (PVNSG) systems" ([2026 ISP, p. 13](../../../../../data/ISP26/pisp-reports/2026-integrated-system-plan.pdf#page=13)).
# - The demand trace component `PV_TOT` "contains half hourly regional generation traces for all embedded PV, including rooftop PV and PVNSG" ([Electricity Demand Forecasting Methodology, p. 64](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64)). AEMO gives PVNSG generation as `PV_TOT − PV`, where `PV` is its rooftop-only trace component. [AEMO demand components](../reference/demand-components.md) lists every demand trace, and [ParseISP demand schedules](../../../editions/isp2026-demand-schedules.md#Which-output-contains-each-component) shows which output contains it.
# - The PLEXOS model's `Traces\rooftop PV` folder "constrains half-hourly generation traces for rooftop and other small-scale solar" ([PLEXOS model instructions, Table 2, p. 7](../../../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=7)). Its files are `PV_TOT` traces, and [Creating RefYear5000](../../../editions/isp2026-preprocessing.md#Creating-RefYear5000) compares ParseISP's `PV_TOT` traces with them.
# - In the PLEXOS model files (`2026 ISP <scenario> Model.xml`), each region has a category for the generators that read these traces, `PV <subregion> <area>`. The category for New South Wales is "Distributed RooftopPV and PVNSG NSW".
#
# ParseISP reads capacity from the Core outlook and generation from `PV_TOT`.
# The `RTPV` rows therefore represent rooftop PV and PVNSG together.

# ## The workbook sheets and the Core outlook
#
# The `Rooftop PV` and `PVNSG` sheets have the same layout.
# Each has a capacity table (MW) and an energy table (GWh), with one row per subregion and scenario and one column per financial year.

function workbook_table(sheet, range)
    raw = XLSX.readdata(workbook, sheet, range)
    labels = string.(raw[1, 4:end])
    rows = NamedTuple[]
    for row = 2:size(raw, 1), (offset, label) in enumerate(labels)
        push!(
            rows,
            (
                scenario = scenario_id(string(raw[row, 3])),
                region = string(raw[row, 2]),
                subregion = string(raw[row, 1]),
                financial_year_start = financial_year_start(label),
                value = Float64(raw[row, 3+offset]),
            ),
        )
    end
    return DataFrame(rows)
end

rooftop_capacity = workbook_table("Rooftop PV", "B15:AH63")
pvnsg_capacity = workbook_table("PVNSG", "B15:AH63")
rooftop_energy = workbook_table("Rooftop PV", "B68:AH116")
pvnsg_energy = workbook_table("PVNSG", "B68:AH116")
nothing #hide

# ParseISP takes the `RTPV` capacity from the Core outlook, and not from the two workbook sheets.
# The table shows what each source covers:

core_all = ParseISP.read_core_outlook_aux(download_root, ISP26(), :capacity)
filter!(:Technology => ==(ParseISP.ISP26_ROOFTOP_PV_CORE_TECHNOLOGY), core_all)
core_year_columns = names(core_all)[occursin.(r"^\d{4}-\d{2}$", names(core_all))]
development_path_spread = maximum(
    maximum(
        maximum(group[!, column]) - minimum(group[!, column]) for
        column in core_year_columns
    ) for group in groupby(core_all, [:scenario_id, :Subregion])
)
development_path_spread == 0 ||
    error("Core rooftop values differ between development paths")
core = ParseISP.rooftop_pv_capacity_targets(
    core_all[core_all.CDP .== ParseISP._ISP26_ODP, :],
    ParseISP.ISP26_ROOFTOP_PV_CORE_TECHNOLOGY,
)

describe_years(table) =
    financial_year_label(minimum(table.financial_year_start)) *
    " to " *
    financial_year_label(maximum(table.financial_year_start))
DataFrame(
    "Source" => ["Rooftop PV sheet", "PVNSG sheet", "Core outlook"],
    "Regions" => [
        join(sort(unique(rooftop_capacity.region)), ", "),
        join(sort(unique(pvnsg_capacity.region)), ", "),
        join(sort(unique(core_all.Region)), ", "),
    ],
    "NEM subregions" => [
        length(setdiff(unique(rooftop_capacity.subregion), ["WEM"])),
        length(setdiff(unique(pvnsg_capacity.subregion), ["WEM"])),
        length(unique(core.subregion)),
    ],
    "Financial years" => describe_years.([rooftop_capacity, pvnsg_capacity, core]),
    "Development paths" => ["—", "—", string(length(unique(core_all.CDP)))],
)
#-

Markdown.parse(
    "The workbook sheets also cover Western Australia's Wholesale Electricity Market (`WEM`), and they run " *
    "$(maximum(rooftop_capacity.financial_year_start) - maximum(core.financial_year_start)) " *
    "years past the Core outlook. " *
    "The Core outlook gives the same capacity on all $(length(unique(core_all.CDP))) " *
    "development paths, so the choice of path does not change the `RTPV` rows.",
)
#-

# The Core outlook gives one capacity for rooftop PV and PVNSG together, so it should equal the sum of the two sheets.

capacity_comparison = innerjoin(
    rename(core, :capacity_mw => :core),
    rename(select(rooftop_capacity, Not(:region)), :value => :rooftop),
    rename(select(pvnsg_capacity, Not(:region)), :value => :pvnsg);
    on = [:scenario, :subregion, :financial_year_start],
)
capacity_comparison.difference =
    capacity_comparison.core .- capacity_comparison.rooftop .- capacity_comparison.pvnsg
nrow(capacity_comparison) == nrow(core) || error("Core rows without workbook rows")

within_rounding = count(abs.(capacity_comparison.difference) .<= 0.001)
Markdown.parse(
    "Core equals rooftop PV plus PVNSG to within 0.001 MW in **$(within_rounding) of " *
    "$(nrow(capacity_comparison))** combinations of scenario, subregion, and financial year. " *
    "The exceptions are:",
)
#-

capacity_exceptions = sort!(
    filter(:difference => value -> abs(value) > 0.001, capacity_comparison),
    [:financial_year_start, :scenario, :difference],
)
DataFrame(
    "Scenario" => scenario_name.(capacity_exceptions.scenario),
    "Subregion" => capacity_exceptions.subregion,
    "Financial year" => financial_year_label.(capacity_exceptions.financial_year_start),
    "Core (MW)" => mw.(capacity_exceptions.core),
    "Rooftop PV (MW)" => mw.(capacity_exceptions.rooftop),
    "PVNSG (MW)" => mw.(capacity_exceptions.pvnsg),
    "Core − rooftop − PVNSG (MW)" => mw.(capacity_exceptions.difference),
)
#-

large_gaps = filter(:difference => <(-1), capacity_exceptions)
(scenario_ids, gap_years) = unique.((large_gaps.scenario, large_gaps.financial_year_start))
length(scenario_ids) == length(gap_years) == 1 ||
    error("large Core gaps span several cells")
whole_gap = filter(row -> abs(row.core - row.rooftop) <= 0.001, large_gaps)
partial_gap = filter(row -> abs(row.core - row.rooftop) > 0.001, large_gaps)
other_gaps = filter(:difference => >=(-1), capacity_exceptions)
Markdown.parse(
    "The large gaps are all in $(scenario_name(only(scenario_ids))) " *
    "$(financial_year_label(only(gap_years))). There, Core equals the `Rooftop PV` sheet alone for " *
    join(whole_gap.subregion, ", ", ", and ") *
    ", so the gap is the whole PVNSG value. " *
    join(
        (
            "$(row.subregion) is $(mw(-row.difference)) MW short of its $(mw(row.pvnsg)) MW of PVNSG"
            for row in eachrow(partial_gap)
        ),
        "; ",
    ) *
    ". The other differences are at most $(mw(maximum(abs, other_gaps.difference))) MW. " *
    "The schedules start a year later, so the large gaps affect only the static rows.",
)
#-

# A study that uses only the `Rooftop PV` sheet leaves out PVNSG.
# The table gives the share of PVNSG in the NEM capacity in the last financial year of the Core outlook:

last_year = maximum(capacity_comparison.financial_year_start)
nem_totals = combine(
    groupby(filter(:financial_year_start => ==(last_year), capacity_comparison), :scenario),
    :rooftop => sum => :rooftop,
    :pvnsg => sum => :pvnsg,
    :core => sum => :core,
)
nem_totals.pvnsg_share = round.(100 .* nem_totals.pvnsg ./ nem_totals.core; digits = 1)
DataFrame(
    "Scenario ($(financial_year_label(last_year)))" => scenario_name.(nem_totals.scenario),
    "Rooftop PV (MW)" => round.(Int, nem_totals.rooftop),
    "PVNSG (MW)" => round.(Int, nem_totals.pvnsg),
    "Core (MW)" => round.(Int, nem_totals.core),
    "PVNSG share of Core (%)" => nem_totals.pvnsg_share,
)
#-

# ## The static rows in `Generator.csv`
#
# AEMO gives the capacity for each scenario and year, but a static row has only one value.
# ParseISP uses the Core capacity of FY2025–26 in Accelerated Transition for both `capacity` and `pmax`.
# FY2025–26 is the first year of the Core outlook, and Accelerated Transition has the most rooftop PV and PVNSG in every year of the schedules.
# Each row is the total of its subregion, so `n` is 1.

generator_static = ParseISP.read_table(dataset_root, "Generator")
rooftop_static = filter(:name => name -> startswith(name, "RTPV_"), generator_static)
rooftop_static.subregion = chopprefix.(rooftop_static.name, "RTPV_")

static_scenario = ParseISP._ISP26_RTPV_STATIC_SCENARIO
static_year = ParseISP._ISP26_RTPV_STATIC_FINANCIAL_YEAR
static_sources = filter(
    row -> row.scenario == static_scenario && row.financial_year_start == static_year,
    capacity_comparison,
)
static_check = innerjoin(
    select(rooftop_static, :id_gen, :name, :subregion, :capacity, :pmax, :n),
    select(static_sources, :subregion, :core, :rooftop, :pvnsg);
    on = :subregion,
)
nrow(static_check) == nrow(rooftop_static) == 15 || error("unexpected RTPV static rows")
all(isapprox.(static_check.capacity, static_check.core; atol = 1e-6)) ||
    error("static RTPV capacity differs from Core")
all(static_check.capacity .== static_check.pmax) || error("static RTPV pmax differs")
all(static_check.n .== 1) || error("static RTPV n differs from 1")

DataFrame(
    "Name" => static_check.name,
    "capacity = pmax (MW)" => mw.(static_check.capacity),
    "Rooftop PV (MW)" => mw.(static_check.rooftop),
    "PVNSG (MW)" => mw.(static_check.pvnsg),
    "Rooftop + PVNSG − capacity (MW)" =>
        mw.(static_check.rooftop .+ static_check.pvnsg .- static_check.capacity),
)
#-

static_short = filter(row -> row.rooftop + row.pvnsg - row.capacity > 1, static_check)
Markdown.parse(
    "The Core capacities of " *
    join("`" .* static_short.name .* "`", ", ", ", and ") *
    " are among the exceptions above, so these static rows contain less than rooftop PV " *
    "plus PVNSG.",
)
#-

# The static values are for the year before the schedules start (1 July 2026), so they are not the capacity on any date of a schedule.
# For example, `RTPV_NQ` has 1,199 MW in its static row, and `Generator_capacity_sched` gives 2,447 MW on 1 July 2040 in Step Change.

# ## `Generator_capacity_sched.csv`
#
# The capacity schedule copies the Core value for each scenario, subregion, and financial year.
# The Core outlook gives the capacity on 1 July, the start of the financial year (`Capacity!A2`), and ParseISP applies it from that date.
# The inputs workbook gives almost the same values for 30 June, the end of the financial year (`Rooftop PV!B5`), so AEMO's two files do not agree on the date.
# A calendar-year schedule has two steps for each generator and scenario, on 1 January (the second half of the earlier financial year) and on 1 July.
# The rows for one subregion in the 2040 schedule are:

rooftop_ids = Set(rooftop_static.id_gen)
subregion_by_id = Dict(zip(rooftop_static.id_gen, rooftop_static.subregion))
EXAMPLE_SUBREGION = "WNV"
example_id = only(rooftop_static.id_gen[rooftop_static.subregion .== EXAMPLE_SUBREGION])
example_capacity = sort!(
    filter(
        :id_gen => ==(example_id),
        schedule_table("ref2017", 2040, "Generator_capacity_sched"),
    ),
    [:scenario, :date],
)
DataFrame(
    "id_gen" => example_capacity.id_gen,
    "Scenario" => scenario_name.(example_capacity.scenario),
    "date" => example_capacity.date,
    "value (MW)" => mw.(example_capacity.value),
    "Core financial year" =>
        financial_year_label.(financial_year_start.(example_capacity.date)),
)
#-

# In each schedule, the capacity equals the Core value, and it is the same for both reference traces:

function capacity_steps(reftrace)
    steps = DataFrame[]
    schedule_root = joinpath(dataset_root, development_path, reftrace)
    for folder in sort(filter(startswith("schedule-"), readdir(schedule_root)))
        year = parse(Int, chopprefix(folder, "schedule-"))
        table = filter(
            :id_gen => in(rooftop_ids),
            schedule_table(reftrace, year, "Generator_capacity_sched"),
        )
        table.schedule .= folder
        push!(steps, table)
    end
    result = vcat(steps...)
    result.subregion = [subregion_by_id[id] for id in result.id_gen]
    result.financial_year_start = financial_year_start.(result.date)
    return result
end

capacity_by_reftrace =
    Dict(reftrace => capacity_steps(reftrace) for reftrace in reftrace_tags)
capacity_checks = DataFrame(
    "Reference trace" => String[],
    "Schedules" => String[],
    "RTPV steps" => Int[],
    "Largest difference from Core (MW)" => Float64[],
)
for reftrace in reftrace_tags
    steps = capacity_by_reftrace[reftrace]
    joined = innerjoin(steps, core; on = [:scenario, :subregion, :financial_year_start])
    nrow(joined) == nrow(steps) || error("capacity steps without a Core value")
    push!(
        capacity_checks,
        (
            reftrace,
            join(sort(unique(steps.schedule)), ", "),
            nrow(steps),
            maximum(abs.(joined.value .- joined.capacity_mw)),
        ),
    )
end
capacity_checks
#-

same_across_reftraces = isequal(
    sort(capacity_by_reftrace["ref2017"], [:schedule, :id_gen, :scenario, :date])[
        !,
        [:schedule, :id_gen, :scenario, :date, :value],
    ],
    sort(capacity_by_reftrace["ref5000"], [:schedule, :id_gen, :scenario, :date])[
        !,
        [:schedule, :id_gen, :scenario, :date, :value],
    ],
)
same_across_reftraces || error("RTPV capacity schedule depends on the reference trace")
all(
    row -> row.core > row.rooftop,
    eachrow(filter(:financial_year_start => >=(2026), capacity_comparison)),
) || error("Core rooftop capacity is not above the Rooftop PV sheet in a scheduled year")
Markdown.parse(
    "The capacity schedule therefore contains rooftop PV plus PVNSG in every scheduled " *
    "year.",
)
#-

# ## `Generator_pmax_sched.csv`
#
# The pmax schedule is AEMO's `PV_TOT` trace in MW, and ParseISP does not calculate it from the capacity.
# A study that changes the rooftop PV capacity therefore also has to scale this schedule.
# MEL, SNSW, SNW, and WNV have two PV areas, and ParseISP adds their `Area1` and `Area2` traces.
# ParseISP rounds the `RTPV` values to four decimal places.
#
# In the demand archives, `PV_TOT` is the same for every POE, so one schedule for each reference trace is enough.
# The Step Change traces for 2040 are an example:

EXAMPLE_SCENARIO = 2 # Step Change
pv_tot = Dict(
    poe => sort!(
        ParseISP.read_isp2026_distributed_pv_demand_traces(
            download_root,
            EXAMPLE_SCENARIO;
            reference_year = 2017,
            poe,
            target_years = [2040],
        ),
        [:subregion, :area, :Year, :Month, :Day],
    ) for poe in (10, 50)
)
half_hours = [lpad(string(column), 2, '0') for column = 1:48]
poe_keys = [:subregion, :area, :Year, :Month, :Day]
pv_tot[10][!, poe_keys] == pv_tot[50][!, poe_keys] ||
    error("POE tables cover different days")
poe_difference = maximum(
    maximum(abs.(pv_tot[10][!, column] .- pv_tot[50][!, column])) for column in half_hours
)
Markdown.parse(
    "The largest half-hourly difference between POE10 and POE50 is $(poe_difference) MW.",
)
#-

# In a subregion with two PV areas, the schedule is the sum of both, as these two half-hours of `RTPV_WNV` show:

function half_hourly(table)
    long = stack(table, half_hours; variable_name = :half_hour, value_name = :value)
    long.date = Date.(long.Year, long.Month, long.Day)
    long.half_hour = parse.(Int, long.half_hour)
    return combine(
        groupby(long, [:subregion, :date, :half_hour]),
        :value => sum => :area_sum,
    )
end

area_sums = half_hourly(pv_tot[10])
pmax_2040_ref2017 = filter(
    row -> row.id_gen in rooftop_ids && row.scenario == EXAMPLE_SCENARIO,
    schedule_table("ref2017", 2040, "Generator_pmax_sched"),
)
stamps = DateTime.(pmax_2040_ref2017.date)
pmax_2040_ref2017.subregion = [subregion_by_id[id] for id in pmax_2040_ref2017.id_gen]
pmax_2040_ref2017.date = Date.(stamps)
pmax_2040_ref2017.half_hour = 2 .* hour.(stamps) .+ minute.(stamps) .÷ 30 .+ 1
pmax_check = innerjoin(
    select(pmax_2040_ref2017, :subregion, :date, :half_hour, :value),
    area_sums;
    on = [:subregion, :date, :half_hour],
)
nrow(pmax_check) == nrow(pmax_2040_ref2017) == nrow(area_sums) ||
    error("pmax schedule and PV_TOT cover different half-hours")
pmax_check.difference = abs.(pmax_check.value .- round.(pmax_check.area_sum; digits = 4))

EXAMPLE_DAY = Date(2040, 9, 1)
example_day = sort!(
    filter(
        row -> row.subregion == EXAMPLE_SUBREGION && row.date == EXAMPLE_DAY,
        pmax_check,
    ),
    :half_hour,
)
wnv_areas = filter(
    row ->
        row.subregion == EXAMPLE_SUBREGION &&
        Date(row.Year, row.Month, row.Day) == EXAMPLE_DAY,
    pv_tot[10],
)
area_value(area, column) = only(wnv_areas[wnv_areas.area .== area, column])
DataFrame(
    "WNV, $(EXAMPLE_DAY), half-hour starting" => ["12:00", "13:00"],
    "Area1 (MW)" => [area_value("Area1", "25"), area_value("Area1", "27")],
    "Area2 (MW)" => [area_value("Area2", "25"), area_value("Area2", "27")],
    "RTPV_WNV pmax (MW)" => example_day.value[[25, 27]],
)
#-

Markdown.parse(
    "Over all subregions and half-hours of 2040 in Step Change, the largest difference " *
    "between the `ref2017` schedule and the rounded sum is " *
    "$(maximum(pmax_check.difference)) MW.",
)
#-

# ## Generation against capacity and energy
#
# The table compares the pmax schedule of each subregion with its capacity and with the energy forecast in the inputs workbook.
# It covers FY2040–41, from the 2040 and 2041 schedules, in Step Change with the `ref2017` trace:

function fy2041_generation(reftrace)
    pmax = vcat(
        (
            filter(
                :id_gen => in(rooftop_ids),
                schedule_table(reftrace, year, "Generator_pmax_sched"),
            ) for year in (2040, 2041)
        )...,
    )
    filter!(:date => date -> financial_year_start(date) == 2040, pmax)
    step_hours = Dates.value(Minute(minimum(diff(sort!(unique(pmax.date)))))) / 60
    result = combine(
        groupby(pmax, [:id_gen, :scenario]),
        :value => maximum => :peak,
        :value => (values -> sum(values) * step_hours / 1000) => :energy,
    )
    result.subregion = [subregion_by_id[id] for id in result.id_gen]
    result.financial_year_start .= 2040
    result.reftrace .= reftrace
    return result
end

workbook_energy = innerjoin(
    rename(select(rooftop_energy, Not(:region)), :value => :rooftop_energy),
    rename(select(pvnsg_energy, Not(:region)), :value => :pvnsg_energy);
    on = [:scenario, :subregion, :financial_year_start],
)
generation = innerjoin(
    vcat(fy2041_generation.(reftrace_tags)...),
    innerjoin(core, workbook_energy; on = [:scenario, :subregion, :financial_year_start]);
    on = [:scenario, :subregion, :financial_year_start],
)
generation.peak_ratio = generation.peak ./ generation.capacity_mw
generation.total_ratio =
    generation.energy ./ (generation.rooftop_energy .+ generation.pvnsg_energy)
generation.rooftop_ratio = generation.energy ./ generation.rooftop_energy
all(generation.rooftop_ratio .> 1) || error("PV_TOT energy is not above rooftop PV energy")

step_change = sort!(
    filter(
        row -> row.scenario == EXAMPLE_SCENARIO && row.reftrace == "ref2017",
        generation,
    ),
    :id_gen,
)
DataFrame(
    "Subregion" => step_change.subregion,
    "Capacity (MW)" => round.(Int, step_change.capacity_mw),
    "Peak pmax (MW)" => round.(Int, step_change.peak),
    "Peak ÷ capacity" => mw.(step_change.peak_ratio, 2),
    "PV_TOT energy (GWh)" => round.(Int, step_change.energy),
    "Rooftop PV sheet energy (GWh)" => round.(Int, step_change.rooftop_energy),
    "Rooftop + PVNSG energy (GWh)" =>
        round.(Int, step_change.rooftop_energy .+ step_change.pvnsg_energy),
    "Energy ÷ rooftop + PVNSG" => mw.(step_change.total_ratio, 2),
    "Energy ÷ rooftop" => mw.(step_change.rooftop_ratio, 2),
)
#-

# The next table gives the range of each ratio over all subregions and scenarios:

ratio_range(
    values,
) = "$(round(minimum(values); digits = 2)) to $(round(maximum(values); digits = 2))"
combine(
    groupby(generation, :reftrace),
    :peak_ratio => ratio_range => "Peak ÷ capacity",
    :total_ratio => ratio_range => "Energy ÷ rooftop + PVNSG",
    :rooftop_ratio => ratio_range => "Energy ÷ rooftop",
)
#-

# In FY2040–41, the highest half-hourly output of each subregion is 69% to 78% of its scheduled capacity.
# A capacity factor that divides by this peak instead of the capacity in `Generator_capacity_sched` is therefore too high.
#
# The `PV_TOT` energy is close to rooftop PV plus PVNSG and well above rooftop PV alone.
# The match is not exact, because the energy of the trace changes with the weather of the reference trace, and the workbook gives one value for each scenario and year.

clearest = step_change[argmax(step_change.rooftop_ratio .- step_change.total_ratio), :]
Markdown.parse(
    "The two ratios differ most where PVNSG is a large part of the total. In $(clearest.subregion), " *
    "the trace energy is $(mw(clearest.total_ratio, 2)) times rooftop PV plus PVNSG and " *
    "$(mw(clearest.rooftop_ratio, 2)) times rooftop PV alone.",
)
#-

# ## Other non-scheduled generation (ONSG)
#
# The inputs workbook has a third sheet of small generation, `ONSG`.
# The IASR defines other non-scheduled generation (ONSG) as "in service generation under 30 MW and are not PV" ([2025 IASR, p. 57](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=57)).
# Because ONSG is not PV, it is not part of `PV_TOT`, and the `RTPV` rows exclude it.
#
# AEMO represents ONSG in two places, and neither is a generator in the PLEXOS model:
#
# - ONSG generation is forecast from installed capacity and historical capacity factors, "offsetting the electricity consumption in the forecast" ([2025 IASR, p. 58](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=58)). The demand traces are therefore already net of ONSG output. In the PLEXOS model files, each node takes its load from the subregional `OPSO_MODELLING_PVLITE` trace, and no object represents ONSG.
# - AEMO's ONSG capacity excludes ONSG "that is used solely as peaking capacity", "as these generators are modelled as part of AEMO's DSP forecast instead" ([2025 IASR, p. 57](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=57)). ParseISP writes the DSP forecast to `DER_pred_sched.csv`.
#
# The `ONSG` worksheet gives only installed capacity.
# A model that adds ONSG as generators counts its output twice, because this output is already subtracted from the demand schedules.
#
# The PLEXOS model files also have a generator category named "Non-scheduled".
# Its two members, Tully Sugar Mill Biomass and Mugga Lane Renewable Hybrid, are biomass generators that the inputs workbook lists with the other existing and committed generators, so they are not ONSG.
# ParseISP writes both to `Generator.csv`:

non_scheduled = filter(
    :name => in(["Tully Sugar Mill Biomass", "Mugga Lane Renewable Hybrid"]),
    generator_static,
)
nrow(non_scheduled) == 2 ||
    error("non-scheduled biomass generators missing from Generator.csv")
select(non_scheduled, :id_gen, :name, :fuel, :capacity, :n)
#-

# ## Where to go next
#
# - [Rooftop PV sheet](../reference/sources/inputs_and_assumptions/rooftop-pv.md) and [PVNSG sheet](../reference/sources/inputs_and_assumptions/pvnsg.md) show the workbook tables.
# - [Creating RefYear5000](../../../editions/isp2026-preprocessing.md#Creating-RefYear5000) describes how the rolling reference trace is composed.
