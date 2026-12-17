"""Validate positive, nonempty `poe`/`reftrace` vectors and return distinct `Int` values in input order."""
function _isp_builder_target_values(
    value::AbstractVector{<:Integer},
    label::AbstractString,
)::Vector{Int}
    targets = unique(Int.(collect(value)))
    isempty(targets) && throw(ArgumentError("$(label) must not be empty."))
    any(target -> target <= 0, targets) &&
        throw(ArgumentError("$(label) must be positive: got $(targets)."))
    return targets
end


# Each edition adds methods to the four functions below for its own facts and checks.
"""Return the `scenario id => label` map of one ISP edition."""
function _isp_scenario_labels end
"""Return the development path that one ISP edition builds."""
function _isp_development_path end
"""Return one ISP edition's scheduled period as `(first instant, end instant exclusive)`."""
function _isp_schedule_bounds end
"""Validate one ISP edition's complete static tables; return `nothing`."""
function _validate_isp_static end

# Each edition adds methods for its edition-only ESS schedules; an edition without such
# schedules adds a method that returns `nothing`.
"""Add ESS lifecycle rows, before the shared trajectory rows, to `tv`; return `nothing`."""
function _populate_isp_ess_lifecycle! end

# Demand component tables an edition publishes only when its methods below keep them.
const _ISP_DEMAND_COMPONENT_TABLES = (
    :dem_load_modelling,
    :dem_icl,
    :evvpp_load,
    :evvpp_energy,
    :evvpp_lmax,
    :data_centre_energy,
    :dem_furnace,
)

"""Return the static fields one ISP edition writes."""
_isp_static_fields(::Val) = (:bus, :dem, :ess, :gen, :line, :der)
"""Return the schedule tables one ISP edition publishes out of `tables` for `poes`."""
_isp_request_tables(::Val, tables, poes) = setdiff(
    tables,
    (
        _ISP_DEMAND_COMPONENT_TABLES...,
        :gas_offtake_limit,
        :electrolyser_lmax,
        :electrolyser_load,
        :electrolyser_energy,
    ),
)
"""Return the schedule tables one ISP edition publishes out of `tables` for one `poe`."""
_isp_poe_tables(::Val, poe, tables) = collect(tables)

const _ISP_BUILDER_ODP_TOKEN = "ODP"

"""Return `ODP/ref<reftrace>/schedule-<tag>`."""
_isp_builder_schedule_dir(
    reftrace::Integer,
    tag::AbstractString,
) = "$(_ISP_BUILDER_ODP_TOKEN)/ref$(reftrace)/schedule-$(tag)"

"""Project complete Generator `field` histories (`:pmax` or `:capacity`) into one window,
starting from that static column."""
function _window_generator_events(
    events::DataFrame,
    generators::DataFrame,
    generator_ids::AbstractDict,
    schedule_start::DateTime,
    schedule_end::DateTime,
    field::Symbol,
)
    static = Dict(Int(row.id_gen) => Float64(row[field]) for row in eachrow(generators))
    initial = Dict(
        String(asset_key) => static[Int(id_gen)] for (asset_key, id_gen) in generator_ids
    )
    return project_event_scope(
        events,
        (dstart = schedule_start, dend = schedule_end),
        initial,
    )
end

function _materialize_isp_static(
    prepared::NamedTuple,
    request::NamedTuple;
    ts::ParseISPtimeStatic = ParseISPtimeStatic(),
)
    registry = prepared.context.static_id_registry
    grouping = _isp_generator_grouping(prepared, get(request, :generator_grouping, :none))
    static_tables = grouping.static_tables
    artifacts = populate_static_outputs!(ts, static_tables; id_registry = registry)
    extra = (;)
    # 2024 manual rows receive IDs after source rows; schedules retain source-only tables.
    if hasproperty(prepared.edition_inputs, :manual_sources) &&
       prepared.edition_inputs.manual_sources !== nothing
        source_ts = ParseISPtimeStatic()
        for field in fieldnames(ParseISPtimeStatic)
            setfield!(
                source_ts,
                field,
                field in (:gen, :ess) ? copy(getfield(ts, field)) : getfield(ts, field),
            )
        end
        history = ParseISPtimeVarying()
        manual = prepared.edition_inputs.manual_sources
        _apply_manual_buildouts!(
            ts,
            history,
            manual;
            id_registry = registry,
            scenarios = manual.scenarios,
            defaults = manual.defaults,
        )
        extra = (
            source_ts = source_ts,
            manual_history = history,
            manual_source = (filepath = manual.filepath, sheets = manual.sheets),
        )
    end
    _validate_isp_static(Val(prepared.context.edition), ts)
    # The REZ-resolution dataset adds each row's REZ after the standard schema check.
    pieces = get(static_tables.generator, :rez_pieces, nothing)
    for (table, id, ids, zones) in (
        (
            ts.gen,
            :id_gen,
            artifacts.generator_ids,
            pieces === nothing ? nothing : zip(pieces.asset_key, pieces.rez),
        ),
        (ts.ess, :id_ess, artifacts.ess_ids, get(static_tables.storage, :rez_ids, nothing)),
    )
        zones === nothing && continue
        rez = Dict(Int(ids[key]) => zone for (key, zone) in zones if zone !== missing)
        table.id_rez = [get(rez, Int(row_id), missing) for row_id in table[!, id]]
    end
    validate_static_id_registry(registry)
    grouped = grouping.result === nothing ? (;) : (generator_grouping = grouping.result,)
    return merge(prepared.supplemental, (; ts, artifacts), extra, grouped)
