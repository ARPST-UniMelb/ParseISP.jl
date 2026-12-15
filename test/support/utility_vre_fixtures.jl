using DataFrames
using Dates

day_problems(scenario, dates) = DataFrame(
    scenario = fill(scenario, length(dates)),
    dstart = DateTime.(dates),
    dend = DateTime.(dates) .+ Hour(23),
)

# Each existing asset at its `capacity_mw` in every scenario and FY of `problems`.
vre_capacity_by_fy(existing, problems) = Dict(
    (
        Int(p.scenario),
        String(e.asset_key),
        ParseISP.financial_year_start_year(DateTime(p.dstart)),
    ) => Float64(e.capacity_mw) for p in eachrow(problems) for e in eachrow(existing)
)

function utility_vre_pmax(problems, aggregates, existing, targets, rez, profiles; kwargs...)
    result = ParseISP.schema_to_dataframe(ParseISP.MOD_GEN_PMAX)
    ParseISP.populate_utility_vre_pmax_schedule!(
        result,
        problems,
        aggregates,
        existing,
        targets,
        rez,
        profiles;
        tstep = 60,
        existing_capacity_by_fy = vre_capacity_by_fy(existing, problems),
        kwargs...,
    )
    return result
end

# Normalized utility-VRE tables, one positional tuple per row in the table's column order.
vre_aggregates(rows...) =
    foldl(push!, rows; init = ParseISP._empty_utility_vre_aggregate_ids())
vre_existing(rows...) =
    foldl(push!, rows; init = ParseISP._empty_utility_vre_existing_assets())
vre_targets(rows...) =
    foldl(push!, rows; init = ParseISP._empty_utility_vre_subregion_targets())
vre_rez_targets(rows...) =
    foldl(push!, rows; init = ParseISP._empty_utility_vre_rez_targets())
# Profile rows are `(trace_key, technology, date, half_hour_fractions, source_file)`.
vre_profiles(rows...) =
    foldl(rows; init = ParseISP._empty_utility_vre_profiles()) do table, row
        push!(table, [row[1:3]..., row[4]..., row[5], 2])
    end
