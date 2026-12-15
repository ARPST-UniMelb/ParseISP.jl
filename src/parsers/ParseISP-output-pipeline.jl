"""Allocate IDs to the keys of `assets.identity_rows` (default: the emitted rows) and return the
emitted rows' IDs. IASR keys take IDs first and derived keys (`_derived_static_key`) after, each
in static sort order, so a new derived key never moves an IASR key's ID. Throw when an emitted
key has no identity row."""
function _persistent_static_ids!(
    id_registry::StaticIDRegistry,
    table::Symbol,
    assets,
    bus_rows,
    bus_ids,
)
    emitted_keys = String.(sort(assets.rows, :output_order).asset_key)
    _validate_static_id_keys(emitted_keys, table)
    sort_rows = table == :generator ? _static_sort_generator_rows : _static_sort_ess_rows
    keys = String.(
        sort_rows(get(assets, :identity_rows, assets.rows), bus_rows, bus_ids).asset_key,
    )
    derived = _derived_static_key.(keys)
    persistent_keys = vcat(keys[.!derived], keys[derived])
    _validate_static_id_keys(persistent_keys, table)
    missing_keys = setdiff(emitted_keys, persistent_keys)
    isempty(missing_keys) || throw(
        ArgumentError(
            "Emitted $(table) keys are absent from the persistent $(table) keys: " *
            "$(join(sort!(missing_keys), ", ")).",
        ),
    )
    persistent_ids = static_ids!(id_registry, table, persistent_keys)
    return Dict(key => persistent_ids[key] for key in emitted_keys)
end

