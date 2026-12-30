const _ISP24_UTILITY_VRE_CONFIG = (
    solar = (
        technology = :solar,
        aggregate_order = ParseISP.LARGE_SOLAR_BUS_ORDER,
        existing_trace_source = ISP24_EXISTING_SOLAR_TRACE_SOURCE,
        rez_trace_source = ISP24_REZ_SOLAR_TRACE_SOURCE,
    ),
    wind = (
        technology = :wind,
        aggregate_order = ParseISP.LARGE_WIND_BUS_ORDER,
        existing_trace_source = ISP24_EXISTING_WIND_TRACE_SOURCE,
        rez_trace_source = ISP24_REZ_WIND_TRACE_SOURCE,
    ),
)

# NOTE: The 2024 REZ capacity outlook has Non-REZ rows (`N0`, `V0`) and a `T5` offshore row
# outside the IASR `Renewable Energy Zones` sheet, holding up to 0.00104652 MW. These rows are
# dropped. The Core subregion target still holds their MW, so the pmax total still equals Core.
const _ISP24_UTILITY_VRE_TECHNOLOGIES = ("Utility solar", "Wind", "Offshore wind")
const _ISP24_REZ_VRE_TECHNOLOGIES = ("Solar", "Wind", "Offshore Wind")

# NOTE: Unit IDs in the 2024 IASR `Retirement` sheet that differ from the unit names in the
# 2024 PLEXOS models. A blank DUID falls back to the generator name.
const _ISP24_PLEXOS_UNIT_ALIASES = Dict(
    "KiataWF1" => "KIATAWF1",
    "OAKEYSF1" => "OAKEY1SF",
    "Port Augusta Renewable Energy Park - Solar" => "PAREPS1",
    "Mortlake South Wind Farm" => "MRTLSWF1",
    "Port Augusta Renewable Energy Park - Wind" => "PAREPW1",
    "Dulacca Wind Farm" => "DULAWF1",
    "Edenvale Solar Park" => "EDENVSF1",
    "HVWAPV1" => "HVWWPV1",
    "GGSF" => "Girgarre Solar Farm",
    "FLYCRKWF" => "Flyers Creek Wind Farm",
    "QPSF" => "Quorn Park Solar Farm",
    "COPBEL" => "Coppabella Wind Farm",
    "Kiamal Solar Farm – Stage 2" => "Kiamal Solar Farm - Stage 2",
    "New England Solar Farm - stage 2" => "New England Solar Farm 2",
)

# NOTE: The 2024 IASR `Retirement` sheet repeats one DUID on every row of two stations: three
# `DUNDWF2` rows for Dundonnell Wind Farm and two `SNOWNTH1` rows for Snowtown S2 Wind Farm. The
# 2024 PLEXOS models hold each unit with its own trace.
const _ISP24_PLEXOS_STATION_UNITS = Dict(
    "Dundonnell Wind Farm" => ("DUNDWF1", "DUNDWF2", "DUNDWF3"),
    "Snowtown S2 Wind Farm" => ("SNOWNTH1", "SNOWSTH1"),
)

# Wind and solar aggregates take the IASR new-entrant auxiliary load of their technology,
# because new-entrant capacity outgrows the existing units over the planning horizon. The
# 2024 IASR gives existing wind and solar the same values. The summary repeats each
# technology's value for every region.
function _isp2024_new_entrant_auxiliary_load(summary_cells, technology)
    header = strip.(string.(summary_cells[1, :]))
    technology_column = only(findall(==("Technology type"), header))
    aux_column = only(findall(==("Auxiliary load (%)"), header))
    return only(
        unique(
            Float64(summary_cells[row, aux_column]) for row = 2:size(summary_cells, 1) if
            isequal(summary_cells[row, technology_column], technology)
        ),
    )
end

