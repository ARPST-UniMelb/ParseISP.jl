"""Source-independent Generator/ESS hydro step schedules: write each source row once at its timestamp (half-hour/hour, day, month start or 1 July), holding the value until the asset's next row."""

const _HYDRO_ASSET_COLUMNS = (
    :output_order,
    :asset_key,
    :id_gen,
    :pmax,
    :unit_count,
    :total_capacity_mw,
    :inflow_group,
    :constraint,
    :snowy_group,
    :dam,
    :dam_share,
    :source_row,
)
const _HYDRO_INFLOW_COLUMNS =
    (:source_file, :source_row, :scenario, :inflow_group, :date, :equivalent_mw)
const _HYDRO_ANNUAL_COLUMNS = (
    :source_file,
    :source_row,
    :scenario,
    :constraint,
    :financial_year_start,
    :annual_energy_gwh,
)
const _HYDRO_ESS_COLUMNS = (:id_ess, :linked_id_gen, :dam, :dam_share, :source_row)

_is_hydro_generator(fuel) = _generator_fuel_key(fuel) == "Water"

# `unit_count` is the edition's source unit count, not static `n`, so a committed station
# that starts at zero units keeps its inflow share like every ESS hydro row.
_empty_hydro_assets() = DataFrame(
    output_order = Int[],
    asset_key = String[],
    id_gen = Int[],
    pmax = Float64[],
    unit_count = Int[],
    total_capacity_mw = Float64[],
    inflow_group = Union{Missing,String}[],
    constraint = Union{Missing,String}[],
    snowy_group = Union{Missing,String}[],
    dam = Union{Missing,String}[],
    dam_share = Union{Missing,Float64}[],
    source_row = Union{Missing,Int}[],
)

_empty_hydro_inflows() = DataFrame(
    source_file = String[],
    source_row = Int[],
    scenario = Int[],
    inflow_group = String[],
    date = DateTime[],
    equivalent_mw = Float64[],
)

_empty_hydro_annual_limits() = DataFrame(
    source_file = String[],
    source_row = Int[],
    scenario = Int[],
    constraint = String[],
    financial_year_start = Int[],
    annual_energy_gwh = Float64[],
)

_hydro_month_start_row(table, row) =
    row == 1 ||
    (table.Year[row], table.Month[row]) != (table.Year[row-1], table.Month[row-1])

"""Append one inflow trace's dated rows, converting `value_column` to MW with `to_mw`.

A `MonthlyNaturalInflow_*` trace lists every day, but a month's days repeat its value, so
`month_starts = true` keeps each month's first listed day, the 1st in the released files."""
function _hydro_inflow_rows!(
    inflows,
    table,
    path,
    scenario_id::Integer,
    group,
    to_mw;
    value_column::Symbol = :Inflows,
    month_starts::Bool = false,
)
    for (source_row, row) in enumerate(eachrow(table))
        month_starts && !_hydro_month_start_row(table, source_row) && continue
        push!(
            inflows,
            (
                source_file = string(path),
                source_row = source_row,
                scenario = Int(scenario_id),
                inflow_group = group,
                date = DateTime(Int(row.Year), Int(row.Month), Int(row.Day)),
                equivalent_mw = to_mw(Float64(getproperty(row, value_column))),
            ),
        )
    end
    return nothing
end

# NOTE: a `MaxEnergyYear` trace names each row by the year its financial year ends, so row
# 2027 is FY2026-27, in both editions. No AEMO document states this; the released data does:
# - 2026 ISP (`MaxEnergyYear_RefYear5000_Flat.csv`): rows 2020 and 2025 are identical in
#   every column. Read as ending years, both are the 2019-20 hydrological year, which the
#   16-year cycle holds twice (FY2019-20 and FY2024-25). Read as starting years, they would be
#   2020-21 and the 2006-07 dry year. Each station's budgets track the workbook `Hydro Scheme
#   Inflows` volumes of the hydro year the ending-year reading gives (r 0.56 to 0.94 over the
#   eight stations with a block), and not those of the starting-year reading (r -0.45 to
#   0.43). Barron Gorge is the exception, but it takes a natural inflow trace, so its column
#   is not consumed.
# - 2024 ISP (`MaxEnergyYear_LT_RefYear4006_*.csv`): `HT Annual Storage Constraint`
#   correlates with the dated Tasmanian `MonthlyNaturalInflow_*` traces summed by financial
#   year at r 0.82 read as ending years and -0.25 read as starting years, and 6 of the 11
#   columns are lowest in row 2030, the FY2029-30 dry year of Table 1 of the 2024 ISP PLEXOS
#   Model Instructions (p. 6). AEMO's North Queensland hydro generation (Step Change Core
#   results, CDP14) equals its two limits read as ending years in every year from 2024-25 to
#   2036-37, and in none read as starting years.
function _hydro_annual_rows!(annual, table, path, scenario_id::Integer, column::Symbol)
    for (source_row, row) in enumerate(eachrow(table))
        push!(
            annual,
            (
                source_file = string(path),
                source_row = source_row,
                scenario = Int(scenario_id),
                constraint = String(column),
                financial_year_start = Int(row.Year) - 1,
                annual_energy_gwh = Float64(getproperty(row, column)),
            ),
        )
    end
    return nothing