end

_is_within(path, root) = path == root || startswith(path, joinpath(root, ""))

"""With `request.overwrite`, delete `output_root` so the build starts fresh."""
function _reset_isp_build!(request::NamedTuple)
    request.overwrite || return nothing
    isnothing(request.output_root) && throw(
        ArgumentError("overwrite=true deletes output_root; pass an explicit output_root."),
    )
    output_root, downloadpath = abspath(request.output_root), abspath(request.downloadpath)
    (_is_within(output_root, downloadpath) || _is_within(downloadpath, output_root)) &&
        throw(
            ArgumentError(
                "overwrite=true deletes output_root, so it must be separate from downloadpath.",
            ),
        )
    rm(output_root; force = true, recursive = true)
    return nothing
end

"""Throw when a static CSV or Arrow file already in `output_root` holds other names or IDs than
this build. With `overwrite=false` the build keeps that file, so the schedules it adds would
use IDs the file does not give."""
function _check_isp_static_ids(ts::ParseISPtimeStatic, request::NamedTuple)
    request.write_csv || request.write_arrow || return nothing
    root = something(request.output_root, pwd())
    for field in _isp_static_fields(Val(request.edition)), extension in ("csv", "arrow")
        path = joinpath(root, "$(_output_filename(field, nothing)).$extension")
        isfile(path) || continue
        old = read_table(path)
        id_pairs(table) = Set(zip(String.(table[!, 2]), Int.(table[!, 1])))
        id_pairs(old) == id_pairs(getfield(ts, field)) || throw(
            ArgumentError(
                "$path holds other names or IDs than this build. Rebuild output_root with " *
                "overwrite=true, requesting every reference year, window, and POE it should hold.",
            ),
        )
    end
    return nothing
end

const _ISP_DATASET_RECORD = "Dataset.toml"

# Request options that change what the files in `output_root` hold.
const _ISP_DATASET_OPTIONS = (
    :development_path,
    :scenarios,
    :tstep,
    :timeslice,
    :generator_grouping,
    :spatial_resolution,
    :net_negative_hydro_inflow,
    :cascade_hydro_inflow,
    :reallocate_negative_demand,
    :buildout_filepath,
    :sc_buildouts,
)

# Options naming an input file; the record holds the file's SHA-256, so another spelling of the
# same path matches and an edited file does not.
const _ISP_DATASET_FILES = (:timeslice, :buildout_filepath)

_dataset_value(value::Symbol) = string(value)
_dataset_value(::Nothing) = ""
_dataset_value(value::AbstractVector) = sort(value)
_dataset_value(value::AbstractDict) = Dict(string(key) => val for (key, val) in value)
_dataset_value(value) = value

"""Read `output_root/Dataset.toml` and check it against `request` without writing. Return the
record path, the record's options merged with this build's, and its lists. Throw when the record
sets an option this build also sets to another value, or when the root holds files without a
record, because a resumed build would mix them into one dataset."""
function _read_isp_dataset_record(request::NamedTuple)
    root = something(request.output_root, pwd())
    path = joinpath(root, _ISP_DATASET_RECORD)
    options = Dict{String,Any}("edition" => _dataset_value(request.edition))
    for field in _ISP_DATASET_OPTIONS
        haskey(request, field) || continue
        value = request[field]
        options[string(field)] =
            field in _ISP_DATASET_FILES && !isnothing(value) ?
            "sha256:" * bytes2hex(open(sha256, value)) : _dataset_value(value)
    end
    lists = Dict{String,Any}("reftrace" => Int[], "poe" => Int[], "schedules" => String[])
    if isfile(path)
        record = TOML.parsefile(path)
        for key in keys(lists)
            haskey(record, key) && (lists[key] = record[key])
        end
        recorded = filter(pair -> !haskey(lists, first(pair)), record)
        all(
            key -> !haskey(options, key) || recorded[key] == options[key],
            keys(recorded),
        ) || throw(
            ArgumentError(
                "$path records other build options than this build " *
                "($(recorded) against $(options)). Rebuild output_root with overwrite=true.",
            ),
        )
        options = merge(recorded, options)
    elseif isdir(root) && !isempty(readdir(root))
        throw(
            ArgumentError(
                "$root holds files but no $(_ISP_DATASET_RECORD). " *
                "Rebuild output_root with overwrite=true.",
            ),
        )
    end
    return (; path, options, lists)
end

"""Check `output_root/Dataset.toml` against `request`, then rewrite it with the build options
and the reference years, POEs, and schedule windows in the root; `windows` adds to the lists.
A static-only build sets fewer options, which a later full build into the same root adds."""
function _record_isp_dataset!(request::NamedTuple, windows::AbstractVector)
    (; path, options, lists) = _read_isp_dataset_record(request)
    added = (
        reftrace = isempty(windows) ? Int[] : Int.(request.reftrace),
        poe = isempty(windows) ? Int[] : Int.(request.effective_poes),
        schedules = [string(window.key) for window in windows],
    )
    for (key, value) in pairs(added)
        lists[string(key)] = sort!(unique(vcat(lists[string(key)], value)))
    end
    mkpath(dirname(path))
    open(io -> TOML.print(io, merge(options, lists); sorted = true), path, "w")
    return nothing