"""Populate shared static outputs from edition-normalized rows."""
function populate_static_outputs!(
    ts,
    static_tables::NamedTuple;
    id_registry::StaticIDRegistry,
)::NamedTuple
    bus_ids = populate_bus_output!(ts.bus, static_tables.bus, id_registry)
    demand_ids = static_ids!(
        id_registry,
        :demand,
        String.(sort(static_tables.demand, :output_order).name),
    )
    populate_demand_output!(ts.dem, static_tables.demand, bus_ids, demand_ids)
    evvpp_rows = get(static_tables, :evvpp, build_evvpp_identity_rows(String[]))
    evvpp_ids =
        static_ids!(id_registry, :evvpp, String.(sort(evvpp_rows, :output_order).name))
    populate_evvpp_output!(ts.evvpp, evvpp_rows, bus_ids, evvpp_ids)
    line_keys = vcat(
        String.(sort(static_tables.network.lines, :output_order).line_key),
        String.(sort(static_tables.network.investments, :output_order).line_key),
    )
    line_ids = static_ids!(id_registry, :line, line_keys)
    populate_line_output!(ts.line, static_tables.network.lines, bus_ids, line_ids)
    append_line_investment_output!(
        ts.line,
        static_tables.network.investments,
        bus_ids,
        line_ids,
    )
    generator_ids = _persistent_static_ids!(
        id_registry,
        :generator,
        static_tables.generator,
        static_tables.bus,
        bus_ids,
    )
    ess_ids = _persistent_static_ids!(
        id_registry,
        :ess,
        static_tables.storage,
        static_tables.bus,
        bus_ids,
    )
    append_generator_output!(ts.gen, static_tables.generator.rows; ids = generator_ids)
    append_ess_output!(ts.ess, static_tables.storage.rows; ids = ess_ids)
    bus_order = Dict(
        String(row.name) => Int(row.output_order) for row in eachrow(static_tables.bus)
    )
    der_entries = NamedTuple[]
    dsp_buses = Set(String.(static_tables.der.dsp_buses))
    dsp_demand = filter(
        row -> Bool(row.controllable) && String(row.bus_name) in dsp_buses,
        sort(static_tables.demand, :output_order),
    )
    for row in eachrow(dsp_demand)
        for band in eachrow(static_tables.der.dsp_rows)
            push!(
                der_entries,
                (
                    bus_order = bus_order[String(row.bus_name)],
                    asset_kind = 1,
                    asset_order = Int(band.output_order),
                    name = "$(row.name)_$(band.band_key)",
                ),
            )
        end
    end
    for row in eachrow(sort(static_tables.der.ev_rows, :output_order))
        subregion = String(row.bus_name)
        haskey(bus_order, subregion) || throw(
            ArgumentError("EV DER $(row.name) references missing Bus `$(subregion)`."),
        )
        push!(
            der_entries,
            (
                bus_order = bus_order[subregion],
                asset_kind = 2,
                asset_order = Int(row.output_order),
                name = String(row.name),
            ),
        )
    end
    der_names = String[
        row.name for row in sort(
            der_entries;
            by = row -> (row.asset_kind, row.bus_order, row.asset_order, row.name),
        )
    ]
    persistent_der_ids = static_ids!(id_registry, :der, der_names)
    dsp_ids = populate_dsp_der_identities!(
        ts.der,
        ts.dem[in.(String.(ts.dem.name), Ref(Set(String.(dsp_demand.name)))), :],
        static_tables.der.dsp_rows,
        persistent_der_ids,
    )
    ev_ids = populate_ev_der_identities!(
        ts.der,
        ts.dem,
        bus_ids,
        static_tables.der.ev_rows,
        persistent_der_ids,
    )
    der_ids = Dict{String,Int}(
        "$(id_dem):$(band_key)" => Int(id_der) for ((id_dem, band_key), id_der) in dsp_ids
    )
    for (bus_name, id_der) in ev_ids
        der_ids[String(bus_name)] = Int(id_der)
    end
    sort!(ts.der, :id_der)
    gas_ids = (;)
    if hasproperty(static_tables, :gas)
        populate_gas_outputs!(ts, static_tables.gas, id_registry)
        gas_ids = (
            gas_offtake_ids = populate_gas_offtake!(
                ts,
                static_tables.gas.offtake_generators,
                generator_ids,
                id_registry,
                get(static_tables.generator, :membership, nothing),
            ),
        )
    end

    electrolyser_ids =
        hasproperty(static_tables, :hydrogen) ?
        populate_hydrogen_output!(ts, static_tables.hydrogen, bus_ids, id_registry) : (;)

    return (
        bus_ids = bus_ids,
        demand_ids = demand_ids,
        line_ids = line_ids,
        generator_ids = generator_ids,
        ess_ids = ess_ids,
        der_ids = der_ids,
        evvpp_ids = evvpp_ids,
        gas_ids...,
        electrolyser_ids...,
    )
end

"""Return the `(asset_key, scenario)` pairs of identity `events` in event-group order."""
function _lifecycle_event_scope(events::DataFrame)::DataFrame
    groups = groupby(events, [:asset_key, :scenario])
    return DataFrame(
        asset_key = String[string(key.asset_key) for key in keys(groups)],
        scenario = Int[Int(key.scenario) for key in keys(groups)],
    )
end

"""
Key one shared value, or one value per `asset_key`, by every `(asset_key, scenario)`
pair in `rows`.
"""
function _lifecycle_keyed_values(rows::DataFrame, value)::Dict{Tuple{String,Int},Any}
    return Dict{Tuple{String,Int},Any}(
        (String(row.asset_key), Int(row.scenario)) =>
            value isa AbstractDict ? value[String(row.asset_key)] : value for
        row in eachrow(rows)
    )
end

"""Return one keyed history as date-ordered steps, rejecting simultaneous conflicts."""
function _lifecycle_history(group, asset_key::AbstractString, scenario::Integer)
    by_date = Dict{DateTime,Any}()
    for row in eachrow(group)
        date = DateTime(row.date)
        if haskey(by_date, date)
            by_date[date] != row.value && throw(
                ArgumentError(
                    "Conflicting lifecycle state for $(asset_key) in scenario " *
                    "$(scenario) at $(date): $(by_date[date]) and $(row.value).",
                ),
            )
        else
            by_date[date] = row.value
        end
    end
    return [(date = date, value = by_date[date]) for date in sort!(collect(keys(by_date)))]