end

"""Net each run of negative inflow rates against its neighbours in place, conserving `sum(values .* weights)`.

A negative run widens one row on each side until its window holds a non-negative volume; the
window's negative rows become zero and its positive rows scale down to keep that volume. Later
runs see the netted values. `weights` are row durations in any one unit."""
function _hydro_net_negative_inflows!(
    values::AbstractVector,
    weights::AbstractVector,
    label::AbstractString = "Hydro inflow series",
)
    n = length(values)
    length(weights) == n || throw(
        ArgumentError("$(label) has $(n) inflow values but $(length(weights)) weights."),
    )
    all(>(0), weights) || throw(ArgumentError("$(label) has a non-positive row duration."))
    # The whole series is the widest window, so a non-negative total balances every run.
    sum(values[k] * weights[k] for k = 1:n; init = 0.0) >= 0 || throw(
        ArgumentError(
            "$(label) has a negative total inflow volume, so its negative rows cannot be netted.",
        ),
    )
    index = 1
    while index <= n
        if values[index] >= 0
            index += 1
            continue
        end
        lower = upper = index
        while upper < n && values[upper+1] < 0
            upper += 1
        end
        volume = sum(values[k] * weights[k] for k = lower:upper)
        while volume < 0 && (lower > 1 || upper < n)
            lower > 1 && (lower -= 1; volume += values[lower] * weights[lower])
            upper < n && (upper += 1; volume += values[upper] * weights[upper])
        end
        # Only rounding can leave the whole-series window below zero after the check above.
        volume = max(volume, 0.0)
        positive = sum(values[k] * weights[k] for k = lower:upper if values[k] > 0)
        for k = lower:upper
            values[k] = values[k] > 0 ? values[k] * volume / positive : 0.0
        end
        index = upper + 1
    end
    return values
end

"""Net negative `equivalent_mw` within each `(inflow_group, scenario)` series of a shared inflow
table, in place. A row holds until the next one, so its weight is the gap to that row, and the
last row repeats the previous gap. Series without negative rows are left untouched."""
function _hydro_net_negative_series!(inflows::DataFrame)
    for rows in groupby(inflows, [:inflow_group, :scenario]; sort = false)
        any(<(0), rows.equivalent_mw) || continue
        label = "Hydro inflow group $(first(rows.inflow_group)) in scenario $(first(rows.scenario))"
        issorted(rows.date) || throw(ArgumentError("$(label) is not sorted by date."))
        gaps = Dates.value.(diff(rows.date))
        weights = isempty(gaps) ? [1] : push!(gaps, last(gaps))
        _hydro_net_negative_inflows!(rows.equivalent_mw, weights, label)
    end
    return inflows
end

"""Net negative `equivalent_mw` within each `(inflow_group, scenario)` series of one
window's date-sorted rows, in place. A row's weight is the part of `[dstart, window_end)`
it holds for, so a row opening the window before `dstart` counts from `dstart` and the last
row runs to `window_end`. A series whose window volume is negative raises."""
function _hydro_net_negative_window!(
    inflows::DataFrame,
    dstart::DateTime,
    window_end::DateTime,
)
    for rows in groupby(inflows, [:inflow_group, :scenario]; sort = false)
        any(<(0), rows.equivalent_mw) || continue
        label =
            "Hydro inflow group $(first(rows.inflow_group)) in scenario " *
            "$(first(rows.scenario)) from $(dstart)"
        issorted(rows.date) || throw(ArgumentError("$(label) is not sorted by date."))
        ends = vcat(rows.date[2:end], window_end)
        weights = Dates.value.(ends .- max.(rows.date, dstart))
        _hydro_net_negative_inflows!(rows.equivalent_mw, weights, label)
    end
    return inflows
end

function _hydro_asset_table(assets::DataFrame)
    _require_columns(assets, _HYDRO_ASSET_COLUMNS, "hydro assets")
    any(ismissing, assets.output_order) &&
        throw(ArgumentError("hydro assets contain a missing output_order"))
    any(ismissing, assets.asset_key) &&
        throw(ArgumentError("hydro assets contain a missing asset_key"))
    any(ismissing, assets.id_gen) &&
        throw(ArgumentError("hydro assets contain a missing id_gen"))
    all(count -> !ismissing(count) && count >= 1, assets.unit_count) ||
        throw(ArgumentError("hydro assets need a source unit count of at least 1"))
    any(Float64.(assets.total_capacity_mw) .< 0) &&
        throw(ArgumentError("hydro assets contain negative capacity"))
    allunique(Int.(assets.id_gen)) ||
        throw(ArgumentError("hydro assets contain duplicate id_gen values"))
    return sort(assets, :output_order)