end

"""Build the complete static catalogue without weather schedules."""
function build_isp_static_datasets(edition::Val{year}, request::NamedTuple) where {year}
    _reset_isp_build!(request)
    request = merge(request, (edition = year, effective_tables = Symbol[]))
    writing = request.write_csv || request.write_arrow
    # Static tables cover every scenario, so `scenarios` decides nothing in a static-only root
    # unless a 2024 manual buildout reads it; a later full build records its own.
    record =
        get(request, :buildout_filepath, nothing) === nothing ?
        Base.structdiff(request, NamedTuple{(:scenarios,)}) : request
    writing && _read_isp_dataset_record(record)
    prepared = prepare_isp_build(edition, request, NamedTuple[])
    result = _materialize_isp_static(prepared, request)
    _check_isp_static_ids(result.ts, request)
    writing && _record_isp_dataset!(record, NamedTuple[])
    _write_isp_data(result.ts, request)
    return merge(result, (; request))
end

const _ISP_BUILD_ASSETS = (:Bus, :Demand, :ESS, :Generator, :Line, :DER)
_isp_build_assets(::Val) = _ISP_BUILD_ASSETS
const _ISP_BUILD_TABLE_FAMILIES = (
    dem_load = :Demand,
    gen_n = :Generator,
    gen_capacity = :Generator,
    gen_pmax = :Generator,
    gen_inflow = :Generator,
    ess_n = :ESS,
    ess_capacity = :ESS,
    ess_pmax = :ESS,
    ess_lmax = :ESS,
    ess_emax = :ESS,
    ess_inflow = :ESS,
    line_fwcap = :Line,
    line_rvcap = :Line,
    line_n_tl = :Line,
    line_n_cir = :Line,
    der_pred = :DER,
    dem_load_modelling = :Demand,
    dem_icl = :Demand,
    evvpp_load = :Demand,
    evvpp_energy = :Demand,
    evvpp_lmax = :Demand,
    data_centre_energy = :Demand,
    gas_offtake_limit = :Gas,
    dem_furnace = :Demand,
    electrolyser_lmax = :Electrolyser,
    electrolyser_load = :Electrolyser,
    electrolyser_energy = :Electrolyser,
)

function _warn_deprecated_write_traces(write_traces, static_builder::AbstractString)
    write_traces === nothing && return nothing
    @warn "`write_traces` is deprecated and ignored; traces are now always built. Use `$(static_builder)` for static tables only."
    return nothing
end

function _isp_build_request(edition::Integer, options::NamedTuple)
    isempty(options.assets) && throw(ArgumentError("assets must not be empty."))
    unknown = setdiff(options.assets, _isp_build_assets(Val(edition)))
    isempty(unknown) || throw(ArgumentError("Unknown assets $(unknown)."))
    scenarios = unique(Int.(options.scenarios))
    isempty(scenarios) && throw(ArgumentError("scenarios must not be empty."))
    labels = _isp_scenario_labels(Val(edition))
    all(id -> haskey(labels, id), scenarios) ||
        throw(ArgumentError("Unknown scenarios $(scenarios)."))
    expected_path = _isp_development_path(Val(edition))
    options.development_path == expected_path || throw(
        ArgumentError("ISP $(edition) requires development_path $(repr(expected_path))."),
    )
    tstep = _validate_problem_tstep(options.tstep)
    _validate_trace_formats(
        options.remove_trace_formats;
        add_trace_formats = get(options, :add_trace_formats, nothing),
    )
    poes = _isp_builder_target_values(options.poe, "poe")
    refs = _isp_builder_target_values(options.reftrace, "reftrace")
    assets = unique(Symbol.(options.assets))
    tables = _isp_request_tables(Val(edition), resolve_output_selection(assets), poes)
    request = merge(
        options,
        (
            edition = Int(edition),
            scenarios = scenarios,
            tstep = tstep,
            poe = poes,
            reftrace = refs,
            assets = assets,
            effective_poes = any(in(_POE_OUTPUT_FIELDS), tables) ? poes : [first(poes)],
            effective_tables = tables,
        ),
    )
    windows = resolve_isp_windows(;
        years = options.years,
        drange = options.drange,
        scenarios,
        scenario_labels = labels,
        tstep,
        schedule_bounds = _isp_schedule_bounds(Val(edition)),
    )
    return request, windows
end

"""Return whether every selected schedule file exists for one reference year and window."""
function _isp_schedule_written(request::NamedTuple, reference_year, window, tables)
    directory = joinpath(
        something(request.output_root, pwd()),
        _isp_builder_schedule_dir(reference_year, string(window.key)),
    )
    for (enabled, extension) in ((request.write_csv, "csv"), (request.write_arrow, "arrow"))
        enabled || continue
        for field in tables
            poes =
                field in _POE_OUTPUT_FIELDS ?
                filter(
                    poe -> field in _isp_poe_tables(Val(request.edition), poe, (field,)),
                    request.effective_poes,
                ) : [first(request.effective_poes)]
            all(
                poe -> isfile(
                    joinpath(directory, "$(_output_filename(field, poe)).$extension"),
                ),
                poes,
            ) || return false
        end
    end
    return true