end

"""Project only `(asset_key, scenario)` pairs listed in `rows`, using pair-keyed `initial_values`.
Seed `window.dstart` from the latest event at/before it, otherwise the initial value; retain changes through `window.dend`.
`missing` initial state means no seed before the first event.
Reject conflicting same-date values and coalesce equal ones. Emit event-bearing pairs in event-group order, then event-free pairs in `rows` order."""
function project_lifecycle_events(
    events::DataFrame,
    rows::DataFrame,
    window::NamedTuple;
    initial_values::AbstractDict,
)::DataFrame
    _require_columns(events, _IDENTITY_EVENT_COLUMNS, "lifecycle events")
    _require_columns(rows, (:asset_key, :scenario), "lifecycle event scope")
    schedule_start = DateTime(window.dstart)
    schedule_end = DateTime(window.dend)
    schedule_end < schedule_start &&
        throw(ArgumentError("Lifecycle window end precedes its start."))
    requested = [(String(row.asset_key), Int(row.scenario)) for row in eachrow(rows)]
    scope = Set(requested)
    projected = _empty_identity_events(eltype(events.value))
    emitted = Set{Tuple{String,Int}}()
    output_order = 0
    function project!(key, history)
        push!(emitted, key)
        haskey(initial_values, key) || throw(
            ArgumentError(
                "Lifecycle history for $(key[1]) in scenario $(key[2]) has no " *
                "declared initial value.",
            ),
        )
        initial_value = initial_values[key]
        started = any(step -> step.date <= schedule_start, history)
        entries = if initial_value === missing && !started
            [step for step in history if schedule_start < step.date <= schedule_end]
        else
            start_value = step_value_at(history, schedule_start, initial_value)
            slice_step_changes(history, schedule_start, schedule_end, start_value)
        end
        for entry in entries
            output_order += 1
            push!(
                projected,
                _identity_event(
                    output_order,
                    key[1],
                    key[2],
                    entry.date,
                    entry.value,
                    :schedule_window,
                ),
            )
        end
        return nothing
    end
    for group in groupby(events, [:asset_key, :scenario])
        key = (string(first(group.asset_key)), Int(first(group.scenario)))
        key in scope || continue
        project!(key, _lifecycle_history(group, key...))
    end
    for key in requested
        key in emitted || project!(key, NamedTuple[])
    end
    return projected
end

"""Project every `(asset_key, scenario)` pair `events` names over `window`, seeded from
`initial`: one shared value, or one value per `asset_key`."""
function project_event_scope(events::DataFrame, window, initial)
    rows = _lifecycle_event_scope(events)
    return project_lifecycle_events(
        events,
        rows,
        window;
        initial_values = _lifecycle_keyed_values(rows, initial),
    )
end

_empty_ess_trajectory_rows()::DataFrame = DataFrame(
    output_order = Int[],
    asset_key = String[],
    scenario = Int[],
    date = DateTime[],
    pmax = Union{Missing,Float64}[],
    lmax = Union{Missing,Float64}[],
    emax = Union{Missing,Float64}[],
)

"""Reject an installed count that is not a finite non-negative integer."""
function _require_unit_count(value, context::AbstractString)
    value isa Real && isfinite(value) && isinteger(value) && value >= 0 || throw(
        ArgumentError(
            "Installed count $(value) for $(context) must be a finite " *
            "non-negative integer.",
        ),
    )
    return nothing
end

function _require_unit_counts(events, label::AbstractString)
    for event in eachrow(events)
        _require_unit_count(
            event.value,
            "$(label) $(event.asset_key) in scenario $(event.scenario) at $(event.date)",
        )
    end
    return nothing
end

