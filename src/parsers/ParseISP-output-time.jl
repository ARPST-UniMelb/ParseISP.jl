"""Shared problem-window, financial-year, and schedule-time helpers."""

const _NORMALIZED_HALF_HOUR_COLUMNS =
    Tuple(Symbol("hh", lpad(string(index), 2, '0')) for index = 1:48)
const _EV_SOURCE_HALF_HOUR_COLUMNS = Tuple(
    Symbol(
        lpad(string(div(index - 1, 2)), 2, '0'),
        "_",
        lpad(string(30 * mod(index - 1, 2)), 2, '0'),
    ) for index = 1:48
)

_next_schedule_id(target::AbstractDataFrame) = isempty(target) ? 1 : maximum(target.id) + 1

function _ordered_event_rows(events::DataFrame, required, label::AbstractString)
    _require_columns(events, required, label)
    any(ismissing, events.output_order) &&
        throw(ArgumentError("$label contains a missing output_order"))
    any(ismissing, events.asset_key) &&
        throw(ArgumentError("$label contains a missing asset_key"))
    any(ismissing, events.scenario) &&
        throw(ArgumentError("$label contains a missing scenario"))
    ordered = sort(events, [:output_order, :scenario, :date])
    seen = Set{Tuple{String,Int,DateTime,Symbol}}()
    for row in eachrow(ordered)
        key = (
            string(row.asset_key),
            Int(row.scenario),
            DateTime(row.date),
            Symbol(row.event),
        )
        key in seen && throw(ArgumentError("$label contains duplicate event key $(key)"))
        push!(seen, key)
    end
    return ordered
end

function _validate_source_date(year, month, day, source_file, source_row)
    try
        Date(year, month, day)
    catch
        throw(
            ArgumentError(
                "Source $(source_file) has a malformed date at source row $(source_row): " *
                "$(year)-$(month)-$(day).",
            ),
        )
    end
    return nothing
end

function _validate_unique_source_dates(trace::AbstractDataFrame, source_file)
    seen = Set{Tuple}()
    for row in axes(trace, 1)
        _validate_source_date(
            trace.Year[row],
            trace.Month[row],
            trace.Day[row],
            source_file,
            row + 1,
        )
        key = (trace.Year[row], trace.Month[row], trace.Day[row])
        key in seen && throw(
            ArgumentError(
                "Source $(source_file) has a duplicate source key at source row $(row + 1): $(key).",
            ),
        )
        push!(seen, key)
    end
    return nothing
end

function _append_problem_rows!(
    rows::DataFrame,
    blocks,
    scenarios::AbstractVector{<:Integer},
    scenario_labels::AbstractDict{<:Integer,<:AbstractString},
    tstep::Integer,
    range_names::Bool = false,
)::DataFrame
    row_id = 1
    for (dstart, dend) in blocks
        suffix = month(dstart) < 7 ? "H1" : "H2"
        for scenario in scenarios
            haskey(scenario_labels, scenario) || throw(
                ArgumentError("No scenario label is registered for scenario $(scenario)."),
            )
            label = replace(String(scenario_labels[scenario]), " " => "_")
            name = if range_names
                start_str = Dates.format(dstart, "ddmmyyyy")
                end_str = Dates.format(dend, "ddmmyyyy")
                "$(label)_$(start_str)-$(end_str)"
            else
                "$(label)_$(year(dstart))_$(suffix)"
            end
            push!(rows, [row_id, name, Int(scenario), 1.0, "UC", dstart, dend, Int(tstep)])
            row_id += 1
        end
    end
    return rows
end

"""Build the two calendar-year problem blocks in caller scenario order."""
function build_problem_rows_year(
    year::Integer,
    scenarios::AbstractVector{<:Integer},
    scenario_labels::AbstractDict{<:Integer,<:AbstractString};
    tstep::Integer = 30,
)::DataFrame
    tstep = _validate_problem_tstep(tstep)
    day_end_minute = 60 - tstep
    blocks = (
        (
            DateTime(Int(year), 1, 1, 0, 0, 0),
            DateTime(Int(year), 6, 30, 23, day_end_minute, 0),
        ),
        (
            DateTime(Int(year), 7, 1, 0, 0, 0),
            DateTime(Int(year), 12, 31, 23, day_end_minute, 0),
        ),
    )
    return _append_problem_rows!(
        schema_to_dataframe(MOD_PROBLEM),
        blocks,
        scenarios,
        scenario_labels,
        tstep,
    )
