"""Internal source evidence and exact finite-thermal Generator grouping."""

const _GENERATOR_UNIT_EVIDENCE_COLUMNS = (
    (:member_asset_key, String),
    (:source_asset_key, String),
    (:site_key, Union{Missing,String}),
    (:site_verified, Bool),
    (:representation, Symbol),
    (:unit_count, Int),
    (:unit_capacity_mw, Float64),
    (:source_ref, String),
)

const _GENERATOR_REPRESENTATIONS =
    (:finite_thermal, :investment_archetype, :aggregate_block, :unresolved)

# Identity, display, order and count are not per-unit material properties.
const _GENERATOR_MATERIAL_PARAMETERS = Tuple(
    field for field in _GENERATOR_NORMALIZED_COLUMNS if
    !(field in (:output_order, :asset_key, :name, :alias, :n))
)
const _GENERATOR_THERMAL_FUELS = ("Coal", "Natural Gas", "Diesel", "Hydrogen")

"""Return `(representation, basis)`; only source-fixed physical partitions are `:verified`.
Other partition symbols remain the reason for `:unresolved` members."""
function _generator_unit_representation(;
    thermal::Bool,
    investment::Bool,
    aggregate::Bool,
    partition::Symbol,
    unit_count::Real,
    unit_capacity_mw::Real,
)::Tuple{Symbol,Symbol}
    valid_size = isfinite(unit_capacity_mw) && unit_capacity_mw > 0
    aggregate && return (:aggregate_block, :aggregate_source)
    if investment
        unit_count == 0 && valid_size && return (:investment_archetype, :candidate_unit)
        return (:unresolved, :invalid_candidate_unit)
    end
    thermal || return (:unresolved, :non_thermal)
    partition == :verified || return (:unresolved, partition)
    isinteger(unit_count) && unit_count > 0 || return (:unresolved, :invalid_unit_count)
    valid_size || return (:unresolved, :invalid_unit_capacity)
    return (:finite_thermal, :verified_unit_partition)
end

"""Return the site key for source-backed coordinates; a 0,0 placeholder is unknown."""
function _generator_site_evidence(latitude, longitude)
    known =
        latitude isa Real &&
        longitude isa Real &&
        isfinite(latitude) &&
        isfinite(longitude) &&
        !(iszero(latitude) && iszero(longitude))
    known || return (site_key = missing, site_verified = false)
    return (
        site_key = string(Float64(latitude), ",", Float64(longitude)),
        site_verified = true,
    )
end

"""Return a unit's site: its station's curated coordinates, else, when `shared`, the site
`isp<edition>:station:<station>` that every unit of the station shares."""
function _generator_unit_site(
    edition::Integer,
    station::AbstractString,
    properties;
    shared::Bool = true,
)
    site =
        properties === nothing ? _generator_site_evidence(missing, missing) :
        _generator_site_evidence(properties.latitude, properties.longitude)
    (site.site_verified || !shared) && return site
    return (site_key = "isp$(edition):station:$(station)", site_verified = true)
end

"""Build one member's grouping eligibility detail: its evidence `basis` and unknown parameters."""
_generator_evidence_detail(; basis::Symbol, unknown_parameters = Symbol[]) = (
    basis = basis,
    unknown_parameters = sort!(unique(Symbol.(collect(unknown_parameters)))),
)

"""Push one named Generator row's unit evidence onto `records` and its detail onto `details`.
A missing capacity or unverified site is recorded as unknown."""
function _push_generator_unit_evidence!(
    records,
    details,
    row;
    site,
    investment::Bool,
    partition::Symbol,
    unit_count::Real,
    source_ref::AbstractString,
    unknown_parameters = Symbol[],
)
    key = String(row.asset_key)
    capacity = row.capacity === missing ? NaN : Float64(row.capacity)
    representation, basis = _generator_unit_representation(;
        thermal = _generator_fuel_key(row.fuel) in _GENERATOR_THERMAL_FUELS,
        investment,
        aggregate = false,
        partition,
        unit_count,
        unit_capacity_mw = capacity,
    )
    unknown = collect(Symbol, unknown_parameters)
    row.capacity === missing && push!(unknown, :capacity)
    site.site_verified || append!(unknown, (:latitude, :longitude))
    push!(
        records,
        (
            member_asset_key = key,
            source_asset_key = key,
            site_key = site.site_key,
            site_verified = site.site_verified,
            representation = representation,
            unit_count = Int(unit_count),
            unit_capacity_mw = capacity,
            source_ref = String(source_ref),
        ),
    )
    details[key] = _generator_evidence_detail(; basis, unknown_parameters = unknown)
    return nothing
