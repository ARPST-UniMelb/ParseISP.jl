"""Source-independent Generator projection and fleet-event materialisation."""

"""Decode edition-supplied seasonal column blocks without changing their year or identity keys."""
function _seasonal_rating_rows(
    cells,
    spec::XlsxSourceSpec,
    blocks,
    year_columns;
    key_column::Integer,
)
    first_source_row = _isp_cell_range_start_row(spec.cell_range)
    asset_keys = String[]
    rating_years = Int[]
    states = Symbol[]
    ratings = Union{Missing,Float64}[]
    source_rows = Int[]
    for raw_row = 3:size(cells, 1)
        key = _isp_optional_text(cells[raw_row, key_column])
        key === missing && continue
        source_row = first_source_row + raw_row - 1
        for (state_index, (state, first_column)) in enumerate(blocks)
            for (year_index, rating_year) in enumerate(year_columns[state_index])
                column = first_column + year_index - 1
                value = cells[raw_row, column]
                if !ismissing(value)
                    value isa Real && isfinite(value) || throw(
                        ArgumentError(
                            "Source $(spec.id) has a non-numeric seasonal capacity for " *
                            "asset $(repr(key)) at row $(source_row), column " *
                            "$(column + 1): $(repr(value)).",
                        ),
                    )
                    value >= 0 || throw(
                        ArgumentError(
                            "Source $(spec.id) has negative seasonal capacity for asset " *
                            "$(repr(key)) at row $(source_row), column $(column + 1).",
                        ),
                    )
                end
                push!(asset_keys, String(key))
                push!(rating_years, rating_year)
                push!(states, state)
                push!(ratings, ismissing(value) ? missing : Float64(value))
                push!(source_rows, source_row)
            end
        end
    end
    return DataFrame(
        :asset_key => asset_keys,
        :rating_year => rating_years,
        :state => states,
        :rating_mw => ratings,
        :source_row => source_rows,
    )
end

"""Index absolute seasonal MW by asset, rating year and state, retaining source provenance."""
function _seasonal_rating_indexes(
    seasonal_ratings::DataFrame;
    key_column::Symbol = :asset_key,
    source_label::Symbol = :seasonal_ratings,
)
    key_column = _isp_column(seasonal_ratings, (key_column,), source_label; required = true)
    year_column =
        _isp_column(seasonal_ratings, (:rating_year,), source_label; required = true)
    state_column = _isp_column(seasonal_ratings, (:state,), source_label; required = true)
    rating_column =
        _isp_column(seasonal_ratings, (:rating_mw,), source_label; required = true)

    maxima = Dict{String,Tuple{Union{Missing,Float64},Union{Missing,Int}}}()
    series =
        Dict{Tuple{String,Int,Symbol},Tuple{Union{Missing,Float64},Union{Missing,Int}}}()
    source_horizons = Dict{Tuple{String,Symbol},Int}()
    last_published = Dict{Tuple{String,Symbol},Tuple{Int,Float64,Union{Missing,Int}}}()
    for row in axes(seasonal_ratings, 1)
        key = _isp_optional_text(seasonal_ratings[row, key_column])
        key === missing && continue
        raw_year = seasonal_ratings[row, year_column]
        raw_year isa Integer && raw_year >= 0 || throw(
            ArgumentError(
                "Source $(source_label) has invalid rating year " *
                "$(repr(raw_year)) at $(_isp_source_row(seasonal_ratings, row)).",
            ),
        )
        raw_state = seasonal_ratings[row, state_column]
        ismissing(raw_state) && throw(
            ArgumentError(
                "Source $(source_label) has a missing seasonal state " *
                "at $(_isp_source_row(seasonal_ratings, row)).",
            ),
        )
        state = raw_state isa Symbol ? raw_state : Symbol(string(raw_state))
        state in (:peak, :summer, :winter) || throw(
            ArgumentError(
                "Source $(source_label) has unknown seasonal state " *
                "$(repr(state)) at $(_isp_source_row(seasonal_ratings, row)).",
            ),
        )
        rating = _isp_number(
            seasonal_ratings[row, rating_column],
            seasonal_ratings,
            row,
            source_label,
            :rating_mw,
        )
        rating === missing || (
            rating isa Real && isfinite(rating) && rating >= 0 || throw(
                ArgumentError(
                    "Source $(source_label) has invalid seasonal " *
                    "rating $(repr(rating)) MW at $(_isp_source_row(seasonal_ratings, row)).",
                ),
            )
        )

        asset_key = lowercase(String(key))
        series_key = (asset_key, Int(raw_year), state)
        haskey(series, series_key) && throw(
            ArgumentError(
                "Source $(source_label) contains duplicate asset key " *
                "$(repr(key)), rating year $(raw_year), and state $(state).",
            ),
        )
        source_row =
            hasproperty(seasonal_ratings, :source_row) ?
            seasonal_ratings[row, :source_row] : missing
        normalized_rating = rating === missing ? missing : Float64(rating)
        series[series_key] = (normalized_rating, source_row)

        asset_state = (asset_key, state)
        source_horizons[asset_state] =
            max(get(source_horizons, asset_state, Int(raw_year)), Int(raw_year))
        if normalized_rating !== missing
            previous_published = get(last_published, asset_state, nothing)
            if previous_published === nothing || Int(raw_year) > previous_published[1]
                last_published[asset_state] = (Int(raw_year), normalized_rating, source_row)
            end
        end

        previous = get(maxima, asset_key, (missing, missing))
        if normalized_rating !== missing &&
           (previous[1] === missing || normalized_rating > previous[1])
            maxima[asset_key] = (normalized_rating, source_row)
        elseif !haskey(maxima, asset_key)
            maxima[asset_key] = (missing, missing)
        end
    end
    return (
        maxima = maxima,
        series = series,
        source_horizons = source_horizons,
        last_published = last_published,
    )
end

# Both editions key Winter ratings by calendar year and other states by financial-year start.
_operational_rating_year(date::DateTime, state::Symbol) =
    state == :winter ? year(date) : financial_year_start_year(date)

"""Return the `(MW, source row)` rating of `key` in `state` on `date`, or `missing` MW when the
source gives none. Ratings past the last published year carry forward until retirement."""
function _seasonal_rating_at(ratings, key::AbstractString, date::DateTime, state::Symbol)
    rating_year = _operational_rating_year(date, state)
    rating_key = (key, rating_year, state)
    haskey(ratings.series, rating_key) && return ratings.series[rating_key]
    source_state = (key, state)
    if haskey(ratings.source_horizons, source_state) &&
       rating_year > ratings.source_horizons[source_state]
        _, rating, source_row =
            get(ratings.last_published, source_state, (0, missing, missing))
        return rating, source_row
    end
    return missing, missing
end

# TODO: Decide static `pmax` for the rows this function never rates: REZ station pieces,
# rooftop (`RTPV_`) rows, and solar and wind aggregates. They keep `pmax` = `capacity` from
# construction, while their schedules carry traces.
# Rooftop capacity differs by scenario in the source, but static rooftop capacity comes from
# one scenario and the base financial year (`_ISP24_RTPV_STATIC_SCENARIO`,
# `_ISP26_RTPV_STATIC_SCENARIO`), not from the first scheduled financial year.
"""Set static `pmax` of each built row (`n` > 0) to its highest IASR rating in the financial
year that starts in `fy_edition_start`, the edition's first scheduled financial year: Summer
Peak and Summer Typical of that year, and Winter of `fy_edition_start`. A built row without a
rating in that year, and every row not yet built (`n` = 0), keeps its nameplate `pmax`. `key`
names the column holding the rating's asset key."""
function _current_seasonal_pmax!(
    rows::AbstractDataFrame,
    ratings,
    fy_edition_start::Integer;
    key::Symbol = :asset_key,
)
    for row in eachrow(rows)
        # NOTE: The IASR rates a unit not yet built at 0 until its commissioning year. Its
        # `pmax_sched` carries that 0 while `n` is 0, so static `pmax` keeps the nameplate the
        # unit has once built, as new-entrant rows do.
        row.n == 0 && continue
        asset = lowercase(String(row[key]))
        published = collect(
            skipmissing(
                first(
                    get(
                        ratings.series,
                        (asset, fy_edition_start, state),
                        (missing, missing),
                    ),
                ) for state in (:peak, :summer, :winter)
            ),
        )
        isempty(published) || (row.pmax = maximum(published))
    end
    return rows
end

"""Project source seasonal MW through regional Timeslices and persistent absolute limits.
Edition adapters supply the rating boundary dates."""
function _seasonal_pmax_events(
    assets::AbstractDataFrame,
    inventory_by_key::AbstractDict,
    ratings,
    timeslice::DataFrame,
    scenarios::AbstractVector{<:Integer},
    schedule_start::DateTime,
    schedule_end::DateTime,
    rating_boundaries;
    limits::DataFrame = _empty_identity_events(Float64),
    constant_ratings::AbstractDict = Dict(),
)::DataFrame
    schedule_end >= schedule_start ||
        throw(ArgumentError("Seasonal schedule end precedes its start."))
    region_transitions = timeslice_region_transitions(timeslice)

    events = DataFrame(
        output_order = Int[],
        asset_key = String[],
        scenario = Int[],
        date = DateTime[],
        value = Float64[],
        source_row = Union{Missing,Int}[],
        event = Symbol[],
    )
    schedule_dates = Set{DateTime}([schedule_start])
    for transitions in values(region_transitions), transition in transitions
        schedule_start < transition.date <= schedule_end &&
            push!(schedule_dates, transition.date)
    end
    for boundary in rating_boundaries
        schedule_start < boundary <= schedule_end && push!(schedule_dates, boundary)
    end
    for date in limits.date
        schedule_start < date <= schedule_end && push!(schedule_dates, DateTime(date))
    end
    limit_histories = Dict(
        (lowercase(String(first(group.asset_key))), Int(first(group.scenario))) =>
            _lifecycle_history(
                group,
                String(first(group.asset_key)),
                Int(first(group.scenario)),
            ) for group in groupby(limits, [:asset_key, :scenario])
    )
    ordered_dates = sort!(collect(schedule_dates))
    default_states = fill(_TIMESLICE_INITIAL_STATE, length(ordered_dates))
    region_states = Dict(
        region => [
            step_value_at(transitions, date, _TIMESLICE_INITIAL_STATE) for
            date in ordered_dates
        ] for (region, transitions) in region_transitions
    )
    base_values = Vector{Float64}(undef, length(ordered_dates))
    base_rows = Vector{Union{Missing,Int}}(undef, length(ordered_dates))

    for generator in eachrow(sort(assets, :output_order))
        key = lowercase(String(generator.asset_key))
        annual = ratings !== nothing && haskey(ratings.maxima, key)
        constants = get(constant_ratings, key, nothing)
        annual || constants !== nothing || continue
        haskey(inventory_by_key, key) || continue
        region = inventory_by_key[key]
        states = get(region_states, region, default_states)
        # NOTE: The IASR `Seasonal ratings` sheet uses nameplate capacity where Generation
        # Information gives no rating.
        nameplate = Float64(generator.capacity)
        isfinite(nameplate) && nameplate >= 0 || throw(
            ArgumentError(
                "Named generator `$(generator.asset_key)` has invalid capacity " *
                "$(repr(generator.capacity)) MW.",
            ),
        )

        for (index, date) in enumerate(ordered_dates)
            state = states[index]
            rating, source_row =
                constants !== nothing ? constants[state] :
                _seasonal_rating_at(ratings, key, date, state)
            base_values[index] = rating === missing ? nameplate : rating
            base_rows[index] = source_row
        end

        output_order = Int(generator.output_order)
        asset_key = String(generator.asset_key)
        for scenario in scenarios
            limit_history = get(limit_histories, (key, Int(scenario)), NamedTuple[])
            limit_cursor = 1
            limit_value = Inf
            previous = nothing
            for (index, date) in enumerate(ordered_dates)
                while limit_cursor <= length(limit_history) &&
                      limit_history[limit_cursor].date <= date
                    limit_value = limit_history[limit_cursor].value
                    limit_cursor += 1
                end
                value = min(base_values[index], limit_value)
                if previous === nothing || value != previous
                    push!(
                        events,
                        (
                            output_order = output_order,
                            asset_key = asset_key,
                            scenario = Int(scenario),
                            date = date,
                            value = value,
                            source_row = base_rows[index],
                            event = :seasonal_rating,
                        ),
                    )
                    previous = value
                end
            end
        end
    end
    return events