end

"""Build problem blocks split at every financial-year boundary in the range."""
function build_problem_rows_range(
    dstart::DateTime,
    dend::DateTime,
    scenarios::AbstractVector{<:Integer},
    scenario_labels::AbstractDict{<:Integer,<:AbstractString};
    tstep::Integer = 30,
)::DataFrame
    tstep = _validate_problem_tstep(tstep)
    blocks = _split_financial_year_blocks(dstart, dend, tstep)
    return _append_problem_rows!(
        schema_to_dataframe(MOD_PROBLEM),
        blocks,
        scenarios,
        scenario_labels,
        tstep,
        true,
    )
end

"""Return the financial-year start year containing `date`."""
function financial_year_start_year(date::TimeType)::Int
    return month(date) < 7 ? year(date) - 1 : year(date)
end

const _FINANCIAL_YEAR_LABEL = r"^(\d{4})-(\d{2})\z"

"""Return July-to-July boundaries for a consecutive `YYYY-YY` label."""
function financial_year_bounds(label::AbstractString)
    match_result = match(_FINANCIAL_YEAR_LABEL, label)
    match_result === nothing && throw(
        ArgumentError(
            "Malformed financial-year label: $(repr(label)). Expected the form \"YYYY-YY\", " *
            "for example \"2025-26\".",
        ),
    )

    start_year = parse(Int, match_result[1])
    end_suffix = match_result[2]
    expected_suffix = lpad(mod(start_year + 1, 100), 2, '0')
    end_suffix == expected_suffix || throw(
        ArgumentError(
            "Malformed financial-year label: $(repr(label)). The second year must be the " *
            "first year plus one (expected suffix \"$(expected_suffix)\", observed \"$(end_suffix)\").",
        ),
    )

    return (
        start = DateTime(start_year, 7, 1),
        end_exclusive = DateTime(start_year + 1, 7, 1),
    )
end

schedule_tag(year::Integer)::String = string(year)

function schedule_tag(dstart::DateTime, dend::DateTime)::String
    return "$(Dates.format(dstart, "ddmmyyyy"))-$(Dates.format(dend, "ddmmyyyy"))"
end

"""Average adjacent pairs from an even-length half-hour vector."""
function pair_halfhours_to_hourly(values::AbstractVector)::Vector
    iseven(length(values)) || throw(
        ArgumentError(
            "Expected an even number of half-hour values, got $(length(values)).",
        ),
    )
    return [
        ismissing(values[index]) || ismissing(values[index+1]) ? missing :
        (values[index] + values[index+1]) / 2 for index = 1:2:(length(values)-1)
    ]
end

function _validate_problem_tstep(tstep::Integer)::Int
    tstep in (30, 60) ||
        throw(ArgumentError("Problem timestep must be 30 or 60 minutes (got $(tstep))."))
    return Int(tstep)
end

function _validate_problem_date_alignment(dstart::DateTime, dend::DateTime, tstep::Integer)
    for date in (dstart, dend)
        (minute(date) % tstep == 0 && second(date) == 0 && millisecond(date) == 0) || throw(
            ArgumentError(
                "Problem range bounds must be aligned to $(tstep)-minute intervals.",
            ),
        )
    end
    return nothing
end

function _isp_window_endpoint(value, bound::Symbol, tstep::Integer)::DateTime
    step_minutes = _validate_problem_tstep(tstep)
    bound in (:start, :end) ||
        throw(ArgumentError("Window endpoint bound must be :start or :end (got $(bound))."))

    date = if value isa DateTime
        Date(value)
    elseif value isa Date
        value
    elseif value isa AbstractString
        try
            Date(String(value), dateformat"dd-mm-yyyy")
        catch error
            error isa ArgumentError || rethrow()
            throw(ArgumentError("Invalid window date $(repr(value)); expected dd-mm-yyyy."))
        end
    else
        throw(
            ArgumentError(
                "Unsupported window date $(repr(value)); expected Date, DateTime, or dd-mm-yyyy string.",
            ),
        )
    end

    start_of_day = DateTime(date)
    return bound === :start ? start_of_day : start_of_day + Day(1) - Minute(step_minutes)