end

function _hydro_annual_table(annual_limits::DataFrame)
    _require_columns(annual_limits, _HYDRO_ANNUAL_COLUMNS, "annual hydro limits")
    any(ismissing, annual_limits.scenario) &&
        throw(ArgumentError("annual hydro limits contain a missing scenario"))
    any(ismissing, annual_limits.constraint) &&
        throw(ArgumentError("annual hydro limits contain a missing constraint"))
    any(ismissing, annual_limits.financial_year_start) &&
        throw(ArgumentError("annual hydro limits contain a missing financial_year_start"))
    return annual_limits
end

function _hydro_schedule_dataframe(id_column::Symbol, asset_ids, scenario, date, value)
    result = DataFrame(
        id_column => Int.(asset_ids),
        :scenario => Int.(scenario),
        :date => DateTime.(date),
        :value => Float64.(value),
    )
    sort!(result, [id_column, :scenario, :date])
    insertcols!(result, 1, :id => 1:nrow(result))
    return result
end

"""Slice each asset's step rows to every problem window.

A window opens with the latest row at or before `dstart`, re-stamped at `dstart`, followed by
every row inside the window, so one window's rows read correctly on their own."""
function _hydro_filter_problems(raw, problems::DataFrame, id_column::Symbol)
    _require_columns(problems, (:scenario, :dstart, :dend), "problem rows")
    _require_columns(raw, (id_column, :scenario, :date, :value), "hydro schedule")
    asset_ids = Int[]
    scenario = Int[]
    date = DateTime[]
    value = Float64[]
    for group in groupby(raw, [id_column, :scenario]; sort = false)
        dates = group.date
        for problem in eachrow(problems)
            problem.scenario == first(group.scenario) || continue
            first_index = max(searchsortedlast(dates, problem.dstart), 1)
            for index = first_index:searchsortedlast(dates, problem.dend)
                push!(asset_ids, first(group[!, id_column]))
                push!(scenario, first(group.scenario))
                push!(date, max(dates[index], problem.dstart))
                push!(value, group.value[index])
            end
        end
    end
    return _hydro_schedule_dataframe(id_column, asset_ids, scenario, date, value)
end

"""Scope inflow series by requested scenarios/spans, retaining each `(inflow_group, scenario)` series' latest row at/before the start.
Search in date order without mutating `inflows`; return retained rows in input order. Reject conflicting same-timestamp values.
Scope before spreading rows across units to avoid processing the whole horizon."""
function scope_hydro_inflows(inflows::DataFrame, problems::DataFrame)
    (isempty(inflows) || isempty(problems)) && return inflows[1:0, :]
    scenarios = Set(Int.(problems.scenario))
    first_start = minimum(DateTime.(problems.dstart))
    last_end = maximum(DateTime.(problems.dend))
    keep = falses(nrow(inflows))
    for rows in groupby(inflows, [:inflow_group, :scenario]; sort = false)
        Int(first(rows.scenario)) in scenarios || continue
        order = issorted(rows.date) ? collect(1:nrow(rows)) : sortperm(rows.date)
        dates = rows.date[order]
        values = rows.equivalent_mw[order]
        for index = 2:length(dates)
            dates[index] == dates[index-1] &&
                !isequal(values[index], values[index-1]) &&
                throw(
                    ArgumentError(
                        "Hydro inflow group $(first(rows.inflow_group)) has conflicting " *
                        "values on $(dates[index]) in scenario $(first(rows.scenario)).",
                    ),
                )
        end
        lower = max(searchsortedlast(dates, first_start), 1)
        upper = searchsortedlast(dates, last_end)
        keep[parentindices(rows)[1][order[lower:upper]]] .= true
    end
    return inflows[keep, :]
end

"""Require static members for every prepared inflow group before window scoping, preventing silently lost storage inflow after source renames."""
function _hydro_require_grouped_assets(
    assets::DataFrame,
    inflows::DataFrame,
    edition::AbstractString,
    label::AbstractString = "generator",
)
    isempty(inflows) && return nothing
    grouped = Set(String.(skipmissing(assets.inflow_group)))
    orphaned = sort([g for g in unique(String.(inflows.inflow_group)) if !(g in grouped)])
    isempty(orphaned) || throw(
        ArgumentError(
            "$(edition) hydro inflow groups have rows but no static $(label): " *
            join(orphaned, ", "),
        ),
    )
    return nothing
end