end

function _validate_seasonal_region_keys(regions)
    unknown = setdiff(Set(String.(values(regions))), _TIMESLICE_REGIONS)
    isempty(unknown) || throw(
        ArgumentError(
            "Seasonal source regions $(sort!(collect(unknown))) are not NEM regions.",
        ),
    )
    return nothing
end

"""Read the published percentage-point technology ratings as dimensionless seasonal factors."""
function _technology_seasonal_rating_rows(cells, spec::XlsxSourceSpec)
    result = DataFrame(
        technology = String[],
        state = Symbol[],
        factor = Float64[],
        source_row = Int[],
    )
    first_row = _isp_cell_range_start_row(spec.cell_range)
    for row = 2:size(cells, 1), (column, state) in ((2, :peak), (3, :summer), (4, :winter))
        technology = _isp_optional_text(cells[row, 1])
        technology === missing && continue
        value = cells[row, column]
        value isa Real && isfinite(value) && value >= 0 || throw(
            ArgumentError(
                "Source $(spec.id) has invalid seasonal percentage at row $(first_row + row - 1).",
            ),
        )
        push!(
            result,
            (String(technology), state, Float64(value) / 100, first_row + row - 1),
        )
    end
    return result
end

"""Rate emitted thermal candidates once from nominal source-unit MW, without annual keys."""
function _thermal_candidate_seasonal_pmax_events(
    generators::DataFrame,
    candidates::DataFrame,
    factors::DataFrame,
    timeslice::DataFrame,
    scenarios,
    schedule_start::DateTime,
    schedule_end::DateTime,
    rating_boundaries,
)
    source = Dict(String(row.asset_key) => row for row in eachrow(candidates))
    by_technology = Dict(
        lowercase(String(first(group.technology))) => group for
        group in groupby(factors, :technology)
    )
    constants = Dict{String,Dict{Symbol,Tuple{Float64,Int}}}()
    regions = Dict{String,String}()
    for generator in eachrow(generators)
        key = String(generator.asset_key)
        haskey(source, key) || continue
        candidate = source[key]
        factor_rows = by_technology[lowercase(String(candidate.technology))]
        constants[lowercase(key)] = Dict(
            row.state =>
                (Float64(candidate.unit_size_mw) * row.factor, Int(row.source_row)) for
            row in eachrow(factor_rows)
        )
        regions[lowercase(key)] = String(candidate.region)
    end
    _validate_seasonal_region_keys(regions)
    return _seasonal_pmax_events(
        generators,
        regions,
        nothing,
        timeslice,
        scenarios,
        schedule_start,
        schedule_end,
        rating_boundaries;
        constant_ratings = constants,
    )
end

const _GENERATOR_NORMALIZED_COLUMNS = (
    :output_order,
    :asset_key,
    :name,
    :alias,
    :fuel,
    :fuel_backup,
    :tech,
    :type,
    :capacity,
    :fullout,
    :partialout,
    :derate,
    :mttrfull,
    :mttrpart,
    :id_bus,
    :pmin,
    :pmax,
    :rup,
    :rdw,
    :investment,
    :active,
    :cvar,
    :cfuel,
    :cvom,
    :fom_per_kw_year,
    :co2,
    :slope,
    :hrate,
    :aux,
    :pfrmax,
    :g,
    :inertia,
    :ffr,
    :pfr,
    :res2,
    :res3,
    :powerfactor,
    :latitude,
    :longitude,
    :n,
    :contingency,
    :down_time,
    :up_time,
    :last_state,
    :last_state_period,
    :last_state_output,
    :start_up_cost,
    :shut_down_cost,
    :start_up_time,
    :shut_down_time,
)

const _GENERATOR_OUTPUT_FIELDS = (
    (:id_gen, Int),
    (:name, String),
    (:alias, String),
    (:fuel, String),
    (:fuel_backup, Vector{String}),
    (:tech, String),
    (:type, String),
    (:capacity, Float64),
    (:forate, Float64),
    (:fullout, Float64),
    (:partialout, Float64),
    (:derate, Float64),
    (:mttrfull, Float64),
    (:mttrpart, Float64),
    (:id_bus, Int),
    (:pmin, Float64),
    (:pmax, Float64),
    (:rup, Float64),
    (:rdw, Float64),
    (:investment, Bool),
    (:active, Bool),
    (:cvar, Float64),
    (:cfuel, Float64),
    (:cvom, Float64),
    (:cfom, Float64),
    (:co2, Float64),
    (:slope, Float64),
    (:hrate, Float64),
    (:aux, Float64),
    (:pfrmax, Float64),
    (:g, Float64),
    (:inertia, Float64),
    (:ffr, Bool),
    (:pfr, Bool),
    (:res2, Bool),
    (:res3, Bool),
    (:powerfactor, Float64),
    (:latitude, Float64),
    (:longitude, Float64),
    (:n, Int),
    (:contingency, Bool),
    (:down_time, Float64),
    (:up_time, Float64),
    (:last_state, Float64),
    (:last_state_period, Float64),
    (:last_state_output, Float64),
    (:start_up_cost, Float64),
    (:shut_down_cost, Float64),
    (:start_up_time, Float64),
    (:shut_down_time, Float64),
    (:emax, Float64),
)

# Shared model defaults after an edition maps fuel and technology labels.
# NOTE: GPST slope and inertia are package conventions shared with OCGT, not AEMO
# inputs.
#! format: off
const _GENERATOR_SLOPE_BY_TECH = Dict(
    "OCGT"                         => 0.6,
    "GPST"                         => 0.6,
    "Black Coal"                   => 0.3,
    "Black Coal NSW"               => 0.3,
    "Black Coal QLD"               => 0.3,
    "Brown Coal"                   => 0.3,
    "Brown Coal VIC"               => 0.3,
    "Reservoir"                    => 0.6,
    "Run-of-River"                 => 0.6,
    "Pumped-Storage"               => 0.6,
    "Diesel"                       => 0.6,
    "CCGT"                         => 0.4,
    "Hydrogen-based gas turbines"  => 0.4,
)

const _GENERATOR_INERTIA_BY_TECH = Dict(
    "OCGT"                         => 4.0,
    "GPST"                         => 4.0,
    "Black Coal"                   => 4.0,
    "Black Coal NSW"               => 4.0,
    "Black Coal QLD"               => 4.0,
    "Brown Coal"                   => 4.0,
    "Brown Coal VIC"               => 4.0,
    "Reservoir"                    => 2.5,
    "Run-of-River"                 => 2.5,
    "Pumped-Storage"               => 2.2,
    "Diesel"                       => 4.0,
    "CCGT"                         => 4.0,
    "Hydrogen-based gas turbines"  => 4.0,
)
#! format: on

const _GENERATOR_DEFAULTS = (
    investment = false,
    active = true,
    # Missing-source reliability, minimum up time, and emissions fallbacks.
    fullout = 0.0,
    partialout = 0.0,
    derate = 0.0,
    mttrfull = 0.0,
    mttrpart = 0.0,
    up_time = 0.0,
    co2 = 0.0,
    # Ramp rate (MW/min) written for a ramp that does not limit dispatch.
    rup = _ISP_SUFFICIENTLY_HIGH,
    rdw = _ISP_SUFFICIENTLY_HIGH,
    g = 0.0,
    ffr = false,
    pfr = true,
    res2 = true,
    res3 = false,
    powerfactor = 0.85,
    contingency = true,
    last_state = 0.0,
    last_state_period = 0.0,
    last_state_output = 0.0,
    shut_down_cost = 0.0,
    start_up_time = 0.0,
    shut_down_time = 0.0,
)

# 2024 ISP minimum up and down time stations whose generator names differ.
const _GENERATOR_MIN_UP_STATION_ALIASES =
    Dict("Condamine" => "Condamine A", "Tamar Valley" => "Tamar Valley Combined Cycle")

"""Return minimum up and down times (h) by generator station from the 2024 workbook, with
gaps filled from 2019. Callers record a station without one as unknown.
The 2024 ISP gives one shared Min Up/Down Time per unit (`Min Up&Down Times!B8:E25`). 2019
gives only Min Up Time; using it as the down time is a ParseISP decision based on that
shared 2024 column."""
function generator_min_up_down_time(inputs2024, inputs2019)
    from_2024 = _generator_station_values(
        inputs2024,
        ISP24_GENERATOR_MIN_UP_DOWN_SOURCE,
        "Min Up/Down Time (h)",
    )
    from_2019 = _generator_station_values(
        inputs2019,
        ISP19_GENERATOR_MIN_UP_SOURCE,
        "Min Up Time (hours)",
    )
    return merge(
        from_2019,
        Dict(
            get(_GENERATOR_MIN_UP_STATION_ALIASES, station, station) => value for
            (station, value) in from_2024
        ),
    )
end

function _generator_station_values(source, spec, value_column::AbstractString)
    source isa AbstractString &&
        !isfile(source) &&
        throw(ArgumentError("Minimum up time workbook not found: $(source)."))
    table = read_xlsx_with_header(source, spec)
    result = Dict{String,Float64}()
    for group in groupby(table, "Generator Station")
        station = strip(string(first(group[!, "Generator Station"])))
        values = unique(skipmissing(group[!, value_column]))
        length(values) <= 1 || throw(
            ArgumentError(
                "Generator Station \"$(station)\" in $(spec.worksheet) has distinct $(value_column) values $(values); a station needs one minimum up time.",
            ),
        )
        isempty(values) && continue
        result[station] = Float64(first(values))
    end
    return result
end

