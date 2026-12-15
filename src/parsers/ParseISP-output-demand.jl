"""Source-independent demand and rooftop-PV schedule construction."""

const _TRACE_PROFILE_COLUMNS =
    (:source_file, :source_row, :scenario, :subregion, :reference_year, :poe, :date)

"""Convert a half-hour trace table carrying per-row source metadata to the shared profile rows."""
function _normalize_halfhour_profiles(table::DataFrame; rooftop::Bool = false)
    required = [
        :source_file,
        :source_row,
        :scenario_id,
        :reference_year,
        :subregion,
        :poe,
        Symbol.(_TRACE_PARQUET_COLUMNS)...,
    ]
    rooftop && push!(required, :area)
    _require_columns(table, required, "half-hour trace table")

    columns = Pair{Symbol,Any}[
        :source_file=>String[String(value) for value in table.source_file],
        :source_row=>Int[Int(value) for value in table.source_row],
        :scenario=>Int[Int(value) for value in table.scenario_id],
        :subregion=>String[String(value) for value in table.subregion],
        :reference_year=>Int[Int(value) for value in table.reference_year],
        :poe=>Int[Int(value) for value in table.poe],
        :date=>Date[
            Date(year, month, day) for
            (year, month, day) in zip(table.Year, table.Month, table.Day)
        ],
    ]
    if rooftop
        push!(
            columns,
            :area => Union{Missing,String}[
                value === missing ? missing : String(value) for value in table.area
            ],
        )
    end
    for (source, column) in
        zip(_TRACE_PARQUET_COLUMNS[4:end], _NORMALIZED_HALF_HOUR_COLUMNS)
        raw = table[!, Symbol(source)]
        push!(
            columns,
            column => Union{Missing,Float64}[
                value === missing ? missing : Float64(value) for value in raw
            ],
        )
    end
    if hasproperty(table, :source_reference_year)
        push!(
            columns,
            :source_reference_year =>
                Int[Int(value) for value in table.source_reference_year],
        )
    end
    return DataFrame(columns; makeunique = false)
end

function _validate_and_index_trace_profiles(
    profiles::DataFrame,
    label::AbstractString,
    target_reference_year::Int,
    target_poe::Int;
    rooftop::Bool = false,
)
    required = rooftop ? (_TRACE_PROFILE_COLUMNS..., :area) : _TRACE_PROFILE_COLUMNS
    _require_columns(profiles, (required..., _NORMALIZED_HALF_HOUR_COLUMNS...), label)
    source_files = profiles.source_file
    scenarios = profiles.scenario
    subregions = profiles.subregion
    reference_years = profiles.reference_year
    poes = profiles.poe
    dates = profiles.date
    seen = Set{Tuple{String,Int,String,Int,Int,Date}}()
    by_series = Dict{Tuple{Int,String},Vector{Tuple{Date,String,Int}}}()
    sizehint!(seen, nrow(profiles))
    for row_index in Base.OneTo(nrow(profiles))
        source_file = String(source_files[row_index])
        scenario = Int(scenarios[row_index])
        subregion = String(subregions[row_index])
        reference_year = Int(reference_years[row_index])
        poe = Int(poes[row_index])
        date = Date(dates[row_index])
        key = (source_file, scenario, subregion, reference_year, poe, date)
        key in seen && throw(
            ArgumentError(
                "$label contains duplicate profile key $(key) at source row $(_row_source(profiles[row_index, :]))",
            ),
        )
        push!(seen, key)
        if reference_year == target_reference_year && poe == target_poe
            push!(
                get!(valtype(by_series), by_series, (scenario, subregion)),
                (date, source_file, row_index),
            )
        end
    end
    return by_series
end

function _copy_trace_slot!(
    dest::Vector{Float64},
    col::AbstractVector,
    rows::Vector{Int},
    offset::Int,
)::Bool
    idx = offset
    @inbounds for row in rows
        value = col[row]
        value === missing && return false
        dest[idx] = Float64(value)
        idx += 48
    end
    return true
end

function _copy_trace_hourly_slot!(
    dest::Vector{Float64},
    col1::AbstractVector,
    col2::AbstractVector,
    rows::Vector{Int},
    offset::Int,
)::Bool
    idx = offset
    @inbounds for row in rows
        v1 = col1[row]
        v2 = col2[row]
        (v1 === missing || v2 === missing) && return false
        dest[idx] = (Float64(v1) + Float64(v2)) / 2
        idx += 24
    end
    return true
end