end

"""Return whether every selected schedule file of `window` exists."""
_isp_window_written(request::NamedTuple, window) = all(
    ref -> _isp_schedule_written(request, ref, window, request.effective_tables),
    request.reftrace,
)

"""Schedule tables built separately for each reference year."""
const _ISP_REFERENCE_YEAR_TABLES = (
    :gen_pmax,
    :dem_load,
    :dem_load_modelling,
    :dem_icl,
    :evvpp_load,
    :evvpp_lmax,
    :gen_inflow,
    :ess_inflow,
)

_isp_timeslice_tables(::Union{Val{2024},Val{2026}}) =
    (:gen_pmax, :ess_pmax, :line_fwcap, :line_rvcap, :line_n_tl, :line_n_cir)

_isp_demand_directories(::Val, prepared, request) = String[]

function _isp_demand_directories(edition::Union{Val{2024},Val{2026}}, prepared, request)
    any(in((:dem_load, :dem_load_modelling, :gen_pmax)), request.effective_tables) ||
        return String[]
    traces_root =
        edition isa Val{2024} ? prepared.edition_inputs.paths.traces_dir :
        joinpath(prepared.edition_inputs.root, "Traces")
    labels = _isp_scenario_labels(edition)
    suffixes = ["_" * labels[scenario] for scenario in request.scenarios]
    return _demand_trace_directories(traces_root, suffixes)
end

function _isp_read_schedule_files(request, tables, source_reference_year, window)
    directory = joinpath(
        something(request.output_root, pwd()),
        _isp_builder_schedule_dir(source_reference_year, string(window.key)),
    )
    schedules = Dict{Symbol,DataFrame}()
    schema = ParseISPtimeVarying()
    for field in tables
        stem = joinpath(directory, _output_filename(field, first(request.effective_poes)))
        schedules[field] = if request.write_arrow
            read_table(stem * ".arrow")
        else
            types = Dict(
                name => eltype(column) for
                (name, column) in pairs(eachcol(getfield(schema, field)))
            )
            CSV.read(stem * ".csv", DataFrame; types, strict = true)
        end
    end
    return schedules
end