"""Return a station's `PROPERTIES_BY_STATION` entry as `(n, fuel, tech, type, latitude, longitude)`,
or `nothing` when `stations` has no entry for it."""
function _generator_station_properties(
    station,
    stations::AbstractDict = PROPERTIES_BY_STATION,
)
    entry = get(stations, String(station), nothing)
    entry === nothing && return nothing
    n, fuel, tech, type, latitude, longitude = entry
    return (;
        n = Int(n),
        fuel = String(fuel),
        tech = String(tech),
        type = String(type),
        latitude,
        longitude,
    )
end

"""Return the shared fuel key for a source fuel label, or `nothing` when it is missing.
2024 ISP labels are already keys and map to themselves."""
function _generator_fuel_key(fuel)
    fuel === missing && return nothing
    lowered = lowercase(String(fuel))
    occursin("coal", lowered) && return "Coal"
    # NOTE: `Gas` is the 2026 workbook's fuel name for natural gas. 2026 Generator output
    # keeps `Gas`; 2024 output writes the package label `Natural Gas`.
    lowered in ("gas", "natural gas") && return "Natural Gas"
    lowered == "water" && return "Water"
    lowered in ("diesel", "liquid fuel") && return "Diesel"
    # NOTE: `Hyblend` is the 2024 workbook's fuel name for the gas and hydrogen blend at
    # Kogan Gas and SA Hydrogen Turbine; the 2024 PLEXOS models put both fuels in category
    # `Hydrogen`.
    lowered == "hyblend" && return "Hydrogen"
    return String(fuel)
end

"""Return the slope and inertia technology key for a source technology label.
2024 ISP labels are already keys and map to themselves."""
function _generator_technology_key(fuel, tech)
    tech_text = String(tech)
    haskey(_GENERATOR_SLOPE_BY_TECH, tech_text) && return tech_text
    lowered = lowercase(tech_text)
    occursin("combined cycle", lowered) && return "CCGT"
    occursin("open cycle", lowered) && return "OCGT"
    occursin("ocgt", lowered) && return "OCGT"
    occursin("ccgt", lowered) && return "CCGT"
    occursin("reciprocating", lowered) && return "Diesel"
    occursin("biomass", lowered) && return "OCGT"
    occursin("pumped", lowered) && return "Pumped-Storage"
    occursin("hydro", lowered) && return "Reservoir"
    occursin("run-of-river", lowered) && return "Run-of-River"
    occursin("reservoir", lowered) && return "Reservoir"
    occursin("hydrogen", lowered) && return "Hydrogen-based gas turbines"
    occursin("coal", lowered) &&
        return occursin("brown", lowered) ? "Brown Coal" : "Black Coal"
    occursin("steam", lowered) &&
        occursin("coal", lowercase(String(fuel))) &&
        return "Black Coal"
    occursin("gpg", lowered) && return "OCGT"
    lowercase(String(fuel)) == "diesel" && return "Diesel"
    throw(
        ArgumentError(
            "No slope/inertia convention matches generator technology `$(tech_text)`.",
        ),
    )
end

"""Return the source minimum output, or a share of nameplate `capacity` by fuel and technology
when the source gives none. Unresolved fuel or technology labels keep zero. A missing source
value pushes `:pmin` onto `unknown`."""
function _generator_pmin!(unknown::Vector{Symbol}, fuel, tech, pmin, capacity)
    pmin === missing && push!(unknown, :pmin)
    value = pmin === missing ? 0.0 : Float64(pmin)
    value != 0.0 && return value
    capacity_value = capacity === missing ? 0.0 : Float64(capacity)
    fuel_key = _generator_fuel_key(fuel)
    # TODO: Find a source for, or replace, these `capacity` shares (CCGT 0.52, OCGT 0.33,
    # Hydro and Diesel 0.2). No ISP workbook or report gives them.
    if fuel_key == "Natural Gas" && tech !== missing
        tech_key = _generator_technology_key(fuel, tech)
        tech_key == "CCGT" && return round(0.52 * capacity_value, digits = 2)
        tech_key == "OCGT" && return round(0.33 * capacity_value, digits = 2)
    elseif fuel_key == "Water" || fuel_key == "Diesel"
        return round(0.2 * capacity_value, digits = 2)
    end
    return value
end

"""Return `value`, or the `_GENERATOR_DEFAULTS` fallback for `field` when `value` is
missing. A filled field is pushed onto `unknown`."""
function _generator_value_or_default!(unknown::Vector{Symbol}, field::Symbol, value)
    value === missing || return value
    push!(unknown, field)
    return getproperty(_GENERATOR_DEFAULTS, field)
end

"""Return the minimum up and down time, or the `_GENERATOR_DEFAULTS.up_time` fallback when
`value` is missing. ParseISP uses one value for both, so a fill pushes both fields onto
`unknown`."""
function _generator_commitment_time!(unknown::Vector{Symbol}, value)
    value === missing || return value
    append!(unknown, (:down_time, :up_time))
    return _GENERATOR_DEFAULTS.up_time
end

"""Return ramp rates `rup` and `rdw` in MW/min, and the `unknown` fields filled by convention.
A missing, non-positive, or `NaN` rate is not a usable limit. It takes the other direction's
rate (symmetric ramping), else the `_GENERATOR_DEFAULTS` no-limit rate."""
function _generator_ramps(rup, rdw)
    usable(value) = value === missing || !(value > 0) ? missing : Float64(value)
    up, down = usable(rup), usable(rdw)
    return (
        rup = coalesce(up, down, _GENERATOR_DEFAULTS.rup),
        rdw = coalesce(down, up, _GENERATOR_DEFAULTS.rdw),
        unknown = Symbol[
            field for (field, value) in ((:rup, up), (:rdw, down)) if value === missing
        ],
    )
end

function _generator_compatibility_values(fuel, tech, capacity, cvar)
    defaults = _GENERATOR_DEFAULTS
    tech_key = _generator_technology_key(fuel, tech)
    return (
        investment = defaults.investment,
        active = defaults.active,
        slope = _GENERATOR_SLOPE_BY_TECH[tech_key],
        pfrmax = capacity === missing ? missing : 0.1 * Float64(capacity),
        g = defaults.g,
        inertia = _GENERATOR_INERTIA_BY_TECH[tech_key],
        ffr = defaults.ffr,
        pfr = defaults.pfr,
        res2 = defaults.res2,
        res3 = defaults.res3,
        powerfactor = defaults.powerfactor,
        contingency = defaults.contingency,
        last_state = defaults.last_state,
        last_state_period = defaults.last_state_period,
        last_state_output = defaults.last_state_output,
        start_up_cost = _generator_fuel_key(fuel) == "Coal" &&
                        capacity !== missing &&
                        cvar !== missing ? Float64(cvar) * Float64(capacity) * 4.0 : 0.0,
        shut_down_cost = defaults.shut_down_cost,
        start_up_time = defaults.start_up_time,
        shut_down_time = defaults.shut_down_time,
    )
end

"""Return `(tech, type)` with standalone gas-fired steam units labelled `ST`/`GPST` and CCGT
components `ST`/`CCGT-ST` or `GT`/`CCGT-GT`; other labels pass through unchanged.
Call after numeric lookups, which key on the source labels."""
function _generator_physical_labels(tech, type; standalone_gas_steam = false)
    if type == "Gas-powered steam turbine" ||
       (standalone_gas_steam && tech == "CCGT - Steam Turbine")
        return (tech = "ST", type = "GPST")
    elseif tech == "CCGT - Steam Turbine"
        return (tech = "ST", type = "CCGT-ST")
    elseif tech == "CCGT - Gas Turbine"
        return (tech = "GT", type = "CCGT-GT")
    end
    return (; tech, type)
end

"""Build one normalized VRE Generator row using the shared fixed static conventions."""
function build_vre_generator_row(
    output_order::Integer,
    asset_key::AbstractString,
    fuel::AbstractString,
    tech::AbstractString,
    capacity_mw::Real;
    id_bus = missing,
    latitude = missing,
    longitude = missing,
    aux = 0.0,
)
    capacity = Float64(capacity_mw)
    key = String(asset_key)
    return (
        output_order = Int(output_order),
        asset_key = key,
        name = key,
        alias = key,
        fuel = String(fuel),
        fuel_backup = String[],
        tech = String(tech),
        type = String(tech),
        capacity = capacity,
        fullout = 0.0,
        partialout = 0.0,
        derate = 0.0,
        mttrfull = 1.0,
        mttrpart = 1.0,
        id_bus = id_bus === missing ? missing : Int(id_bus),
        pmin = 0.0,
        pmax = capacity,
        rup = _GENERATOR_DEFAULTS.rup,
        rdw = _GENERATOR_DEFAULTS.rdw,
        investment = false,
        active = true,
        cvar = 0.0,
        cfuel = 0.0,
        cvom = 0.0,
        fom_per_kw_year = 0.0,
        co2 = 0.0,
        slope = 1.0,
        hrate = 0.0,
        aux = aux === missing ? missing : Float64(aux),
        pfrmax = 0.0,
        g = 0.0,
        inertia = 0.0,
        ffr = false,
        pfr = false,
        res2 = false,
        res3 = false,
        powerfactor = 1.0,
        latitude = latitude === missing ? missing : Float64(latitude),
        longitude = longitude === missing ? missing : Float64(longitude),
        n = 1,
        contingency = false,
        down_time = 0.0,
        up_time = 0.0,
        last_state = 0.0,
        last_state_period = 0.0,
        last_state_output = 0.0,
        start_up_cost = 0.0,
        shut_down_cost = 0.0,
        start_up_time = 0.0,
        shut_down_time = 0.0,
    )
end

"""Build rooftop-PV Generator rows in Bus order; `capacity_mw` maps each bus name to static rooftop MW."""
function build_rooftop_generator_rows(buses, capacity_mw::AbstractDict)::DataFrame
    bus_rows = buses isa AbstractDataFrame ? eachrow(buses) : buses
    for bus in bus_rows
        haskey(capacity_mw, String(bus.name)) || throw(
            ArgumentError("No static rooftop-PV capacity for subregion '$(bus.name)'."),
        )
    end
    return DataFrame([
        build_vre_generator_row(
            output_order,
            "RTPV_$(String(bus.name))",
            "Solar",
            "RoofPV",
            Float64(capacity_mw[String(bus.name)]);
            id_bus = bus.id_bus,
            latitude = bus.latitude,
            longitude = bus.longitude,
        ) for (output_order, bus) in enumerate(bus_rows)
    ])
end