"""Keep the latest annual entry at/before the window and its next boundary: entries run from their 1 July to the next entry's, with the last lasting one year.
Retain the entry after the window to preserve the covering span; for constraints wholly outside the window, keep their nearest entry."""
function _hydro_annual_bounds(annual::DataFrame, first_year::Int, last_year::Int)
    years = Dict{Tuple{Int,String},Vector{Int}}()
    for row in eachrow(annual)
        key = (Int(row.scenario), String(row.constraint))
        push!(get!(years, key, Int[]), Int(row.financial_year_start))
    end
    bounds = Dict{Tuple{Int,String},Tuple{Int,Int}}()
    for (key, list) in years
        at_or_before = filter(<=(first_year), list)
        lower = isempty(at_or_before) ? minimum(list) : maximum(at_or_before)
        after = filter(>(last_year), list)
        upper = isempty(after) ? maximum(list) : minimum(after)
        bounds[key] = (lower, max(lower, upper))
    end
    return bounds
end

"""Restrict an annual limit table to the scenarios and financial years the problems cover.

A constraint giving two different limits for one scenario and financial year is rejected."""
function scope_hydro_annual(annual::DataFrame, problems::DataFrame)
    (isempty(annual) || isempty(problems)) && return annual[1:0, :]
    limits = Dict{Tuple{Int,String,Int},Float64}()
    for row in eachrow(annual)
        key = (Int(row.scenario), String(row.constraint), Int(row.financial_year_start))
        energy = Float64(row.annual_energy_gwh)
        isequal(get!(limits, key, energy), energy) || throw(
            ArgumentError(
                "Hydro constraint $(key[2]) has conflicting annual limits for financial " *
                "year $(key[3]) in scenario $(key[1]).",
            ),
        )
    end
    scenarios = Set(Int.(problems.scenario))
    first_year = financial_year_start_year(minimum(DateTime.(problems.dstart)))
    last_year = financial_year_start_year(maximum(DateTime.(problems.dend)))
    bounds = _hydro_annual_bounds(annual, first_year, last_year)
    keep = Bool[]
    for row in eachrow(annual)
        lower, upper = bounds[(Int(row.scenario), String(row.constraint))]
        year = Int(row.financial_year_start)
        push!(keep, Int(row.scenario) in scenarios && lower <= year <= upper)
    end
    return annual[keep, :]
end

# NOTE: an annual limit takes the `Hydro Climate Factor` column after its own financial year,
# because AEMO's 2024 ISP `MaxEnergyYear` files do: the 2029-30 limit holds the 2030-31 factor.
# No AEMO document gives the reason. Removing and adding the factor both use this column, which
# keeps AEMO's published limits.
"""Return `rows` with each value multiplied (`op = *`) or divided (`op = /`) by the climate
scalar of its area and scenario: that of its own financial year for an inflow, and of the next
one for an annual limit. Rows without a scalar are dropped; the sheet covers every schedule
year of both editions."""
function _scale_hydro_climate(op, edition::ISPEdition, rows::DataFrame, climate_scalars)
    name, value, year_offset =
        hasproperty(rows, :inflow_group) ? (:inflow_group, :equivalent_mw, 0) :
        (:constraint, :annual_energy_gwh, 1)
    years =
        hasproperty(rows, :financial_year_start) ? rows.financial_year_start :
        financial_year_start_year.(rows.date)
    scalars = fill(NaN, nrow(rows))
    for part in groupby(rows, [name, :scenario]; sort = false)
        area = _hydro_climate_area(edition, first(part[!, name]))
        by_year = climate_scalars[(area, first(part.scenario))]
        for index in parentindices(part)[1]
            scalars[index] = get(by_year, years[index] + year_offset, NaN)
        end
    end
    covered = .!isnan.(scalars)
    scaled = rows[covered, :]
    scaled[!, value] = op.(scaled[!, value], scalars[covered])
    return scaled
end
_scale_hydro_climate(op, ::ISPEdition, rows::DataFrame, ::Nothing) = rows

"""Return a copy of the `rows` from `edition`'s first sequence year onward, with each row's
`financial_year_start`, taken from `date` when absent, and its `hydro_year`."""
function _hydro_year_library(rows::DataFrame, edition::ISPEdition)
    starts =
        hasproperty(rows, :financial_year_start) ? rows.financial_year_start :
        financial_year_start_year.(rows.date)
    in_sequence = starts .>= _isp_reftrace(edition).first_financial_year
    library = rows[in_sequence, :]
    library.financial_year_start = starts[in_sequence]
    library.hydro_year = Union{Int,String}[
        _isp_hydro_clock_year(edition, start) for start in library.financial_year_start
    ]
    return library
end

