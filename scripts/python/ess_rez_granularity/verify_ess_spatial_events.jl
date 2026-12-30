using CSV
using DataFrames
using Dates
using ParseISP

function verify_ess_spatial_events(edition; factors = nothing)
    root = normpath(joinpath(@__DIR__, "..", "..", ".."))
    output = joinpath(@__DIR__, "outputs")
    input = joinpath(root, "data", "ISP$(edition == 2024 ? 24 : 26)", "pisp-downloads")
    stock = CSV.read(
        joinpath(output, "production", "production_stock_$(edition).csv"),
        DataFrame,
    )
    spatial = CSV.read(joinpath(output, "all_years_children.csv"), DataFrame)
    filter!(row -> row.edition == edition && row.geography == "source", spatial)
    child_stock = DataFrame(
        asset_key = spatial.asset .* "::" .* spatial.location,
        parent_asset_key = spatial.asset,
        scenario = Int.(spatial.scenario),
        date = [DateTime(parse(Int, fy[1:4]), 7, 1) for fy in spatial.financial_year],
        pmax = Float64.(spatial.pmax),
        subregion = spatial.bus,
        family = spatial.family,
        duration_hours = Float64.(spatial.hours),
    )
    if factors === nothing
        path = joinpath(
            input,
            "$(edition)-isp-inputs-and-assumptions-workbook.$(edition == 2024 ? "xlsx" : "xlsm")",
        )
        workbook =
            edition == 2024 ? ParseISP.read_isp2024_inputs_workbook(path) :
            ParseISP.read_isp2026_inputs_workbook(path)
        factors =
            edition == 2024 ? ParseISP.read_isp2024_technology_seasonal_ratings(workbook) :
            ParseISP.read_isp2026_technology_seasonal_ratings(workbook)
    end
    parent_names =
        edition == 2024 ? Dict("BOTN - Cethana - 20h" => "BOTN - Cethana") :
        ParseISP._ISP26_ESS_NEW_RELIABILITY_KEYS
    child_names = Dict(
        String(row.asset_key) => parent_names[String(row.parent_asset_key)] for
        row in eachrow(child_stock) if haskey(parent_names, String(row.parent_asset_key))
    )
    timeslice = ParseISP.normalize_timeslice_trace(
        ParseISP.read_timeslice_trace(
            edition == 2024 ? joinpath(input, "Traces") : input,
            edition,
        ),
    )
    regions = edition == 2024 ? ParseISP.AREA_BY_BUS : ParseISP._ISP26_BUS_NEM_REGION
    dstart, dend = ParseISP._isp_schedule_bounds(edition == 2024 ? ISP24() : ISP26())
    boundaries = [DateTime(y, 7, 1) for y = year(dstart):year(dend)]
    events(table, names) = ParseISP._storage_stock_seasonal_pmax_events(
        table,
        factors,
        names,
        regions,
        timeslice,
        [1, 2, 3],
        dstart,
        dend,
        boundaries,
    )
    parent_events, child_events =
        events(stock, parent_names), events(child_stock, child_names)
    histories(table) = Dict(
        (String(first(group.asset_key)), Int(first(group.scenario))) =>
            sort(group, :date) for group in groupby(table, [:asset_key, :scenario])
    )
    parent_raw, child_raw = histories(stock), histories(child_stock)
    parent_rated, child_rated = histories(parent_events), histories(child_events)
    child_by_parent = Dict(
        String(first(group.parent_asset_key)) => unique(String.(group.asset_key)) for
        group in groupby(child_stock, :parent_asset_key)
    )
    function value(key, scenario, date, rated, raw)
        pair = (key, scenario)
        table = get(rated, pair, nothing)
        if table !== nothing
            return ParseISP.step_value_at(eachrow(table), date, 0.0)
        end
        table = get(raw, pair, nothing)
        table === nothing && return 0.0
        history = [
            (date = DateTime(row.date), value = Float64(row.pmax)) for row in eachrow(table)
        ]
        return ParseISP.step_value_at(history, date, 0.0)
    end
    result = NamedTuple[]
    for parent in unique(String.(stock.asset_key)), scenario = 1:3
        children = child_by_parent[parent]
        dates = DateTime[dstart, dend]
        for (table, keys) in (
            (parent_raw, [parent]),
            (parent_rated, [parent]),
            (child_raw, children),
            (child_rated, children),
        )
            for key in keys
                haskey(table, (key, scenario)) &&
                    append!(dates, DateTime.(table[(key, scenario)].date))
            end
        end
        for date in sort!(unique(filter(d -> dstart <= d <= dend, dates)))
            before = value(parent, scenario, date, parent_rated, parent_raw)
            after = sum(
                value(child, scenario, date, child_rated, child_raw) for child in children
            )
            push!(
                result,
                (;
                    edition,
                    parent,
                    scenario,
                    date,
                    parent_pmax = before,
                    children_pmax = after,
                    difference_mw = after - before,
                ),
            )
        end
    end
    table = DataFrame(result)
    CSV.write(joinpath(output, "all_years_seasonal_event_check_$(edition).csv"), table)
    println(
        edition,
        ": ",
        nrow(table),
        " full-horizon seasonal/stock event states; maximum MW difference ",
        maximum(abs.(table.difference_mw)),
    )
    return table
end

if abspath(PROGRAM_FILE) == (@__FILE__)
    verify_ess_spatial_events(2024)
    verify_ess_spatial_events(2026)
end