"""Project normalised Generator rows in `MOD_GEN` order, deriving forced-outage rates and FOM units.
`emax` is optional on the rows: a row without one (absent column or `missing`) has no
storage and projects `0.0`."""
function generator_output_dataframe(rows::DataFrame; require_complete::Bool = false)
    _validate_identity_rows(rows, _GENERATOR_NORMALIZED_COLUMNS, "Generator rows")
    ordered = sort(rows, :output_order)
    values = Dict{Symbol,Vector}(
        :id_gen => collect(1:nrow(ordered)),
        :forate => [
            any(ismissing, (row.fullout, row.partialout, row.derate)) ? missing :
            1 - (
                Float64(row.fullout) + Float64(row.partialout) * (1 - Float64(row.derate))
            ) for row in eachrow(ordered)
        ],
        :cfom => [
            row.fom_per_kw_year === missing ? missing : Float64(row.fom_per_kw_year) * 1000 for row in eachrow(ordered)
        ],
        :emax => [
            (value = _row_value(row, :emax)) === missing ? 0.0 : Float64(value) for
            row in eachrow(ordered)
        ],
    )
    for (field, _) in _GENERATOR_OUTPUT_FIELDS
        haskey(values, field) ||
            (values[field] = [_row_value(row, field) for row in eachrow(ordered)])
    end
    require_complete && _require_complete_values(
        values,
        _GENERATOR_OUTPUT_FIELDS,
        "normalized Generator output",
    )

    return _project_output_dataframe(values, _GENERATOR_OUTPUT_FIELDS)
end

"""Append complete normalized Generator rows without renumbering existing rows."""
function append_generator_output!(target::DataFrame, rows::DataFrame; ids::AbstractDict)
    projected = generator_output_dataframe(rows; require_complete = true)
    if isempty(target) && names(projected) != names(target)
        throw(
            ArgumentError(
                "Generator output columns $(names(projected)) do not match empty target columns $(names(target)); " *
                "projected-only = $(setdiff(names(projected), names(target))), " *
                "target-only = $(setdiff(names(target), names(projected)))",
            ),
        )
    end
    return _append_identity_output!(target, rows, projected, :id_gen, ids)
end

function _validate_generator_event_foreign_keys(
    ordered,
    generator_ids,
    valid_scenarios,
    label,
)
    for row in eachrow(ordered)
        asset_key = string(row.asset_key)
        haskey(generator_ids, asset_key) || throw(
            ArgumentError(
                "$label references unknown generator asset_key '$asset_key' at source row $(_row_source(row))",
            ),
        )
        scenario = Int(row.scenario)
        scenario in valid_scenarios || throw(
            ArgumentError(
                "$label references unknown scenario $scenario at source row $(_row_source(row))",
            ),
        )
    end
    return nothing
end

function _append_generator_events!(
    target,
    events,
    generator_ids,
    valid_scenarios,
    label,
    value_type,
)
    ordered = _ordered_event_rows(events, _IDENTITY_EVENT_COLUMNS, label)
    _validate_generator_event_foreign_keys(ordered, generator_ids, valid_scenarios, label)
    return _append_identity_events!(target, ordered, generator_ids, :id_gen, value_type)
end

"""Append normalized unit-count events to `Generator_n_sched`."""
function append_generator_n_events!(
    target::DataFrame,
    events::DataFrame,
    generator_ids::AbstractDict{<:AbstractString,<:Integer},
    valid_scenarios::AbstractSet{<:Integer},
)
    _require_unit_counts(events, "Generator")
    return _append_generator_events!(
        target,
        events,
        generator_ids,
        valid_scenarios,
        "Generator unit events",
        Int,
    )
end

"""Append normalized absolute-capacity events to `Generator_pmax_sched`."""
function append_generator_pmax_events!(
    target::DataFrame,
    events::DataFrame,
    generator_ids::AbstractDict{<:AbstractString,<:Integer},
    valid_scenarios::AbstractSet{<:Integer},
)
    return _append_generator_events!(
        target,
        events,
        generator_ids,
        valid_scenarios,
        "Generator capacity events",
        Float64,
    )
end

const _UTILITY_VRE_AGGREGATE_COLUMNS =
    (:output_order, :subregion, :technology, :asset_key, :id_gen, :source_row)
const _UTILITY_VRE_EXISTING_COLUMNS =
    (:asset_key, :subregion, :rez, :technology, :capacity_mw, :trace_key, :source_row)
const _UTILITY_VRE_SUBREGION_TARGET_COLUMNS =
    (:scenario, :financial_year_start, :subregion, :technology, :capacity_mw, :source_row)
const _UTILITY_VRE_REZ_TARGET_COLUMNS = (
    :scenario,
    :financial_year_start,
    :subregion,
    :rez,
    :technology,
    :capacity_mw,
    :source_row,
    :fallback_average,
)
const _UTILITY_VRE_PROFILE_COLUMNS = (
    :trace_key,
    :technology,
    :date,
    _NORMALIZED_HALF_HOUR_COLUMNS...,
    :source_file,
    :source_row,
)

_empty_utility_vre_aggregate_ids() = DataFrame(
    output_order = Int[],
    subregion = String[],
    technology = Symbol[],
    asset_key = String[],
    id_gen = Int[],
    source_row = Union{Missing,Int}[],
)

"""
Return the `LSPV_<subregion>` and `WIND_<subregion>` aggregates among Generator
`name => id_gen` pairs, ordered by `id_gen`.
"""
function _utility_vre_aggregate_ids(generator_ids)::DataFrame
    rows = _empty_utility_vre_aggregate_ids()
    for (name, id_gen) in generator_ids
        match_ = match(r"^(LSPV|WIND)_(.+)$", String(name))
        match_ === nothing && continue
        push!(
            rows,
            (
                output_order = 0,
                subregion = String(match_.captures[2]),
                technology = match_.captures[1] == "LSPV" ? :solar : :wind,
                asset_key = String(name),
                id_gen = Int(id_gen),
                source_row = missing,
            ),
        )
    end
    nrow(rows) > 0 || throw(
        ArgumentError("Generator output contains no utility-VRE aggregate identities."),
    )
    sort!(rows, :id_gen)
    rows.output_order = collect(1:nrow(rows))
    return rows
end

_empty_utility_vre_existing_assets() = DataFrame(
    asset_key = String[],
    subregion = String[],
    rez = Union{Missing,String}[],
    technology = Symbol[],
    capacity_mw = Float64[],
    trace_key = String[],
    source_row = Union{Missing,Int}[],
)

_empty_utility_vre_subregion_targets() = DataFrame(
    scenario = Int[],
    financial_year_start = Int[],
    subregion = String[],
    technology = Symbol[],
    capacity_mw = Float64[],
    source_row = Union{Missing,Int}[],
)

_empty_utility_vre_rez_targets() = DataFrame(
    scenario = Int[],
    financial_year_start = Int[],
    subregion = String[],
    rez = String[],
    technology = Symbol[],
    capacity_mw = Float64[],
    source_row = Union{Missing,Int}[],
    fallback_average = Bool[],
)

function _empty_utility_vre_profiles()
    columns = Pair{Symbol,Any}[:trace_key=>String[], :technology=>Symbol[], :date=>Date[]]
    append!(columns, [column => Float64[] for column in _NORMALIZED_HALF_HOUR_COLUMNS])
    push!(columns, :source_file => String[])
    push!(columns, :source_row => Int[])
    return DataFrame(columns; makeunique = false)
end

# Establish one availability table's invariant schema once instead of once per
# daily row and per half-hour cell: the required date columns, the fixed
# normalized-to-source half-hour column mapping, and whether each source column
# is already numeric so typed reader output can skip fallback text parsing.
function _utility_vre_profile_schema(
    table::DataFrame,
    source_label::AbstractString;
    source_columns = Symbol.(replace.(String.(_NORMALIZED_HALF_HOUR_COLUMNS), "hh" => "")),
)
    _isp_column(table, ("Year",), source_label; required = true)
    _isp_column(table, ("Month",), source_label; required = true)
    _isp_column(table, ("Day",), source_label; required = true)
    length(source_columns) == length(_NORMALIZED_HALF_HOUR_COLUMNS) ||
        throw(ArgumentError("Source $(source_label) must contain 48 half-hour columns."))
    numeric_columns = Bool[]
    for source_column in source_columns
        hasproperty(table, source_column) || throw(
            ArgumentError(
                "Source $(source_label) has no half-hour column `$(source_column)`. ",
            ),
        )
        push!(numeric_columns, eltype(table[!, source_column]) <: Union{Number,Missing})
    end
    return (source_columns = source_columns, numeric_columns = numeric_columns)
end

function _utility_vre_profile_row(
    schema::NamedTuple,
    table::DataFrame,
    row::Integer,
    source_label::AbstractString,
    trace_key::AbstractString,
    technology::Symbol;
    source_file::AbstractString = table[row, :source_file],
    source_row = _utility_vre_source_row(table, row),
)
    try
        date = Date(Int(table[row, :Year]), Int(table[row, :Month]), Int(table[row, :Day]))
        values = Vector{Float64}(undef, length(schema.source_columns))
        for index in eachindex(schema.source_columns)
            value = table[row, schema.source_columns[index]]
            value === missing && throw(
                ArgumentError(
                    "Source $(source_label) has a missing fraction at $(_isp_source_row(table, row)).",
                ),
            )
            number = if schema.numeric_columns[index]
                Float64(value)
            elseif value isa Number
                Float64(value)
            else
                try
                    parse(Float64, strip(String(value)))
                catch
                    throw(
                        ArgumentError(
                            "Source $(source_label) has a non-numeric half-hour value $(repr(value)) at " *
                            "$(_isp_source_row(table, row)).",
                        ),
                    )
                end
            end
            isfinite(number) && number >= 0.0 || throw(
                ArgumentError(
                    "Source $(source_label) has a negative or non-finite half-hour value at " *
                    "$(_isp_source_row(table, row)).",
                ),
            )
            values[index] = number
        end
        return (
            trace_key = String(trace_key),
            technology = technology,
            date = date,
            values = values,
            source_file = String(source_file),
            source_row = source_row,
        )
    catch error
        error isa ArgumentError && rethrow()
        throw(
            ArgumentError(
                "Source $(source_label) has an invalid date at $(_isp_source_row(table, row)).",
            ),
        )
    end
end

function _utility_vre_technology(value, label::AbstractString)
    value === missing && throw(ArgumentError("$label contains a missing technology."))
    technology = value isa Symbol ? value : Symbol(value)
    technology in (:solar, :wind) || throw(
        ArgumentError(
            "$label contains unsupported utility-VRE technology $(repr(technology)); " *
            "expected :solar or :wind.",
        ),
    )
    return technology
end

function _utility_vre_profile_index(profiles::DataFrame)
    index = Dict{Tuple{String,Symbol},Vector{Int}}()
    for (row_index, row) in enumerate(eachrow(profiles))
        key = (
            string(row.trace_key),
            _utility_vre_technology(row.technology, "utility-VRE availability profiles"),
        )
        rows = get!(index, key) do
            Int[]
        end
        push!(rows, row_index)
    end
    for rows in values(index)
        sort!(rows; by = row_index -> profiles.date[row_index])
    end
    return index
end

