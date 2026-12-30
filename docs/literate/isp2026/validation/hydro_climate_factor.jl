#src # NOTE: Purpose: Compare the 2026 ISP dataset built with `climate_factor_hydro_inflow = true` against the same build without it. Show which tables change, how much inflow each area loses in each scenario and year, and which worksheet column each kind of inflow takes.
# # 2026 ISP: Hydro climate factor
#
# AEMO's 2024 ISP lowers hydro inflow for climate change with the [`Hydro Climate Factor`](../../isp2024/reference/sources/inputs_and_assumptions/hydro-climate-factor.md) worksheet. The 2026 ISP does not:
#
# > "Removed 'Hydro Climate Factor' worksheet (factors no longer used). Impacts of Climate Change on hydro inflow variability is captured through the use of a wide range of hydro inflow pattern reference years, which include extreme drought and extreme wet weather." (2026 inputs workbook, [`Change Log`](../reference/sources/inputs_and_assumptions/change-log.md))
#
# Building the 2026 ISP with [`climate_factor_hydro_inflow = true`](../../../api.md#Hydro-climate-factor) applies the 2024 factor to its inflow.
# This is a sensitivity and not part of AEMO's 2026 ISP.
# Slower Growth takes the factor of Progressive Change, Step Change that of Step Change, and Accelerated Transition that of Green Energy Exports.
#
# The tables compare two datasets: `pisp-datasets`, the standard dataset without the factor, and `pisp-datasets-hydro`, built with it.
# The comparison uses `reftrace = [2017]`, which repeats the same hydrological year in every financial year, so the inflow of 2030 and 2045 differs only by the factor.

using DataFrames
using Dates
using Printf
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
data_root = joinpath(working_directory, "data", "ISP26")
download_root = joinpath(data_root, "pisp-downloads")

DEFAULT_ROOT = joinpath(data_root, "pisp-datasets")
FACTOR_ROOT = joinpath(data_root, "pisp-datasets-hydro")
YEARS = (2030, 2045)
SCENARIOS = 1:3

isdir(DEFAULT_ROOT) || error(
    "2026 ISP standard dataset root does not exist: $(DEFAULT_ROOT). Build one with " *
    "build_datasets(ISP26()).",
)
isdir(FACTOR_ROOT) || error(
    "2026 ISP hydro dataset root does not exist: $(FACTOR_ROOT). Build one with " *
    "build_datasets(ISP26(); climate_factor_hydro_inflow = true).",
)

schedule(root, year, table) =
    ParseISP.read_table(joinpath(root, "ODP", "ref2017", "schedule-$(year)"), table)
nothing #hide

# ## Tables that change
#
# The factor changes only the two inflow schedules.
# Capacity, storage energy (`Generator.emax` and `ESS.emax`), and all other static tables and schedules stay the same.

dataset_tables(root) = sort([
    relpath(joinpath(directory, file), root) for (directory, _, files) in walkdir(root)
    for file in files if lowercase(splitext(file)[2]) in (".csv", ".arrow")
])
tables = dataset_tables(FACTOR_ROOT)
same_table(file) = read(joinpath(DEFAULT_ROOT, file)) == read(joinpath(FACTOR_ROOT, file))
unchanged = filter(same_table, tables)
@assert all(file -> isfile(joinpath(DEFAULT_ROOT, file)), tables) #hide
@assert all(contains("_inflow_sched"), setdiff(tables, unchanged)) #hide

function changed_rows(table, year)
    default = schedule(DEFAULT_ROOT, year, table).value
    factor = schedule(FACTOR_ROOT, year, table).value
    return "$(count(default .!= factor)) of $(length(default))"
end

DataFrame(
    "Table" => [
        "`Generator_inflow_sched`",
        "`ESS_inflow_sched`",
        "$(length(unchanged)) other tables",
    ],
    (
        "Rows changed in $(year)" => [
            changed_rows("Generator_inflow_sched", year),
            changed_rows("ESS_inflow_sched", year),
            "none",
        ] for year in YEARS
    )...,
)

# About half of the rows in `Generator_inflow_sched` do not change.
# They belong to Kareeya and Barron Gorge in North Queensland, where the factor is zero.

# ## Inflow by area
#
# The factor depends on the area, scenario, and financial year.
# The table gives the inflow of all hydro generators and pumped hydro storage in each area for a calendar year, in GWh, and the change from the default in parentheses.

bus = ParseISP.read_table(DEFAULT_ROOT, "Bus")
bus_name = Dict(bus.id_bus .=> bus.name)
area(id_bus) =
    bus_name[id_bus] == "TAS" ? "Tasmania" :
    bus_name[id_bus] == "NQ" ? "North Queensland" : "South QLD, NSW, VIC"

## These stations have an annual energy limit and no natural inflow trace.
LIMIT_ONLY = ("Bogong / Mackay", "West Kiewa")

