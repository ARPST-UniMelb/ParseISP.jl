#src # NOTE: Purpose: Validate generated schedule keys and compare installed utility renewable capacity with the Core outlook.
# # 2026 ISP: Generated-output consistency
#
# The optimal development path dataset stores assets in static tables and time-varying values in annual schedules. The default selection uses reference year 2017 and the 2030 planning year.

using DataFrames
using Dates
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")

reference = "ref2017"
period = "schedule-2030"
schedule_dir = joinpath(dataset_root, "ODP", reference, period)
static_table(name) = ParseISP.read_table(dataset_root, name)
schedule_table(name) = ParseISP.read_table(schedule_dir, name)
nothing #hide

# ## Schedule identifiers
#
# Each schedule identifies its asset by the key in the corresponding static table. Data centre schedules use the NEM area key, and the electrolyser energy schedule uses the hydrogen demand key.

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
# The installed capacity steps in `Generator_capacity_sched.csv` use the optimal development path rows in `Capacity!A3:AC7737` of the [AEMO Core scenario workbooks](https://www.aemo.com.au/-/media/files/major-publications/isp/2026/supporting-materials/2026-isp-generation-and-storage-outlook.zip?rev=b64eda28a46b4d3eb3e4b3cbafea3f84&sc_lang=en). The wind schedule combines onshore and offshore capacity within each subregion. A January step uses the financial year that began the previous July.
#
# ParseISP assigns Guthries Gap Solar Power Station to CQ, where the Fitzroy REZ (Q6) is located. AEMO's [Summary Mapping](../reference/sources/inputs_and_assumptions/summary-mapping.md) labels the station SQ and Q6. The comparison transfers the station's installed MW from SQ to CQ using [Maximum capacity](../reference/sources/inputs_and_assumptions/maximum-capacity.md).

capacity = schedule_table("Generator_capacity_sched")
generators = static["Generator"]
vre = filter(
    :name => name -> startswith(name, "LSPV_") || startswith(name, "WIND_"),
    generators,
)
installed = innerjoin(capacity, select(vre, :id_gen, :name); on = :id_gen)
@assert Set(installed.id_gen) == Set(vre.id_gen) #hide
@assert allunique(select(installed, :id_gen, :scenario, :date)) #hide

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
    @assert all(iszero, gaps) #hide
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