function _trace_schedule_values(
    profiles::DataFrame,
    hh_cols::Vector{Any},
    series_rows::Vector{Tuple{Date,String,Int}},
    scenario::Integer,
    subregion::AbstractString,
    dstart::DateTime,
    dend::DateTime,
    expected_intervals::Int,
    label::AbstractString,
    tstep::Integer,
)
    start_date = Date(dstart)
    end_date = Date(dend)
    end_date < start_date && throw(ArgumentError("profile window end precedes its start"))
    n_days = Dates.value(end_date - start_date) + 1
    selected = [entry for entry in series_rows if start_date <= entry[1] <= end_date]
    sort!(selected; by = entry -> (entry[1], entry[2]))
    valid_dates =
        length(selected) == n_days && all(
            @inbounds(selected[i][1]) == start_date + Day(i - 1) for i in Base.OneTo(n_days)
        )
    valid_dates || throw(
        ArgumentError(
            "$label has incomplete or duplicate daily coverage for scenario $(scenario), " *
            "subregion $(subregion), $(start_date) to $(end_date)",
        ),
    )

    rows = Int[entry[3] for entry in selected]
    if tstep == 30
        schedule_values = Vector{Float64}(undef, 48 * n_days)
        for slot = 1:48
            _copy_trace_slot!(schedule_values, hh_cols[slot], rows, slot) || throw(
                ArgumentError(
                    "$label contains a missing half-hour value for scenario $(scenario), " *
                    "subregion $(subregion), source row $(_row_source(profiles[first(rows), :]))",
                ),
            )
        end
    else
        schedule_values = Vector{Float64}(undef, 24 * n_days)
        for hour_index = 1:24
            _copy_trace_hourly_slot!(
                schedule_values,
                hh_cols[2*hour_index-1],
                hh_cols[2*hour_index],
                rows,
                hour_index,
            ) || throw(
                ArgumentError(
                    "$label contains a missing half-hour value for scenario $(scenario), " *
                    "subregion $(subregion), source row $(_row_source(profiles[first(rows), :]))",
                ),
            )
        end
    end
    length(schedule_values) == expected_intervals || throw(
        ArgumentError(
            "$label produced $(length(schedule_values)) schedule values; expected $(expected_intervals)",
        ),
    )
    return schedule_values
end

function _populate_trace_schedule!(
    target::DataFrame,
    problems::DataFrame,
    identities::DataFrame,
    profiles::DataFrame,
    id_field::Symbol,
    id_label::AbstractString,
    profile_label::AbstractString;
    reference_year::Integer,
    poe::Integer,
    tstep::Integer = 30,
    rooftop::Bool = false,
)
    tstep in (30, 60) ||
        throw(ArgumentError("Schedule timestep must be 30 or 60 minutes, got $(tstep)."))
    _require_columns(problems, (:scenario, :dstart, :dend), "problem rows")
    _require_columns(identities, (:subregion, id_field), id_label)
    by_series = _validate_and_index_trace_profiles(
        profiles,
        profile_label,
        Int(reference_year),
        Int(poe);
        rooftop = rooftop,
    )
    allunique(identities.subregion) ||
        throw(ArgumentError("$(id_label) contain duplicate subregions"))

    hh_cols = Any[profiles[!, column] for column in _NORMALIZED_HALF_HOUR_COLUMNS]
    problem_specs = [
        (
            scenario = Int(row.scenario),
            dstart = row.dstart,
            dend = row.dend,
            dates = problem_interval_dates(row.dstart, row.dend, tstep),
        ) for row in eachrow(problems)
    ]
    empty_rows = Tuple{Date,String,Int}[]
    names = (:id, id_field, :scenario, :date, :value)
    next_id = _next_schedule_id(target)
    for identity in eachrow(identities), problem in problem_specs
        values = _trace_schedule_values(
            profiles,
            hh_cols,
            get(by_series, (problem.scenario, String(identity.subregion)), empty_rows),
            problem.scenario,
            identity.subregion,
            problem.dstart,
            problem.dend,
            length(problem.dates),
            profile_label,
            tstep,
        )
        rooftop && (values .= round.(values; digits = 4))
        n_out = length(problem.dates)
        append!(
            target,
            NamedTuple{names}((
                range(next_id; length = n_out),
                fill(Int(identity[id_field]), n_out),
                fill(problem.scenario, n_out),
                problem.dates,
                values,
            )),
        )
        next_id += n_out
    end
    return nothing
end

"""Populate daily 48-value demand traces at interval starts: default `tstep=30` keeps source values; `tstep=60` averages adjacent pairs."""
function populate_demand_load_schedule!(
    target::DataFrame,
    problems::DataFrame,
    demand_ids::DataFrame,
    profiles::DataFrame;
    reference_year::Integer,
    poe::Integer,
    tstep::Integer = 30,
)
    return _populate_trace_schedule!(
        target,
        problems,
        demand_ids,
        profiles,
        :id_dem,
        "demand IDs",
        "demand profiles";
        reference_year = reference_year,
        poe = poe,
        tstep = tstep,
    )