function _utility_vre_profile_values(
    profiles::DataFrame,
    profile_index,
    trace_key::AbstractString,
    technology::Symbol,
    dstart::DateTime,
    dend::DateTime,
    label::AbstractString,
)
    start_date = Date(dstart)
    end_date = Date(dend)
    dates = collect(start_date:Day(1):end_date)
    key = String(trace_key)
    row_indices = get(profile_index, (key, technology), nothing)
    selected_indices =
        row_indices === nothing ? Int[] :
        filter(index -> start_date <= profiles.date[index] <= end_date, row_indices)
    length(selected_indices) == length(dates) || throw(
        ArgumentError(
            "$label has incomplete profile mapping for trace_key '$key' and " *
            "$(technology): expected $(length(dates)) daily rows between $(start_date) and " *
            "$(end_date), found $(length(selected_indices)).",
        ),
    )
    profiles.date[selected_indices] == dates || throw(
        ArgumentError(
            "$label has duplicate or missing dates for trace_key '$key' and $(technology).",
        ),
    )

    values = Float64[]
    for row_index in selected_indices
        for column in _NORMALIZED_HALF_HOUR_COLUMNS
            value = profiles[row_index, column]
            value === missing && throw(
                ArgumentError(
                    "$label has a missing half-hour value for trace_key '$key' at " *
                    "$(profiles.date[row_index]), $(column).",
                ),
            )
            value isa Number || throw(
                ArgumentError(
                    "$label has a non-numeric half-hour value for trace_key '$key' at " *
                    "$(profiles.date[row_index]), $(column).",
                ),
            )
            push!(values, Float64(value))
        end
    end
    return values
end

_utility_vre_target_rows(targets, scenario, financial_year_start, subregion, technology) =
    targets[
        (targets.scenario .== scenario) .& (targets.financial_year_start .== financial_year_start) .& (string.(
            targets.subregion,
        ) .== String(subregion)) .& (Symbol.(targets.technology) .== technology),
        :,
    ]

function _utility_vre_target_row(
    targets::DataFrame,
    scenario::Int,
    financial_year_start::Int,
    subregion::AbstractString,
    technology::Symbol,
    label::AbstractString;
    rez = nothing,
)
    rows = _utility_vre_target_rows(
        targets,
        scenario,
        financial_year_start,
        subregion,
        technology,
    )
    rez === nothing || (rows = rows[string.(rows.rez) .== String(rez), :])
    nrow(rows) <= 1 || throw(
        ArgumentError(
            "$label contains duplicate target rows for scenario $(scenario), FY " *
            "$(financial_year_start), subregion '$(subregion)', technology $(technology)" *
            (rez === nothing ? "" : ", REZ '$(rez)'"),
        ),
    )
    return isempty(rows) ? nothing : only(eachrow(rows))
end

function _utility_vre_validate_normalized_inputs(
    target::DataFrame,
    problems::DataFrame,
    aggregate_ids::DataFrame,
    existing_assets::DataFrame,
    subregion_targets::DataFrame,
    rez_targets::DataFrame,
    profiles::DataFrame,
)
    _require_columns(
        target,
        (:id, :id_gen, :scenario, :date, :value),
        "Generator pmax target",
    )
    _require_columns(problems, (:scenario, :dstart, :dend), "problem rows")
    _require_columns(
        aggregate_ids,
        _UTILITY_VRE_AGGREGATE_COLUMNS,
        "utility-VRE aggregate identities",
    )
    _require_columns(
        existing_assets,
        _UTILITY_VRE_EXISTING_COLUMNS,
        "utility-VRE existing assets",
    )
    _require_columns(
        subregion_targets,
        _UTILITY_VRE_SUBREGION_TARGET_COLUMNS,
        "utility-VRE subregion targets",
    )
    _require_columns(
        rez_targets,
        _UTILITY_VRE_REZ_TARGET_COLUMNS,
        "utility-VRE REZ targets",
    )
    _require_columns(
        profiles,
        _UTILITY_VRE_PROFILE_COLUMNS,
        "utility-VRE availability profiles",
    )

    any(ismissing, aggregate_ids.output_order) && throw(
        ArgumentError("utility-VRE aggregate identities contain a missing output_order."),
    )
    any(ismissing, aggregate_ids.id_gen) &&
        throw(ArgumentError("utility-VRE aggregate identities contain a missing id_gen."))
    allunique(aggregate_ids.output_order) || throw(
        ArgumentError(
            "utility-VRE aggregate identities contain duplicate output_order values.",
        ),
    )
    aggregate_keys = [
        (
            String(row.subregion),
            _utility_vre_technology(row.technology, "aggregate identities"),
        ) for row in eachrow(aggregate_ids)
    ]
    allunique(aggregate_keys) || throw(
        ArgumentError(
            "utility-VRE aggregate identities contain duplicate (subregion, technology) keys.",
        ),
    )
    allunique(string.(aggregate_ids.asset_key)) || throw(
        ArgumentError(
            "utility-VRE aggregate identities contain duplicate asset_key values.",
        ),
    )

    any(ismissing, existing_assets.subregion) &&
        throw(ArgumentError("utility-VRE existing assets contain a missing subregion."))
    any(ismissing, existing_assets.capacity_mw) &&
        throw(ArgumentError("utility-VRE existing assets contain a missing capacity_mw."))
    for row in eachrow(existing_assets)
        _utility_vre_technology(row.technology, "utility-VRE existing assets")
        Float64(row.capacity_mw) >= 0 || throw(
            ArgumentError(
                "utility-VRE existing assets contain a negative capacity_mw at source row $(row.source_row).",
            ),
        )
    end
    for (label, rows) in (
        ("utility-VRE subregion targets", subregion_targets),
        ("utility-VRE REZ targets", rez_targets),
    )
        any(ismissing, rows.scenario) &&
            throw(ArgumentError("$label contain a missing scenario."))
        any(ismissing, rows.subregion) &&
            throw(ArgumentError("$label contain a missing subregion."))
        any(ismissing, rows.capacity_mw) &&
            throw(ArgumentError("$label contain a missing capacity_mw."))
        for row in eachrow(rows)
            _utility_vre_technology(row.technology, label)
            Float64(row.capacity_mw) >= 0 || throw(
                ArgumentError(
                    "$label contain a negative capacity_mw at source row $(row.source_row).",
                ),
            )
        end
    end
    any(ismissing, rez_targets.fallback_average) && throw(
        ArgumentError("utility-VRE REZ targets contain a missing fallback_average flag."),
    )
    all(v -> v isa Bool, rez_targets.fallback_average) || throw(
        ArgumentError(
            "utility-VRE REZ targets contain a non-boolean fallback_average flag.",
        ),
    )
    for row in eachrow(existing_assets)
        any(ismissing, (row.asset_key, row.trace_key)) && throw(
            ArgumentError(
                "utility-VRE existing assets contain a missing asset or trace key.",
            ),
        )
    end

    subregion_keys = [
        (
            Int(row.scenario),
            Int(row.financial_year_start),
            String(row.subregion),
            _utility_vre_technology(row.technology, "utility-VRE subregion targets"),
        ) for row in eachrow(subregion_targets)
    ]
    allunique(subregion_keys) || throw(
        ArgumentError(
            "utility-VRE subregion targets contain duplicate scenario/FY/subregion/technology keys.",
        ),
    )
    rez_keys = [
        (
            Int(row.scenario),
            Int(row.financial_year_start),
            String(row.subregion),
            String(row.rez),
            _utility_vre_technology(row.technology, "utility-VRE REZ targets"),
        ) for row in eachrow(rez_targets)
    ]
    allunique(rez_keys) || throw(
        ArgumentError(
            "utility-VRE REZ targets contain duplicate scenario/FY/subregion/REZ/technology keys.",
        ),
    )
    for row in eachrow(profiles)
        row.trace_key === missing &&
            throw(ArgumentError("utility-VRE profiles contain a missing trace_key."))
        row.date isa Date ||
            throw(ArgumentError("utility-VRE profiles require date::Date."))
        _utility_vre_technology(row.technology, "utility-VRE availability profiles")
    end
    return nothing
end

"""Existing utility-VRE rows still in service at the start of `financial_year_start`."""
function _utility_vre_active_existing(
    existing_rows::AbstractDataFrame,
    scenario::Int,
    financial_year_start::Int,
    existing_retirements::AbstractDict,
)
    return [
        existing for existing in eachrow(existing_rows) if begin
            retirement =
                get(existing_retirements, (scenario, String(existing.asset_key)), nothing)
            retirement === nothing || retirement > DateTime(financial_year_start, 7, 1)
        end
    ]
end

"""Return aggregate utility-VRE installed MW for one FY: subregion target when present, otherwise existing capacity still in service.
`populate_utility_vre_pmax_schedule!` scales profiles to this same total."""
function _utility_vre_installed_capacity(
    existing_assets::DataFrame,
    subregion_targets::DataFrame,
    scenario::Int,
    financial_year_start::Int,
    subregion::AbstractString,
    technology::Symbol,
    existing_retirements::AbstractDict,
)::Float64
    target_row = _utility_vre_target_row(
        subregion_targets,
        scenario,
        financial_year_start,
        subregion,
        technology,
        "utility-VRE subregion targets",
    )
    target_row === nothing || return Float64(target_row.capacity_mw)
    existing_rows = existing_assets[
        (string.(existing_assets.subregion) .== subregion) .& (Symbol.(
            existing_assets.technology,
        ) .== technology),
        :,
    ]
    return sum(
        (
            Float64(existing.capacity_mw) for existing in _utility_vre_active_existing(
                existing_rows,
                scenario,
                financial_year_start,
                existing_retirements,
            )
        );
        init = 0.0,
    )
end

"""Append a schedule row for `id` at each scenario/FY's first problem window, coalescing equal consecutive values.
`value_for(scenario, financial_year_start)` supplies the value; `id_field` names the ID column."""
function _append_financial_year_steps!(
    target::DataFrame,
    problems::DataFrame,
    id::Int,
    value_for;
    id_field::Symbol = :id_gen,
)::Nothing
    for scenario_windows in groupby(sort(problems, [:scenario, :dstart]), :scenario)
        scenario = Int(first(scenario_windows.scenario))
        previous = nothing
        for window in eachrow(scenario_windows)
            dstart = DateTime(window.dstart)
            value = Float64(value_for(scenario, financial_year_start_year(dstart)))
            isfinite(value) && value >= 0 ||
                throw(ArgumentError("Invalid value $(value) for $(id_field)=$(id)."))
            value == previous && continue
            push!(
                target,
                NamedTuple{(:id, id_field, :scenario, :date, :value)}((
                    _next_schedule_id(target),
                    id,
                    scenario,
                    dstart,
                    value,
                ),),
            )
            previous = value
        end
    end
    return nothing
end