end

"""Assemble `unit_evidence` from member records, sorted by member key."""
function _generator_unit_evidence_frame(records)::DataFrame
    frame = DataFrame([
        column => type[getproperty(record, column) for record in records] for
        (column, type) in _GENERATOR_UNIT_EVIDENCE_COLUMNS
    ],)
    return sort!(frame, :member_asset_key)
end

"""Record regional and station capacity blocks as ineligible for physical-unit grouping."""
function _generator_aggregate_unit_evidence(rows::DataFrame, source::AbstractString)
    records = [
        (
            member_asset_key = String(row.asset_key),
            source_asset_key = String(row.asset_key),
            site_key = missing,
            site_verified = false,
            representation = :aggregate_block,
            unit_count = Int(row.n),
            unit_capacity_mw = ismissing(row.capacity) ? NaN : Float64(row.capacity),
            source_ref = "$source:$(row.asset_key)",
        ) for row in eachrow(rows)
    ]
    details = Dict(
        String(row.asset_key) => _generator_evidence_detail(
            basis = :aggregate_source,
            unknown_parameters = ismissing(row.capacity) ? (:capacity,) : (),
        ) for row in eachrow(rows)
    )
    return (unit_evidence = _generator_unit_evidence_frame(records), details = details)
end

function _validate_generator_unit_evidence(unit_evidence::DataFrame)
    label = "Generator unit evidence"
    _require_columns(unit_evidence, first.(_GENERATOR_UNIT_EVIDENCE_COLUMNS), label)
    for (column, type) in _GENERATOR_UNIT_EVIDENCE_COLUMNS
        eltype(unit_evidence[!, column]) <: type || throw(
            ArgumentError("$(label) column `$(column)` must have element type $(type)."),
        )
    end
    keys = unit_evidence.member_asset_key
    allunique(keys) || throw(
        ArgumentError(
            "$(label) repeats member keys: " *
            join(sort!(unique(filter(key -> count(==(key), keys) > 1, keys))), ", "),
        ),
    )
    for row in eachrow(unit_evidence)
        context = "$(label) for $(repr(row.member_asset_key))"
        row.representation in _GENERATOR_REPRESENTATIONS || throw(
            ArgumentError(
                "$(context) has unknown representation $(repr(row.representation)).",
            ),
        )
        row.site_verified &&
            row.site_key === missing &&
            throw(ArgumentError("$(context) is site-verified without a site key."))
        if row.representation == :finite_thermal
            row.unit_count > 0 &&
            isfinite(row.unit_capacity_mw) &&
            row.unit_capacity_mw > 0 || throw(
                ArgumentError(
                    "$(context) is finite_thermal without a positive unit count and " *
                    "positive finite per-unit MW.",
                ),
            )
        end
    end
    return nothing
end

const _GENERATOR_RATING_COLUMNS = (:asset_key, :rating_year, :state, :rating_mw)

# Changing this prefix changes every group key, and so every group ID.
const _GENERATOR_GROUPING_POLICY = "identical-finite-thermal-v1"

function _generator_grouping_mode(mode::Symbol)::Symbol
    mode in (:none, :identical) ||
        throw(ArgumentError("generator_grouping must be :none or :identical; got $mode."))
    return mode
end

_generator_canonical_value(value::Bool) = value
_generator_canonical_value(value::AbstractFloat) = iszero(value) ? 0.0 : Float64(value)
_generator_canonical_value(value::Integer) = Int(value)
_generator_canonical_value(value::AbstractString) = String(value)
_generator_canonical_value(value) = value

"""Key each lowercased asset ID's rows by `columns`, excluding event labels and source-row metadata."""
function _generator_capability_keys(table, columns)
    table === missing && return Dict{String,Tuple}()
    return Dict(
        lowercase(String(first(group.asset_key))) => Tuple(
            sort!([
                Tuple(_generator_canonical_value(row[column]) for column in columns) for
                row in eachrow(group)
            ]),
        ) for group in groupby(table, :asset_key)
    )