"""Build and write one window at a time through the shared static and weather pipeline; return `nothing`.
Static files use `output_root`; schedules use `ODP/ref<reference_year>/schedule-<tag>` with `Demand_load_poe<poe>_sched` per POE.
With `overwrite=false`, reuse existing files, skipping complete windows and reference years.
With `overwrite=true`, first delete `output_root`.
Common schedules are built once per window. Reference-year tables include Timeslice-dependent power, line limits, and counts.
Missing reference-year-independent files are read from a complete requested reference year instead of rebuilt.
Demand inputs are prepared for the current POE only. With `overwrite=false`, other files, such as other POEs, stay untouched.
"""
function build_isp_datasets(edition::Val, request::NamedTuple, windows::AbstractVector)
    _reset_isp_build!(request)
    writing = request.write_csv || request.write_arrow
    writing && _read_isp_dataset_record(request)
    requested = windows
    if !request.overwrite && writing
        windows = filter(window -> !_isp_window_written(request, window), windows)
    end
    prepared = prepare_isp_build(edition, request, windows)
    manual = get(prepared.edition_inputs, :manual_sources, nothing) !== nothing
    if !isempty(windows) && !manual
        :Generator in request.assets && _validate_named_commissioning(
            prepared.static_tables.generator.rows,
            prepared.histories.generator_events,
            request.scenarios,
            "Generator",
        )
        :ESS in request.assets && _validate_named_commissioning(
            prepared.static_tables.storage.rows,
            prepared.histories.ess_events,
            request.scenarios,
            "ESS",
        )
    end
    static_result = _materialize_isp_static(prepared, request)
    _check_isp_static_ids(static_result.ts, request)
    writing && _record_isp_dataset!(request, NamedTuple[])
    _write_isp_data(static_result.ts, request)
    if isempty(windows)
        writing && _record_isp_dataset!(request, requested)
        return nothing
    end
    prepared = _isp_apply_generator_grouping(prepared, static_result)
    prepared = bind_isp_projection_inputs(
        edition,
        merge(prepared, (static_result = static_result,)),
        static_result.ts,
        static_result.artifacts,
    )
    first_poe = first(request.effective_poes)
    seasonal_tables = intersect(request.effective_tables, _isp_timeslice_tables(edition))
    seasonal_assets =
        unique([getproperty(_ISP_BUILD_TABLE_FAMILIES, field) for field in seasonal_tables])
    reference_tables = union(_ISP_REFERENCE_YEAR_TABLES, seasonal_tables)
    shared_tables = setdiff(request.effective_tables, reference_tables)
    # Reference-year pmax still needs the Generator unit-count and lifecycle state.
    reference_year_request = merge(
        request,
        (
            assets = intersect(request.assets, [:Generator, :Demand, seasonal_assets...]),
            effective_tables = intersect(request.effective_tables, reference_tables),
        ),
    )
    seasonal_request =
        merge(request, (assets = seasonal_assets, effective_tables = seasonal_tables))
    done(ref, window, tables) =
        writing && !request.overwrite && _isp_schedule_written(request, ref, window, tables)
    for window in windows
        pending =
            filter(ref -> !done(ref, window, request.effective_tables), request.reftrace)
        isempty(pending) && continue
        source_index = findfirst(ref -> done(ref, window, shared_tables), request.reftrace)
        window_request = source_index === nothing ? request : reference_year_request
        stored =
            source_index === nothing ? Dict{Symbol,DataFrame}() :
            _isp_read_schedule_files(
                request,
                filter(
                    field -> any(ref -> !done(ref, window, (field,)), pending),
                    shared_tables,
                ),
                request.reftrace[source_index],
                window,
            )
        common = ParseISPtimeVarying()
        populate_isp_common_window!(
            common,
            prepared,
            prepare_isp_window_inputs(
                edition,
                prepared,
                window,
                window_request,
                first(pending),
            ),
            window,
            window_request,
        )
        demand_dirs = _isp_demand_directories(edition, prepared, window_request)
        synthetic_ref =
            isempty(demand_dirs) ? nothing : _isp_reftrace(edition).reference_year
        demand_selected =
            any(in((:dem_load, :dem_load_modelling)), window_request.effective_tables)
        rooftop_selected =
            :Generator in window_request.assets &&
            :gen_pmax in window_request.effective_tables
        demand_pairs =
            isempty(demand_dirs) ? Tuple{Int,Int}[] :
            [
                (Int(ref), Int(poe)) for ref in pending for
                poe in window_request.effective_poes if ref != synthetic_ref &&
                    (demand_selected || (poe == first_poe && rooftop_selected))
            ]
        demand_cache = isempty(demand_pairs) ? nothing : Dict{Tuple{String,Int,Int},Any}()
        if demand_cache !== nothing
            for directory in demand_dirs
                _demand_trace_source_groups_batch!(
                    demand_cache,
                    directory,
                    demand_pairs;
                    target_years = window.calendar_years,
                )
            end
        end
        window_prepared =
            demand_cache === nothing ? prepared :
            merge(prepared, (demand_source_groups = demand_cache,))
        for (index, reference_year) in enumerate(pending),
            poe in window_request.effective_poes

            publish(tv, fields) = _write_isp_data(
                static_result.ts,
                request,
                tv;
                poe,
                varying_path = _isp_builder_schedule_dir(
                    reference_year,
                    string(window.key),
                ),
                write_static = false,
                varying_fields = fields,
            )
            weather = prepare_isp_weather(
                edition,
                window_prepared,
                window_request,
                reference_year,
                window,
                poe,
            )
            if demand_cache !== nothing
                for directory in demand_dirs
                    delete!(demand_cache, (directory, Int(reference_year), Int(poe)))
                end
            end
            poe_tables(tables) = _isp_poe_tables(edition, poe, tables)
            if poe != first_poe
                tv = ParseISPtimeVarying()
                populate_isp_weather_window!(
                    tv,
                    prepared,
                    weather,
                    window,
                    reference_year,
                    poe,
                    window_request,
                )
                publish(
                    tv,
                    poe_tables(
                        intersect(window_request.effective_tables, _POE_OUTPUT_FIELDS),
                    ),
                )
            elseif index == 1
                populate_isp_weather_window!(
                    common,
                    prepared,
                    weather,
                    window,
                    reference_year,
                    poe,
                    window_request,
                )
                for (field, table) in stored
                    setfield!(common, field, table)
                end
                _validate_window_lifecycle(
                    static_result.ts,
                    common,
                    common,
                    request.effective_tables,
                )
                publish(common, poe_tables(request.effective_tables))
            else
                tv = ParseISPtimeVarying()
                if !isempty(seasonal_tables)
                    populate_isp_common_window!(
                        tv,
                        prepared,
                        prepare_isp_window_inputs(
                            edition,
                            prepared,
                            window,
                            seasonal_request,
                            reference_year,
                        ),
                        window,
                        seasonal_request,
                    )
                end
                populate_isp_weather_window!(
                    tv,
                    prepared,
                    weather,
                    window,
                    reference_year,
                    poe,
                    window_request;
                    shared = false,
                )
                _validate_window_lifecycle(
                    static_result.ts,
                    common,
                    tv,
                    request.effective_tables,
                )
                publish(common, shared_tables)
                publish(
                    tv,
                    poe_tables(intersect(request.effective_tables, reference_tables)),
                )
            end
        end
        # Record each finished window, so an aborted build still lists it.
        writing && _record_isp_dataset!(request, [window])
    end
    writing && _record_isp_dataset!(request, requested)
    return nothing
end