function _build_isp2024_vre_aggregate_rows(
    buses::DataFrame,
    existing_source::DataFrame,
    aggregate_order,
    technology::Symbol;
    aux::Real,
)
    rows = NamedTuple[]
    for (output_order, subregion) in enumerate(aggregate_order)
        bus_data = buses[buses[!, :name] .== subregion, :]
        matching = existing_source[existing_source[!, 4] .== subregion, :]
        static_capacity = Float64(sum(matching[!, 7]; init = 0.0))
        prefix = _utility_vre_prefix(technology)
        fuel = technology == :solar ? "Solar" : "Wind"
        tech = technology == :solar ? "LargePV" : "Wind"
        asset_key = "$(prefix)_$(subregion)"
        push!(
            rows,
            build_vre_generator_row(
                output_order,
                asset_key,
                fuel,
                tech,
                static_capacity;
                id_bus = Int(bus_data[!, :id_bus][1]),
                latitude = Float64(bus_data[!, :latitude][1]),
                longitude = Float64(bus_data[!, :longitude][1]),
                aux,
            ),
        )
    end
    return DataFrame(rows)
end

# NOTE: Every 2024 PLEXOS wind and solar retirement falls on 1 July of the IASR closure year.
# The `Retirement` sheet also lists `NUMURSF2` for Numurkah Solar Farm, which has no object in
# the 2024 PLEXOS models; `NUMURSF1` carries the whole 99.95 MW.
"""Map each PLEXOS unit name to its existing 2024 utility wind or solar asset, from the IASR
`Retirement` sheet rows `(generator name, DUID, closure year)`."""
function _isp2024_vre_plexos_units(asset_names, retirement_rows::DataFrame)
    station(name) = lowercase(strip(rstrip(strip(String(name)), '*')))
    asset_by_station = Dict(station(name) => String(name) for name in asset_names)
    asset_by_unit = Dict{String,String}()
    for row in eachrow(retirement_rows)
        row[1] === missing && continue
        asset = get(asset_by_station, station(row[1]), nothing)
        (asset === nothing || haskey(_ISP24_PLEXOS_STATION_UNITS, asset)) && continue
        # XLSX stores a carriage return inside one DUID cell as `_x000D_`.
        unit = strip(replace(string(coalesce(row[2], "")), "_x000D_" => ""))
        unit = isempty(unit) ? strip(String(row[1])) : unit
        asset_by_unit[get(_ISP24_PLEXOS_UNIT_ALIASES, unit, String(unit))] = asset
    end
    for asset in asset_names, unit in get(_ISP24_PLEXOS_STATION_UNITS, asset, ())
        asset_by_unit[unit] = asset
    end
    return asset_by_unit
end

"""Return the 2024 IASR utility wind and solar stations: Existing and Committed generators at
their IASR MW, and Anticipated and Additional projects, not yet built, at zero MW."""
function _isp2024_vre_station_rows(inputs_workbook::ISP2024InputsWorkbook)
    tables = (
        (_build_isp2024_existing_and_committed_generators(inputs_workbook), true),
        (
            read_xlsx_with_header(
                inputs_workbook,
                ISP24_ANTICIPATED_GENERATOR_SUMMARY_SOURCE,
            ),
            false,
        ),
        (
            read_xlsx_with_header(
                inputs_workbook,
                ISP24_ADDITIONAL_GENERATOR_SUMMARY_SOURCE,
            ),
            false,
        ),
    )
    rows = NamedTuple[]
    for (table, built) in tables, row in eachrow(table)
        kind = coalesce(row[2], "")
        technology =
            occursin("olar", kind) ? :solar : occursin("ind", kind) ? :wind : continue
        # Wind takes `Maximum capacity`, solar its `Winter rating`.
        capacity = built ? Float64(row[technology == :solar ? 10 : 7]) : 0.0
        push!(
            rows,
            (
                station = String(row[1]),
                technology,
                subregion = String(row[4]),
                rez = row[5] === missing ? missing : String(row[5]),
                capacity_mw = capacity,
                source_row = length(rows) + 1,
            ),
        )
    end
    return DataFrame(rows)