function _apply_lifecycle_limits!(target, counts, assets, id_field, field)
    isempty(counts) && return nothing
    asset_by_id = Dict(Int(row[id_field]) => row for row in eachrow(assets))
    histories = Dict(
        (Int(first(group[!, id_field])), Int(first(group.scenario))) =>
            sort(group, :date) for group in groupby(target, [id_field, :scenario])
    )
    replacement = empty(target)
    affected = Set{Tuple{Int,Int}}()
    for group in groupby(counts, [id_field, :scenario])
        id = Int(first(group[!, id_field]))
        haskey(asset_by_id, id) ||
            throw(ArgumentError("Lifecycle schedule references unknown $(id_field)=$(id)."))
        asset = asset_by_id[id]
        scenario = Int(first(group.scenario))
        for row in eachrow(group)
            _require_unit_count(row.value, "$(id_field)=$(id) at $(row.date)")
        end
        ordered_counts = sort(group, :date)
        allunique(ordered_counts.date) ||
            throw(ArgumentError("Conflicting lifecycle dates for $(id_field)=$(id)."))
        key = (id, scenario)
        push!(affected, key)
        history = get(histories, key, empty(target))
        allunique(history.date) ||
            throw(ArgumentError("Conflicting $(field) dates for $(id_field)=$(id)."))
        dates = sort!(unique(vcat(DateTime.(ordered_counts.date), DateTime.(history.date))))
        count_index = 1
        limit_index = 1
        installed = asset.n
        limit = Float64(asset[field])
        previous = nothing
        for date in dates
            while count_index <= nrow(ordered_counts) &&
                  ordered_counts.date[count_index] <= date
                installed = ordered_counts.value[count_index]
                count_index += 1
            end
            while limit_index <= nrow(history) && history.date[limit_index] <= date
                limit = Float64(history.value[limit_index])
                limit_index += 1
            end
            value = installed == 0 ? 0.0 : limit
            isfinite(value) && value >= 0 ||
                throw(ArgumentError("Invalid $(field) for $(id_field)=$(id)."))
            value == previous && continue
            push!(replacement, (0, id, scenario, date, value))
            previous = value
        end
    end
    filter!(row -> !((Int(row[id_field]), Int(row.scenario)) in affected), target)
    append!(target, replacement)
    sort!(target, [id_field, :scenario, :date])
    target.id = collect(1:nrow(target))
    return nothing
end

"""Seed each Generator/scenario without `Generator_capacity_sched` at its first problem window: static capacity, or zero for `n=0`.
Run after all other capacity producers to avoid duplicating trajectories."""
function _seed_generator_capacity_schedule!(
    target::DataFrame,
    generators::DataFrame,
    problems::DataFrame,
)::Nothing
    scheduled = Set(zip(Int.(target.id_gen), Int.(target.scenario)))
    starts = combine(groupby(problems, :scenario), :dstart => minimum => :dstart)
    for generator in eachrow(sort(generators, :id_gen)), start in eachrow(starts)
        key = (Int(generator.id_gen), Int(start.scenario))
        key in scheduled && continue
        value = generator.n == 0 ? 0.0 : Float64(generator.capacity)
        push!(
            target,
            (
                id = _next_schedule_id(target),
                id_gen = key[1],
                scenario = key[2],
                date = DateTime(start.dstart),
                value = value,
            ),
        )
    end
    return nothing
end

function _materialize_lifecycle_capabilities!(ts, tv)
    _apply_lifecycle_limits!(tv.gen_capacity, tv.gen_n, ts.gen, :id_gen, :capacity)
    _apply_lifecycle_limits!(tv.gen_pmax, tv.gen_n, ts.gen, :id_gen, :pmax)
    _apply_lifecycle_limits!(tv.ess_capacity, tv.ess_n, ts.ess, :id_ess, :capacity)
    _apply_lifecycle_limits!(tv.ess_pmax, tv.ess_n, ts.ess, :id_ess, :pmax)
    _apply_lifecycle_limits!(tv.ess_lmax, tv.ess_n, ts.ess, :id_ess, :lmax)
    _apply_lifecycle_limits!(tv.ess_emax, tv.ess_n, ts.ess, :id_ess, :emax)
    return nothing