"""Populate shared schedules from one edition's window inputs.
ESS `trajectories` supplies power and energy; `capacity_trajectories` supplies intrinsic capacity."""
function populate_isp_common_window!(
    tv::ParseISPtimeVarying,
    prepared::NamedTuple,
    window_inputs::NamedTuple,
    window::NamedTuple,
    request::NamedTuple,
)
    artifacts = prepared.artifacts
    if :gas_offtake_limit in request.effective_tables
        events = project_event_scope(prepared.edition_inputs.gas_limits, window, missing)
        _append_identity_events!(
            tv.gas_offtake_limit,
            events,
            artifacts.gas_offtake_ids,
            :id_goft,
            Float64,
        )
    end
    if :data_centre_energy in request.effective_tables
        budgets = prepared.edition_inputs.data_centre_energy
        for area in sort!(unique(key[2] for key in keys(budgets)))
            _append_financial_year_steps!(
                tv.data_centre_energy,
                window.problem,
                area,
                (scenario, fy) -> budgets[(scenario, area, fy)];
                id_field = :id_area,
            )
        end
    end
    for (field, ids, id_field) in (
        (:electrolyser_lmax, :electrolyser_ids, :id_ely),
        (:electrolyser_load, :electrolyser_ids, :id_ely),
        (:dem_furnace, :demand_ids, :id_dem),
    )
        field in request.effective_tables || continue
        values = getproperty(prepared.edition_inputs, field)
        names = Set(key[2] for key in keys(values))
        for (name, id) in sort!(collect(getproperty(artifacts, ids)); by = last)
            name in names || continue
            _append_financial_year_steps!(
                getfield(tv, field),
                window.problem,
                id,
                (scenario, fy) -> values[(scenario, name, fy)];
                id_field,
            )
        end
    end
    if :electrolyser_energy in request.effective_tables
        _append_identity_events!(
            tv.electrolyser_energy,
            project_event_scope(
                prepared.edition_inputs.electrolyser_energy,
                window,
                missing,
            ),
            artifacts.hydrogen_demand_ids,
            :id_hdem,
            Float64,
        )
    end
    if :Line in request.assets
        append_line_capacity_events!(
            tv.line_fwcap,
            tv.line_rvcap,
            tv.line_n_tl,
            tv.line_n_cir,
            artifacts.line_ids,
            window_inputs.line,
        )
    end
    if :Generator in request.assets
        scenarios = Set(request.scenarios)
        append_generator_n_events!(
            tv.gen_n,
            window_inputs.generator.n_events,
            artifacts.generator_ids,
            scenarios,
        )
        append_generator_pmax_events!(
            tv.gen_pmax,
            window_inputs.generator.pmax_events,
            artifacts.generator_ids,
            scenarios,
        )
        append_generator_pmax_events!(
            tv.gen_capacity,
            window_inputs.generator.capacity_events,
            artifacts.generator_ids,
            scenarios,
        )
        append_generator_hydro_inflow!(tv.gen_inflow, window_inputs.hydro.generator)
    end
    if :ESS in request.assets
        edition = Val(prepared.context.edition)
        append_ess_n_events!(tv.ess_n, window_inputs.storage.n_events, artifacts.ess_ids)
        _populate_isp_ess_lifecycle!(edition, tv, prepared, window_inputs, window)
        populate_ess_trajectory_schedules!(
            tv.ess_pmax,
            tv.ess_lmax,
            tv.ess_emax,
            window_inputs.storage.trajectories,
            artifacts.ess_ids,
        )
        populate_ess_capacity_trajectory_schedules!(
            tv.ess_capacity,
            window_inputs.storage.capacity_trajectories,
            artifacts.ess_ids,
        )
        _append_identity_events!(
            tv.ess_capacity,
            get(window_inputs.storage, :capacity_events, _empty_identity_events(Float64)),
            artifacts.ess_ids,
            :id_ess,
            Float64,
        )
        _replace_ess_seasonal_pmax!(
            tv.ess_pmax,
            get(window_inputs.storage, :pmax_events, _empty_identity_events(Float64)),
            artifacts.ess_ids,
        )
        append_ess_hydro_inflow!(tv.ess_inflow, window_inputs.hydro.storage)
    end
    if :evvpp_energy in request.effective_tables
        edition_inputs = prepared.edition_inputs
        populate_financial_year_schedule!(
            tv.evvpp_energy,
            window.problem,
            edition_inputs.evvpp_ids,
            :id_evvpp,
            edition_inputs.evvpp.energy,
        )
    end
    if :DER in request.assets && window_inputs.dsp !== nothing
        dsp = window_inputs.dsp
        populate_dsp_schedule!(
            tv.der_pred,
            dsp.availability,
            dsp.allocations,
            dsp.der_ids,
            dsp.dates,
        )
        ev = window_inputs.ev
        append_ev_der_schedule!(
            tv.der_pred,
            build_ev_der_schedule(
                window.problem,
                ev.profiles,
                ev.vehicle_numbers,
                ev.charging_shares,
                ev.allocations,
                ev.der_ids;
                tstep = request.tstep,
            ),
        )
    end
    # Weather rows are added after this limit; utility VRE retirements are applied
    # through `vre_retirements` instead.
    _materialize_lifecycle_capabilities!(prepared.edition_inputs.schedule_static, tv)
    return nothing
end