end

"""Split each station into one piece per PLEXOS `Rating` trace of its units. Return
`unit => piece` and the pieces as station rows with `asset_key` and `trace_key`. A station whose
units share one trace keeps its name; otherwise each piece takes its trace's name."""
function _isp2024_vre_station_pieces(
    stations::DataFrame,
    station_by_unit::AbstractDict,
    trace_by_unit::AbstractDict,
)
    traces = Dict{String,Set{String}}()
    for (unit, station) in station_by_unit
        haskey(trace_by_unit, unit) &&
            push!(get!(traces, station, Set{String}()), trace_by_unit[unit])
    end
    piece(station, trace) = length(traces[station]) == 1 ? station : trace
    piece_by_unit = Dict{String,String}(
        unit => piece(station, trace_by_unit[unit]) for
        (unit, station) in station_by_unit if haskey(trace_by_unit, unit)
    )
    pieces = NamedTuple[]
    for row in eachrow(stations)
        haskey(traces, row.station) || throw(
            ArgumentError(
                "2024 ISP VRE station `$(row.station)` has no PLEXOS unit with a `Rating` trace.",
            ),
        )
        for trace in sort!(collect(traces[row.station]))
            push!(
                pieces,
                merge(
                    copy(row),
                    (asset_key = piece(row.station, trace), trace_key = trace),
                ),
            )
        end
    end
    return piece_by_unit, DataFrame(pieces)
end

"""Return `(scenario_id, IASR ID, date)` with each asset's last unit retirement date, because
the 2024 inputs give one capacity per station."""
function _isp2024_asset_retirements(asset_by_unit::AbstractDict, unit_dates::DataFrame)
    latest = Dict{Tuple{Int,String},Date}()
    for row in eachrow(unit_dates)
        key = (Int(row.scenario_id), asset_by_unit[row."IASR ID"])
        latest[key] = max(get(latest, key, row.date), row.date)
    end
    keys_ = sort!(collect(keys(latest)))
    return DataFrame(
        :scenario_id => first.(keys_),
        Symbol("IASR ID") => last.(keys_),
        :date => [latest[key] for key in keys_],
    )
end

# NOTE: The 2024 Core wind and solar totals count existing assets at their PLEXOS capacity
# (`Units` times `Max Capacity` at each financial year's end), not the IASR rating. For
# example, Step Change SNSW wind for 2024-25 is 1,850.1 MW in Core and PLEXOS against
# 1,873.8 MW in the IASR, and NQ wind is 375.6 MW against 380.5 MW.
"""Return the 2024 utility wind and solar station pieces, their PLEXOS retirements as
`(scenario_id, IASR ID, date)` rows, and their PLEXOS capacity as
`(scenario, piece, financial_year_start) => MW`, each piece summed over its PLEXOS units."""
function _isp2024_vre_model_inputs(
    root::AbstractString,
    inputs_workbook::ISP2024InputsWorkbook,
    scenarios::AbstractVector{<:Integer},
    financial_years::AbstractVector{<:Integer},
)
    stations = _isp2024_vre_station_rows(inputs_workbook)
    station_by_unit = _isp2024_vre_plexos_units(
        stations.station,
        read_xlsx_with_header(inputs_workbook, ISP24_GENERATOR_RETIREMENTS_SOURCE),
    )
    paths =
        Dict(scenario => _isp_model_path(root, ISP24(), scenario) for scenario in scenarios)
    piece_by_unit, pieces =
        _isp2024_vre_station_pieces(stations, station_by_unit, ISP24_VRE_RATING_TRACES)
    units = Set(keys(piece_by_unit))
    unit_dates = vcat(
        (
            _isp_read_model_retirement_dates(paths[scenario], units, scenario) for
            scenario in scenarios
        )...,
    )
    capacity = Dict(
        scenario => _isp_read_model_vre_capacity(
            paths[scenario],
            scenario,
            financial_years,
            units,
        ) for scenario in scenarios
    )
    capacity_by_fy = _isp_existing_vre_model_capacity(capacity, piece_by_unit)
    # A station split across traces shares its IASR MW equally across its pieces.
    for group in groupby(pieces, :station)
        nrow(group) == 1 && continue
        group.capacity_mw ./= nrow(group)
    end
    return (
        stations = pieces,
        retirements = _isp2024_asset_retirements(piece_by_unit, unit_dates),
        capacity_by_fy,
    )
