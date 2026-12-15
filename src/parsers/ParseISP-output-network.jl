"""Shared Line timing readers, outputs and capacity schedules."""

const _REDUCED_NETWORK_LINE_CONVENTION = (
    investment = false,
    active = true,
    r = 0.01,
    x = 0.1,
    voltage_kv = 220.0,
    segments = 1,
    # TODO: Set `n` from `n_tl`, with `fwcap` and `rvcap` per line, once downstream models
    # multiply Line capacity by `n`. Until then `n = 1` keeps the flow-path capacity intact.
    n = 1,
    contingency = false,
)

_line_row_defaults(convention = _REDUCED_NETWORK_LINE_CONVENTION) = merge(
    convention,
    (
        fullout = 0.0,
        mttrfull_hours = 1.0,
        latitude = "",
        longitude = "",
        length = 1.0,
        n_tl = missing,
        n_cir = missing,
        source_row = missing,
    ),
)

const _LINE_OUTPUT_COLUMNS = (
    :output_order,
    :line_key,
    :name,
    :alias,
    :tech,
    :bus_from,
    :bus_to,
    :capacity_mw,
    :investment,
    :active,
    :r,
    :x,
    :rvcap_mw,
    :fwcap_mw,
    :fullout,
    :mttrfull_hours,
    :voltage_kv,
    :segments,
    :latitude,
    :longitude,
    :length,
    :n,
    :contingency,
    :n_tl,
    :n_cir,
)

_empty_line_rows() = DataFrame(
    output_order = Int[],
    line_key = String[],
    name = String[],
    alias = String[],
    tech = String[],
    bus_from = String[],
    bus_to = String[],
    capacity_mw = Float64[],
    investment = Bool[],
    active = Bool[],
    r = Float64[],
    x = Float64[],
    rvcap_mw = Float64[],
    fwcap_mw = Float64[],
    fullout = Float64[],
    mttrfull_hours = Float64[],
    voltage_kv = Float64[],
    segments = Int[],
    latitude = String[],
    longitude = String[],
    length = Float64[],
    n = Int[],
    contingency = Bool[],
    n_tl = Union{Missing,Int}[],
    n_cir = Union{Missing,Int}[],
    source_row = Union{Missing,Int}[],
)

_empty_line_capacity_events()::DataFrame = DataFrame(
    line_key = String[],
    scenario = Int[],
    date = DateTime[],
    fwcap_mw = Float64[],
    rvcap_mw = Float64[],
    n_tl = Union{Missing,Int}[],
    n_cir = Union{Missing,Int}[],
    source_row = Union{Missing,Int}[],
)

function _network_bus_id(bus_ids, bus_name, source_row, endpoint)
    key = string(bus_name)
    haskey(bus_ids, key) || throw(
        ArgumentError(
            "missing $endpoint bus '$key' for normalized line source row $(source_row)",
        ),
    )
    return Int(bus_ids[key])
end

function _network_line_keys(rows::DataFrame, label::AbstractString)
    keys = string.(rows.line_key)
    any(isempty, keys) && throw(ArgumentError("$label contains an empty line_key"))
    allunique(keys) || throw(ArgumentError("$label contains duplicate line_key values"))
    return keys
end

function _ordered_line_rows(rows::DataFrame, label::AbstractString)
    _require_columns(rows, _LINE_OUTPUT_COLUMNS, label)
    ordered = sort(rows, :output_order)
    allunique(ordered.output_order) ||
        throw(ArgumentError("$label contain duplicate output_order values"))
    _network_line_keys(ordered, label)
    aliases = string.(ordered.alias)
    allunique(aliases) || throw(ArgumentError("$label contains duplicate alias values"))
    return ordered
end

function _append_line_output_row!(target, row, bus_ids, id_lin)
    source_row = _row_source(row)
    line_key = string(row.line_key)
    push!(
        target,
        (
            id_lin = Int(id_lin),
            name = string(row.name),
            alias = string(row.alias),
            tech = string(row.tech),
            capacity = Float64(row.capacity_mw),
            id_bus_from = _network_bus_id(bus_ids, row.bus_from, source_row, "from"),
            id_bus_to = _network_bus_id(bus_ids, row.bus_to, source_row, "to"),
            investment = Bool(row.investment),
            active = Bool(row.active),
            r = Float64(row.r),
            x = Float64(row.x),
            rvcap = Float64(row.rvcap_mw),
            fwcap = Float64(row.fwcap_mw),
            fullout = Float64(row.fullout),
            mttrfull = Float64(row.mttrfull_hours),
            voltage = Float64(row.voltage_kv),
            segments = Int(row.segments),
            latitude = string(row.latitude),
            longitude = string(row.longitude),
            length = Float64(row.length),
            n = Int(row.n),
            contingency = Bool(row.contingency),
            n_tl = row.n_tl,
            n_cir = row.n_cir,
        ),
    )
    return line_key
end

function _append_line_output_rows!(target, rows, bus_ids, ids)
    line_ids = OrderedDict{String,Int}()
    for row in eachrow(rows)
        id_lin = Int(ids[string(row.line_key)])
        line_key = _append_line_output_row!(target, row, bus_ids, id_lin)
        line_ids[line_key] = id_lin
    end
    return line_ids
end

"""Write existing Lines in `output_order` to `MOD_LINE`, resolving names with `bus_ids`; return `OrderedDict{String,Int}` identities."""
function populate_line_output!(
    target::DataFrame,
    rows::DataFrame,
    bus_ids::AbstractDict{<:AbstractString,<:Integer},
    ids::AbstractDict,
)
    ordered = _ordered_line_rows(rows, "line rows")

    empty!(target)
    return _append_line_output_rows!(target, ordered, bus_ids, ids)
end

"""Append normalized investment options to an existing line output."""
function append_line_investment_output!(
    target::DataFrame,
    rows::DataFrame,
    bus_ids::AbstractDict{<:AbstractString,<:Integer},
    ids::AbstractDict,
)
    ordered = _ordered_line_rows(rows, "line investment rows")

    existing_aliases = Set(string.(target.alias))
    for row in eachrow(ordered)
        line_key = string(row.line_key)
        line_key in existing_aliases && throw(
            ArgumentError(
                "line investment line_key '$line_key' conflicts with an existing alias",
            ),
        )
    end

    return _append_line_output_rows!(target, ordered, bus_ids, ids)
end