# NOTE: a synthetic reference year repeats its sequence: 2024 ISP's RefYear4006 every 14 years
# and 2026 ISP's RefYear5000 every 16. Copies of one hydrological year are not identical:
# - 2024 ISP: each copy holds the `Hydro Climate Factor` of its own years. Without it, the
#   `MaxEnergyYear` copies are equal, except in Step Change (up to 0.1%), whose mainland
#   factors the sheet rounds to 3 decimals. Tasmanian annual totals still differ by up to
#   1.4%, and single months by more.
# - 2026 ISP: Table 1 of the PLEXOS Model Instructions (p. 6) gives the 16 planning years
#   2025-26 to 2040-41 one hydrological year each, and footnote 3 gives 2040-41 the 2019-20
#   hydrology, which 2035-36 also uses. Copies of one hydrological year match by calendar
#   date, except in two trace groups:
#   - Tasmanian monthly rates differ between copies by up to 27% (annual totals up to 0.6%)
#     over FY2026-27 to FY2050-51, and by up to 42% (annual totals up to 1.4%) across the full
#     FY2019-20 to FY2057-58 file.
#   - Snowy monthly February rates are 0.8% to 2.9% higher in 2040-41 than in 2035-36.
# Each target year therefore reads the same copy, the first one in the sequence.
"""Return the rows of the first financial year in `rows` that holds `hydro_year`."""
function _first_hydro_copy(rows, hydro_year)
    copies = view(rows, isequal.(rows.hydro_year, hydro_year), :)
    isempty(copies) && return copies
    return view(
        copies,
        copies.financial_year_start .== minimum(copies.financial_year_start),
        :,
    )
end

"""Append the rows of the financial year starting `source_year` onto the one starting `target_year`,
by calendar date. 29 February is dropped for a target without one, and a target with one
whose source has none repeats 28 February's rows on it."""
function _shift_hydro_year!(
    series::DataFrame,
    rows::AbstractDataFrame,
    source_year::Integer,
    target_year::Integer,
)
    offset = Year(target_year - source_year)
    source_leap = isleapyear(source_year + 1)
    target_leap = isleapyear(target_year + 1)
    for row in eachrow(rows)
        date = row.date
        shifted = _shift_reference_date(date, offset)
        shifted === nothing && continue
        for moved in (
            target_leap && !source_leap && month(date) == 2 && day(date) == 28 ?
            (shifted, shifted + Day(1)) : (shifted,)
        )
            push!(
                series,
                (
                    source_file = row.source_file,
                    source_row = row.source_row,
                    scenario = row.scenario,
                    inflow_group = row.inflow_group,
                    date = moved,
                    equivalent_mw = row.equivalent_mw,
                ),
            )
        end
    end
    return series
end

"""Build one window's inflow rows for a single hydrological year from `library`.

Each financial year the window touches takes the first copy of `hydro_year`. The year before
does too, so a window opening in a source gap keeps the prior year's last row. Each year is
multiplied by its own `climate_scalars`, unless that is `nothing`. Then the rows are scoped to
the window and, with `net`, netted over it alone."""
function _reference_hydro_inflows(
    edition::ISPEdition,
    library::DataFrame,
    problems::DataFrame,
    hydro_year;
    net::Bool,
    climate_scalars,
)
    result = _empty_hydro_inflows()
    (isempty(library) || isempty(problems)) && return result
    scenarios = Set(Int.(problems.scenario))
    dstart = minimum(DateTime.(problems.dstart))
    dend = maximum(DateTime.(problems.dend))
    window_end = dend + Minute(maximum(Int.(problems.tstep)))
    target_years = (financial_year_start_year(dstart)-1):financial_year_start_year(dend)
    for rows in groupby(library, [:inflow_group, :scenario]; sort = false)
        Int(first(rows.scenario)) in scenarios || continue
        source = _first_hydro_copy(rows, hydro_year)
        isempty(source) && throw(
            ArgumentError(
                "Hydro inflow group $(first(rows.inflow_group)) has no " *
                "$(hydro_year) hydrological year in scenario $(first(rows.scenario)).",
            ),
        )
        source_year = first(source.financial_year_start)
        series = _empty_hydro_inflows()
        for target_year in target_years
            _shift_hydro_year!(series, source, source_year, target_year)
        end
        sort!(series, :date)
        scoped = scope_hydro_inflows(
            _scale_hydro_climate(*, edition, series, climate_scalars),
            problems,
        )
        net && _hydro_net_negative_window!(scoped, dstart, window_end)
        append!(result, scoped)
    end
    return result
end

"""Build one window's annual limits for a single hydrological year: each financial year the
window touches takes the limit of the first financial year holding `hydro_year`, multiplied by
its climate scalar unless `climate_scalars` is `nothing`."""
function _reference_hydro_annual(
    edition::ISPEdition,
    annual::DataFrame,
    problems::DataFrame,
    hydro_year;
    climate_scalars,
)
    result = _empty_hydro_annual_limits()
    (isempty(annual) || isempty(problems)) && return result
    scenarios = Set(Int.(problems.scenario))
    first_year = financial_year_start_year(minimum(DateTime.(problems.dstart)))
    last_year = financial_year_start_year(maximum(DateTime.(problems.dend)))
    for rows in groupby(annual, [:scenario, :constraint]; sort = false)
        Int(first(rows.scenario)) in scenarios || continue
        source = _first_hydro_copy(rows, hydro_year)
        isempty(source) && throw(
            ArgumentError(
                "Hydro constraint $(first(rows.constraint)) has no " *
                "$(hydro_year) hydrological year in scenario $(first(rows.scenario)).",
            ),
        )
        limit = only(eachrow(source))
        for target_year = first_year:last_year
            push!(
                result,
                (
                    source_file = limit.source_file,
                    source_row = limit.source_row,
                    scenario = limit.scenario,
                    constraint = limit.constraint,
                    financial_year_start = target_year,
                    annual_energy_gwh = limit.annual_energy_gwh,
                ),
            )
        end
    end
    return _scale_hydro_climate(*, edition, result, climate_scalars)