end

"""Project each ESS capability independently, merging by asset/scenario/date; unknown initial fields have no start seed."""
function slice_ess_trajectories(
    trajectories::DataFrame,
    schedule_start::DateTime,
    schedule_end::DateTime,
)::DataFrame
    sliced = _empty_ess_trajectory_rows()
    isempty(trajectories) && return sliced
    rows = _lifecycle_event_scope(trajectories)
    window = (dstart = schedule_start, dend = schedule_end)
    initial = _lifecycle_keyed_values(rows, missing)
    entries = Dict{Tuple{String,Int},Dict{DateTime,Vector{Union{Missing,Float64}}}}()
    for (index, field) in enumerate((:pmax, :lmax, :emax))
        events = _empty_identity_events(Float64)
        for row in eachrow(trajectories)
            ismissing(row[field]) && continue
            push!(
                events,
                _identity_event(
                    nrow(events) + 1,
                    row.asset_key,
                    row.scenario,
                    row.date,
                    Float64(row[field]),
                    field,
                ),
            )
        end
        projected = project_lifecycle_events(events, rows, window; initial_values = initial)
        for row in eachrow(projected)
            dates = get!(
                entries,
                (row.asset_key, row.scenario),
                Dict{DateTime,Vector{Union{Missing,Float64}}}(),
            )
            values =
                get!(dates, row.date, Union{Missing,Float64}[missing, missing, missing])
            values[index] = row.value
        end
    end
    for row in eachrow(rows)
        key = (row.asset_key, row.scenario)
        haskey(entries, key) || continue
        for date in sort!(collect(keys(entries[key])))
            push!(sliced, (nrow(sliced) + 1, key..., date, entries[key][date]...))
        end
    end
    return sliced
end

"""Seed each selected ESS/scenario from full history, using zero before its first state.
Retain other trajectory rows and order all rows by static ESS ID, scenario and date."""
function seed_ess_trajectory_window_starts(
    windowed::DataFrame,
    trajectories::DataFrame,
    static_ess::DataFrame,
    scenarios::AbstractVector{<:Integer},
    schedule_start::DateTime;
    asset_keys::AbstractSet,
)
    candidates = filter(row -> String(row.alias) in asset_keys, static_ess)
    scenario_ids = sort!(unique(Int.(scenarios)))
    filter!(
        row -> !(
            String(row.asset_key) in asset_keys &&
            Int(row.scenario) in scenario_ids &&
            DateTime(row.date) == schedule_start
        ),
        windowed,
    )
    seeds = NamedTuple[]
    # The output ESS table is ordered by `output_order`, so `id_ess` carries it.
    for asset in eachrow(sort(candidates, :id_ess))
        asset_key = String(asset.alias)
        for scenario in scenario_ids
            history = filter(
                row ->
                    String(row.asset_key) == asset_key && Int(row.scenario) == scenario,
                trajectories,
            )
            value_at_start(field) = begin
                events = [
                    (date = DateTime(row.date), value = Float64(row[field])) for
                    row in eachrow(history) if row[field] !== missing
                ]
                sort!(events; by = event -> event.date)
                isempty(events) ? 0.0 : Float64(step_value_at(events, schedule_start, 0.0))
            end
            push!(
                seeds,
                (
                    output_order = Int(asset.id_ess),
                    asset_key,
                    scenario,
                    date = schedule_start,
                    pmax = value_at_start(:pmax),
                    lmax = value_at_start(:lmax),
                    emax = value_at_start(:emax),
                ),
            )
        end
    end
    isempty(seeds) || append!(windowed, DataFrame(seeds); cols = :setequal)
    output_order = Dict(String(row.alias) => Int(row.id_ess) for row in eachrow(static_ess))
    windowed.output_order = [
        get(output_order, String(row.asset_key), Int(row.output_order)) for
        row in eachrow(windowed)
    ]
    sort!(windowed, [:output_order, :scenario, :date])
    return windowed
end

const _COMMISSIONING_EVENTS = (:commission, :commissioning)