function _network_line_id(line_ids, line_key, source_row)
    key = string(line_key)
    haskey(line_ids, key) || throw(
        ArgumentError(
            "missing line_id for normalized line '$key' from source row $(source_row)",
        ),
    )
    return Int(line_ids[key])
end

"""Append staged forward/reverse capacity events, and the line and circuit counts where they
change. A Line with unknown counts has no count rows."""
function append_line_capacity_events!(
    fw_target::DataFrame,
    rv_target::DataFrame,
    n_tl_target::DataFrame,
    n_cir_target::DataFrame,
    line_ids::AbstractDict,
    events::DataFrame,
)
    _require_columns(
        events,
        (:line_key, :scenario, :date, :fwcap_mw, :rvcap_mw, :n_tl, :n_cir),
        "line capacity events",
    )
    _append_line_count_events!(n_tl_target, line_ids, events, :n_tl)
    _append_line_count_events!(n_cir_target, line_ids, events, :n_cir)
    fw_id = _next_schedule_id(fw_target)
    rv_id = _next_schedule_id(rv_target)
    for event in eachrow(events)
        source_row = _row_source(event)
        id_lin = _network_line_id(line_ids, event.line_key, source_row)
        push!(
            fw_target,
            (
                id = fw_id,
                id_lin = id_lin,
                scenario = Int(event.scenario),
                date = DateTime(event.date),
                value = Float64(event.fwcap_mw),
            ),
        )
        push!(
            rv_target,
            (
                id = rv_id,
                id_lin = id_lin,
                scenario = Int(event.scenario),
                date = DateTime(event.date),
                value = Float64(event.rvcap_mw),
            ),
        )
        fw_id += 1
        rv_id += 1
    end
    return nothing
end

function _append_line_count_events!(target, line_ids, events, field)
    id = _next_schedule_id(target)
    previous = Dict{Tuple{String,Int},Int}()
    for event in eachrow(events)
        value = event[field]
        value === missing && continue
        key = (String(event.line_key), Int(event.scenario))
        get(previous, key, nothing) == value && continue
        previous[key] = value
        push!(
            target,
            (
                id = id,
                id_lin = _network_line_id(line_ids, event.line_key, _row_source(event)),
                scenario = key[2],
                date = DateTime(event.date),
                value = value,
            ),
        )
        id += 1
    end
    return nothing
end

"""Build compressed capacities per `(line_key, scenario)` from `resolver`'s initial `(fwcap, rvcap, n_tl, n_cir)` and full absolute history.
Seed/slice the window, validate finite non-negative capacity, and return the `append_line_capacity_events!` schema.
A change in line or circuit count must come with a change in capacity."""
function build_line_capacity_schedule_events(
    line_keys,
    scenarios,
    schedule_start::DateTime,
    schedule_end::DateTime,
    resolver::Function,
)::DataFrame
    events = _empty_line_capacity_events()
    for line_key in line_keys
        key = String(line_key)
        for scenario in scenarios
            initial, abs_events = resolver(key, Int(scenario))
            start_value = step_value_at(abs_events, schedule_start, initial)
            sliced =
                slice_step_changes(abs_events, schedule_start, schedule_end, start_value)
            for (previous, entry) in zip(sliced, sliced[2:end])
                isequal(
                        (previous.value.n_tl, previous.value.n_cir),
                        (entry.value.n_tl, entry.value.n_cir),
                    ) ||
                    previous.value.fwcap != entry.value.fwcap ||
                    previous.value.rvcap != entry.value.rvcap ||
                    throw(
                        ArgumentError(
                            "Line `$(key)` scenario $(scenario) changes its line or " *
                            "circuit count at $(entry.date) without a capacity change.",
                        ),
                    )
            end
            for entry in sliced
                fwcap = entry.value.fwcap
                rvcap = entry.value.rvcap
                isfinite(fwcap) && fwcap >= 0.0 || throw(
                    ArgumentError(
                        "Effective forward capacity for Line `$(key)` scenario " *
                        "$(scenario) at $(entry.date) is not finite and non-negative: " *
                        "$(fwcap).",
                    ),
                )
                isfinite(rvcap) && rvcap >= 0.0 || throw(
                    ArgumentError(
                        "Effective reverse capacity for Line `$(key)` scenario " *
                        "$(scenario) at $(entry.date) is not finite and non-negative: " *
                        "$(rvcap).",
                    ),
                )
                push!(
                    events,
                    (
                        line_key = key,
                        scenario = Int(scenario),
                        date = entry.date,
                        fwcap_mw = fwcap,
                        rvcap_mw = rvcap,
                        n_tl = entry.value.n_tl,
                        n_cir = entry.value.n_cir,
                        source_row = missing,
                    ),
                )
            end
        end
    end
    return events
end

# Soft hyphens, en dashes, bullets, tabs, and repeated spaces vary between workbook cells.
function _sanitize_line_text(text)
    cleaned =
        replace(string(text), '\u00ad' => "", r"[–—]" => "-", '•' => "\n", '\t' => " ")
    lines = (strip(replace(line, r" {2,}" => " ")) for line in split(cleaned, '\n'))
    return join(Iterators.filter(!isempty, lines), '\n')
end

# 2024 labels space their dashes (`CQ – GG`, `SESA- CSA`); 2026 labels do not (`CQ-GG`).
_flow_path_label_key(label) = replace(_sanitize_line_text(label), r"\s*-\s*" => "-")

"""
Return the line and circuit counts in one cell of AEMO's sub-regional flow-path
representation table, which lists each line as `<route> <kV> (N circuits)`.

`post` maps a project to the lines that the cell marks `-post <project> (<abbreviation>)`;
they are not in the baseline counts. A normally open circuit carries no flow and is not
counted. An HVDC cable counts as one line with one circuit.
"""
function _flow_path_circuit_counts(cell)
    n_tl = 0
    n_cir = 0
    post = Dict{String,NamedTuple{(:n_tl, :n_cir),Tuple{Int,Int}}}()
    for item in split(_sanitize_line_text(cell), '\n')
        circuit = match(
            r"\((\d+ )?circuits?( which is normally open)?\)(?:\s*-\s*post (.+?)(?:\s*\([A-Z]+\))?)?$",
            item,
        )
        if circuit !== nothing
            circuit[2] === nothing || continue
            count = circuit[1] === nothing ? 1 : parse(Int, circuit[1])
            if circuit[3] === nothing
                n_tl += 1
                n_cir += count
            else
                added = get(post, circuit[3], (n_tl = 0, n_cir = 0))
                post[circuit[3]] = (n_tl = added.n_tl + 1, n_cir = added.n_cir + count)
            end
        elseif endswith(item, "HVDC cable")
            n_tl += 1
            n_cir += 1
        else
            throw(ArgumentError("Unrecognised flow-path line `$(item)`."))
        end
    end
    return (; n_tl, n_cir, post)