end

function _reference_hydro_year(
    hydro_inputs::NamedTuple,
    edition::ISPEdition,
    reference_year::Integer,
)
    get(hydro_inputs, :library, nothing) === nothing && throw(
        ArgumentError(
            "$(_isp_year(edition)) ISP hydro inputs were loaded without reference year $(reference_year).",
        ),
    )
    return _isp_hydro_year_for_reference(edition, reference_year)
end

"""Window inflows of the `:gen` or `:ess` series: the released rolling sequence at `edition`'s
synthetic reference year, otherwise the hydrological year paired with `reference_year`."""
function _hydro_window_inflows(edition, problems, inputs, reference_year, series::Symbol)
    reference_year == _isp_reftrace(edition).reference_year &&
        return scope_hydro_inflows(getproperty(inputs, series), problems)
    hydro_year = _reference_hydro_year(inputs, edition, reference_year)
    return _reference_hydro_inflows(
        edition,
        getproperty(inputs.library, series),
        problems,
        hydro_year;
        net = get(inputs, :net_negative_hydro_inflow, false),
        inputs.climate_scalars,
    )
end

function _generator_hydro_window(edition, problems, inputs, reference_year, snowy)
    inflows = _hydro_window_inflows(edition, problems, inputs, reference_year, :gen)
    annual =
        reference_year == _isp_reftrace(edition).reference_year ?
        scope_hydro_annual(inputs.annual, problems) :
        _reference_hydro_annual(
            edition,
            inputs.library.annual,
            problems,
            _reference_hydro_year(inputs, edition, reference_year);
            inputs.climate_scalars,
        )
    return build_generator_hydro_inflow_schedule(
        problems,
        inputs.assets,
        inflows,
        annual,
        snowy,
    )
end

function _hydro_snowy_representatives(assets::DataFrame)
    snowy = assets[.!ismissing.(assets.snowy_group), :]
    rows = NamedTuple[]
    for file_group in unique(String.(snowy.inflow_group))
        file_assets = snowy[String.(snowy.inflow_group) .== file_group, :]
        representatives = NamedTuple[]
        for group in unique(String.(file_assets.snowy_group))
            group_assets = file_assets[String.(file_assets.snowy_group) .== group, :]
            capacities = Float64.(group_assets.total_capacity_mw)
            maximum(capacities) > 0 ||
                throw(ArgumentError("Snowy group $(group) has zero total capacity"))
            index = argmax(capacities)
            push!(
                representatives,
                (
                    inflow_group = file_group,
                    snowy_group = group,
                    id_gen = Int(group_assets.id_gen[index]),
                    capacity = capacities[index],
                ),
            )
        end
        total_capacity = sum(row.capacity for row in representatives)
        total_capacity > 0 || throw(
            ArgumentError(
                "Snowy inflow group $(file_group) has zero representative capacity",
            ),
        )
        for row in representatives
            push!(rows, merge(row, (partial = row.capacity / total_capacity,)))
        end
    end
    return DataFrame(rows)
end

function _hydro_snowy_group_shares(assets::DataFrame)
    snowy = assets[.!ismissing.(assets.snowy_group), :]
    representatives = _hydro_snowy_representatives(assets)
    partial = Dict(
        (String(row.inflow_group), String(row.snowy_group)) => Float64(row.partial) for
        row in eachrow(representatives)
    )
    shares = Dict{Int,Float64}()
    for row in eachrow(snowy)
        shares[Int(row.id_gen)] =
            partial[(String(row.inflow_group), String(row.snowy_group))]
    end
    return shares
end

function _hydro_append_inflows!(id_gen, scenario, date, value, assets, inflows)
    # An edition may leave a station without an inflow group when its only
    # published quantity is an annual energy limit.
    for group in unique(String.(skipmissing(assets.inflow_group)))
        group_assets = assets[
            [!ismissing(entry) && String(entry) == group for entry in assets.inflow_group],
            :,
        ]
        total_capacity = sum(Float64.(group_assets.total_capacity_mw))
        total_capacity > 0 ||
            throw(ArgumentError("Hydro inflow group $(group) has zero total capacity"))
        group_inflows = inflows[String.(inflows.inflow_group) .== group, :]
        for inflow in eachrow(group_inflows)
            for asset in eachrow(group_assets)
                partial = Float64(asset.total_capacity_mw) / total_capacity
                push!(id_gen, Int(asset.id_gen))
                push!(scenario, Int(inflow.scenario))
                push!(date, DateTime(inflow.date))
                push!(value, Float64(inflow.equivalent_mw) * partial / asset.unit_count)
            end
        end
    end
    return nothing