end

function _generator_group_key(members)
    return "group:$(_GENERATOR_GROUPING_POLICY):" * join(
        (replace(key, "\\" => "\\\\", "|" => "\\|") for key in sort(String.(members))),
        '|',
    )
end

_empty_generator_membership() = DataFrame(
    group_asset_key = String[],
    member_asset_key = String[],
    source_asset_key = String[],
    source_ref = String[],
    n = Int[],
    representative = Bool[],
)

"""Sum member count states at union dates; event-free members hold their static count. The group total never exceeds the members' unit counts."""
function build_grouped_generator_count_events(
    events::DataFrame,
    membership::DataFrame;
    scenarios,
    initial_counts::AbstractDict,
)::DataFrame
    _require_columns(events, (:asset_key, :scenario, :date, :value), "member events")
    _require_columns(membership, (:group_asset_key, :member_asset_key, :n), "membership")
    envelopes =
        Dict(String(row.member_asset_key) => Int(row.n) for row in eachrow(membership))
    for event in eachrow(events)
        haskey(envelopes, event.asset_key) || throw(
            ArgumentError(
                "Generator count event for $(event.asset_key) has no membership.",
            ),
        )
        event.scenario in scenarios ||
            throw(ArgumentError("Unlisted scenario $(event.scenario)."))
        _require_unit_count(event.value, "$(event.asset_key) at $(event.date)")
    end
    for (member, envelope) in envelopes
        haskey(initial_counts, member) ||
            throw(ArgumentError("No initial count for $member."))
        _require_unit_count(initial_counts[member], "initial count of $member")
        _require_unit_count(envelope, "envelope of $member")
    end
    histories = Dict(
        (String(first(group.asset_key)), Int(first(group.scenario))) =>
            _lifecycle_history(
                group,
                String(first(group.asset_key)),
                Int(first(group.scenario)),
            ) for group in groupby(events, [:asset_key, :scenario])
    )
    result = _empty_identity_events()
    for group in
        groupby(sort(membership, [:group_asset_key, :member_asset_key]), :group_asset_key)
        members = String.(group.member_asset_key)
        envelope = sum(group.n)
        for scenario in sort!(unique(Int.(collect(scenarios))))
            states = [get(histories, (member, scenario), nothing) for member in members]
            dates = sort!(
                unique(
                    DateTime[
                        step.date for history in states if history !== nothing for
                        step in history
                    ],
                ),
            )
            previous = nothing
            for date in dates
                total = sum(
                    history === nothing ? initial_counts[member] :
                    Int(step_value_at(history, date, initial_counts[member])) for
                    (member, history) in zip(members, states)
                )
                total <= envelope || throw(
                    ArgumentError(
                        "Count exceeds envelope of $(first(group.group_asset_key)).",
                    ),
                )
                total == previous && continue
                push!(
                    result,
                    _identity_event(
                        nrow(result) + 1,
                        first(group.group_asset_key),
                        scenario,
                        date,
                        total,
                        :group_count,
                    ),
                )
                previous = total
            end
        end
    end
    return result
end