end

"""
Read `(n_tl, n_cir)` for each Line from AEMO's sub-regional flow-path representation table.

`line_keys` maps each table label, as `_flow_path_label_key` normalises it, to the Line keys
that represent that flow path. Return `counts` by Line key and `post` by
`(line_key, project)` for lines that a committed project adds.
"""
function read_line_circuit_counts(workbook, edition::Integer, line_keys::AbstractDict)
    spec =
        source_spec(:network_representation_sub_regional_flow_path_representation, edition)
    cells = read_xlsx_cells(workbook, spec)[2:end, :]
    labels = _flow_path_label_key.(cells[:, 1])
    unknown = setdiff(labels, keys(line_keys))
    isempty(unknown) ||
        throw(ArgumentError("Unmapped ISP $(edition) flow paths: $(join(unknown, ", "))."))
    absent = setdiff(keys(line_keys), labels)
    isempty(absent) || throw(
        ArgumentError("ISP $(edition) flow paths not in the table: $(join(absent, ", "))."),
    )
    counts = Dict{String,NamedTuple{(:n_tl, :n_cir),Tuple{Int,Int}}}()
    post = Dict{Tuple{String,String},NamedTuple{(:n_tl, :n_cir),Tuple{Int,Int}}}()
    for (label, cell) in zip(labels, cells[:, 2])
        parsed = _flow_path_circuit_counts(cell)
        for key in line_keys[label]
            counts[key] = (n_tl = parsed.n_tl, n_cir = parsed.n_cir)
            for (project, added) in parsed.post
                post[(key, project)] = added
            end
        end
    end
    return (; counts, post)
end

"""Set each Line's `n_tl` and `n_cir` from `counts`; every Line needs a count."""
function assign_line_circuit_counts!(rows::DataFrame, counts::AbstractDict)
    for (index, key) in enumerate(rows.line_key)
        haskey(counts, key) ||
            throw(ArgumentError("No flow-path line count for Line `$(key)`."))
        rows.n_tl[index] = counts[key].n_tl
        rows.n_cir[index] = counts[key].n_cir
    end
    return rows
end

# An option's `n_tl` and `n_cir` are the parallel lines and circuits it adds across the
# flow-path boundary, net of those it removes, so a corridor's counts are its base Line's
# plus those of each option built. The parser reads one work item (bullet) at a time.
const _OPTION_COUNT_AMBIGUOUS =
    r"rebuild|decommission|retire|retain|rearrange|re-?connect|normally|one side|\boption \d+\b(?!:)"i
const _OPTION_LINE_WORD = r"\blines?\b|circuit|\bDCST\b|\bSCST\b"i
const _OPTION_HVDC_LINK = r"(hvdc|bi-?pole|monopole).*\b(link|line|transmission)\b"i
const _OPTION_LINE_EQUIPMENT =
    r"reactor|compensation|\bbays?\b|converter|power flow control"i
# Cutting a line into a substation, re-terminating it, or raising its rating or voltage
# keeps the same lines crossing the boundary.
const _OPTION_NO_COUNT_CHANGE =
    r"\bcut|\btie in\b|connection into|switching (station|substation)|re-?terminat|thermal upgrade|re-?conductor|capacity increase|\brating\b|accommodate|\braise\b|\bupgrade\b|from \d+ ?kv to \d+ ?kv"i
const _OPTION_BUILD = r"\b(new|additional|build|construct|establish|install)\b"i
const _COUNT_WORDS = Dict("two" => 2, "three" => 3, "four" => 4)

# Pre-requisite and note lines describe other works. A line that starts in lower case, with a
# digit, or with a dash continues the item above it.
function _option_work_items(description)
    items = String[]
    for raw in split(string(description), '\n')
        line = strip(raw)
        (isempty(line) || occursin(r"^\W*(pre-?requisite|notes?\s*:)"i, line)) && continue
        if !isempty(items) && occursin(r"^[a-z0-9\-–]", line)
            items[end] *= " " * line
        else
            push!(items, line)
        end
    end
    return [replace(_sanitize_line_text(item), '\n' => " ") for item in items]
end

function _option_route_place(text)
    place = lowercase(
        first(
            split(
                text,
                r"[.,;:()]|\b(in|along|with|including|adjacent|operat\w*|initially)\b"i,
            ),
        ),
    )
    place = replace(
        place,
        r"\b(a|an|the|new|existing|near|locality of|substations?|switching station|terminal station|\d+ ?kv)\b" => " ",
    )
    return strip(replace(place, r"\s+" => " "))
end

# The lines a new-line item builds, with the route's first and last place when it names them.
function _option_route(item)
    number = match(r"\b(two|three|four|\d+) new\b"i, item)
    n_tl =
        number === nothing ? 1 :
        get(() -> parse(Int, number[1]), _COUNT_WORDS, lowercase(number[1]))
    circuits =
        occursin(r"double[- ]circuit|\bDCST\b"i, item) ? 2 :
        occursin(r"single[- ]circuit|\bSCST\b"i, item) ? 1 : missing
    route = match(r"\b(?:between|from)\s+(.+)"i, item)
    places =
        route === nothing ? String[] :
        _option_route_place.(split(route[1], r"\s+(?:and|to|via)\s+"i))
    ends = length(places) >= 2 ? (first(places), last(places)) : nothing
    return (
        n_tl = n_tl,
        n_cir = circuits === missing ? missing : n_tl * circuits,
        ends = ends,
    )
end