end

function _split_financial_year_blocks(dstart::DateTime, dend::DateTime, tstep::Integer)
    step_minutes = _validate_problem_tstep(tstep)
    dstart <= dend || throw(ArgumentError("Window start exceeds window end."))
    _validate_problem_date_alignment(dstart, dend, step_minutes)

    blocks = Tuple{DateTime,DateTime}[]
    cursor = dstart
    while cursor <= dend
        next_boundary = DateTime(financial_year_start_year(cursor) + 1, 7, 1)
        block_end = min(dend, next_boundary - Minute(step_minutes))
        push!(blocks, (cursor, block_end))
        cursor = block_end + Minute(step_minutes)
    end
    return blocks
end

"""Return inclusive interval-start timestamps from `dstart` through `dend` at `tstep` minutes."""
function problem_interval_dates(
    dstart::DateTime,
    dend::DateTime,
    tstep::Integer,
)::Vector{DateTime}
    interval = _validate_problem_tstep(tstep)
    dend < dstart && throw(ArgumentError("Problem range end precedes its start."))
    _validate_problem_date_alignment(dstart, dend, interval)
    return collect(dstart:Minute(interval):dend)
end

"""Clip `dstart`-`dend` to `schedule_bounds`, `(first instant, end instant exclusive)`."""
function _clip_to_schedule(
    dstart::DateTime,
    dend::DateTime,
    schedule_bounds,
    tstep::Integer,
)
    first_scheduled, end_scheduled = schedule_bounds
    clipped_start = max(dstart, first_scheduled)
    clipped_end = min(dend, end_scheduled - Minute(tstep))
    clipped_start <= clipped_end || throw(
        ArgumentError(
            "Window $(dstart) to $(dend) lies outside the scheduled period " *
            "$(first_scheduled) to $(end_scheduled).",
        ),
    )
    return clipped_start, clipped_end
end