"""Group verified finite thermal units by exact per-unit properties, seasonal rating rows and
capacity histories; same-site members share season dates, so this needs no Timeslice calendar.
Keep singleton rows and member IDs; sum envelopes and count states, not capacity or event increments.
Missing site, material properties or initial counts leave a member ungrouped.
Members group only with members that took the same fields from defaults.
"""
function group_identical_generators(
    rows::DataFrame,
    evidence::DataFrame,
    histories::NamedTuple;
    edition::Integer,
    mode::Symbol = :none,
    details::AbstractDict = Dict(),
    identity_rows = rows,
)
    _generator_grouping_mode(mode)
    edition in (2024, 2026) ||
        throw(ArgumentError("Unsupported grouping edition $edition."))
    _require_columns(rows, _GENERATOR_NORMALIZED_COLUMNS, "Generator grouping rows")
    _validate_generator_unit_evidence(evidence)
    allunique(rows.asset_key) || throw(ArgumentError("Generator rows repeat asset keys."))
    members = Set(String.(rows.asset_key))
    members == Set(evidence.member_asset_key) ||
        throw(ArgumentError("Generator rows and unit evidence name different assets."))
    isempty(setdiff(keys(details), members)) ||
        throw(ArgumentError("Unit details name unknown members."))
    for field in (:n_events, :capacity_events)
        events = get(histories, field, missing)
        events === missing ||
            _require_columns(events, _IDENTITY_EVENT_COLUMNS, string(field))
    end
    ratings = get(histories, :ratings, missing)
    ratings === missing || _require_columns(ratings, _GENERATOR_RATING_COLUMNS, "ratings")
    initial = get(histories, :initial_n, missing)
    initial === missing ||
        initial isa AbstractDict ||
        throw(ArgumentError("initial_n must be a keyed map."))
    rating = _generator_capability_keys(ratings, _GENERATOR_RATING_COLUMNS[2:end])
    capacity = _generator_capability_keys(
        get(histories, :capacity_events, missing),
        (:scenario, :date, :value),
    )
    row_by_key = Dict(String(row.asset_key) => row for row in eachrow(rows))
    partition = Dict{Tuple,Vector{String}}()
    if mode == :identical && initial !== missing
        for member in eachrow(evidence)
            key = member.member_asset_key
            member.representation == :finite_thermal && member.site_verified || continue
            get(initial, key, missing) === missing && continue
            detail = get(details, key, (basis = missing, unknown_parameters = Symbol[]))
            row = row_by_key[key]
            material = Tuple(
                _generator_canonical_value(row[field]) for
                field in _GENERATOR_MATERIAL_PARAMETERS
            )
            any(
                value -> ismissing(value) || (value isa AbstractFloat && !isfinite(value)),
                material,
            ) && continue
            _require_unit_count(row.n, "envelope of $key")
            _require_unit_count(initial[key], "initial count of $key")
            # Verified finite thermal members have no reservoir, inflow or VRE trace coupling.
            group_key = (
                edition,
                detail.basis,
                Tuple(detail.unknown_parameters),
                member.site_key,
                member.unit_capacity_mw,
                material,
                get(rating, lowercase(key), ()),
                get(capacity, lowercase(key), ()),
            )
            push!(get!(partition, group_key, String[]), key)
        end
    end
    groups =
        sort!([sort(group) for group in values(partition) if length(group) > 1]; by = first)
    group_of =
        Dict(member => _generator_group_key(group) for group in groups for member in group)
    representatives = Set(first.(groups))
    membership = _empty_generator_membership()
    for member in eachrow(evidence)
        key = member.member_asset_key
        push!(
            membership,
            (
                get(group_of, key, key),
                key,
                member.source_asset_key,
                member.source_ref,
                Int(member.unit_count),
                !haskey(group_of, key) || key in representatives,
            ),
        )
    end
    sort!(membership, [:group_asset_key, :member_asset_key])
    result_rows =
        isempty(groups) ? rows : rows[[!haskey(group_of, key) for key in rows.asset_key], :]
    initial_counts = initial === missing ? Dict{String,Any}() : Dict{String,Any}(initial)
    for group in groups
        key = group_of[first(group)]
        member_rows = [row_by_key[member] for member in group]
        push!(
            result_rows,
            merge(
                copy(first(member_rows)),
                (
                    output_order = minimum(row.output_order for row in member_rows),
                    asset_key = key,
                    name = join(unique(row.name for row in member_rows), ";"),
                    alias = join((row.alias for row in member_rows), ";"),
                    n = sum(row.n for row in member_rows),
                ),
            );
            promote = false,
        )
        initial_counts[key] = sum(initial[member] for member in group)
        for member in group
            delete!(initial_counts, member)
        end
    end
    isempty(groups) || sort!(result_rows, :output_order)
    events = get(histories, :n_events, missing)
    grouped = membership[membership.group_asset_key .!= membership.member_asset_key, :]
    count_events = if isempty(groups)
        _empty_identity_events()
    elseif events === missing
        missing
    else
        selected = events[[haskey(group_of, key) for key in events.asset_key], :]
        build_grouped_generator_count_events(
            selected,
            grouped;
            scenarios = unique(selected.scenario),
            initial_counts = initial,
        )
    end
    group_keys = Set(values(group_of))
    identity_rows = vcat(
        identity_rows,
        result_rows[in.(result_rows.asset_key, Ref(group_keys)), :];
        cols = :union,
    )
    return (; rows = result_rows, membership, count_events, identity_rows, initial_counts)