"""
Return the `(n_tl, n_cir)` that an augmentation option adds across its flow path, read from
its description, or `missing` where the text does not settle it.

Items without a line, such as transformers, reactive plant, switching stations, or a virtual
transmission line (storage), add none; so do cut-ins and rating or voltage upgrades. A new
line gives `(1, 2)` for a double circuit (or DCST), `(1, 1)` for a single circuit (or SCST),
and `(N, ?)` for "N new lines"; stringing a circuit on existing towers gives `(0, 1)`, and an
HVDC link `(1, 1)`. A route built in sections, each starting where the one before ends,
counts once. Rebuilds, decommissioning, rearrangements, and several separate routes stay
`missing`, because the count then depends on which lines cross the boundary.
"""
function _option_circuit_counts(description)
    unknown = (n_tl = missing, n_cir = missing)
    description === missing && return unknown
    items = _option_work_items(
        replace(string(description), r"virtual transmission line"i => ""),
    )
    any(item -> occursin(_OPTION_COUNT_AMBIGUOUS, item), items) && return unknown
    strung = 0
    routes = []
    for item in items
        occursin(_OPTION_LINE_EQUIPMENT, item) && continue
        if occursin(_OPTION_HVDC_LINK, item)
            push!(routes, (n_tl = 1, n_cir = 1, ends = nothing))
        elseif !occursin(_OPTION_LINE_WORD, item) || occursin(_OPTION_NO_COUNT_CHANGE, item)
            continue
        elseif occursin(r"\bstring\b"i, item)
            strung += 1
        elseif occursin(_OPTION_BUILD, item)
            push!(routes, _option_route(item))
        else
            return unknown
        end
    end
    isempty(routes) && return (n_tl = 0, n_cir = strung)
    strung == 0 || return unknown
    length(routes) == 1 && return (n_tl = only(routes).n_tl, n_cir = only(routes).n_cir)
    sections = all(routes) do route
        route.ends !== nothing && route.n_tl == 1 && route.n_cir !== missing
    end
    sections || return unknown
    joined = all(zip(routes, routes[2:end])) do (before, after)
        before.ends[2] == after.ends[1] && before.n_cir == after.n_cir
    end
    places = [first(routes).ends[1]; [route.ends[2] for route in routes]]
    return joined && allunique(places) ? (n_tl = 1, n_cir = first(routes).n_cir) : unknown
end

function _line_augmentation_sanitized_key(value::AbstractString)
    cleaned = replace(uppercase(strip(value)), r"[^A-Z0-9]+" => "_")
    return strip(cleaned, '_')
end

"""Read Core `Timings`, retaining every CDP and worksheet row; require string labels and integer `StartFYE`.
`require_line_name=false` preserves missing `LineName` values in the 2024 counterfactual rows."""
function _read_core_timings_table(
    workbook,
    spec::XlsxSourceSpec;
    require_line_name::Bool = true,
)
    cells = read_xlsx_cells(workbook, spec)
    names_, start_row = _isp_exact_header(cells, spec)
    kept_rows = [row for row = 2:size(cells, 1) if any(_isp_present, cells[row, :])]
    table = DataFrame(cells[kept_rows, :], Symbol.(names_); makeunique = false)
    insertcols!(table, 1, :source_row => start_row .+ kept_rows .- 1)
    for name in names_
        values = table[!, name]
        for (row, value) in enumerate(values)
            name == "LineName" && !require_line_name && ismissing(value) && continue
            valid =
                name == "StartFYE" ? value isa Integer :
                value isa AbstractString && _isp_present(value)
            valid || throw(
                ArgumentError(
                    "Source $(spec.id) has an invalid `$(name)` at workbook row " *
                    "$(table.source_row[row]): $(repr(value)).",
                ),
            )
        end
        table[!, name] =
            name == "StartFYE" ? Int.(values) :
            [ismissing(value) ? missing : String(strip(value)) for value in values]
    end
    return table
end

"""Build scenario-specific Line commissioning events from Core `Timings` and `(timing_name => line_key)` options."""
function build_line_buildout_events(
    timings_by_scenario,
    options,
    modelled_line_keys;
    cdp::AbstractString,
)::DataFrame
    canonical_options = Dict{String,String}()
    for (name, line_key) in options
        key = _line_augmentation_sanitized_key(String(name))
        haskey(canonical_options, key) && throw(
            ArgumentError(
                "ISP augmentation options have an ambiguous commissioning identity `$(key)`.",
            ),
        )
        canonical_options[key] = String(line_key)
    end
    modelled = Set(String(key) for key in modelled_line_keys)
    events = DataFrame(
        line_key = String[],
        scenario = Int[],
        cdp = String[],
        date = DateTime[],
        built = Bool[],
        source_row = Union{Missing,Int}[],
    )
    seen = Dict{Tuple{Int,String},Int}()

    for (scenario_id, timings) in timings_by_scenario
        _require_columns(timings, (:source_row, :CDP, :Line, :StartFYE), "ISP Core Timings")
        for row in eachrow(timings)
            String(row.CDP) == cdp || continue

            key = _line_augmentation_sanitized_key(String(row.Line))
            haskey(canonical_options, key) || continue
            resolved_line_key = canonical_options[key]
            resolved_line_key in modelled || continue

            join_key = (Int(scenario_id), resolved_line_key)
            haskey(seen, join_key) && throw(
                ArgumentError(
                    "ISP ODP buildout has an ambiguous duplicate commissioning event " *
                    "for Line `$(resolved_line_key)` in scenario $(scenario_id) at source " *
                    "rows $(seen[join_key]) and $(row.source_row).",
                ),
            )
            seen[join_key] = Int(row.source_row)

            # AEMO's `StartFYE` is financial-year granular (the FY ending in the given
            # calendar year); `1 July` of the preceding calendar year is ParseISP's own
            # step anchor for that financial year's start
            # (`financial_year_bounds(...).start`). `resolve_model_line_dates` moves
            # it to the as-modelled date.
            push!(
                events,
                (
                    line_key = resolved_line_key,
                    scenario = Int(scenario_id),
                    cdp = String(cdp),
                    date = DateTime(row.StartFYE - 1, 7, 1),
                    built = true,
                    source_row = Int(row.source_row),
                ),
            )
        end
    end

    return sort!(events, [:scenario, :line_key])
end