end

# NOTE: The annual energy limits run by financial year from 1 July, so a calendar-year problem
# sees two limits, and a consumer that budgets energy by calendar year has to split them itself.
"""One row per financial year at 1 July: GWh × 1000 ÷ that year's hours (8,760, or 8,784 when
it holds 29 February), the constant power that uses exactly the limit."""
function _hydro_expand_annual(row_start, values)
    dates = DateTime.(Int.(row_start), 7, 1)
    hours = [Dates.value(date + Year(1) - date) ÷ 3_600_000 for date in dates]
    return dates, Float64.(values) ./ (hours ./ 1000)
end

function _hydro_append_annual!(id_gen, scenario, date, value, assets, limits)
    constrained = assets[.!ismissing.(assets.constraint), :]
    for constraint in unique(String.(constrained.constraint))
        constraint_assets = constrained[String.(constrained.constraint) .== constraint, :]
        total_capacity = sum(Float64.(constraint_assets.total_capacity_mw))
        total_capacity > 0 ||
            throw(ArgumentError("Hydro constraint $(constraint) has zero total capacity"))
        constraint_limits = limits[String.(limits.constraint) .== constraint, :]
        for scenario_id in unique(Int.(constraint_limits.scenario))
            scenario_limits =
                constraint_limits[Int.(constraint_limits.scenario) .== scenario_id, :]
            sort!(scenario_limits, :financial_year_start)
            dates, annual_powers = _hydro_expand_annual(
                scenario_limits.financial_year_start,
                scenario_limits.annual_energy_gwh,
            )
            for asset in eachrow(constraint_assets)
                partial = Float64(asset.total_capacity_mw) / total_capacity
                for index in eachindex(dates)
                    push!(id_gen, Int(asset.id_gen))
                    push!(scenario, scenario_id)
                    push!(date, dates[index])
                    push!(value, annual_powers[index] * partial / asset.unit_count)
                end
            end
        end
    end
    return nothing
end

function _hydro_append_snowy!(
    id_gen,
    scenario,
    date,
    value,
    assets,
    snowy_monthly,
    problem_scenarios,
)
    snowy = assets[.!ismissing.(assets.snowy_group), :]
    isempty(snowy) && return nothing
    _require_columns(snowy, (:dam_share,), "Snowy hydro assets")
    any(ismissing, snowy.dam_share) &&
        throw(ArgumentError("Snowy hydro assets contain a missing dam_share"))
    shares = _hydro_snowy_group_shares(assets)
    for row in eachrow(snowy_monthly)
        for asset in eachrow(snowy)
            share_gen = shares[Int(asset.id_gen)] * Float64(asset.dam_share)
            scenario_ids =
                :scenario in propertynames(snowy_monthly) ? (Int(row.scenario),) :
                problem_scenarios
            for scenario_id in scenario_ids
                push!(id_gen, Int(asset.id_gen))
                push!(scenario, scenario_id)
                push!(date, DateTime(row.date))
                push!(value, Float64(row.value) * share_gen * 1000.0 / asset.unit_count)
            end
        end
    end
    return nothing
end

function build_generator_hydro_inflow_schedule(
    problems::DataFrame,
    assets::DataFrame,
    inflows::DataFrame,
    annual_limits::DataFrame,
    snowy_monthly::DataFrame,
)
    normalized_assets = _hydro_asset_table(assets)
    _require_columns(inflows, _HYDRO_INFLOW_COLUMNS, "hydro inflows")
    any(ismissing, inflows.scenario) &&
        throw(ArgumentError("hydro inflows contain a missing scenario"))
    any(ismissing, inflows.inflow_group) &&
        throw(ArgumentError("hydro inflows contain a missing inflow_group"))
    any(ismissing, inflows.date) &&
        throw(ArgumentError("hydro inflows contain a missing date"))
    normalized_annual = _hydro_annual_table(annual_limits)
    _require_columns(snowy_monthly, (:date, :value), "Snowy monthly inflows")

    id_gen = Int[]
    scenario = Int[]
    date = DateTime[]
    value = Float64[]
    _hydro_append_inflows!(id_gen, scenario, date, value, normalized_assets, inflows)
    _hydro_append_annual!(
        id_gen,
        scenario,
        date,
        value,
        normalized_assets,
        normalized_annual,
    )
    _hydro_append_snowy!(
        id_gen,
        scenario,
        date,
        value,
        normalized_assets,
        snowy_monthly,
        unique(Int.(problems.scenario)),
    )
    raw = _hydro_schedule_dataframe(:id_gen, id_gen, scenario, date, value)
    return _hydro_filter_problems(raw, problems, :id_gen)
end