end

function _isp2024_vre_rez_trace_key(file::AbstractString, technology::Symbol, rez_ids)
    parts = split(file, ['_', '.'])
    if technology == :solar
        length(parts) >= 2 &&
            parts[1] == "REZ" &&
            "SAT" in parts &&
            parts[2] in rez_ids &&
            return String(parts[2])
    else
        length(parts) >= 1 &&
            parts[1] in rez_ids &&
            # NOTE: The 2024 PLEXOS models allow only fixed offshore builds: every
            # `<REZ>_WFL_*` (floating) generator has `Max Units Built` 0, so offshore REZs use
            # the `WFX` (fixed) trace. The 2024 IASR `Build limits` sheet gives nonzero
            # floating limits (for example V7 5,000 MW and V8 3,330 MW); PLEXOS is followed.
            any(part -> part in ("WH", "WFX"), parts) &&
            return String(parts[1])
    end
    return nothing
end

"""Return 2024 utility wind and solar subregion and REZ targets from the Core capacity and
REZ capacity outlooks."""
function _isp2024_vre_targets(
    core_outlooks,
    rez_bus::DataFrame,
    aggregate_ids::DataFrame,
    scenarios,
)
    by_scenario(table, technologies) = Dict(
        Int(scenario) => filter(
            row ->
                row.scenario_id == scenario &&
                row.CDP == _ISP24_ODP &&
                row.Technology in technologies,
            table,
        ) for scenario in scenarios
    )
    subregion_of = Dict(
        String(row.ID) => String(row[Symbol("ISP Sub-region")]) for
        row in eachrow(rez_bus) if row.ID !== missing
    )
    rez = by_scenario(core_outlooks.rez_capacity, _ISP24_REZ_VRE_TECHNOLOGIES)
    for table in values(rez)
        deleteat!(table, .!in.(String.(table.REZ), Ref(keys(subregion_of))))
    end
    values_, subregion_targets, _ = _utility_vre_subregion_targets(
        by_scenario(core_outlooks.capacity, _ISP24_UTILITY_VRE_TECHNOLOGIES),
        _utility_vre_aggregate_keys(aggregate_ids),
    )
    rez_targets = _utility_vre_rez_targets(
        rez,
        (by_id = Dict(id => (subregion = sub,) for (id, sub) in subregion_of),),
        (aggregate = Dict{String,String}(),),
        values_;
        distributed_profiles = Dict{String,String}(),
    )
    return (; subregion_targets, rez_targets)
end

