#src # NOTE: Purpose: Validate generated schedule keys, and compare installed utility renewable capacity with the Core outlook.
# # 2024 ISP: Generated-output consistency
#
# The optimal development path dataset stores assets in static tables and their time-varying values in annual schedules. The comparisons use the 2030 schedules for the rolling reference trace `4006`.
# For the POEs in the dataset, every table that a build writes is present, every schedule key has a row in its static table, and the utility-scale solar and wind capacity equals the Core outlook.

using DataFrames
using Dates
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")
dataset_root = joinpath(working_directory, "data", "ISP24", "pisp-datasets")

reference = "ref4006"
period = "schedule-2030"
schedule_dir = joinpath(dataset_root, "ODP", reference, period)
static_table(name) = ParseISP.read_table(dataset_root, name)
schedule_table(name) = ParseISP.read_table(schedule_dir, name)
nothing #hide

# ## Tables in the build
#
# A schedule that varies with POE has a separate table for each applicable POE.
# The comparison counts each table name once across CSV and Arrow files and checks the names against what the build is expected to write.
# It takes the POEs from the names of the files, so it does not show when every table of one POE is missing.

table_names(folder) = unique!([
    splitext(file)[1] for
    file in readdir(folder) if lowercase(splitext(file)[2]) in (".csv", ".arrow")
])

static_names = table_names(dataset_root)
schedule_names = table_names(schedule_dir)
poe_matches = filter(!isnothing, match.(r"_poe(\d+)_sched$", schedule_names))
poes = sort!(unique!([parse(Int, found[1]) for found in poe_matches]))

schedule_fields = ParseISP._isp_request_tables(
    ISP24(),
    collect(fieldnames(ParseISP.ParseISPtimeVarying)),
    poes,
)
poe_fields = intersect(schedule_fields, ParseISP._POE_OUTPUT_FIELDS)
static_written = [
    ParseISP._output_filename(field, nothing) for
    field in ParseISP._isp_static_fields(ISP24())
]
schedules_written = vcat(
    [
        ParseISP._output_filename(field, nothing) for
        field in setdiff(schedule_fields, poe_fields)
    ],
    [
        ParseISP._output_filename(field, poe) for poe in poes for
        field in ParseISP._isp_poe_tables(ISP24(), poe, poe_fields)
    ],
)

differences =
    [symdiff(static_written, static_names), symdiff(schedules_written, schedule_names)]
@assert all(isempty, differences) #hide
DataFrame(
    "Tables" => ["Static tables", "Schedules of 2030"],
    "Written by a build" => [length(static_written), length(schedules_written)],
    "In the dataset" => [length(static_names), length(schedule_names)],
    "In only one of the two" =>
        [isempty(names) ? "None" : join(names, ", ") for names in differences],
)

# ## Schedule identifiers
#
# A schedule key identifies its asset in the corresponding static table.

static = Dict(
    name => static_table(name) for name in ("DER", "Demand", "ESS", "Generator", "Line")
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
    asset_ids = Set(skipmissing(static[asset][!, key]))
    schedule_ids = Set(table[!, key])
    @assert !any(ismissing, schedule_ids) stem #hide
    @assert issubset(schedule_ids, asset_ids) stem #hide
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
@assert !isempty(rows) #hide
(
    frame ->
        rename(frame, Pair.(names(frame), ["Schedule", "Key", "Assets", "Unmatched keys"]))
)(
    DataFrame(rows),
)

# ## Utility-scale solar and wind capacity
#
# `Generator_capacity_sched.csv` gives installed capacity for each financial year. The comparison uses the optimal development path (`CDP14`) in `Capacity!A3:AG5000` of the [Core workbooks](../reference/source-data.md). Wind combines onshore and offshore capacity in each subregion.

spec = ParseISP.source_spec(:core_capacity_outlook, 2024)
capacity = schedule_table("Generator_capacity_sched")
vre = filter(
    :name => name -> startswith(name, "LSPV_") || startswith(name, "WIND_"),
    static["Generator"],
)
installed = innerjoin(capacity, select(vre, :id_gen, :name); on = :id_gen)
@assert Set(installed.id_gen) == Set(vre.id_gen) #hide
@assert allunique(select(installed, :id_gen, :scenario, :date)) #hide
comparisons = NamedTuple[]
for group in groupby(installed, :scenario)
    scenario = ParseISP.ISP24_SCENARIO_NAME_BY_ID[first(group.scenario)]
    path = ParseISP.source_path(
        download_root,
        spec;
        core_workbook = "2024 ISP - $(scenario) - Core.xlsx",
    )
    raw = dropmissing(ParseISP.read_xlsx_with_header(path, spec), [:CDP, :Technology])
    outlook = filter(
        row ->
            row.CDP == "CDP14" &&
            row.Technology in ("Utility solar", "Wind", "Offshore wind"),
        raw,
    )
    outlook.asset = [
        (row.Technology == "Utility solar" ? "LSPV_" : "WIND_") * row.Subregion for
        row in eachrow(outlook)
    ]
    by_asset = groupby(outlook, :asset)
    gaps = map(eachrow(group)) do row
        fy = ParseISP.financial_year_start_year(DateTime(row.date))
        column = "$(fy)-$(lpad(string((fy + 1) % 100), 2, '0'))"
        return abs(row.value - sum(by_asset[(row.name,)][!, column]))
    end
    @assert all(iszero, gaps) scenario #hide
    push!(
        comparisons,
        (scenario, compared_steps = length(gaps), maximum_difference_mw = maximum(gaps)),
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