"""Write aggregate utility-VRE installed MW per scenario/FY to `Generator_capacity_sched`, matching the total distributed across availability profiles by `populate_utility_vre_pmax_schedule!`.
With REZ-resolution `pieces`, write each piece's MW from the same split instead; this needs
`rez_targets`, `profiles` and `existing_capacity_by_fy` as for the availability schedule."""
function populate_utility_vre_capacity_schedule!(
    target::DataFrame,
    problems::DataFrame,
    aggregate_ids::DataFrame,
    existing_assets::DataFrame,
    subregion_targets::DataFrame;
    existing_retirements::AbstractDict = Dict{Tuple{Int,String},DateTime}(),
    pieces::Union{Nothing,DataFrame} = nothing,
    rez_targets::Union{Nothing,DataFrame} = nothing,
    profiles::Union{Nothing,DataFrame} = nothing,
    existing_capacity_by_fy::Union{Nothing,AbstractDict} = nothing,
)::Nothing
    profile_index = pieces === nothing ? nothing : _utility_vre_profile_index(profiles)
    for aggregate in
        sort(collect(eachrow(aggregate_ids)); by = row -> Int(row.output_order))
        subregion = String(aggregate.subregion)
        technology = _utility_vre_technology(aggregate.technology, "aggregate identities")
        if pieces !== nothing
            splits = Dict{Tuple{Int,Int},Dict{Int,Float64}}()
            piece_mw(scenario, financial_year_start) =
                get!(splits, (scenario, financial_year_start)) do
                    window = _utility_vre_aggregate_split(
                        existing_assets,
                        subregion_targets,
                        rez_targets,
                        key -> haskey(profile_index, (key, technology)),
                        scenario,
                        financial_year_start,
                        subregion,
                        technology;
                        existing_retirements,
                        existing_capacity_by_fy,
                    )
                    window.target || throw(
                        ArgumentError(
                            "REZ-resolution utility VRE needs a subregion target for " *
                            "`$(aggregate.asset_key)` in scenario $(scenario), FY " *
                            "$(financial_year_start).",
                        ),
                    )
                    values = Dict{String,Float64}()
                    for (asset, mw) in zip(window.existing, window.split.existing_mw)
                        values[asset.key] = mw
                    end
                    for (piece, mw) in zip(window.rez, window.split.rez_mw)
                        values[_utility_vre_piece_key(:rez, piece.key, technology)] = mw
                    end
                    Dict(
                        id_gen => something(mw, 0.0) for
                        (id_gen, mw) in _utility_vre_piece_values(
                            values,
                            window.split.remainder_mw,
                            pieces,
                            aggregate,
                        )
                    )
                end
            members = pieces.id_gen[pieces.aggregate .== String(aggregate.asset_key)]
            for id_gen in [Int.(members); Int(aggregate.id_gen)]
                _append_financial_year_steps!(
                    target,
                    problems,
                    id_gen,
                    (scenario, financial_year_start) ->
                        piece_mw(scenario, financial_year_start)[id_gen],
                )
            end
            continue
        end
        _append_financial_year_steps!(
            target,
            problems,
            Int(aggregate.id_gen),
            (scenario, financial_year_start) -> _utility_vre_installed_capacity(
                existing_assets,
                subregion_targets,
                scenario,
                financial_year_start,
                subregion,
                technology,
                existing_retirements,
            ),
        )
    end
    return nothing
end

"""Select one Core technology as rooftop-PV MW per `scenario`, `financial_year_start` and `subregion`."""
function rooftop_pv_capacity_targets(
    capacity::AbstractDataFrame,
    technology::AbstractString,
)::DataFrame
    rows = capacity[string.(capacity.Technology) .== technology, :]
    isempty(rows) && throw(
        ArgumentError("Core capacity outlook has no `$(technology)` rooftop-PV rows."),
    )
    long = _outlook_wide_to_long(rows)
    targets = DataFrame(
        scenario = Int.(long.scenario_id),
        financial_year_start = year.(long.date),
        subregion = String.(long.Subregion),
        capacity_mw = Float64.(long.value),
    )
    allunique(eachrow(targets[!, [:scenario, :financial_year_start, :subregion]])) || throw(
        ArgumentError(
            "Core capacity outlook has duplicate `$(technology)` rooftop-PV rows.",
        ),
    )
    return targets
end

function _rooftop_pv_capacity(targets::DataFrame, scenario, financial_year_start, subregion)
    rows = targets[
        (targets.scenario .== scenario) .& (targets.financial_year_start .== financial_year_start) .& (targets.subregion .== subregion),
        :,
    ]
    nrow(rows) == 1 || throw(
        ArgumentError(
            "Core rooftop-PV capacity has $(nrow(rows)) rows for scenario $(scenario), " *
            "FY $(financial_year_start), subregion '$(subregion)'; expected exactly one.",
        ),
    )
    return only(rows.capacity_mw)
end

"""Return subregion rooftop-PV MW for one scenario/FY, used by scenario-independent `RTPV_<subregion>` static rows."""
function rooftop_pv_static_capacity(
    targets::DataFrame,
    scenario::Integer,
    financial_year_start::Integer,
)::Dict{String,Float64}
    rows = targets[
        (targets.scenario .== scenario) .& (targets.financial_year_start .== financial_year_start),
        :,
    ]
    isempty(rows) && throw(
        ArgumentError(
            "Core rooftop-PV capacity has no rows for scenario $(scenario), FY " *
            "$(financial_year_start).",
        ),
    )
    return Dict(String(row.subregion) => Float64(row.capacity_mw) for row in eachrow(rows))
end

"""Write Core `RTPV_<subregion>` MW per scenario/FY to `Generator_capacity_sched`."""
function populate_rooftop_pv_capacity_schedule!(
    target::DataFrame,
    problems::DataFrame,
    rooftop_ids::DataFrame,
    targets::DataFrame,
)::Nothing
    for row in eachrow(rooftop_ids)
        subregion = String(row.subregion)
        _append_financial_year_steps!(
            target,
            problems,
            Int(row.id_gen),
            (scenario, financial_year_start) ->
                _rooftop_pv_capacity(targets, scenario, financial_year_start, subregion),
        )
    end
    return nothing
end

"""Split each offshore REZ wind target into fixed (`<REZ>_WFX`) and floating (`<REZ>_WFL`) rows
by the PLEXOS build limits in `limits[(scenario, REZ)]`."""
function _split_offshore_rez_targets(
    rez_targets::DataFrame,
    limits::AbstractDict,
)::DataFrame
    result = empty(rez_targets)
    for row in eachrow(rez_targets)
        limit =
            Symbol(row.technology) == :wind ?
            get(limits, (Int(row.scenario), String(row.rez)), nothing) : nothing
        if limit === nothing
            push!(result, row)
            continue
        end
        # NOTE: The Core REZ outlook gives one offshore MW per REZ, not its fixed and floating
        # split. Fixed fills its PLEXOS build limit first and floating takes the rest, because
        # in the 2026 PLEXOS models fixed costs less per MWh in every scenario, zone, and build
        # year (`Build Cost`, `FO&M Charge`, `WACC`, and `Economic Life` against the
        # `RefYear5000` trace capacity factors), although its trace yields slightly less
        # energy. Fixed is also cheaper to build, except in Accelerated Transition from 2030-31,
        # where the higher floating `FO&M Charge` decides.
        fixed = min(Float64(row.capacity_mw), limit.fixed)
        floating = Float64(row.capacity_mw) - fixed
        floating <= limit.floating || throw(
            ArgumentError(
                "Offshore REZ $(row.rez) target $(row.capacity_mw) MW in scenario " *
                "$(row.scenario), FY $(row.financial_year_start) exceeds its PLEXOS fixed " *
                "($(limit.fixed) MW) and floating ($(limit.floating) MW) build limits.",
            ),
        )
        values = NamedTuple(row)
        # The fallback average keeps one profile per offshore REZ, its WFL trace, so the
        # fixed row stays out of it.
        push!(
            result,
            merge(
                values,
                (rez = "$(row.rez)_WFX", capacity_mw = fixed, fallback_average = false),
            ),
        )
        push!(result, merge(values, (rez = "$(row.rez)_WFL", capacity_mw = floating)))
    end
    return result
end

"""Split one subregion's utility-VRE MW for one scenario/FY between its pieces.
`existing` holds `(; mw)` per active existing asset and `rez` holds `(; mw, explicit)` per REZ residual
with a profile, both in schedule order; `instcap` is the subregion total and `has_fallback` tells
whether an average REZ profile exists. Return each piece's MW: `existing_mw`, `rez_mw`, and
`remainder_mw`."""
function _utility_vre_piece_capacity(
    existing::AbstractVector,
    rez::AbstractVector,
    instcap::Float64,
    has_fallback::Bool;
    subregion::AbstractString,
    technology::Symbol,
)
    existing_capacity = 0.0
    for piece in existing
        existing_capacity += piece.mw
    end
    rez_capacity = 0.0
    explicit_capacity = 0.0
    for piece in rez
        rez_capacity += piece.mw
        piece.explicit && (explicit_capacity += piece.mw)
    end
    # TODO: Find where each gap comes from, unit by unit, in both editions, all
    # scenarios, and both technologies, so the average-profile and clipping paths
    # below stop applying. A shortfall that clips the derived REZ residuals
    # may mean an existing farm is counted twice, once as existing MW and again
    # inside its REZ outlook. A leftover may be the same farm counted in the
    # wrong place, with Core placing it inside a REZ where this count places it
    # outside, or the reverse, so that a shortfall in one REZ is offset by a
    # leftover in the subregion outlook. The schedule total follows the Core
    # outlook at any gap size, so the gap can shrink in steps.
    delta = instcap - existing_capacity
    excess = delta - rez_capacity
    if excess >= 0
        # Existing and REZ MW keep their own profiles; the unresolved MW take the
        # average REZ profile. Unresolved MW within `_MW_MWH_TOLERANCE` are the same MW
        # summed in a different order; without an average REZ profile they add nothing.
        excess > _MW_MWH_TOLERANCE &&
            !has_fallback &&
            throw(
                ArgumentError(
                    "No fallback availability profile is available for subregion '$(subregion)' " *
                    "and technology $(technology), although future capacity is required.",
                ),
            )
        return (;
            existing_mw = [piece.mw for piece in existing],
            rez_mw = [piece.mw for piece in rez],
            remainder_mw = excess,
        )
    elseif delta < 0
        # Core installs less than the existing fleet: scale the existing
        # MW down to the target instead of adding capacity. When the station MW sum
        # exceeds the Core total by no more than `_MW_MWH_TOLERANCE`, the two are the
        # same MW summed in a different order, so the station MW stay exact.
        scale = -delta <= _MW_MWH_TOLERANCE ? 1.0 : instcap / existing_capacity
        return (;
            existing_mw = [piece.mw * scale for piece in existing],
            rez_mw = zeros(Float64, length(rez)),
            remainder_mw = 0.0,
        )
    end
    # Existing plus REZ MW exceed the Core total. Explicit (offshore and
    # distributed) targets already follow the outlook and stay whole; the
    # derived onshore REZ residuals are clipped to what remains. An overshoot within
    # `_MW_MWH_TOLERANCE` beyond the clippable MW is the same MW summed in a different
    # order, as in 2026 SNSW solar for FY2026-27, not an over-allocation.
    clippable = rez_capacity - explicit_capacity
    -excess <= clippable + _MW_MWH_TOLERANCE || throw(
        ArgumentError(
            "Explicit non-fallback utility-VRE targets exceed the subregion net " *
            "build for subregion '$(subregion)' and technology $(technology): " *
            "net build $(delta) MW, explicit target $(explicit_capacity) MW.",
        ),
    )
    clip = clippable > 0 ? max(clippable + excess, 0.0) / clippable : 0.0
    return (;
        existing_mw = [piece.mw for piece in existing],
        rez_mw = [piece.explicit ? piece.mw : piece.mw * clip for piece in rez],
        remainder_mw = 0.0,
    )
