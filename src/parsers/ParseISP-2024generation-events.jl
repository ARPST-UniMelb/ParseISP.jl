"""Give each thermal unit its own DUID's ratings, and each station row its source members'
summed MW divided by its represented unit count. `station_keys` resolves every source station
to its canonical named inventory identity; non-Generator owners remain in the unfiltered source
table for their own adapters."""
function normalize_isp2024_generator_seasonal_ratings(
    ratings::DataFrame,
    generators::DataFrame,
    station_keys::AbstractDict,
)
    owners = Dict(String(row.asset_key) => row for row in eachrow(generators))
    canonical = String[]
    for row in eachrow(ratings)
        unit = String(row.asset_key)
        haskey(owners, unit) && (push!(canonical, unit); continue)
        haskey(station_keys, row.station) || throw(
            ArgumentError(
                "2024 seasonal station $(repr(row.station)) at source row $(row.source_row) has no inventory owner.",
            ),
        )
        push!(canonical, String(station_keys[row.station]))
    end
    source = copy(ratings)
    source.station_key = canonical
    filter!(row -> haskey(owners, row.station_key), source)
    result = DataFrame(
        asset_key = String[],
        rating_year = Int[],
        state = Symbol[],
        rating_mw = Float64[],
        region = String[],
        source_row = Int[],
    )
    for group in groupby(source, [:station_key, :rating_year, :state])
        key = String(first(group.station_key))
        allunique(group.asset_key) || throw(
            ArgumentError(
                "2024 Generator $(repr(key)) has repeated seasonal source members.",
            ),
        )
        any(ismissing, group.rating_mw) && throw(
            ArgumentError(
                "2024 Generator $(repr(key)) has an incomplete source-member seasonal rating.",
            ),
        )
        units = Int(owners[key].n)
        units > 0 || throw(
            ArgumentError("2024 named Generator $(repr(key)) has no represented units."),
        )
        push!(
            result,
            (
                key,
                Int(first(group.rating_year)),
                first(group.state),
                sum(group.rating_mw) / units,
                only(unique(String.(group.region))),
                minimum(group.source_row),
            ),
        )
    end
    return result
end

"""Build 2024 named Generator seasonal limits using its FY-Summer/calendar-Winter clock."""
function build_isp2024_generator_seasonal_pmax_events(
    generators::DataFrame,
    seasonal_ratings::DataFrame,
    timeslice::DataFrame,
    scenarios::AbstractVector{<:Integer},
    schedule_start::DateTime,
    schedule_end::DateTime,
)
    regions = Dict(
        lowercase(String(first(group.asset_key))) =>
            only(unique(String.(group.region))) for
        group in groupby(seasonal_ratings, :asset_key)
    )
    return _generator_seasonal_pmax_events(
        generators,
        regions,
        seasonal_ratings,
        timeslice,
        scenarios,
        schedule_start,
        schedule_end;
        source_label = :isp2024_generator_seasonal_ratings,
    )
end

function _isp2024_seasonal_station_keys(ratings, sources, generator)
    names = _isp2024_output_station_names(sources)
    technologies = Dict(
        String(row[1]) => String(row[2]) for row in eachrow(sources.summary_mapping) if
        row[1] isa AbstractString && row[2] isa AbstractString
    )
    generators = Set(String.(generator.rows.name))
    storage = Set(String.(generator.pumped_storage_stations.Generator))
    result = Dict{String,String}()
    for station in unique(String.(ratings.station))
        source_name = _isp2024_seasonal_source_name(station)
        key = names[source_name]
        technology = lowercase(technologies[source_name])
        key in generators ||
            key in storage ||
            any(label -> occursin(label, technology), ("wind", "solar", "battery")) ||
            throw(
                ArgumentError(
                    "2024 seasonal station $(repr(station)) has no Generator, storage or VRE owner.",
                ),
            )
        result[station] = key
    end
    return result
end

"""Return the 2024 ISP generators that are not built yet. The IASR lists them as commissioning
after 2020 or without a date, and gives existing generators a 2020 placeholder date."""
_isp2024_future_generators(generator_stations::DataFrame) = [
    String(row.unit) for row in eachrow(generator_stations) if begin
        date = row[Symbol("Commissioning date")]
        ismissing(date) || date > DateTime(2020, 1, 1, 1)
    end
]

"""Build 2024 ISP generator commissioning events from the 2024 PLEXOS `Units` dates of the
generators that are not built yet."""
function _build_isp2024_generator_commissioning_events(
    generator_stations::DataFrame,
    root::AbstractString,
)
    # NOTE: The 2024 PLEXOS `Units` dates differ from the IASR `Commissioning date`
    # for Kurri Kurri OCGT (2024-12-31 vs 2024-12-01) and Tallawarra B (2023-11-24 vs
    # 2024-02-01), and give Kogan Gas 2026-07-01 where the IASR has no date.
    generators = _isp2024_future_generators(generator_stations)
    targets = Set(generators)
    scenarios = sort!(collect(keys(ParseISP.ISP24_SCENARIO_NAME_BY_ID)))
    dates = vcat(
        (
            _isp_read_model_commissioning_dates(
                _isp_model_path(root, ISP24(), sc),
                targets,
                sc,
            ) for sc in scenarios
        )...,
    )
    events = _empty_identity_events()
    output_order = 0
    for gen in generators, sc in scenarios
        row = findfirst((dates.scenario_id .== sc) .& (dates.name .== gen))
        row === nothing && throw(
            ArgumentError(
                "2024 PLEXOS model for scenario $(sc) has no `Units` date for $(repr(gen)).",
            ),
        )
        output_order += 1
        push!(
            events,
            _identity_event(
                output_order,
                gen,
                sc,
                DateTime(dates.date[row]),
                Int(dates.units[row]),
                :commission,
            ),
        )
    end
    return events
end

"""Read exact 2024 PLEXOS retirement dates for the thermal units of the stations the IASR
retires within the schedule. Each unit's count drops to zero on its own PLEXOS `Units` date,
which can differ within a station: Hallett's AGLHALRE retires in 2050, the other twelve
units in 2032."""
# NOTE: The 2024 IASR `Retirement` sheet lists Hallett GT only as `AGLHAL`, twice, retiring in
# 2032 (rows 78 and 79). The 2024 PLEXOS models retire AGLHAL01 to AGLHAL12 on 2032-07-01 and
# AGLHALRE on 2050-07-01, and zero the `Rating` of the twelve, not AGLHALRE, from 2032.
function _build_isp2024_generator_retirement_events(
    root::AbstractString,
    generators::DataFrame,
    iasr::DataFrame,
    scenarios::AbstractVector{<:Integer},
)
    stop = Date(last(_isp_schedule_bounds(ISP24())))
    retiring = Set(
        String(row.Generator) for row in eachrow(iasr) if year(row.RETIRE) <= year(stop)
    )
    units = [
        String(row.asset_key) for row in eachrow(generators) if
        !_is_hydro_generator(row.fuel) && String(row.name) in retiring
    ]
    dates = vcat(
        (
            _isp_read_model_retirement_dates(
                _isp_model_path(root, ISP24(), scenario),
                Set(units),
                scenario,
            ) for scenario in scenarios
        )...,
    )
    return _unit_retirement_events(eachrow(filter(:date => <(stop), dates)))
end