## One row per step of an inflow schedule, with both values and the unit-hours for which it holds.
## The unit count comes from the `n` schedule, or from static `n` for an asset without a row there.
function inflow_steps(year, static, id)
    table = "$(static)_inflow_sched"
    steps = innerjoin(
        schedule(DEFAULT_ROOT, year, table),
        select(schedule(FACTOR_ROOT, year, table), [id, :scenario, :date, :value]);
        on = [id, :scenario, :date],
        renamecols = "" => "_factor",
    )
    assets = ParseISP.read_table(DEFAULT_ROOT, static)
    steps = innerjoin(steps, select(assets, [id, :name, :id_bus, :n]); on = id)
    units = semijoin(schedule(DEFAULT_ROOT, year, "$(static)_n_sched"), steps; on = id)
    units = select(units, [id, :scenario], :value => :scheduled_n)
    steps = leftjoin(steps, units; on = [id, :scenario], validate = (false, true))
    steps.n = coalesce.(steps.scheduled_n, steps.n)
    sort!(steps, [id, :scenario, :date])
    transform!(
        groupby(steps, [id, :scenario]),
        :date => (date -> [date[2:end]; DateTime(year + 1)]) => :until,
    )
    return DataFrame(
        year = year,
        scenario = Int.(steps.scenario),
        area = area.(steps.id_bus),
        limit_only = in.(steps.name, Ref(LIMIT_ONLY)),
        financial_year = ParseISP.financial_year_start_year.(steps.date),
        default = Float64.(steps.value),
        factor = Float64.(steps.value_factor),
        unit_hours = steps.n .* (steps.until .- steps.date) ./ Hour(1),
    )
end

steps = reduce(
    vcat,
    [
        inflow_steps(year, static, id) for year in YEARS for
        (static, id) in (("Generator", :id_gen), ("ESS", :id_ess))
    ],
)

@assert all(>(0), steps.unit_hours) #hide

energy_gwh(value, unit_hours) = sum(value .* unit_hours) / 1000
energy = combine(
    groupby(steps, [:area, :year, :scenario]; sort = true),
    [:default, :unit_hours] => energy_gwh => :default,
    [:factor, :unit_hours] => energy_gwh => :factor,
)
energy.change = 100 .* (energy.factor ./ energy.default .- 1)

by_area = DataFrame([
    (
        area = first(rows.area),
        year = first(rows.year),
        default = round(Int, first(rows.default)),
        (
            Symbol(ParseISP.isp2026_scenario_label(row.scenario)) =>
                @sprintf("%.0f (%.1f%%)", row.factor, row.change) for
            row in eachrow(rows)
        )...,
    ) for rows in groupby(energy, [:area, :year])
])
rename(by_area, :area => "Area", :year => "Year", :default => "Default, every scenario")

#-
change(area, year) = energy[(energy.area .== area) .& (energy.year .== year), :change]
mainland, tasmania = change.("South QLD, NSW, VIC", YEARS), change.("Tasmania", YEARS)
@assert all(rows -> allequal(round.(rows.default; digits = 6)), groupby(energy, :area)) #hide
@assert all(argmin(values) == 1 for values in mainland) && mainland[2][1] < mainland[1][1] #hide
@assert all(mainland[2][2:3] .> mainland[1][2:3]) && all(tasmania[2] .> tasmania[1]) #hide

# **Insights**
#
# - Without the factor, inflow is the same in the three scenarios and in both years.
# - In South QLD, NSW, and VIC, the factor lowers inflow most in Slower Growth, and more in 2045 than in 2030. In the other two scenarios, the reduction is slightly smaller in 2045.
# - In Tasmania, the reduction is smaller in 2045 than in 2030 in all three scenarios.
# - In North Queensland, the factor is zero.

# ## Worksheet column of each inflow
#
# Inflow from a trace takes the factor of its own financial year.
# An annual energy limit takes the factor of the next financial year, as in AEMO's 2024 ISP files ([evidence](../../isp2024/reference/hydro-parameters-and-constants.md#Climate-factor-in-the-published-inflow)).
# In the 2026 ISP, this applies to Bogong / Mackay and West Kiewa, which have an annual limit and no trace.
#
# The table shows the change in the first financial year of each dataset year.
# Each change equals the factor in the worksheet column shown.

climate_scalars = ParseISP.read_isp2024_hydro_climate_scalars(download_root)
fy_label(start) = "$(start)–$(lpad(string(mod(start + 1, 100)), 2, '0'))"

columns = NamedTuple[]
for rows in groupby(steps, [:limit_only, :area, :financial_year]; sort = true)
    financial_year = first(rows.financial_year)
    financial_year in YEARS .- 1 || continue
    limit_only, area_name = first(rows.limit_only), first(rows.area)
    column = financial_year + limit_only
    changes = map(SCENARIOS) do scenario
        inflow = filter(row -> row.scenario == scenario && row.default != 0, rows)
        ratios = extrema(inflow.factor ./ inflow.default)
        worksheet = climate_scalars[(area_name, scenario)][column]
        @assert all(isapprox.(ratios, worksheet)) #hide
        @sprintf("%.2f%%", 100 * (first(ratios) - 1))
    end
    push!(
        columns,
        (
            inflow = limit_only ? "Annual limits" : "Traces",
            area = area_name,
            financial_year = fy_label(financial_year),
            column = fy_label(column),
            slower = changes[1],
            step = changes[2],
            accelerated = changes[3],
        ),
    )
end
rename(
    DataFrame(columns),
    [
        "Inflow",
        "Area",
        "Financial year",
        "Worksheet column",
        ParseISP.isp2026_scenario_label.(SCENARIOS)...,
    ],
)
