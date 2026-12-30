"""Return a copy of `capacity` that keeps raw IASR IDs and installed MW. `static_capacity_mw` is
`unit_capacity` (IASR ID => MW) where it has the asset, else installed MW.
`seasonal_max_capacity_mw` is the highest seasonal rating, and `seasonal_envelope_mw`, the
larger of the two, feeds Core accounting. `canonical_capacity` gives join keys in `capacity` row order."""
function normalize_isp2026_generator_maximum_capacity_source(
    capacity::DataFrame,
    seasonal_ratings::DataFrame,
    canonical_capacity::DataFrame;
    unit_capacity::AbstractDict = Dict{String,Float64}(),
)
    # Canonical keys join seasonal ratings; raw identifiers remain source evidence.
    result = copy(capacity, copycols = true)
    key_column = _isp_column(
        result,
        _ISP26_IASR_COLUMNS,
        :isp2026_generator_maximum_capacity;
        required = true,
    )
    installed_column = _isp_column(
        result,
        ("Installed capacity (MW)",),
        :isp2026_generator_maximum_capacity;
        required = true,
    )
    seasonal_indexes = _isp2026_generator_seasonal_rating_indexes(seasonal_ratings)
    n = size(result, 1)
    raw_capacity = Vector{Union{Missing,Float64}}(missing, n)
    seasonal_max = Vector{Union{Missing,Float64}}(missing, n)
    seasonal_source_row = Vector{Union{Missing,Int}}(missing, n)
    static_capacity = Vector{Union{Missing,Float64}}(missing, n)
    seasonal_envelope = Vector{Union{Missing,Float64}}(missing, n)

    for row in axes(result, 1)
        key = _isp_optional_text(canonical_capacity[row, key_column])
        installed = _isp_number(
            result[row, installed_column],
            result,
            row,
            :isp2026_generator_maximum_capacity,
            :installed_capacity_mw,
        )
        raw_capacity[row] = installed === missing ? missing : Float64(installed)
        value = key === missing ? installed : get(unit_capacity, String(key), installed)
        seasonal_value, seasonal_row =
            key === missing ? (missing, missing) :
            get(seasonal_indexes.maxima, lowercase(String(key)), (missing, missing))
        seasonal_max[row] = seasonal_value
        seasonal_source_row[row] = seasonal_row
        static_capacity[row] = value === missing ? seasonal_value : value
        seasonal_envelope[row] =
            value === missing ? seasonal_value :
            seasonal_value === missing ? value : max(value, seasonal_value)
    end
    result.source_installed_capacity_mw = raw_capacity
    result.seasonal_max_capacity_mw = seasonal_max
    result.seasonal_source_row = seasonal_source_row
    result.static_capacity_mw = static_capacity
    result.seasonal_envelope_mw = seasonal_envelope
    return result
end

_isp2026_generator_seasonal_rating_indexes(seasonal_ratings::DataFrame) =
    _seasonal_rating_indexes(
        seasonal_ratings;
        key_column = Symbol("IASR ID"),
        source_label = :isp2026_generator_seasonal_ratings,
    )

"""Build named-generator `Generator_pmax_sched` events from IASR ratings and Timeslice states.
Missing in-horizon ratings take static `capacity`; published 0 MW ratings remain schedule values.
Post-horizon ratings carry forward until lifecycle gating retires the generator.
"""
function build_isp2026_generator_seasonal_pmax_events(
    generators::AbstractDataFrame,
    inventory::DataFrame,
    seasonal_ratings::DataFrame,
    timeslice::DataFrame,
    scenarios::AbstractVector{<:Integer},
    schedule_start::DateTime,
    schedule_end::DateTime,
)::DataFrame
    _require_columns(
        generators,
        (:output_order, :alias, :capacity),
        "2026 ISP static Generator",
    )
    key_column = _isp_column(
        inventory,
        (:asset_key, _ISP26_IASR_COLUMNS...),
        :isp2026_named_schedule_catalogue;
        required = true,
    )
    region_column = _isp_column(
        inventory,
        (:region, :Region),
        :isp2026_named_schedule_catalogue;
        required = true,
    )

    inventory_by_key = Dict{String,String}()
    for row in eachrow(inventory)
        key = lowercase(String(row[key_column]))
        haskey(inventory_by_key, key) && throw(
            ArgumentError(
                "2026 ISP named schedule catalogue has duplicate IASR ID `$(key)`.",
            ),
        )
        inventory_by_key[key] = String(row[region_column])
    end
    assets = select(generators, :output_order, :alias => :asset_key, :capacity)
    return _generator_seasonal_pmax_events(
        assets,
        inventory_by_key,
        seasonal_ratings,
        timeslice,
        scenarios,
        schedule_start,
        schedule_end;
        key_column = Symbol("IASR ID"),
        source_label = :isp2026_generator_seasonal_ratings,
    )