end

"""Return one utility-VRE subregion's MW for one scenario/FY: `existing` holds `(; key, rez,
trace_key, mw)` per active existing asset, `rez` holds `(; key, mw, explicit, fallback)` per REZ
residual whose profile `has_profile(key)` confirms, and `split` holds their
`_utility_vre_piece_capacity` factors."""
function _utility_vre_aggregate_split(
    existing_assets::DataFrame,
    subregion_targets::DataFrame,
    rez_targets::DataFrame,
    has_profile,
    scenario::Int,
    financial_year_start::Int,
    subregion::String,
    technology::Symbol;
    existing_retirements::AbstractDict,
    existing_capacity_by_fy::AbstractDict,
)
    existing_rows = existing_assets[
        (string.(existing_assets.subregion) .== subregion) .& (Symbol.(
            existing_assets.technology,
        ) .== technology),
        :,
    ]
    existing_capacity = 0.0
    assigned_rez = Dict{String,Float64}()
    existing = NamedTuple[]
    for asset in _utility_vre_active_existing(
        existing_rows,
        scenario,
        financial_year_start,
        existing_retirements,
    )
        capacity = existing_capacity_by_fy[(
            scenario,
            String(asset.asset_key),
            financial_year_start,
        )]
        existing_capacity += capacity
        rez = asset.rez === missing ? missing : String(asset.rez)
        rez === missing || (assigned_rez[rez] = get(assigned_rez, rez, 0.0) + capacity)
        push!(
            existing,
            (
                key = String(asset.asset_key),
                rez = rez,
                trace_key = String(asset.trace_key),
                mw = capacity,
            ),
        )
    end

    target_row = _utility_vre_target_row(
        subregion_targets,
        scenario,
        financial_year_start,
        subregion,
        technology,
        "utility-VRE subregion targets",
    )
    instcap = target_row === nothing ? existing_capacity : Float64(target_row.capacity_mw)
    rez = NamedTuple[]
    if target_row !== nothing
        for row in eachrow(
            _utility_vre_target_rows(
                rez_targets,
                scenario,
                financial_year_start,
                subregion,
                technology,
            ),
        )
            key = String(row.rez)
            has_profile(key) || continue
            residual = max(Float64(row.capacity_mw) - get(assigned_rez, key, 0.0), 0.0)
            push!(
                rez,
                (
                    key = key,
                    mw = residual,
                    explicit = !row.fallback_average,
                    fallback = Bool(row.fallback_average),
                ),
            )
        end
    end
    split = _utility_vre_piece_capacity(
        existing,
        rez,
        instcap,
        any(piece -> piece.fallback, rez);
        subregion,
        technology,
    )
    return (; existing, rez, target = target_row !== nothing, split)
end

"""Return one utility-VRE subregion's availability for one problem window as `pieces`: its
existing assets, REZ residuals and remainder. Each piece holds `kind` (`:station`, `:rez` or
`:remainder`), `key` (asset key, REZ target key or `nothing`) and `values`, its MW profile after
the `_utility_vre_piece_capacity` factors. The subregion's `Generator_pmax_sched` profile is
their sum."""
function _utility_vre_aggregate_window(
    profiles::DataFrame,
    profile_index,
    existing_assets::DataFrame,
    subregion_targets::DataFrame,
    rez_targets::DataFrame,
    scenario::Int,
    financial_year_start::Int,
    dstart::DateTime,
    dend::DateTime,
    subregion::String,
    technology::Symbol;
    existing_retirements::AbstractDict,
    existing_capacity_by_fy::AbstractDict,
)
    window = _utility_vre_aggregate_split(
        existing_assets,
        subregion_targets,
        rez_targets,
        key -> haskey(profile_index, (key, technology)),
        scenario,
        financial_year_start,
        subregion,
        technology;
        existing_retirements,
        existing_capacity_by_fy,
    )
    profile(key, label) = _utility_vre_profile_values(
        profiles,
        profile_index,
        key,
        technology,
        dstart,
        dend,
        label,
    )
    pieces = NamedTuple{(:kind, :key, :values)}[]
    for (asset, mw) in zip(window.existing, window.split.existing_mw)
        values = profile(asset.trace_key, "existing asset $(asset.key)")
        push!(pieces, (kind = :station, key = asset.key, values = values .* mw))
    end
    average = zeros(Float64, 48 * length(Date(dstart):Day(1):Date(dend)))
    fallback_count = 0
    for (piece, mw) in zip(window.rez, window.split.rez_mw)
        values = profile(piece.key, "REZ target profile for subregion '$subregion'")
        push!(pieces, (kind = :rez, key = piece.key, values = values .* mw))
        if piece.fallback
            average .+= values
            fallback_count += 1
        end
    end
    fallback_count > 0 && (average ./= fallback_count)
    push!(
        pieces,
        (kind = :remainder, key = nothing, values = average .* window.split.remainder_mw),
    )
    return pieces
end

"""Return the Generator name prefix of utility `technology` (`:solar` or `:wind`)."""
_utility_vre_prefix(technology::Symbol) = technology == :solar ? "LSPV" : "WIND"

"""Return the static REZ-resolution key of one `_utility_vre_aggregate_window` piece."""
_utility_vre_piece_key(kind::Symbol, key::AbstractString, technology::Symbol) =
    kind == :rez ? "$(_utility_vre_prefix(technology))_$(key)" : String(key)

"""Return `(id_gen, MW)` per REZ-resolution row of `aggregate`, its pieces in `pieces` order then
the aggregate as remainder, from `values[static key]` and `remainder`. A positive value with no
row throws."""
function _utility_vre_piece_values(
    values::AbstractDict,
    remainder,
    pieces::DataFrame,
    aggregate,
)
    values = copy(values)
    rows = Tuple{Int,Any}[]
    for member in eachrow(pieces[pieces.aggregate .== String(aggregate.asset_key), :])
        push!(rows, (Int(member.id_gen), pop!(values, String(member.asset_key), nothing)))
    end
    for (key, value) in values
        all(iszero, value) || throw(
            ArgumentError(
                "Utility-VRE piece `$(key)` of `$(aggregate.asset_key)` has MW but no " *
                "REZ-resolution Generator row.",
            ),
        )
    end
    push!(rows, (Int(aggregate.id_gen), remainder))
    return rows
end

"""Return `(id_gen, profile)` per REZ-resolution row of `aggregate` from one window's pieces,
with zeros for a row without a piece in the window."""
function _utility_vre_piece_profiles(window_pieces, pieces::DataFrame, aggregate)
    technology = Symbol(aggregate.technology)
    remainder = last(window_pieces)
    remainder.kind == :remainder ||
        throw(ArgumentError("Utility-VRE window has no remainder."))
    values = Dict(
        _utility_vre_piece_key(piece.kind, piece.key, technology) => piece.values for
        piece in window_pieces[1:(end-1)]
    )
    zero_profile = zeros(Float64, length(remainder.values))
    return [
        (id_gen, value === nothing ? zero_profile : value) for (id_gen, value) in
        _utility_vre_piece_values(values, remainder.values, pieces, aggregate)
    ]
end

"""Write utility solar/wind availability to `Generator_pmax_sched`, capacity-weighting existing/REZ profiles, giving MW the Core total leaves unresolved the average `fallback_average` profile, and clipping the derived onshore REZ residuals when existing plus REZ MW exceed the Core total.
Each FY uses its own targets, without next-FY peak rescaling. `existing_retirements[(scenario, asset_key)]` excludes assets from FYs starting on/after retirement.
`existing_capacity_by_fy[(scenario, asset_key, financial_year_start)]` is each active existing asset's MW in that FY.
Default `tstep=30` keeps native half-hours; `tstep=60` averages adjacent pairs.
With REZ-resolution `pieces` (`aggregate`, `asset_key`, `id_gen`), each aggregate's existing-asset, REZ and remainder profiles are written to their own rows instead of their sum."""
function populate_utility_vre_pmax_schedule!(
    target::DataFrame,
    problems::DataFrame,
    aggregate_ids::DataFrame,
    existing_assets::DataFrame,
    subregion_targets::DataFrame,
    rez_targets::DataFrame,
    profiles::DataFrame;
    tstep::Integer = 30,
    existing_retirements::AbstractDict = Dict{Tuple{Int,String},DateTime}(),
    existing_capacity_by_fy::AbstractDict,
    pieces::Union{Nothing,DataFrame} = nothing,
)::Nothing
    tstep in (30, 60) || throw(
        ArgumentError(
            "Utility-VRE schedule timestep must be 30 or 60 minutes, got $tstep.",
        ),
    )
    _utility_vre_validate_normalized_inputs(
        target,
        problems,
        aggregate_ids,
        existing_assets,
        subregion_targets,
        rez_targets,
        profiles,
    )
    profile_index = _utility_vre_profile_index(profiles)

    aggregate_rows =
        sort(collect(eachrow(aggregate_ids)); by = row -> Int(row.output_order))
    next_id = _next_schedule_id(target)

    technology_order = unique(
        _utility_vre_technology(row.technology, "aggregate identities") for
        row in aggregate_rows
    )
    for technology_group in technology_order
        for problem in eachrow(problems)
            scenario = Int(problem.scenario)
            dstart = DateTime(problem.dstart)
            dend = DateTime(problem.dend)
            dates = problem_interval_dates(dstart, dend, tstep)
            financial_year_start = financial_year_start_year(dstart)

            for aggregate in aggregate_rows
                Symbol(aggregate.technology) == technology_group || continue
                window_pieces = _utility_vre_aggregate_window(
                    profiles,
                    profile_index,
                    existing_assets,
                    subregion_targets,
                    rez_targets,
                    scenario,
                    financial_year_start,
                    dstart,
                    dend,
                    String(aggregate.subregion),
                    _utility_vre_technology(aggregate.technology, "aggregate identities");
                    existing_retirements,
                    existing_capacity_by_fy,
                )
                # The subregion row is the sum of its pieces.
                rows =
                    pieces === nothing ?
                    ((
                        Int(aggregate.id_gen),
                        sum(piece.values for piece in window_pieces),
                    ),) : _utility_vre_piece_profiles(window_pieces, pieces, aggregate)
                for (id_gen, pmax_profile) in rows
                    schedule_values =
                        tstep == 30 ? pmax_profile : pair_halfhours_to_hourly(pmax_profile)

                    length(schedule_values) == length(dates) || throw(
                        ArgumentError(
                            "Utility-VRE profile produced $(length(schedule_values)) values for " *
                            "$(length(dates)) problem intervals.",
                        ),
                    )
                    for (date, value) in zip(dates, schedule_values)
                        push!(
                            target,
                            (
                                id = next_id,
                                id_gen = id_gen,
                                scenario = scenario,
                                date = date,
                                value = Float64(value),
                            ),
                        )
                        next_id += 1
                    end
                end
            end
        end
    end
    return nothing