"""Check that named rows (`investment === false`) start at zero units exactly when they
commission: a row with static `n` = 0 has a commissioning event in every scenario, and no
commissioning event targets a row with static `n` > 0. Events may name a row by its
`asset_key`, `name`, or `alias`. A unit added to a built station needs its own event tag."""
function _validate_named_commissioning(
    rows::DataFrame,
    events::DataFrame,
    scenarios,
    label::AbstractString,
)
    commissioned = Set{Tuple{String,Int}}()
    for (key, scenario, value, event) in
        zip(events.asset_key, events.scenario, events.value, events.event)
        event in _COMMISSIONING_EVENTS &&
            value > 0 &&
            push!(commissioned, (String(key), Int(scenario)))
    end
    targets = Set(first.(commissioned))
    unscheduled = String[]
    early = String[]
    for row in eachrow(rows)
        row.investment === false || continue
        row_keys = unique(
            String(row[field]) for field in (:asset_key, :name, :alias) if
            hasproperty(row, field) && !ismissing(row[field])
        )
        if Int(row.n) == 0
            all(s -> any(key -> (key, Int(s)) in commissioned, row_keys), scenarios) ||
                push!(unscheduled, first(row_keys))
        elseif any(in(targets), row_keys)
            push!(early, first(row_keys))
        end
    end
    isempty(unscheduled) || throw(
        ArgumentError(
            "$(label) rows with static `n` = 0 have no commissioning event in every " *
            "scenario: $(join(unscheduled, ", ")).",
        ),
    )
    isempty(early) || throw(
        ArgumentError(
            "$(label) rows with a commissioning event have static `n` > 0: " *
            "$(join(early, ", ")).",
        ),
    )
    return nothing
end

"""Reject a window where a row with static `n` = 0 and no unit-count row in a scenario has a
positive capacity, power, or energy row in that scenario: such a row stays unbuilt."""
function _validate_window_lifecycle(
    ts::ParseISPtimeStatic,
    counts::ParseISPtimeVarying,
    values::ParseISPtimeVarying,
    tables,
)
    for (static, id, n_field, fields) in (
        (ts.gen, :id_gen, :gen_n, (:gen_capacity, :gen_pmax)),
        (ts.ess, :id_ess, :ess_n, (:ess_capacity, :ess_pmax, :ess_lmax, :ess_emax)),
    )
        n_table = getfield(counts, n_field)
        n_field in tables && !isempty(n_table) || continue
        unbuilt = Set(Int(i) for (i, n) in zip(static[!, id], static.n) if Int(n) == 0)
        isempty(unbuilt) && continue
        scheduled = Set(zip(Int.(n_table[!, id]), Int.(n_table.scenario)))
        for field in fields
            field in tables || continue
            table = getfield(values, field)
            for (i, scenario, value) in zip(table[!, id], table.scenario, table.value)
                coalesce(value, 0.0) > 0 &&
                    Int(i) in unbuilt &&
                    (Int(i), Int(scenario)) ∉ scheduled &&
                    throw(
                        ArgumentError(
                            "$(alt_names[field]) gives $(id) $(i) a positive value in " *
                            "scenario $(scenario), but it has static `n` = 0 and no " *
                            "$(alt_names[n_field]) row.",
                        ),
                    )
            end
        end
    end
    return nothing
end

"""Reject any `Inf` or `NaN` in the floating-point columns of the given schedule tables."""
function _validate_finite_schedules(tv::ParseISPtimeVarying, fields)
    for field in fields
        table = getfield(tv, field)
        for name in propertynames(table)
            column = table[!, name]
            Base.nonmissingtype(eltype(column)) <: AbstractFloat || continue
            index = findfirst(value -> !ismissing(value) && !isfinite(value), column)
            index === nothing || throw(
                ArgumentError(
                    "$(alt_names[field]) has non-finite $(name) $(column[index]) at row " *
                    "$(index).",
                ),
            )
        end
    end
    return nothing
end