function _isp2024_normalize_utility_vre(
    probs::DataFrame,
    inputs_workbook::ISP2024InputsWorkbook,
    profilespath::AbstractString;
    technology::Symbol,
    aggregate_order,
    existing_trace_source::CsvSourceSpec,
    rez_trace_source::CsvSourceSpec,
    refyear::Int,
    stations::AbstractDataFrame,
)
    rez_bus =
        ParseISP.read_xlsx_with_header(inputs_workbook, ISP24_RENEWABLE_ENERGY_ZONES_SOURCE)
    rez_id_by_name = Dict(
        String(row.Name) => String(row.ID) for
        row in eachrow(rez_bus) if row.Name !== missing && row.ID !== missing
    )

    profiles = _empty_utility_vre_profiles()
    loaded = Dict{Any,Bool}()
    existing_assets = _empty_utility_vre_existing_assets()
    folder = joinpath(profilespath, "$(technology)_$(refyear)")
    parquet = _trace_parquet_path(folder)
    synthetic = refyear == 4006
    target_years = sort!(
        unique(
            vcat(
                [
                    collect(year(DateTime(p.dstart)):year(DateTime(p.dend))) for
                    p in eachrow(probs)
                ]...,
            ),
        ),
    )
    if synthetic
        composed = _read_isp2024_availability_traces(
            profilespath,
            technology;
            reference_year = refyear,
            target_years,
        )
        stored = groupby(composed, :site_id)
        files = sort!(unique("$(site)_RefYear$(refyear).csv" for site in composed.site_id))
        parquet_metadata = nothing
    else
        files = _trace_source_files(folder)
        stored = isfile(parquet) ? _read_trace_parquet(parquet; target_years) : nothing
        parquet_metadata =
            stored === nothing ? nothing : _trace_parquet_dataset(parquet).metadata
    end
    for row in eachrow(stations)
        row.technology == technology || continue
        trace_path = ParseISP.source_path(
            profilespath,
            existing_trace_source;
            reference_year = refyear,
            generator_file = "$(row.trace_key)_RefYear$(refyear).csv",
        )
        _isp2024_append_vre_profile!(
            profiles,
            loaded,
            trace_path,
            row.trace_key,
            technology,
            existing_trace_source;
            stored,
            parquet_metadata,
        )
        rez = row.rez === missing ? missing : get(rez_id_by_name, row.rez, row.rez)
        _push_utility_vre_asset!(existing_assets, row, row.trace_key, row.capacity_mw; rez)
    end

    for subregion in aggregate_order
        rez_ids = String.(rez_bus[rez_bus[!, Symbol("ISP Sub-region")] .== subregion, :ID])
        for file in files
            rez_key = _isp2024_vre_rez_trace_key(file, technology, rez_ids)
            rez_key === nothing && continue
            trace_path = ParseISP.source_path(
                profilespath,
                rez_trace_source;
                reference_year = refyear,
                rez_trace_file = file,
            )
            _isp2024_append_vre_profile!(
                profiles,
                loaded,
                trace_path,
                rez_key,
                technology,
                rez_trace_source;
                stored,
                parquet_metadata,
            )
        end
    end
    return (existing_assets = existing_assets, profiles = profiles)
end

function _isp2024_normalized_utility_vre_inputs(prepared, problems, refyear)
    inputs = prepared.edition_inputs
    inputs_workbook = inputs.workbooks.inputs
    normalized = [
        _isp2024_normalize_utility_vre(
            problems,
            inputs_workbook,
            inputs.paths.traces_dir;
            config...,
            refyear,
            stations = inputs.vre_model.stations,
        ) for
        config in (_ISP24_UTILITY_VRE_CONFIG.solar, _ISP24_UTILITY_VRE_CONFIG.wind)
    ]
    aggregate_ids = _utility_vre_aggregate_ids(prepared.artifacts.generator_ids)
    targets = _isp2024_vre_targets(
        inputs.core_outlooks,
        read_xlsx_with_header(inputs_workbook, ISP24_RENEWABLE_ENERGY_ZONES_SOURCE),
        aggregate_ids,
        sort!(unique(Int.(problems.scenario))),
    )
    return (
        aggregate_ids = aggregate_ids,
        existing_assets = vcat(
            (n.existing_assets for n in normalized)...;
            cols = :setequal,
        ),
        existing_capacity_by_fy = inputs.vre_model.capacity_by_fy,
        subregion_targets = targets.subregion_targets,
        rez_targets = targets.rez_targets,
        profiles = vcat((n.profiles for n in normalized)...; cols = :setequal),
    )
end