"""Add demand, reference-year availability and any reference-year hydro inflow to `tv`; with
`shared=true`, also add the reference-year-independent capacity and buildout rows."""
function populate_isp_weather_window!(
    tv::ParseISPtimeVarying,
    prepared::NamedTuple,
    weather::NamedTuple,
    window::NamedTuple,
    reference_year::Integer,
    poe::Integer,
    request::NamedTuple;
    shared::Bool = true,
)
    tables = _isp_poe_tables(Val(prepared.context.edition), poe, request.effective_tables)
    edition_inputs = prepared.edition_inputs
    for (field, profile) in
        ((:dem_load, :demand_profile), (:dem_load_modelling, :demand_modelling_profile))
        field in tables && populate_demand_load_schedule!(
            getfield(tv, field),
            window.problem,
            edition_inputs.demand_ids,
            getproperty(weather, profile);
            reference_year,
            poe,
            tstep = request.tstep,
        )
    end
    :dem_icl in tables && populate_demand_load_schedule!(
        tv.dem_icl,
        window.problem,
        edition_inputs.icl_ids,
        weather.icl_profile;
        reference_year,
        poe,
        tstep = request.tstep,
    )
    :evvpp_load in tables && populate_evvpp_load_schedule!(
        tv.evvpp_load,
        window.problem,
        edition_inputs.evvpp_ids,
        weather.evvpp_profile;
        reference_year,
        poe,
        tstep = request.tstep,
    )
    poe == first(request.effective_poes) &&
        :evvpp_lmax in tables &&
        populate_financial_year_schedule!(
            tv.evvpp_lmax,
            window.problem,
            edition_inputs.evvpp_ids,
            :id_evvpp,
            weather.evvpp_lmax,
        )
    if poe == first(request.effective_poes) && :Generator in request.assets
        utility = weather.utility_vre
        populate_rooftop_pv_schedule!(
            tv.gen_pmax,
            window.problem,
            prepared.edition_inputs.rooftop_ids,
            weather.rooftop_profiles;
            reference_year,
            poe,
            tstep = request.tstep,
        )
        populate_utility_vre_pmax_schedule!(
            tv.gen_pmax,
            window.problem,
            utility.aggregate_ids,
            utility.existing_assets,
            utility.subregion_targets,
            utility.rez_targets,
            utility.profiles;
            existing_retirements = prepared.edition_inputs.vre_retirements,
            existing_capacity_by_fy = utility.existing_capacity_by_fy,
            tstep = request.tstep,
            pieces = get(edition_inputs, :vre_pieces, nothing),
        )
        if shared && weather.capacity_enabled
            populate_rooftop_pv_capacity_schedule!(
                tv.gen_capacity,
                window.problem,
                prepared.edition_inputs.rooftop_ids,
                weather.rooftop_capacity,
            )
            populate_utility_vre_capacity_schedule!(
                tv.gen_capacity,
                window.problem,
                utility.aggregate_ids,
                utility.existing_assets,
                utility.subregion_targets;
                existing_retirements = prepared.edition_inputs.vre_retirements,
                (
                    (pieces = get(edition_inputs, :vre_pieces, nothing)) === nothing ? (;) :
                    (;
                        pieces,
                        utility.rez_targets,
                        utility.profiles,
                        utility.existing_capacity_by_fy,
                    )
                )...,
            )
        end
    end
    # An edition whose inflow follows the reference year returns it with the weather inputs.
    hydro = get(weather, :hydro, nothing)
    if hydro !== nothing && poe == first(request.effective_poes)
        hydro.generator === nothing ||
            append_generator_hydro_inflow!(tv.gen_inflow, hydro.generator)
        hydro.storage === nothing || append_ess_hydro_inflow!(tv.ess_inflow, hydro.storage)
    end
    if poe == first(request.effective_poes)
        shared &&
            :Generator in request.assets &&
            _seed_generator_capacity_schedule!(
                tv.gen_capacity,
                prepared.edition_inputs.schedule_static.gen,
                window.problem,
            )
        if hasproperty(prepared.edition_inputs, :manual_history)
            _append_buildout_window!(
                tv,
                prepared.edition_inputs.manual_history,
                prepared.ts,
                request.scenarios,
                window.dstart,
                window.dend;
                fields = shared ? fieldnames(ParseISPtimeVarying) :
                         _isp_timeslice_tables(Val(prepared.context.edition)),
            )
        end
    end
    return nothing
end

"""Return selected schedule fields for `assets`."""
function resolve_output_selection(assets::AbstractVector{Symbol})::Vector{Symbol}
    unknown = setdiff(assets, (_ISP_BUILD_ASSETS..., :Gas, :Electrolyser))
    isempty(unknown) || throw(ArgumentError("Unknown assets $unknown."))
    fields = [
        field for field in fieldnames(ParseISPtimeVarying) if
        getproperty(_ISP_BUILD_TABLE_FAMILIES, field) in assets
    ]
    # Preserve the request's common, weather, demand order without three parallel lists.
    demand = (:dem_load, :dem_load_modelling, :dem_icl, :evvpp_load, :evvpp_lmax)
    return vcat(
        filter(f -> !(f in (:gen_pmax, demand...)), fields),
        filter(==(:gen_pmax), fields),
        filter(in(demand), fields),
    )
end

"""Write selected static or varying tables with the resolved build options. Static tables
cover every scenario; varying tables keep only `request.scenarios`, with `id` renumbered from 1."""
function _write_isp_data(
    ts,
    request,
    tv = ParseISPtimeVarying();
    varying_fields = Symbol[],
    kwargs...,
)
    _validate_finite_schedules(tv, varying_fields)
    request.write_csv || request.write_arrow || return nothing
    for field in varying_fields
        table = getfield(tv, field)
        hasproperty(table, :scenario) || continue
        filter!(:scenario => in(request.scenarios), table)
        table.id = collect(1:nrow(table))
    end
    return write_time_data(
        ts,
        tv;
        varying_path = "",
        varying_fields,
        static_fields = _isp_static_fields(Val(request.edition)),
        output_root = something(request.output_root, pwd()),
        overwrite = request.overwrite,
        write_csv = request.write_csv,
        write_arrow = request.write_arrow,
        kwargs...,
    )