end

"""Keep one representative's intrinsic events under its group key; retain singleton events."""
function _generator_group_intrinsic_events(events, membership)
    grouped = membership[membership.group_asset_key .!= membership.member_asset_key, :]
    target = Dict(
        row.member_asset_key => row.group_asset_key for
        row in eachrow(grouped) if row.representative
    )
    dropped = Set(grouped.member_asset_key)
    result =
        events[[!(key in dropped) || haskey(target, key) for key in events.asset_key], :]
    result.asset_key = [get(target, key, key) for key in result.asset_key]
    return result
end

"""Group prepared rows before ID allocation and rewrite their count and pmax histories.
With `mode=:none`, keep the rows and histories, return `result = nothing`, and still add the
group rows to the identity rows, so both modes give each member and group the same ID."""
function _isp_generator_grouping(prepared::NamedTuple, mode::Symbol)
    mode = _generator_grouping_mode(mode)
    generator = prepared.static_tables.generator
    hasproperty(generator, :unit_evidence) ||
        throw(ArgumentError("Generator grouping requires unit evidence."))
    histories = prepared.histories
    family(field) = get(histories, field, missing)
    result = group_identical_generators(
        generator.rows,
        generator.unit_evidence,
        (
            n_events = family(:generator_events),
            ratings = family(:generator_seasonal_ratings),
            capacity_events = family(:generator_capacity_events),
            initial_n = family(:generator_initial_n),
        );
        mode = :identical,
        edition = prepared.context.edition,
        details = get(generator, :unit_evidence_details, Dict()),
        identity_rows = get(generator, :identity_rows, generator.rows),
    )
    if mode == :none
        static_tables = merge(
            prepared.static_tables,
            (generator = merge(generator, (identity_rows = result.identity_rows,)),),
        )
        return (; static_tables, result = nothing)
    end
    grouped = Set(
        result.membership.member_asset_key[result.membership.group_asset_key .!= result.membership.member_asset_key],
    )
    rewritten = Pair{Symbol,Any}[]
    events = family(:generator_events)
    if events !== missing
        kept = events[[!(key in grouped) for key in events.asset_key], :]
        if result.count_events !== missing && !isempty(result.count_events)
            counts = copy(result.count_events)
            counts.output_order .+= maximum(events.output_order; init = 0)
            kept = vcat(kept, select(counts, propertynames(kept)))
        end
        push!(rewritten, :generator_events => kept)
    end
    for field in (:generator_pmax_events, :generator_capacity_events)
        events = family(field)
        events === missing || push!(
            rewritten,
            field => _generator_group_intrinsic_events(events, result.membership),
        )
    end
    family(:generator_initial_n) === missing ||
        push!(rewritten, :generator_initial_n => result.initial_counts)
    grouped_histories = (; rewritten...)
    static_tables = merge(
        prepared.static_tables,
        (
            generator = merge(
                generator,
                (
                    rows = result.rows,
                    identity_rows = result.identity_rows,
                    membership = result.membership,
                ),
            ),
        ),
    )
    return (; static_tables, result = merge(result, (histories = grouped_histories,)))
end

"""Replace a prepared build's Generator histories with its grouped static histories."""
function _isp_apply_generator_grouping(prepared::NamedTuple, static::NamedTuple)
    hasproperty(static, :generator_grouping) || return prepared
    if hasproperty(prepared.edition_inputs, :seasonal)
        seasonal = prepared.edition_inputs.seasonal
        membership = static.generator_grouping.membership
        for (reference_year, inputs) in seasonal
            generator_pmax_events =
                _generator_group_intrinsic_events(inputs.generator_pmax_events, membership)
            seasonal[reference_year] = merge(inputs, (; generator_pmax_events))
        end
    end
    histories = static.generator_grouping.histories
    return merge(prepared, (histories = merge(prepared.histories, histories),))
end