end

const _ISP26_GENERATOR_PRECOMMISSION_DATE = DateTime(2020, 1, 1)

function _isp2026_commissioning_events(
    inventory::DataFrame,
    capacity::DataFrame,
    scenarios::AbstractVector{<:Integer},
    asset_type::AbstractString,
    keep_technology,
)::DataFrame
    inventory_source = :isp2026_named_asset_inventory
    capacity_source = :isp2026_generator_maximum_capacity
    inventory_key = _isp_column(
        inventory,
        (:asset_key, _ISP26_IASR_COLUMNS...),
        inventory_source;
        required = true,
    )
    capacity_key =
        _isp_column(capacity, _ISP26_IASR_COLUMNS, capacity_source; required = true)
    status_column =
        _isp_column(inventory, (:status, "Status"), inventory_source; required = true)
    technology_column = _isp_column(
        inventory,
        (:technology, "Technology Type"),
        inventory_source;
        required = true,
    )
    commissioning_column =
        _isp_column(capacity, ("Commissioning date",), capacity_source; required = true)
    capacity_rows_by_key = Dict{String,Int}(
        String(capacity[index, capacity_key]) => index for index in axes(capacity, 1)
    )

    events = _empty_identity_events()
    for index in axes(inventory, 1)
        status = strip(String(inventory[index, status_column]))
        status in _ISP26_GENERATOR_FUTURE_STATUSES || continue
        technology = strip(String(inventory[index, technology_column]))
        keep_technology(technology) || continue

        asset_key = String(inventory[index, inventory_key])
        capacity_index = get(capacity_rows_by_key, asset_key, nothing)
        capacity_index === nothing && throw(
            ArgumentError(
                "2026 ISP $(asset_type) `$(asset_key)` has status `$(status)` at $(_isp_source_row(inventory, index)) but no Maximum capacity row.",
            ),
        )
        commissioning = capacity[capacity_index, commissioning_column]
        commissioning === missing && throw(
            ArgumentError(
                "2026 ISP $(asset_type) `$(asset_key)` has status `$(status)` but no commissioning date at $(_isp_source_row(capacity, capacity_index)).",
            ),
        )
        for scenario in scenarios
            push!(
                events,
                _identity_event(
                    nrow(events) + 1,
                    asset_key,
                    scenario,
                    DateTime(commissioning),
                    1,
                    :commission;
                    source_row = capacity[capacity_index, :source_row],
                ),
            )
        end
    end
    return events
end

"""Build commissioning events for future non-storage, non-VRE 2026 ISP generators."""
function _build_isp2026_generator_commissioning_events(
    inventory::DataFrame,
    capacity::DataFrame,
    scenarios::AbstractVector{<:Integer},
)::DataFrame
    return _isp2026_commissioning_events(
        inventory,
        capacity,
        scenarios,
        "Generator",
        technology ->
            !occursin("Battery storage", technology) &&
            !occursin("Pumped Hydro", technology) &&
            !any(entry -> entry.inventory_technology == technology, ISP26_VRE_CROSSWALK),
    )
end

function _isp2026_retirement_code_matches(id::AbstractString, code::AbstractString)
    startswith(id, code) || return false
    length(id) == length(code) && return true
    return isdigit(id[length(code)+1])
end

"""Return a Core retirement station's units in numeric IASR-ID order."""
function _isp2026_retirement_unit_order(capacity_table::DataFrame, code::AbstractString)
    units = [
        (String(row."IASR ID"), Float64(row."Installed capacity (MW)")) for
        row in eachrow(capacity_table) if
        _isp2026_retirement_code_matches(coalesce(row."IASR ID", ""), code)
    ]
    sort!(units; by = unit -> begin
        suffix = unit[1][(length(code)+1):end]
        isempty(suffix) ? (0, 0) : (1, parse(Int, suffix))
    end)
    return units