"""
Build Line commissioning events for committed and anticipated projects from an edition's
project-timing table.

Each timing-table project must be modelled one way: as a dated revision of an existing Line
(`revised_projects`), as an augmentation option built on its service date in every scenario
(`builds`, `project => option name`, matched to `options` like `build_line_buildout_events`),
or as a project with no Line effect (`no_line_effect`). Any other project fails. Events use
the `build_line_buildout_events` schema with `cdp = "committed"`.
"""
function build_committed_line_buildout_events(
    committed_projects::DataFrame,
    options,
    scenarios;
    builds,
    revised_projects,
    no_line_effect,
)::DataFrame
    _require_columns(
        committed_projects,
        (:source_row, Symbol("Project"), Symbol("Service date")),
        "committed/anticipated project timing",
    )
    line_keys = Dict(
        _line_augmentation_sanitized_key(String(name)) => String(line_key) for
        (name, line_key) in options
    )
    events = DataFrame(
        line_key = String[],
        scenario = Int[],
        cdp = String[],
        date = DateTime[],
        built = Bool[],
        source_row = Union{Missing,Int}[],
    )
    built_projects = Set{String}()

    for row in eachrow(committed_projects)
        project = _isp_cell_text(row[Symbol("Project")])
        isempty(project) && continue
        (project in revised_projects || project in no_line_effect) && continue
        option = get(builds, project, nothing)
        option === nothing && throw(
            ArgumentError(
                "Committed/anticipated project `$(project)` at source row " *
                "$(row.source_row) is neither a Line revision, an augmentation option, " *
                "nor listed as having no Line effect.",
            ),
        )
        line_key = get(line_keys, _line_augmentation_sanitized_key(option), nothing)
        line_key === nothing && throw(
            ArgumentError(
                "Committed/anticipated project `$(project)` maps to unknown augmentation " *
                "option `$(option)`.",
            ),
        )
        date = row[Symbol("Service date")]
        date isa Union{Date,DateTime} || throw(
            ArgumentError(
                "Committed/anticipated project `$(project)` at source row " *
                "$(row.source_row) has no service date: $(repr(date)).",
            ),
        )
        push!(built_projects, project)
        for scenario in scenarios
            push!(
                events,
                (
                    line_key = line_key,
                    scenario = Int(scenario),
                    cdp = "committed",
                    date = DateTime(date),
                    built = true,
                    source_row = Int(row.source_row),
                ),
            )
        end
    end
    unmatched = setdiff(Set(String.(keys(builds))), built_projects)
    isempty(unmatched) || throw(
        ArgumentError(
            "Committed/anticipated Line builds are missing from the project timing " *
            "table: $(join(sort!(collect(unmatched)), ", ")).",
        ),
    )

    return sort!(events, [:scenario, :line_key])
end

"""
Combine committed and ODP Line commissioning events. A committed event replaces the ODP
event for the same Line and scenario, so each Line is built once.
"""
function merge_line_buildout_events(committed::DataFrame, odp::DataFrame)::DataFrame
    committed_keys = Set(zip(committed.scenario, committed.line_key))
    events = vcat(
        committed,
        odp[[!((row.scenario, row.line_key) in committed_keys) for row in eachrow(odp)], :],
    )
    nrow(unique(events, [:scenario, :line_key])) == nrow(events) || throw(
        ArgumentError(
            "Line buildout events have more than one event for a Line and scenario.",
        ),
    )
    return sort!(events, [:scenario, :line_key])
end

# NOTE: Core `Timings` gives each ODP build a financial year only. The PLEXOS models build
# options on month-level dates, which the published ISP Table 1 mostly repeats; where
# Table 1 was later updated (2026 ISP footnote C: CQ-NQ Option 3 and SNSW-CNSW Option 5),
# ParseISP follows the modelled PLEXOS date. Core still selects the option and its year.
"""
Date ODP Line builds and model-linked baseline revisions from the edition's PLEXOS Line steps.

`model_lines` maps each option key to its PLEXOS corridor Line. An ODP event moves from the
1 July financial-year anchor to the single in-year flow step of its corridor, keeps 1 July
when there is none, and fails when there are several. A uniform step must match the option's
capacity change, allowing for other builds and revisions on the same date. Committed events
keep their service date.

A revision that names a corridor Line (`model_line`) takes the date of the one step its
forward and reverse deltas match, alone or with other revisions and option builds dated on
that step on the same Line (at most one per ParseISP Line), and must match the same date in
every scenario. Return the dated builds and revisions.
"""
function resolve_model_line_dates(
    events::DataFrame,
    revisions::DataFrame,
    investments::DataFrame,
    model_lines::AbstractDict;
    root::AbstractString,
    edition::Integer,
    scenarios,
)
    odp = events.cdp .!= "committed"
    pending = findall(!ismissing, revisions.model_line)
    line_names = union(
        Set(String(model_lines[key]) for key in events.line_key[odp]),
        Set(String.(revisions.model_line[pending])),
    )
    steps = Dict(
        scenario => _isp_read_model_line_steps(root, edition, scenario, line_names) for
        scenario in union(events.scenario[odp], scenarios)
    )
    capacity = Dict(
        String(row.line_key) => (
            fwcap_delta_mw = Float64(row.fwcap_mw),
            rvcap_delta_mw = Float64(row.rvcap_mw),
        ) for row in eachrow(investments)
    )
    result = copy(events)
    # Builds and model-linked revisions on `corridor` that may share a step.
    corridor_peers(scenario, corridor, revision_date; skip_build = "", skip_revision = "") =
        vcat(
            [
                (; build.line_key, date = Date(build.date), capacity[build.line_key]...) for
                build in eachrow(result) if build.scenario == scenario &&
                    build.line_key != skip_build &&
                    model_lines[build.line_key] == corridor
            ],
            [
                (
                    line_key = revisions.line_key[index],
                    date = revision_date(index),
                    fwcap_delta_mw = revisions.fwcap_delta_mw[index],
                    rvcap_delta_mw = revisions.rvcap_delta_mw[index],
                ) for index in pending if revisions.model_line[index] == corridor &&
                    revisions.line_key[index] != skip_revision
            ],
        )

    selected = Dict{Tuple{Int,String},NamedTuple}()
    for row in eachrow(result)
        row.cdp == "committed" && continue
        model_line = model_lines[row.line_key]
        start = Date(row.date)
        candidates = [
            step for step in steps[row.scenario][model_line] if
            start < step.date < start + Year(1)
        ]
        length(candidates) > 1 && throw(
            ArgumentError(
                "ISP $(edition) PLEXOS Line `$(model_line)` has several steps in the " *
                "financial year of Line `$(row.line_key)` in scenario $(row.scenario): " *
                "$(join(getproperty.(candidates, :date), ", ")).",
            ),
        )
        isempty(candidates) && continue
        step = only(candidates)
        row.date = DateTime(step.date)
        if step.fwcap_delta !== nothing && step.rvcap_delta !== nothing
            selected[(row.scenario, row.line_key)] = step
        end
    end

    dates = Dict{Int,Date}()
    for scenario in scenarios, index in pending
        row = revisions[index, :]
        peers = corridor_peers(
            scenario,
            row.model_line,
            _ -> nothing;
            skip_revision = row.line_key,
        )
        matches = [
            step.date for step in steps[scenario][row.model_line] if
            _revision_step_matches(row, peers, step)
        ]
        length(matches) == 1 || throw(
            ArgumentError(
                "ISP $(edition) Line `$(row.line_key)` revision " *
                "($(row.fwcap_delta_mw)/$(row.rvcap_delta_mw) MW) matches " *
                "$(length(matches)) steps of PLEXOS Line `$(row.model_line)` in " *
                "scenario $(scenario): $(join(matches, ", ")).",
            ),
        )
        date = get!(dates, index, only(matches))
        date == only(matches) || throw(
            ArgumentError(
                "ISP $(edition) Line `$(row.line_key)` revision is dated $(date) and " *
                "$(only(matches)) in different scenarios.",
            ),
        )
    end
    dated_revisions = copy(revisions)
    dated_revisions.date = DateTime[
        ismissing(row.date) ? DateTime(dates[index]) : row.date for
        (index, row) in enumerate(eachrow(revisions))
    ]

    for row in eachrow(result)
        step = get(selected, (row.scenario, row.line_key), nothing)
        step === nothing && continue
        corridor = model_lines[row.line_key]
        peers = corridor_peers(
            row.scenario,
            corridor,
            index -> Date(dated_revisions.date[index]);
            skip_build = row.line_key,
        )
        _revision_step_matches(capacity[row.line_key], peers, step) || throw(
            ArgumentError(
                "ISP $edition ODP Line `$(row.line_key)` capacity does not match " *
                "the PLEXOS Line `$corridor` step on $(step.date) in scenario $(row.scenario).",
            ),
        )
    end
    return (
        buildout_events = sort!(result, [:scenario, :line_key]),
        revisions = dated_revisions,
    )