end

function _isp_selected_source_manifest(manifest, request)
    tables = request.effective_tables
    function selected(file)
        path = lowercase(file)
        # Builds read only the Core outlook workbooks; sensitivity workbooks stay with
        # `extract_downloads` and the sensitivity readers.
        startswith(path, "sensitivities/") && return false
        endswith(path, ".csv") || endswith(path, ".parquet") || return true
        occursin("timeslice", path) && return true
        # Regional demand archives: only EVVPP and ICL, which have POE10 and POE50 only.
        occursin(r"^traces/[a-z]+_refyear_\d+_.+_poe(10|50)_(evvpp|icl)\.csv$", path) &&
            return :dem_load in tables
        occursin("hydro", path) && return :gen_inflow in tables || :ess_inflow in tables
        occursin("traces/gas/", path) && return :gas_offtake_limit in tables
        occursin("demand", path) &&
            return any(in(tables), (:dem_load, :dem_load_modelling, :gen_pmax))
        (occursin("solar", path) || occursin("wind", path)) && return :gen_pmax in tables
        occursin("traces", path) && return false
        return true
    end
    entries = ISPSourceManifestEntry[]
    for entry in manifest
        if entry isa ArchiveSourceManifestEntry
            _isp_build_model_archive_included(entry.key) || continue
            files = filter(file -> selected(_manifest_path(entry, file)), entry.files)
            isempty(files) && continue
            push!(
                entries,
                ArchiveSourceManifestEntry(
                    entry.key,
                    entry.url,
                    entry.archive,
                    entry.extract_root,
                    files,
                ),
            )
        else
            push!(entries, entry)
        end
    end
    return entries
end

function _isp_build_model_archive_included(key::AbstractString)
    sym = Symbol(key)
    sym in ISPFileDownloader.ISP24_MODEL_KEYS &&
        return sym in ISPFileDownloader.ISP24_BUILD_MODEL_KEYS
    sym in ISP2026FileDownloader.ISP26_MODEL_KEYS &&
        return sym in ISP2026FileDownloader.ISP26_BUILD_MODEL_KEYS
    return true
end

_isp_download_config(::Val{2024}) = (
    downloader = ISPFileDownloader,
    model_keys = ISPFileDownloader.ISP24_MODEL_KEYS,
    build_model_keys = ISPFileDownloader.ISP24_BUILD_MODEL_KEYS,
    manifest = ISP24_SOURCE_MANIFEST,
    manifest_by_key = ISP24_SOURCE_MANIFEST_BY_KEY,
)

_isp_download_config(::Val{2026}) = (
    downloader = ISP2026FileDownloader,
    model_keys = ISP2026FileDownloader.ISP26_MODEL_KEYS,
    build_model_keys = ISP2026FileDownloader.ISP26_BUILD_MODEL_KEYS,
    manifest = ISP26_SOURCE_MANIFEST,
    manifest_by_key = ISP26_SOURCE_MANIFEST_BY_KEY,
)

_isp_manifest_by_key(base::AbstractDict, selected) =
    merge(base, Dict(entry.key => entry for entry in selected))

_isp_selected_model_keys(keys, selected) =
    Tuple(key for key in keys if any(entry -> entry.key == String(key), selected))

"""Download the non-model assets and the manifest-selected build model archives for one ISP edition."""
function _download_isp_build_sources(
    edition::Val,
    root::AbstractString,
    selected_manifest;
    throttle_seconds::Union{Nothing,Real} = nothing,
    download_function::Function = ParseISPScrapperUtils.download_file,
)
    config = _isp_download_config(edition)
    manifest_by_key = _isp_manifest_by_key(config.manifest_by_key, selected_manifest)
    selected_keys = _isp_selected_model_keys(config.build_model_keys, selected_manifest)
    targets = filter(
        target -> !(target.key in config.model_keys) || (target.key in selected_keys),
        config.downloader.isp_file_targets(),
    )
    return ISPFileDownloader.download_isp_targets(
        targets,
        manifest_by_key;
        outdir = root,
        overwrite = false,
        data_root = root,
        throttle_seconds,
        download_function,
    )
end

"""Download and prepare selected build inputs for one ISP edition."""
function _prepare_isp_build_inputs(
    edition::Val{E},
    root::AbstractString,
    request::NamedTuple,
    years::AbstractVector{<:Integer},
) where {E}
    mkpath(root)
    manifest =
        _isp_selected_source_manifest(_isp_download_config(edition).manifest, request)
    request.download_from_AEMO && _download_isp_build_sources(edition, root, manifest)
    extract_downloads(;
        data_root = root,
        overwrite = false,
        manifest,
        remove_trace_formats = request.remove_trace_formats,
        download_from_AEMO = request.download_from_AEMO,
        reference_years = _isp_reftrace_extraction_years(E, root, years, request),
    )
    return nothing
end