"""Resolve `years` or `drange` into schedule windows clipped to the edition's
`schedule_bounds`, so a window crossing either edge keeps only its scheduled part."""
function resolve_isp_windows(;
    years = nothing,
    drange = nothing,
    scenarios,
    scenario_labels,
    tstep::Integer = 30,
    schedule_bounds::Tuple{DateTime,DateTime},
)::Vector{NamedTuple}
    (years === nothing) == (drange === nothing) &&
        throw(ArgumentError("Specify exactly one of `years` or `drange`."))
    step_minutes = _validate_problem_tstep(tstep)

    scenarios isa AbstractVector ||
        throw(ArgumentError("scenarios must be a vector of integer IDs."))
    isempty(scenarios) && throw(ArgumentError("scenarios must not be empty."))
    all(scenario -> scenario isa Integer, scenarios) ||
        throw(ArgumentError("scenarios must contain only integer IDs."))
    scenario_ids = Int.(collect(scenarios))

    scenario_labels isa AbstractDict ||
        throw(ArgumentError("scenario_labels must map integer IDs to string labels."))
    labels = Dict{Int,String}()
    for (scenario, label) in pairs(scenario_labels)
        scenario isa Integer && label isa AbstractString ||
            throw(ArgumentError("scenario_labels must map integer IDs to string labels."))
        labels[Int(scenario)] = String(label)
    end

    windows = NamedTuple[]
    if years !== nothing
        years isa AbstractVector ||
            throw(ArgumentError("years must be a vector of integer years."))
        isempty(years) && throw(ArgumentError("years must not be empty."))
        all(value -> value isa Integer, years) ||
            throw(ArgumentError("years must contain only integer years."))
        seen_years = Set{Int}()
        for requested_year in years
            target_year = Int(requested_year)
            target_year in seen_years && continue
            push!(seen_years, target_year)

            dstart, dend = _clip_to_schedule(
                DateTime(target_year, 1, 1),
                DateTime(target_year, 12, 31, 23, 60 - step_minutes),
                schedule_bounds,
                step_minutes,
            )
            blocks = _split_financial_year_blocks(dstart, dend, step_minutes)
            push!(
                windows,
                (
                    key = target_year,
                    tag = schedule_tag(target_year),
                    dstart = dstart,
                    dend = dend,
                    tstep = step_minutes,
                    problem = _append_problem_rows!(
                        schema_to_dataframe(MOD_PROBLEM),
                        blocks,
                        scenario_ids,
                        labels,
                        step_minutes,
                    ),
                    calendar_years = [target_year],
                    financial_year_starts = Int[
                        financial_year_start_year(first(block)) for block in blocks
                    ],
                ),
            )
        end
    else
        drange isa AbstractVector ||
            throw(ArgumentError("drange must be a vector of two-element endpoint pairs."))
        isempty(drange) && throw(ArgumentError("drange must not be empty."))

        seen_tags = Dict{String,Tuple{DateTime,DateTime}}()
        for request in drange
            (request isa Tuple || request isa AbstractVector || request isa Pair) &&
            length(request) == 2 ||
                throw(ArgumentError("Each drange item must contain exactly two endpoints."))
            raw_start, raw_end = request
            dstart = _isp_window_endpoint(raw_start, :start, step_minutes)
            dend = _isp_window_endpoint(raw_end, :end, step_minutes)
            dstart <= dend || throw(ArgumentError("Window start exceeds window end."))
            dstart, dend = _clip_to_schedule(dstart, dend, schedule_bounds, step_minutes)

            tag = schedule_tag(dstart, dend)
            endpoints = (dstart, dend)
            if haskey(seen_tags, tag)
                seen_tags[tag] == endpoints && continue
                throw(
                    ArgumentError(
                        "Distinct date ranges map to the same schedule tag `$(tag)`.",
                    ),
                )
            end
            seen_tags[tag] = endpoints

            blocks = _split_financial_year_blocks(dstart, dend, step_minutes)
            push!(
                windows,
                (
                    key = tag,
                    tag = tag,
                    dstart = dstart,
                    dend = dend,
                    tstep = step_minutes,
                    problem = build_problem_rows_range(
                        dstart,
                        dend,
                        scenario_ids,
                        labels;
                        tstep = step_minutes,
                    ),
                    calendar_years = collect(year(dstart):year(dend)),
                    financial_year_starts = Int[
                        financial_year_start_year(first(block)) for block in blocks
                    ],
                ),
            )
        end
    end
    return windows
end

"""Shift a date by calendar years and return `nothing` when 29 February has no target date."""
function _shift_reference_date(date::TimeType, offset::Year)
    if month(date) == 2 && day(date) == 29 && !isleapyear(year(date) + Dates.value(offset))
        return nothing
    end
    return date + offset
end

function step_value_at(rows::DataFrames.DataFrameRows, at::DateTime, initial_value)
    table = parent(rows)
    isempty(table) && return initial_value
    index = searchsortedlast(table.date, at)
    return index == 0 ? initial_value : table.value[index]
end

"""Return the step value active at `at` from date-sorted `rows`, using `initial_value` before the first event."""
function step_value_at(rows::AbstractVector, at::DateTime, initial_value)
    isempty(rows) && return initial_value
    index = searchsortedlast(rows, (date = at,); by = row -> DateTime(row.date))
    return index < firstindex(rows) ? initial_value : rows[index].value
end

"""Slice absolute step changes to a standalone window, seeding its active start value and removing consecutive duplicates."""
function slice_step_changes(
    rows,
    schedule_start::DateTime,
    schedule_end::DateTime,
    start_value,
)
    schedule_end < schedule_start &&
        throw(ArgumentError("Schedule slice end precedes its start."))

    result = [(date = schedule_start, value = start_value)]
    previous = start_value

    for row in rows
        date = DateTime(row.date)
        (schedule_start < date <= schedule_end) || continue
        value = row.value
        # `==` keeps +0.0 equal to -0.0; `isequal` compares values holding `missing`.
        coalesce(value == previous, isequal(value, previous)) && continue
        push!(result, (date = date, value = value))
        previous = value
    end

    return result
end