end

# NOTE: Revision MW values come from each edition's workbook uplift table. A revision whose
# date the workbook lacks or contradicts names its PLEXOS corridor Line (`model_line`), and
# `resolve_model_line_dates` dates it from that Line's steps.
"""
Normalise signed-MW Line capacity revisions from an edition's uplift and project-timing
tables.

Each entry in `revisions` names the uplift row (`flow_path_label`), the output `line_key`,
the forward and reverse delta columns and the timing-table `project_label`. Optional
fields: `model_line` names the PLEXOS corridor Line that dates the revision instead of the
timing table (the `date` stays `missing` until `resolve_model_line_dates`), `model_ends`
adds the opposite delta on a later PLEXOS step, `forward_minus_column` subtracts another
column from the forward delta, `reverse_blank_is_zero` reads a blank reverse cell as zero,
and `reverse_note_is_zero` reads a reverse cell holding only a note reference as zero.
`count_deltas` maps `(line_key, project_label)` to the `(n_tl, n_cir)` that the project adds;
every entry must match a revision.
"""
function normalize_line_capacity_revisions(
    uplift::DataFrame,
    committed_projects::DataFrame;
    revisions,
    count_deltas::AbstractDict = Dict{Tuple{String,String},NamedTuple}(),
)::DataFrame
    _require_columns(
        uplift,
        (:source_row, Symbol("Flow path")),
        "network capability uplift",
    )
    _require_columns(
        committed_projects,
        (:source_row, Symbol("Project"), Symbol("Service date")),
        "committed/anticipated project timing",
    )

    committed_dates = Dict{String,DateTime}()
    for row in eachrow(committed_projects)
        project = _isp_cell_text(row[Symbol("Project")])
        value = row[Symbol("Service date")]
        value isa Union{Date,DateTime} || continue
        haskey(committed_dates, project) && throw(
            ArgumentError(
                "Committed/anticipated project timing has duplicate project `$(project)`.",
            ),
        )
        committed_dates[project] = DateTime(value)
    end

    line_key = String[]
    date = Union{Missing,DateTime}[]
    model_line = Union{Missing,String}[]
    state = Union{Missing,Symbol}[]
    fwcap_delta_mw = Float64[]
    rvcap_delta_mw = Float64[]
    n_tl_delta = Int[]
    n_cir_delta = Int[]
    source_row = Union{Missing,Int}[]
    unused_count_deltas = Set(keys(count_deltas))

    for revision in revisions
        row_index = findfirst(
            row -> _isp_cell_text(row[Symbol("Flow path")]) == revision.flow_path_label,
            eachrow(uplift),
        )
        row_index === nothing && throw(
            ArgumentError(
                "Network capability uplift is missing the expected flow path " *
                "`$(revision.flow_path_label)` for `$(revision.project_label)`.",
            ),
        )
        uplift_row = uplift[row_index, :]
        uplift_source_row = _isp_optional_source_row(uplift_row.source_row, "Line revision")
        capacity(column, direction) = _isp_capacity_value(
            uplift_row[column],
            "$(revision.project_label) $(direction) capacity delta",
            uplift_source_row,
        )

        fwcap = capacity(revision.forward_column, "forward")
        hasproperty(revision, :forward_minus_column) &&
            fwcap !== missing &&
            (fwcap -= capacity(revision.forward_minus_column, "forward"))
        reverse_cell = uplift_row[revision.reverse_column]
        rvcap =
            get(revision, :reverse_note_is_zero, false) &&
            occursin(r"^(?:-\s*)?\(Note \d+\)$", _isp_cell_text(reverse_cell)) ? 0.0 :
            capacity(revision.reverse_column, "reverse")
        get(revision, :reverse_blank_is_zero, false) && (rvcap = coalesce(rvcap, 0.0))
        fwcap === missing && throw(
            ArgumentError(
                "Network capability uplift has no forward capacity delta for " *
                "`$(revision.project_label)` at source row $(uplift_source_row).",
            ),
        )
        rvcap === missing && throw(
            ArgumentError(
                "Network capability uplift has no reverse capacity delta for " *
                "`$(revision.project_label)` at source row $(uplift_source_row).",
            ),
        )

        revision_model_line = get(revision, :model_line, missing)
        activation_date = if revision_model_line === missing
            get(committed_dates, revision.project_label, nothing)
        else
            missing
        end
        activation_date === nothing && throw(
            ArgumentError(
                "Committed/anticipated project timing is missing " *
                "`$(revision.project_label)`.",
            ),
        )

        count_key = (revision.line_key, revision.project_label)
        counts = get(count_deltas, count_key, (n_tl = 0, n_cir = 0))
        delete!(unused_count_deltas, count_key)
        push!(line_key, revision.line_key)
        push!(date, activation_date)
        push!(model_line, revision_model_line)
        push!(state, missing)
        push!(fwcap_delta_mw, fwcap)
        push!(rvcap_delta_mw, rvcap)
        push!(n_tl_delta, counts.n_tl)
        push!(n_cir_delta, counts.n_cir)
        push!(source_row, uplift_source_row)
        if get(revision, :model_ends, false)
            push!(line_key, revision.line_key)
            push!(date, missing)
            push!(model_line, revision_model_line)
            push!(state, missing)
            # `0.0 - x` keeps a zero delta at +0.0 rather than -0.0.
            push!(fwcap_delta_mw, 0.0 - fwcap)
            push!(rvcap_delta_mw, 0.0 - rvcap)
            push!(n_tl_delta, -counts.n_tl)
            push!(n_cir_delta, -counts.n_cir)
            push!(source_row, uplift_source_row)
        end
    end
    isempty(unused_count_deltas) || throw(
        ArgumentError(
            "Line count changes match no capacity revision: " *
            "$(join(sort!(collect(unused_count_deltas)), ", ")).",
        ),
    )

    return DataFrame(
        line_key = line_key,
        date = date,
        model_line = model_line,
        state = state,
        fwcap_delta_mw = fwcap_delta_mw,
        rvcap_delta_mw = rvcap_delta_mw,
        n_tl_delta = n_tl_delta,
        n_cir_delta = n_cir_delta,
        source_row = source_row,
    )