end

"""Populate daily 48-value EVVPP traces at interval starts, like `populate_demand_load_schedule!`."""
function populate_evvpp_load_schedule!(
    target::DataFrame,
    problems::DataFrame,
    evvpp_ids::DataFrame,
    profiles::DataFrame;
    reference_year::Integer,
    poe::Integer,
    tstep::Integer = 30,
)
    return _populate_trace_schedule!(
        target,
        problems,
        evvpp_ids,
        profiles,
        :id_evvpp,
        "EVVPP IDs",
        "EVVPP profiles";
        reference_year,
        poe,
        tstep,
    )
end

"""Populate one row per problem start with `values[(scenario, subregion, financial year
start)]`, skipping a value equal to the previous one."""
function populate_financial_year_schedule!(
    target::DataFrame,
    problems::DataFrame,
    ids::DataFrame,
    id_field::Symbol,
    values::AbstractDict,
)::Nothing
    for row in eachrow(ids)
        subregion = String(row.subregion)
        _append_financial_year_steps!(
            target,
            problems,
            Int(row[id_field]),
            (scenario, financial_year) -> values[(scenario, subregion, financial_year)];
            id_field,
        )
    end
    return nothing
end

"""Populate daily 48-value rooftop-PV traces at interval starts, rounded to four decimals.
Default `tstep=30` keeps source values; `tstep=60` averages adjacent pairs."""
function populate_rooftop_pv_schedule!(
    target::DataFrame,
    problems::DataFrame,
    generator_ids::DataFrame,
    profiles::DataFrame;
    reference_year::Integer,
    poe::Integer,
    tstep::Integer = 30,
)
    return _populate_trace_schedule!(
        target,
        problems,
        generator_ids,
        profiles,
        :id_gen,
        "rooftop Generator IDs",
        "rooftop profiles";
        reference_year = reference_year,
        poe = poe,
        tstep = tstep,
        rooftop = true,
    )
end

"""Return `(demand_ids, subregions)` in Bus order, mapping each subregion to `DEM_<subregion>`.
Reject duplicate Bus/Demand subregions or unequal subregion sets."""
function demand_schedule_ids(ts::ParseISPtimeStatic)::Tuple{DataFrame,Vector{String}}
    _require_columns(ts.bus, (:name,), "Bus output")
    _require_columns(ts.dem, (:name, :id_dem), "Demand output")

    subregions = String.(ts.bus.name)
    allunique(subregions) ||
        throw(ArgumentError("Bus output contains duplicate subregion identities."))
    demand_by_subregion = Dict{String,Int}()
    for row in eachrow(ts.dem)
        name = String(row.name)
        startswith(name, "DEM_") || throw(
            ArgumentError(
                "Demand output has unsupported identity $(name); expected DEM_<subregion>.",
            ),
        )
        subregion = name[5:end]
        haskey(demand_by_subregion, subregion) &&
            throw(ArgumentError("Demand output contains duplicate subregion $(subregion)."))
        demand_by_subregion[subregion] = Int(row.id_dem)
    end
    Set(keys(demand_by_subregion)) == Set(subregions) ||
        throw(ArgumentError("Demand output identities do not match the Bus subregions."))

    demand_ids = DataFrame(
        subregion = subregions,
        id_dem = [demand_by_subregion[subregion] for subregion in subregions],
    )
    return demand_ids, subregions
end

"""Return rooftop Generator IDs by subregion in Generator order; require exactly one `RTPV_<subregion>` per schedule subregion and no extra rooftop rows."""
function rooftop_schedule_ids(
    ts::ParseISPtimeStatic,
    subregions::AbstractVector{<:AbstractString},
)::DataFrame
    rows = filter(row -> startswith(String(row.name), "RTPV_"), ts.gen)
    rooftop_subregions = chopprefix.(String.(rows.name), "RTPV_")
    expected_subregions = String.(subregions)
    allunique(expected_subregions) ||
        throw(ArgumentError("Rooftop schedule received duplicate subregions."))
    allunique(rooftop_subregions) || throw(
        ArgumentError("Static output contains duplicate rooftop Generator identities."),
    )
    Set(rooftop_subregions) == Set(expected_subregions) || throw(
        ArgumentError(
            "Static output does not contain rooftop Generator identities for every " *
            "demand subregion.",
        ),
    )
    return DataFrame(subregion = rooftop_subregions, id_gen = Int.(rows.id_gen))
end