end

function _isp2026_retirement_date_lookup(model_retirement_dates::Union{Nothing,DataFrame})
    model_retirement_dates === nothing && return Dict{Tuple{Int,String},Date}()
    _require_columns(
        model_retirement_dates,
        (:scenario_id, Symbol("IASR ID"), :date),
        "2026 ISP Core model generator retirements",
    )
    lookup = Dict{Tuple{Int,String},Date}()
    for row in eachrow(model_retirement_dates)
        key = (Int(row.scenario_id), String(row."IASR ID"))
        date = Date(row.date)
        previous = get(lookup, key, nothing)
        previous === nothing ||
            previous == date ||
            throw(
                ArgumentError(
                    "2026 ISP Core model has contradictory retirement dates for scenario $(key[1]), unit `$(key[2])`: $(previous) and $(date).",
                ),
            )
        lookup[key] = date
    end
    return lookup
end

"""Normalise Core/IASR retirements per unit: Core reductions set timing when available, otherwise IASR supplies the source.
Exact model dates take precedence for source-identified units; undated Core reductions use published FY buckets. Storage uses `ESS_n_sched`.
Each scenario's `combined_core` rows alone suppress station IASR fallback and supply any CDP tag; other scenarios do not affect it."""
function normalize_isp2026_generator_retirements(
    capacity_table::DataFrame,
    combined_core::DataFrame,
    iasr_retirement::DataFrame,
    scenarios = isp2026_scenarios(),
    ;
    core_model_retirement_dates::Union{Nothing,DataFrame} = nothing,
)::DataFrame
    fy_names = [
        column.name for column in source_spec(:core_retirements, 2026).columns if
        column.data_type !== nothing
    ]
    fy_start_years = [parse(Int, split(name, '-')[1]) for name in fy_names]
    model_date_by_key = _isp2026_retirement_date_lookup(core_model_retirement_dates)

    rows = NamedTuple[]
    units_by_station = Dict{String,Vector{Tuple{String,Float64}}}()
    core_station_codes_by_scenario = Dict{Int,Set{String}}()
    cdps_by_scenario = Dict{Int,Set{String}}()
    for record in eachrow(combined_core)
        code = String(record.Station)
        scenario_id = Int(record.scenario_id)
        push!(get!(() -> Set{String}(), core_station_codes_by_scenario, scenario_id), code)
        push!(get!(() -> Set{String}(), cdps_by_scenario, scenario_id), String(record.CDP))
        units = get!(units_by_station, code) do
            _isp2026_retirement_unit_order(capacity_table, code)
        end
        isempty(units) && throw(
            ArgumentError(
                "No generator_maximum_capacity units found for retirement station `$(code)`.",
            ),
        )

        values = Float64[record[Symbol(name)] for name in fy_names]
        context = "Station `$(code)` (CDP $(record.CDP), scenario $(record.scenario))"
        isapprox(values[1], sum(last, units); atol = _MW_MWH_TOLERANCE) || throw(
            ArgumentError(
                "$(context) starts at $(values[1]) MW; unit capacities sum to $(sum(last, units)) MW.",
            ),
        )
        identity = (
            scenario_id = scenario_id,
            scenario = String(record.scenario),
            CDP = String(record.CDP),
            Region = String(record.Region),
            Station = code,
        )

        first_remaining = 1
        previous = values[1]
        for index = 2:length(values)
            decrease = previous - values[index]
            if decrease > _MW_MWH_TOLERANCE
                accumulated = 0.0
                consumed = 0
                for (_, unit_capacity) in @view units[first_remaining:end]
                    consumed += 1
                    accumulated += unit_capacity
                    isapprox(accumulated, decrease; atol = _MW_MWH_TOLERANCE) && break
                end
                isapprox(accumulated, decrease; atol = _MW_MWH_TOLERANCE) || throw(
                    ArgumentError(
                        "$(context) drops $(decrease) MW at $(fy_names[index]); no remaining-unit prefix sums to that drop.",
                    ),
                )
                for (unit_id, _) in
                    @view units[first_remaining:(first_remaining+consumed-1)]
                    date = get(
                        model_date_by_key,
                        (scenario_id, unit_id),
                        Date(fy_start_years[index], 7, 1),
                    )
                    push!(
                        rows,
                        merge(identity, (; iasr_id = unit_id, date, source = "core")),
                    )
                end
                first_remaining += consumed
            elseif decrease < -_MW_MWH_TOLERANCE
                throw(
                    ArgumentError(
                        "$(context) capacity increases at $(fy_names[index]); retirement disaggregation requires non-increasing capacity.",
                    ),
                )
            end
            previous = values[index]
        end
    end

    capacity_by_id = Dict(
        String(row."IASR ID") => (String(row.Region), String(row.Technology)) for
        row in eachrow(capacity_table)
    )
    horizon_calendar_year_cap = fy_start_years[end] + 1

    for record in eachrow(iasr_retirement)
        id = String(record."IASR ID")

        closure_year = Int(record."Expected Closure Year (Calendar year)")
        closure_year <= horizon_calendar_year_cap || continue

        capacity = get(capacity_by_id, id, nothing)
        capacity === nothing && throw(
            ArgumentError(
                "IASR retirement unit `$(id)` has no generator_maximum_capacity row.",
            ),
        )
        region, technology = capacity
        occursin("storage", lowercase(technology)) && continue

        for scenario in scenarios
            station_codes =
                get(core_station_codes_by_scenario, Int(scenario.id), Set{String}())
            any(code -> _isp2026_retirement_code_matches(id, code), station_codes) &&
                continue

            for cdp in get(cdps_by_scenario, Int(scenario.id), Set{String}())
                date = get(model_date_by_key, (Int(scenario.id), id), nothing)
                date === nothing && throw(
                    ArgumentError(
                        "IASR retirement unit `$(id)` in scenario $(scenario.id) has no exact PLEXOS retirement date; Expected Closure Year cannot supply a date.",
                    ),
                )
                push!(
                    rows,
                    (
                        scenario_id = Int(scenario.id),
                        scenario = String(scenario.label),
                        CDP = cdp,
                        Region = region,
                        Station = String(record."Power Station"),
                        iasr_id = id,
                        date = date,
                        source = "iasr",
                    ),
                )
            end
        end
    end

    result = DataFrame(rows)
    rename!(result, :iasr_id => Symbol("IASR ID"))
    sort!(result, [:scenario_id, :CDP, :Region, :Station, :date, Symbol("IASR ID")])
    return result