end

function _revision_step_matches(row, peers, step)
    (step.fwcap_delta === nothing || step.rvcap_delta === nothing) && return false
    peers = [peer for peer in peers if peer.date === nothing || peer.date == step.date]
    for mask = 0:(2^length(peers)-1)
        chosen = [peers[bit] for bit in eachindex(peers) if isodd(mask >> (bit - 1))]
        allunique(peer.line_key for peer in chosen) || continue
        fwcap =
            row.fwcap_delta_mw + sum((peer.fwcap_delta_mw for peer in chosen); init = 0.0)
        rvcap =
            row.rvcap_delta_mw + sum((peer.rvcap_delta_mw for peer in chosen); init = 0.0)
        isapprox(fwcap, step.fwcap_delta; atol = _MW_MWH_TOLERANCE) &&
            isapprox(rvcap, step.rvcap_delta; atol = _MW_MWH_TOLERANCE) &&
            return true
    end
    return false
end

"""
Return Timeslice capacity states for options whose increase differs by season.
`seasonal_increases` maps a Line key to `state => (fwcap_mw, rvcap_mw)` overrides; other
states keep the option's capacity in `investments`.
"""
function build_option_capacity_states(
    investments::DataFrame,
    seasonal_increases::AbstractDict,
)::DataFrame
    states = DataFrame(
        line_key = String[],
        state = Symbol[],
        fwcap_mw = Float64[],
        rvcap_mw = Float64[],
    )
    for (line_key, overrides) in seasonal_increases
        option = only(eachrow(investments[investments.line_key .== line_key, :]))
        for state in (:peak, :summer, :winter)
            value = get(
                overrides,
                state,
                (fwcap_mw = option.fwcap_mw, rvcap_mw = option.rvcap_mw),
            )
            push!(states, (line_key, state, value.fwcap_mw, value.rvcap_mw))
        end
    end
    return states
end

# NOTE: The VIC-SNSW reverse peak limit of 400 MW includes the VNI SIPS, and both the 2024
# and 2026 IASR say it "reduces to 250 MW on conclusion of the VNI SIPS agreement 31 March
# 2032" (2024 `Network Capability` Note 8, 2026 `Network capability!K18`). ParseISP
# follows the IASR in both editions. The 2024 ISP PLEXOS models apply the cut from
# 2032-07-01, and the 2026 ISP PLEXOS models do not apply it.
"""Return the dated peak-state reverse revision for the end of the VNI SIPS on `line_key`."""
vni_sips_expiry_revision(line_key::AbstractString) = DataFrame(
    line_key = [String(line_key)],
    date = Union{Missing,DateTime}[DateTime(2032, 3, 31)],
    model_line = Union{Missing,String}[missing],
    state = Union{Missing,Symbol}[:peak],
    fwcap_delta_mw = [0.0],
    rvcap_delta_mw = [-150.0],
    n_tl_delta = [0],
    n_cir_delta = [0],
    source_row = Union{Missing,Int}[missing],
)

"""Resolve baseline Line capacity from the active Timeslice state plus applicable dated revisions."""
function _baseline_line_capacity_at(
    baseline_states::AbstractDict,
    revisions_by_line::AbstractDict,
    region_transitions::AbstractDict,
    line_key::AbstractString,
    region::AbstractString,
    at::DateTime,
    direction::Symbol,
)::Float64
    transitions = get(region_transitions, region, NamedTuple[])
    state = step_value_at(transitions, at, _TIMESLICE_INITIAL_STATE)
    base = baseline_states[(line_key, state)]
    value = direction == :fwcap ? base.fwcap : base.rvcap
    for revision in get(revisions_by_line, line_key, NamedTuple[])
        revision.date > at && break
        (revision.state === missing || revision.state == state) || continue
        value += direction == :fwcap ? revision.fwcap_delta : revision.rvcap_delta
    end
    return value
end

