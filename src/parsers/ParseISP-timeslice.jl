"""Edition-independent reading of AEMO ISP Timeslice traces."""

"""ISP Timeslice NEM-region state labels, mapped to the `:peak`/`:summer`/`:winter`
step states used by baseline Line capacity states."""
const _TIMESLICE_STATE_LABELS =
    Dict("Hot Day" => :peak, "Typical Summer" => :summer, "Winter" => :winter)

"""NEM regions of both editions' ISP Timeslice traces."""
const _TIMESLICE_REGIONS = Set(["NSW", "QLD", "SA", "TAS", "VIC"])

# Every NEM region is already `:winter` on the first date of both the 2024
# (`timeslice_RefYear4006.csv`) and 2026 (`timeslice_RefYear5000.csv`) Timeslice
# traces, and neither trace has an earlier row.
const _TIMESLICE_INITIAL_DATE = DateTime(2021, 6, 30)
const _TIMESLICE_INITIAL_STATE = :winter

"""Read an edition's released ISP Timeslice (Hot Day/Typical Summer/Winter) state trace
from `root`, the directory its `:timeslice_trace` source spec is relative to, or from `path`
in the same format."""
function read_timeslice_trace(
    root::AbstractString,
    edition::Integer,
    path = nothing,
)::DataFrame
    spec = source_spec(:timeslice_trace, edition)
    return read_csv_source(
        something(path, source_path(root, spec)),
        spec;
        validate_columns = true,
        types = Dict("DATETIME" => String),
    )
end

"""Return each region's Timeslice state changes from the trace's activation rows
(`TIMESLICE == -1`); a deactivation row (`0`) always pairs with an activation on the same date."""
function normalize_timeslice_trace(raw::AbstractDataFrame)::DataFrame
    rows = DataFrame(
        source_row = 2:(nrow(raw)+1),
        date = DateTime.(Date.(String.(raw.DATETIME), dateformat"d/m/y")),
        name = String.(raw.NAME),
        active = Int.(raw.TIMESLICE) .== -1,
    )
    sort!(filter!(:active => identity, rows), [:date, :source_row])
    result = DataFrame(
        date = DateTime[],
        nem_region = String[],
        state = Symbol[],
        source_row = Int[],
    )
    state = Dict{String,Symbol}()
    for row in eachrow(rows)
        region, label = split(row.name, ' '; limit = 2)
        region in _TIMESLICE_REGIONS || throw(
            ArgumentError("Timeslice row $(row.source_row) has unknown region $region."),
        )
        next = _TIMESLICE_STATE_LABELS[label]
        get(state, region, _TIMESLICE_INITIAL_STATE) == next && continue
        state[region] = next
        push!(result, (row.date, region, next, row.source_row))
    end
    return result
end

"""Group a normalized ISP Timeslice trace's step-change rows by NEM region,
sorted by date, for `step_value_at`/step-slicing consumption."""
function timeslice_region_transitions(timeslice::AbstractDataFrame)
    _require_columns(timeslice, (:date, :nem_region, :state), "ISP Timeslice trace")
    grouped = Dict{String,Vector{@NamedTuple{date::DateTime,value::Symbol}}}()
    for row in eachrow(timeslice)
        region = String(row.nem_region)
        push!(
            get!(valtype(grouped), grouped, region),
            (date = DateTime(row.date), value = Symbol(row.state)),
        )
    end
    for region in keys(grouped)
        sort!(grouped[region], by = entry -> entry.date)
    end
    return grouped
end

"""First calendar year of the released financial-year template for `reference_year`."""
function _isp_timeslice_source_year(edition::Integer, reference_year::Integer)
    clock = _isp_reftrace(Val(edition))
    # The ordinary 2015 slot follows the extra slot paired with dry-year hydrology.
    slot = findlast(row -> row.reference == reference_year, clock.sequence)
    slot === nothing && throw(
        ArgumentError(
            "ISP $edition has no Timeslice calendar for reftrace $reference_year.",
        ),
    )
    return clock.cycle_start + slot - 1
end

function _isp_timeslice(
    released::DataFrame,
    edition::Integer,
    reference_year::Integer,
    target_years,
)
    reference_year == _isp_reftrace(Val(edition)).reference_year && return released
    source_year = _isp_timeslice_source_year(edition, reference_year)
    calendar_start, calendar_end = extrema(released.date)
    if calendar_start > DateTime(source_year, 7, 1) ||
       calendar_end < DateTime(source_year + 1, 7, 1)
        throw(
            ArgumentError(
                "ISP $edition Timeslice trace does not cover the template starting 1 July $source_year.",
            ),
        )
    end
    return _repeat_timeslice_year(released, source_year, target_years)
end

function _prepare_isp_timeslice_schedules(
    build_pmax,
    root,
    edition,
    request,
    windows,
    network,
    regions,
)
    released =
        normalize_timeslice_trace(read_timeslice_trace(root, edition, request.timeslice))
    calendar_start, calendar_end = extrema(released.date)
    schedule_start = min(calendar_start, minimum(window.dstart for window in windows))
    schedule_end = max(calendar_end, maximum(window.dend for window in windows))
    target_years =
        financial_year_start_year(schedule_start):financial_year_start_year(schedule_end)
    boundaries = [DateTime(y, 7, 1) for y = year(schedule_start):year(schedule_end)]
    needs_seasonal = any(in(_isp_timeslice_tables(Val(edition))), request.effective_tables)
    function seasonal_inputs(reference_year)
        calendar =
            needs_seasonal && request.timeslice === nothing ?
            _isp_timeslice(released, edition, reference_year, target_years) : released
        pmax = build_pmax(calendar, schedule_start, schedule_end, boundaries)
        line_resolver =
            :Line in request.assets ? line_capacity_resolver(network, calendar, regions) :
            nothing
        return merge(pmax, (; line_resolver))
    end
    return Dict(ref => seasonal_inputs(ref) for ref in request.reftrace)
end

"""Repeat one financial year of regional state changes by calendar date in ascending target years."""
function _repeat_timeslice_year(
    timeslice::AbstractDataFrame,
    source_year::Integer,
    target_years,
)
    start = DateTime(source_year, 7, 1)
    stop = DateTime(source_year + 1, 6, 30)
    result = DataFrame(date = DateTime[], nem_region = String[], state = Symbol[])
    for (region, transitions) in timeslice_region_transitions(timeslice)
        initial = step_value_at(transitions, start, _TIMESLICE_INITIAL_STATE)
        template = slice_step_changes(transitions, start, stop, initial)
        previous = _TIMESLICE_INITIAL_STATE
        for target_year in target_years
            offset = Year(target_year - source_year)
            for (i, row) in enumerate(template)
                shifted = _shift_reference_date(row.date, offset)
                if shifted === nothing
                    # Carry the leap-day state into March only if it still applies on 1 March.
                    march = row.date + Day(1)
                    i < length(template) && template[i+1].date == march && continue
                    shifted = march + offset
                end
                row.value == previous && continue
                push!(result, (shifted, region, row.value))
                previous = row.value
            end
        end
    end
    return sort!(result, [:date, :nem_region])
end