end

function _utility_vre_source_row(table::DataFrame, row::Integer)
    value = hasproperty(table, :source_row) ? table[row, :source_row] : row
    value === missing && return missing
    value isa Integer || throw(
        ArgumentError("Utility-VRE source row must be an integer; got $(repr(value))."),
    )
    return Int(value)
end

function _core_outlook_fy_columns(table::DataFrame, label::AbstractString)
    columns = Symbol[
        property for
        property in propertynames(table) if occursin(r"^\d{4}-\d{2}$", String(property))
    ]
    isempty(columns) && throw(ArgumentError("$(label) has no financial-year columns."))
    sort!(columns; by = column -> parse(Int, first(split(String(column), "-"))))
    return columns
end

function _utility_vre_source_technology(value, source_label::AbstractString, row::Integer)
    text = _isp_optional_text(value)
    text === missing && throw(
        ArgumentError("Source $(source_label) has a missing VRE technology at row $(row)."),
    )
    # The edition adapters select these Core capacity and REZ capacity outlook labels before
    # this lookup, so a label another edition publishes never selects extra rows.
    text in ("Utility-scale solar", "Utility solar", "Solar") && return :solar
    text in ("Wind", "Offshore wind", "Offshore Wind") && return :wind
    throw(
        ArgumentError(
            "Source $(source_label) has unsupported VRE technology `$(text)` at row $(row).",
        ),
    )
end

function _utility_vre_aggregate_keys(aggregate_ids::DataFrame)
    _require_columns(
        aggregate_ids,
        _UTILITY_VRE_AGGREGATE_COLUMNS,
        "Utility-VRE aggregate identities",
    )
    aggregate_keys = Set{Tuple{String,Symbol}}()
    for row in eachrow(aggregate_ids)
        technology =
            _utility_vre_technology(row.technology, "Utility-VRE aggregate identities")
        subregion = _isp_optional_text(row.subregion)
        asset_key = _isp_optional_text(row.asset_key)
        subregion === missing &&
            throw(ArgumentError("Utility-VRE aggregate identity has no subregion."))
        asset_key === missing &&
            throw(ArgumentError("Utility-VRE aggregate identity has no asset_key."))
        String(asset_key) == "$(_utility_vre_prefix(technology))_$(subregion)" || throw(
            ArgumentError(
                "Utility-VRE aggregate identity `$(asset_key)` does not match " *
                "the canonical $(technology)/$(subregion) identity.",
            ),
        )
        Int(row.id_gen) > 0 || throw(
            ArgumentError(
                "Utility-VRE aggregate identity `$(asset_key)` has invalid id_gen.",
            ),
        )
        key = (String(subregion), technology)
        key in aggregate_keys && throw(
            ArgumentError("Utility-VRE aggregate identities contain duplicate key $(key)."),
        )
        push!(aggregate_keys, key)
    end
    return aggregate_keys
end

"""Normalize subregion outlook rows into the shared utility-VRE target contract."""
function _utility_vre_subregion_targets(core_capacity, aggregate_keys)
    # Wind and Offshore wind are additive inputs to one shared wind schedule family.
    subregion_values =
        Dict{Tuple{Int,Int,String,Symbol},Tuple{Float64,Union{Missing,Int}}}()
    source_technology_keys = Set{Tuple{Int,Int,String,String}}()
    for (scenario_id, table) in sort!(collect(core_capacity); by = first)
        subregion_column =
            _isp_column(table, ("Subregion",), "Core capacity outlook"; required = true)
        technology_column =
            _isp_column(table, ("Technology",), "Core capacity outlook"; required = true)
        for fy_column in _core_outlook_fy_columns(table, "Core capacity outlook")
            fy = parse(Int, first(split(String(fy_column), "-")))
            for row in axes(table, 1)
                source_technology = String(table[row, technology_column])
                technology =
                    _utility_vre_source_technology(source_technology, "Core capacity", row)
                subregion = _isp_optional_text(table[row, subregion_column])
                subregion === missing && throw(
                    ArgumentError(
                        "Core VRE row $(_isp_source_row(table, row)) has no Subregion.",
                    ),
                )
                source_key = (Int(scenario_id), fy, String(subregion), source_technology)
                source_key in source_technology_keys && throw(
                    ArgumentError(
                        "Core capacity contains duplicate VRE identity $(source_key) at " *
                        "$(_isp_source_row(table, row)).",
                    ),
                )
                push!(source_technology_keys, source_key)
                capacity_mw = _core_outlook_mw(
                    table[row, fy_column],
                    table,
                    row,
                    "Core capacity outlook",
                    :capacity_mw,
                )
                key = (Int(scenario_id), fy, String(subregion), technology)
                previous = get(subregion_values, key, (0.0, missing))
                source_row = _utility_vre_source_row(table, row)
                subregion_values[key] = (
                    previous[1] + capacity_mw,
                    previous[2] === missing ? source_row :
                    (source_row === missing ? previous[2] : min(previous[2], source_row)),
                )
            end
        end
    end
    isempty(subregion_values) &&
        throw(ArgumentError("Core capacity contains no utility-VRE outlook rows."))
    target_buckets = Set((key[3], key[4]) for key in keys(subregion_values))
    # A Core bucket without an aggregate is dropped, so it must carry no capacity.
    issubset(aggregate_keys, target_buckets) && all(
        value[1] == 0.0 for
        (key, value) in subregion_values if !((key[3], key[4]) in aggregate_keys)
    ) || throw(
        ArgumentError(
            "Utility-VRE aggregate identities do not cover every Core " *
            "(subregion, technology) outlook bucket with capacity.",
        ),
    )

    subregion_targets = _empty_utility_vre_subregion_targets()
    for key in sort!(collect(keys(subregion_values)))
        scenario, fy, subregion, technology = key
        value, source_row = subregion_values[key]
        push!(subregion_targets, (scenario, fy, subregion, technology, value, source_row))
    end
    return subregion_values, subregion_targets, target_buckets
end

"""Normalize REZ capacity rows and seed zero-MW distributed-solar profile targets."""
function _utility_vre_rez_targets(
    core_rez_capacity,
    identity,
    split_aliases,
    subregion_values;
    distributed_profiles::AbstractDict,
)
    rez_values =
        Dict{Tuple{Int,Int,String,String,Symbol},Tuple{Float64,Union{Missing,Int}}}()
    source_keys = Set{Tuple{Int,Int,String,String,String}}()
    for (scenario_id, table) in sort!(collect(core_rez_capacity); by = first)
        rez_column =
            _isp_column(table, ("REZ",), "Core REZ capacity outlook"; required = true)
        technology_column = _isp_column(
            table,
            ("Technology",),
            "Core REZ capacity outlook";
            required = true,
        )
        for fy_column in _core_outlook_fy_columns(table, "Core REZ capacity outlook")
            fy = parse(Int, first(split(String(fy_column), "-")))
            for row in axes(table, 1)
                raw_rez = _isp_optional_text(table[row, rez_column])
                raw_rez === missing && throw(
                    ArgumentError(
                        "Core REZ VRE row $(_isp_source_row(table, row)) has no REZ ID.",
                    ),
                )
                rez = get(split_aliases.aggregate, String(raw_rez), String(raw_rez))
                haskey(identity.by_id, String(rez)) || throw(
                    ArgumentError(
                        "Core REZ capacity row $(_isp_source_row(table, row)) references " *
                        "unknown REZ identity `$(rez)`.",
                    ),
                )
                technology = _utility_vre_source_technology(
                    table[row, technology_column],
                    "Core REZ capacity outlook",
                    row,
                )
                subregion = identity.by_id[String(rez)].subregion
                target_key = (Int(scenario_id), fy, subregion, technology)
                haskey(subregion_values, target_key) || throw(
                    ArgumentError(
                        "Core REZ capacity row $(_isp_source_row(table, row)) maps to " *
                        "unrepresented target bucket $(target_key).",
                    ),
                )
                key = (Int(scenario_id), fy, subregion, String(rez), technology)
                capacity_mw = _core_outlook_mw(
                    table[row, fy_column],
                    table,
                    row,
                    "Core REZ capacity outlook",
                    :capacity_mw,
                )
                source_row = _utility_vre_source_row(table, row)
                # Wind and Offshore Wind rows of one REZ add to its one wind target.
                source_key = (
                    Int(scenario_id),
                    fy,
                    String(raw_rez),
                    String(rez),
                    String(table[row, technology_column]),
                )
                duplicate = source_key in source_keys
                push!(source_keys, source_key)
                if haskey(rez_values, key)
                    (!duplicate || haskey(split_aliases.aggregate, String(raw_rez))) ||
                        throw(
                            ArgumentError(
                                "Core REZ capacity contains duplicate identity $(key) at " *
                                "$(_isp_source_row(table, row)).",
                            ),
                        )
                    previous = rez_values[key]
                    rez_values[key] = (
                        previous[1] + capacity_mw,
                        previous[2] === missing ? source_row :
                        (
                            source_row === missing ? previous[2] :
                            min(previous[2], source_row)
                        ),
                    )
                else
                    rez_values[key] = (capacity_mw, source_row)
                end
            end
        end
    end

    # Distributed-resource traces are valid profile identities even when the released
    # REZ table allocates no capacity to them.
    for (trace_key, profile_subregion) in distributed_profiles
        for scenario_key in keys(subregion_values)
            scenario, fy, subregion, technology = scenario_key
            subregion == profile_subregion && technology == :solar || continue
            key = (scenario, fy, subregion, trace_key, technology)
            haskey(rez_values, key) && throw(
                ArgumentError(
                    "Distributed solar profile `$(trace_key)` conflicts with " *
                    "a source REZ capacity identity $(key).",
                ),
            )
            rez_values[key] = (0.0, missing)
        end
    end

    rez_targets = _empty_utility_vre_rez_targets()
    distributed_trace_keys = Set(keys(distributed_profiles))
    for key in sort!(collect(keys(rez_values)))
        scenario, fy, subregion, rez, technology = key
        capacity_mw, source_row = rez_values[key]
        push!(
            rez_targets,
            (
                scenario,
                fy,
                subregion,
                rez,
                technology,
                capacity_mw,
                source_row,
                !(String(rez) in distributed_trace_keys),
            ),
        )
    end
    return rez_targets
end

"""Return a Core outlook cell as non-negative finite MW."""
function _core_outlook_mw(
    value,
    table::DataFrame,
    row::Integer,
    source_label::AbstractString,
    field::Symbol,
)
    value isa Real && isfinite(value) && value >= 0 || throw(
        ArgumentError(
            "Source $(source_label) has an invalid non-negative `$(field)` value $(repr(value)) at " *
            "$(_isp_source_row(table, row)).",
        ),
    )
    return Float64(value)
end