# NOTE: Line capacity follows the Line `Max Flow` and `Min Flow` of the 2024 and 2026 ISP
# PLEXOS models, which tag both with the regional Hot Day, Typical Summer and Winter
# timeslices from the Timeslice trace: `Max Flow` (forward) by the receiving bus's region and
# `Min Flow` (reverse) by the sending bus's region. DSP follows the fixed `Summer` and
# `Not Summer` month timeslices instead (see `dsp_dates`), as the PLEXOS models do.
"""Resolve `(line_key, scenario)` capacities and line and circuit counts for
`build_line_capacity_schedule_events`.
Baseline Lines use the Timeslice state of each direction's region (via `bus_region`) plus
dated revisions; augmentation Lines use zero before commissioning and their option capacity
afterwards, by Timeslice state when `capacity_states` has rows for them.
Counts are the Line's `n_tl` and `n_cir` plus dated revision deltas, zero while the Line
has no capacity in either direction, and `missing` when the Line's count is unknown."""
function line_capacity_resolver(
    network::NamedTuple,
    timeslice::AbstractDataFrame,
    bus_region::AbstractDict,
)
    _require_columns(network.lines, (:line_key, :bus_from, :bus_to), "network Lines")
    _require_columns(
        network.capacity_states,
        (:line_key, :state, :fwcap_mw, :rvcap_mw),
        "Line capacity states",
    )
    _require_columns(
        network.revisions,
        (
            :line_key,
            :date,
            :state,
            :fwcap_delta_mw,
            :rvcap_delta_mw,
            :n_tl_delta,
            :n_cir_delta,
        ),
        "Line capacity revisions",
    )
    _require_columns(
        network.investments,
        (:line_key, :bus_from, :bus_to, :fwcap_mw, :rvcap_mw, :n_tl, :n_cir),
        "Line investments",
    )
    _require_columns(network.lines, (:n_tl, :n_cir), "network Lines")
    _require_columns(
        network.buildout_events,
        (:line_key, :scenario, :date, :built),
        "Line buildout events",
    )

    endpoints = Dict(
        String(row.line_key) =>
            (bus_from = String(row.bus_from), bus_to = String(row.bus_to)) for
        row in eachrow(network.lines)
    )
    baseline_states = Dict(
        (String(row.line_key), Symbol(row.state)) =>
            (fwcap = Float64(row.fwcap_mw), rvcap = Float64(row.rvcap_mw)) for
        row in eachrow(network.capacity_states)
    )
    revisions_by_line = Dict{String,Vector{NamedTuple}}()
    for row in eachrow(network.revisions)
        push!(
            get!(revisions_by_line, String(row.line_key), NamedTuple[]),
            (
                date = DateTime(row.date),
                state = row.state === missing ? missing : Symbol(row.state),
                fwcap_delta = Float64(row.fwcap_delta_mw),
                rvcap_delta = Float64(row.rvcap_delta_mw),
                n_tl_delta = Int(row.n_tl_delta),
                n_cir_delta = Int(row.n_cir_delta),
            ),
        )
    end
    for key in keys(revisions_by_line)
        sort!(revisions_by_line[key], by = revision -> revision.date)
    end
    region_transitions = timeslice_region_transitions(timeslice)
    investment_capacity = Dict(
        String(row.line_key) =>
            (fwcap = Float64(row.fwcap_mw), rvcap = Float64(row.rvcap_mw)) for
        row in eachrow(network.investments)
    )
    investment_endpoints = Dict(
        String(row.line_key) =>
            (bus_from = String(row.bus_from), bus_to = String(row.bus_to)) for
        row in eachrow(network.investments)
    )
    buildout_by_key = Dict(
        (String(row.line_key), Int(row.scenario)) => DateTime(row.date) for
        row in eachrow(network.buildout_events) if row.built
    )

    capacity_at(line_key, region, at, direction) = _baseline_line_capacity_at(
        baseline_states,
        revisions_by_line,
        region_transitions,
        line_key,
        region,
        at,
        direction,
    )

    line_counts = Dict(
        String(row.line_key) => (n_tl = row.n_tl, n_cir = row.n_cir) for
        table in (network.lines, network.investments) for row in eachrow(table)
    )
    function with_counts(key, at, capacity)
        revisions = (
            revision for
            revision in get(revisions_by_line, key, NamedTuple[]) if revision.date <= at
        )
        # A Line with no capacity in either direction has no lines in service, as before
        # an option or a staged project is commissioned.
        count(value, delta) =
            value === missing ? missing :
            capacity.fwcap == 0.0 && capacity.rvcap == 0.0 ? 0 :
            value + sum((revision[delta] for revision in revisions); init = 0)
        counts = line_counts[key]
        return merge(
            capacity,
            (
                n_tl = count(counts.n_tl, :n_tl_delta),
                n_cir = count(counts.n_cir, :n_cir_delta),
            ),
        )
    end

    resolve_capacity = function (key::String, scenario::Integer)
        if haskey(endpoints, key)
            fw_region = bus_region[endpoints[key].bus_to]
            rv_region = bus_region[endpoints[key].bus_from]

            candidate_dates = Set{DateTime}()
            for region in (fw_region, rv_region)
                for entry in get(region_transitions, region, NamedTuple[])
                    push!(candidate_dates, entry.date)
                end
            end
            for revision in get(revisions_by_line, key, NamedTuple[])
                push!(candidate_dates, revision.date)
            end

            abs_events = [
                (
                    date = date,
                    value = (
                        fwcap = capacity_at(key, fw_region, date, :fwcap),
                        rvcap = capacity_at(key, rv_region, date, :rvcap),
                    ),
                ) for date in sort!(collect(candidate_dates))
            ]
            initial = (
                fwcap = capacity_at(key, fw_region, _TIMESLICE_INITIAL_DATE, :fwcap),
                rvcap = capacity_at(key, rv_region, _TIMESLICE_INITIAL_DATE, :rvcap),
            )
            return initial, abs_events
        elseif haskey(investment_capacity, key)
            commissioning = get(buildout_by_key, (key, Int(scenario)), nothing)
            commissioning === nothing && return (fwcap = 0.0, rvcap = 0.0), NamedTuple[]
            haskey(baseline_states, (key, _TIMESLICE_INITIAL_STATE)) ||
                return (fwcap = 0.0, rvcap = 0.0),
                [(date = commissioning, value = investment_capacity[key])]

            # A built option with Timeslice capacity states follows each direction's
            # regional state, as a baseline Line does.
            fw_region = bus_region[investment_endpoints[key].bus_to]
            rv_region = bus_region[investment_endpoints[key].bus_from]
            dates = Set([commissioning])
            for region in (fw_region, rv_region),
                entry in get(region_transitions, region, NamedTuple[])

                entry.date > commissioning && push!(dates, entry.date)
            end
            abs_events = [
                (
                    date = date,
                    value = (
                        fwcap = capacity_at(key, fw_region, date, :fwcap),
                        rvcap = capacity_at(key, rv_region, date, :rvcap),
                    ),
                ) for date in sort!(collect(dates))
            ]
            return (fwcap = 0.0, rvcap = 0.0), abs_events
        else
            throw(ArgumentError("Unknown Line `$(key)` for capacity scheduling."))
        end
    end

    return function (line_key::AbstractString, scenario::Integer)
        key = String(line_key)
        initial, abs_events = resolve_capacity(key, scenario)
        return with_counts(key, _TIMESLICE_INITIAL_DATE, initial),
        [
            (date = event.date, value = with_counts(key, event.date, event.value)) for
            event in abs_events
        ]
    end
end