function _append_hydro_inflow!(
    target::DataFrame,
    rows::DataFrame,
    id_field::Symbol,
    label::AbstractString,
)
    _require_columns(rows, (:id, id_field, :scenario, :date, :value), label)
    next_id = _next_schedule_id(target)
    appended = copy(rows)
    appended.id .= Int.(appended.id) .+ (next_id - 1)
    append!(target, appended; cols = :setequal)
    return nothing
end

append_generator_hydro_inflow!(target::DataFrame, rows::DataFrame) =
    _append_hydro_inflow!(target, rows, :id_gen, "Generator hydro schedule")

function build_ess_hydro_inflow_schedule(
    problems::DataFrame,
    ess_mapping::DataFrame,
    generator_assets::DataFrame,
    snowy_monthly::DataFrame,
)
    _require_columns(ess_mapping, _HYDRO_ESS_COLUMNS, "ESS hydro mapping")
    any(ismissing, ess_mapping.id_ess) &&
        throw(ArgumentError("ESS hydro mapping contains a missing id_ess"))
    any(ismissing, ess_mapping.linked_id_gen) &&
        throw(ArgumentError("ESS hydro mapping contains a missing linked_id_gen"))
    any(ismissing, ess_mapping.dam_share) &&
        throw(ArgumentError("ESS hydro mapping contains a missing dam_share"))
    normalized_assets = _hydro_asset_table(generator_assets)
    _require_columns(snowy_monthly, (:date, :value), "Snowy monthly inflows")
    shares = _hydro_snowy_group_shares(normalized_assets)
    generator_units =
        Dict(Int(row.id_gen) => Int(row.unit_count) for row in eachrow(normalized_assets))
    for row in eachrow(ess_mapping)
        haskey(shares, Int(row.linked_id_gen)) || throw(
            ArgumentError(
                "ESS hydro mapping references generator without a Snowy share: $(row.linked_id_gen)",
            ),
        )
        haskey(generator_units, Int(row.linked_id_gen)) || throw(
            ArgumentError(
                "ESS hydro mapping references unknown generator $(row.linked_id_gen)",
            ),
        )
    end
    id_ess = Int[]
    scenario = Int[]
    date = DateTime[]
    value = Float64[]
    problem_scenarios = unique(Int.(problems.scenario))
    source_has_scenario = :scenario in propertynames(snowy_monthly)
    for group in groupby(ess_mapping, :id_ess)
        id_ess_value = Int(first(group.id_ess))
        linked_ids = unique(Int.(group.linked_id_gen))
        length(linked_ids) == 1 || throw(
            ArgumentError(
                "ESS hydro mapping links id_ess $(id_ess_value) to multiple generators",
            ),
        )
        linked_id_gen = only(linked_ids)
        partial_scale = sum(Float64.(group.dam_share)) * shares[linked_id_gen]
        for source in eachrow(snowy_monthly)
            scenario_ids = source_has_scenario ? (Int(source.scenario),) : problem_scenarios
            for scenario_id in scenario_ids
                push!(id_ess, id_ess_value)
                push!(scenario, scenario_id)
                push!(date, DateTime(source.date))
                push!(
                    value,
                    Float64(source.value) * partial_scale * 1000.0 /
                    generator_units[linked_id_gen],
                )
            end
        end
    end
    raw = _hydro_schedule_dataframe(:id_ess, id_ess, scenario, date, value)
    return _hydro_filter_problems(raw, problems, :id_ess)
end

_hydro_storage_energy_mwh(volume_ml, efficiency) = volume_ml * 1000 * efficiency / 3600

"""Split each trace-fed ESS inflow group's equivalent MW across its units by `emax`."""
function _build_ess_trace_hydro_inflow_schedule(
    problems::DataFrame,
    assets::DataFrame,
    inflows::DataFrame,
    label::AbstractString,
)::DataFrame
    id_ess = Int[]
    scenario = Int[]
    date = DateTime[]
    value = Float64[]
    for group in unique(String.(assets.inflow_group))
        group_assets = assets[String.(assets.inflow_group) .== group, :]
        total_emax = sum(Float64.(group_assets.emax))
        total_emax > 0 || throw(
            ArgumentError("$(label) ESS hydro inflow group $(group) has zero total emax"),
        )
        group_inflows = inflows[String.(inflows.inflow_group) .== group, :]
        for inflow in eachrow(group_inflows)
            for asset in eachrow(group_assets)
                share = Float64(asset.emax) / total_emax
                push!(id_ess, Int(asset.id_ess))
                push!(scenario, Int(inflow.scenario))
                push!(date, DateTime(inflow.date))
                push!(value, Float64(inflow.equivalent_mw) * share)
            end
        end
    end
    raw = _hydro_schedule_dataframe(:id_ess, id_ess, scenario, date, value)
    return _hydro_filter_problems(raw, problems, :id_ess)
end

append_ess_hydro_inflow!(target::DataFrame, rows::DataFrame) =
    _append_hydro_inflow!(target, rows, :id_ess, "ESS hydro schedule")