end

function _read_isp2026_retirement_outlook(
    root::AbstractString,
    static_sources = _isp2026_prepare_static_sources(root),
)
    inputs_workbook = static_sources.workbooks.inputs
    capacity = static_sources.named_capacity
    scenarios = isp2026_scenarios()
    core = vcat(
        (
            read_isp2026_core_outlook(
                static_sources.workbooks.core[scenario.id],
                :retirements,
            ) for scenario in scenarios
        )...;
        cols = :union,
    )
    iasr = read_isp2026_generator_retirement(inputs_workbook)
    unit_ids = Set(String.(capacity."IASR ID"))
    model_dates = vcat(
        (
            _isp_read_model_retirement_dates(
                _isp_model_path(root, ISP26(), scenario.id),
                unit_ids,
                scenario.id,
            ) for scenario in scenarios
        )...;
        cols = :union,
    )
    result = normalize_isp2026_generator_retirements(
        capacity,
        core,
        iasr,
        scenarios;
        core_model_retirement_dates = model_dates,
    )
    # TODO: Add exact retirement dates for alternative Core development paths
    # before emitting their retirement schedules.
    return filter!(:CDP => ==(_ISP26_ODP), result)
end

function _build_isp2026_generator_retirement_events(
    retirements::DataFrame,
    generator_ids::AbstractDict{<:AbstractString,<:Integer},
    scenarios::AbstractVector{<:Integer};
    development_path::AbstractString,
)::DataFrame
    _require_columns(
        retirements,
        (:scenario_id, :CDP, Symbol("IASR ID"), :date),
        "2026 ISP Generator retirements",
    )
    valid_scenarios = Set(Int.(scenarios))
    return _unit_retirement_events(
        filter(eachrow(retirements)) do row
            Int(row.scenario_id) in valid_scenarios &&
                String(row.CDP) == development_path &&
                haskey(generator_ids, String(row."IASR ID"))
        end,
    )
end
