"""Shared static DSP and EV DER identity processors."""

"""Build one EV DER identity for every normalized Demand identity, costed at the edition's
DSP `Reliability Response` price in `price_bands`."""
function build_ev_der_identity_rows(demand::AbstractDataFrame, price_bands)::DataFrame
    required = (:output_order, :name, :bus_name)
    _require_columns(demand, required, "EV Demand identities")
    allunique(demand.bus_name) ||
        throw(ArgumentError("EV Demand identities must have unique Bus names."))
    cost_red_per_mwh = Dict(price_bands)["Reliability Response"]
    rows = NamedTuple[]
    for row in eachrow(sort(demand, :output_order))
        push!(
            rows,
            (
                output_order = Int(row.output_order),
                bus_name = String(row.bus_name),
                name = "$(row.name)_EV",
                cost_red_per_mwh = cost_red_per_mwh,
                source_row = missing,
            ),
        )
    end
    return DataFrame(rows)
end

function _finite_value(value, label::AbstractString; allow_missing::Bool = false)
    if value === missing
        allow_missing && return missing
        throw(ArgumentError("$label contains a missing value"))
    end
    value isa Real ||
        throw(ArgumentError("$label contains a non-numeric value: $(repr(value))"))
    result = Float64(value)
    isfinite(result) ||
        throw(ArgumentError("$label contains a non-finite value: $(repr(value))"))
    return result
end

function _unit_fraction(value, label::AbstractString, source_row)
    result = _finite_value(value, label)
    0.0 <= result <= 1.0 || throw(
        ArgumentError("$label must be between zero and one at source row $source_row"),
    )
    return result
end

"""Return one DER band row per `price band => cost_red_per_mwh` pair, in source order.
The Reliability Response band is `DSP_BANDRR`, and each price band `i` is `DSP_BANDi`."""
dsp_der_bands(price_bands)::DataFrame = DataFrame(
    output_order = eachindex(price_bands),
    price_band = first.(price_bands),
    band_key = [
        label == "Reliability Response" ? "DSP_BANDRR" : "DSP_BAND$(order)" for
        (order, (label, _)) in enumerate(price_bands)
    ],
    cost_red_per_mwh = last.(price_bands),
)

"""Return the DER band row of one source price-band label."""
function dsp_band(bands::DataFrame, label::AbstractString)
    index = findfirst(==(label), bands.price_band)
    index === nothing && throw(ArgumentError("Unknown DSP price band $(repr(label))."))
    return bands[index, :]
end

"""Return copied cumulative MW DSP bands with incremental `available_mw` per scenario/region/season/period.
A negative Reliability Response increment becomes zero; any other negative increment is an error."""
function incremental_dsp_availability(rows::DataFrame)::DataFrame
    grouped = Dict{Tuple,Vector{Int}}()
    for row_index in axes(rows, 1)
        group_key = Tuple(
            rows[row_index, column] for column in (:scenario, :region, :season, :period)
        )
        push!(get!(grouped, group_key, Int[]), row_index)
    end

    # A missing band would add its MW to the next band's increment.
    band_orders = sort(unique(rows.band_order))
    available = Vector{Float64}(undef, nrow(rows))
    for (group_key, row_indices) in grouped
        sort(rows.band_order[row_indices]) == band_orders || throw(
            ArgumentError("DSP group $(group_key) does not list each price band once."),
        )
        previous = 0.0
        for row_index in sort(row_indices, by = row_index -> rows[row_index, :band_order])
            raw_value = Float64(rows[row_index, :value])
            incremental = raw_value - previous
            if rows[row_index, :band_key] == "DSP_BANDRR"
                # TODO: Cite the AEMO source for clamping a negative Reliability Response
                # increment to zero. Published Reliability Response totals can sit up to
                # 0.03 MW below the `$7,500+` total after rounding, for example 2024 IASR
                # workbook `DSP!J141:J142` (190.99 then 190.98 MW).
                incremental = max(incremental, 0.0)
            else
                incremental < 0.0 && throw(
                    ArgumentError(
                        "DSP availability produced a negative increment in group $(group_key) " *
                        "at band $(rows[row_index, :band_order])",
                    ),
                )
            end
            available[row_index] = incremental
            previous = raw_value
        end
    end

    output = copy(rows, copycols = true)
    output[!, :available_mw] = available
    return output
end

"""Return the `DSP` DER IDs of `ts` keyed by Demand name without `DEM_` and the
`output_order` of the `bands` name suffix that created them."""
function dsp_der_ids(ts, bands::DataFrame)::DataFrame
    demand_names = Dict(Int(row.id_dem) => String(row.name) for row in eachrow(ts.dem))
    rows = [
        (
            subregion = chopprefix(demand_names[Int(row.id_dem)], "DEM_"),
            band_order = Int(band.output_order),
            id_der = Int(row.id_der),
        ) for row in eachrow(ts.der) if String(row.tech) == "DSP" for
        band in eachrow(bands) if
        String(row.name) == "$(demand_names[Int(row.id_dem)])_$(band.band_key)"
    ]
    return DataFrame(rows)
end

"""Append DSP availability on each region's `allocations` Bus in deterministic
`MOD_DER_PRED_MAX` order. Adapters own edition labels, Bus choices and per-region state dates."""
function populate_dsp_schedule!(
    target::DataFrame,
    availability::DataFrame,
    allocations::DataFrame,
    der_ids::DataFrame,
    dates::DataFrame,
)::Nothing
    # A region without an allocation would otherwise drop its DSP from the schedule.
    issubset(Set(String.(availability.region)), Set(String.(allocations.region))) ||
        throw(ArgumentError("DSP allocations are missing at least one availability region"))
    der_id_by_key = Dict(
        (String(row.subregion), Int(row.band_order)) => Int(row.id_der) for
        row in eachrow(der_ids)
    )
    availability_by_key = Dict(
        (
            Int(row.scenario),
            String(row.region),
            Symbol(row.season),
            String(row.period),
            Int(row.band_order),
        ) => row for row in eachrow(availability)
    )

    next_id = _next_schedule_id(target)
    ordered_dates = sort(collect(eachrow(dates)), by = row -> row.output_order)
    ordered_scenarios = sort(unique(Int.(availability.scenario)))
    band_orders = sort(unique(Int.(availability.band_order)))

    for scenario in ordered_scenarios
        for allocation in eachrow(allocations)
            region = String(allocation.region)
            for date_row in ordered_dates
                String(date_row.region) == region || continue
                for band_order in band_orders
                    availability_key = (
                        scenario,
                        region,
                        date_row.season,
                        String(date_row.period),
                        band_order,
                    )
                    der_key = (String(allocation.subregion), band_order)
                    value = Float64(availability_by_key[availability_key].available_mw)
                    push!(
                        target,
                        (
                            id = next_id,
                            id_der = der_id_by_key[der_key],
                            scenario = scenario,
                            date = date_row.date,
                            value = value,
                        ),
                    )
                    next_id += 1
                end
            end
        end
    end
    return nothing
end

# NOTE: DSP follows the fixed `Summer` (`M1-3,11,12`) and `Not Summer` (`M4-10`) timeslices
# that tag every Region's `DSP Bid Quantity` in the 2024 and 2026 ISP PLEXOS models, so a
# summer label such as "2023-24" starts on 1 November of its first year and a winter label
# such as "2024" on 1 April, in every region. Line ratings and 2026 generator seasonal
# ratings follow the regional Timeslice trace instead.
"""Date the DSP state of each summer and winter label in every one of `regions`, in output
order: summer labels, then winter labels, each label across `regions`."""
function dsp_dates(regions, summer_labels, winter_labels)::DataFrame
    rows = [
        (
            region = String(region),
            period = String(label),
            season = season,
            date = DateTime(parse(Int, first(label, 4)), season == :summer ? 11 : 4, 1),
        ) for (season, labels) in ((:summer, summer_labels), (:winter, winter_labels))
        for label in labels for region in regions
    ]
    dates = DataFrame(rows)
    dates.output_order = 1:nrow(dates)
    return dates
end

"""Filter DSP availability to `scenarios` and states within `[window.dstart, window.dend]`.
When a region has no state starting at `dstart`, carry its latest prior state there.
Filter availability rows without recomputing them."""
function prepare_dsp_window_inputs(
    availability::DataFrame,
    allocations::DataFrame,
    der_ids::DataFrame,
    dates::DataFrame,
    window::NamedTuple;
    scenarios,
)::NamedTuple
    window_start = DateTime(window.dstart)
    window_end = DateTime(window.dend)
    window_dates = DateTime.(dates.date)
    keep = window_start .<= window_dates .<= window_end
    seeds = DataFrame[]
    for region in unique(String.(dates.region))
        rows = findall(==(region), String.(dates.region))
        any(row -> window_dates[row] == window_start, rows) && continue
        earlier = filter(row -> window_dates[row] < window_start, rows)
        isempty(earlier) && continue
        seed = DataFrame(dates[earlier[argmax(window_dates[earlier])], :])
        seed.date = [window_start]
        push!(seeds, seed)
    end
    scoped = sort!(vcat(dates[keep, :], seeds...), [:date, :region])
    selected = Set(Int.(scenarios))
    date_key(row) = (String(row.region), String(row.period), Symbol(row.season))
    date_keys = Set(date_key(row) for row in eachrow(scoped))
    availability_keep = [
        Int(row.scenario) in selected && date_key(row) in date_keys for
        row in eachrow(availability)
    ]
    return (
        availability = availability[availability_keep, :],
        allocations = allocations,
        der_ids = der_ids,
        dates = scoped,
    )
end

const _EV_PROFILE_COLUMNS = (:state, :vehicle_type, :category, :charging_profile, :day_type)
const _EV_NUMBER_COLUMNS =
    (:scenario, :state, :vehicle_type, :category, :financial_year, :number)
const _EV_SHARE_COLUMNS =
    (:scenario, :state, :category, :charging_profile, :financial_year, :share)
const _EV_ALLOCATION_COLUMNS =
    (:scenario, :financial_year, :state, :id_bus, :share, :output_order, :source_row)

"""Return the EV DER ID of every Demand Bus, in Bus order."""
function ev_der_ids(ts)::DataFrame
    der_by_dem =
        Dict(row.id_dem => row.id_der for row in eachrow(ts.der) if row.tech == "EV")
    mapping = Dict(
        row.id_bus => der_by_dem[row.id_dem] for
        row in eachrow(ts.dem) if haskey(der_by_dem, row.id_dem)
    )
    ids = sort(unique(Int.(ts.dem.id_bus)))
    all(id_bus -> haskey(mapping, id_bus), ids) || throw(
        ArgumentError("Static output is missing an EV DER identity for at least one Bus."),
    )
    return DataFrame(id_bus = ids, id_der = [mapping[id_bus] for id_bus in ids])
end

"""Bind already-read EV sources and edition-specific `allocations` to the final EV DER identities."""
bind_ev_inputs(sources::NamedTuple, allocations::DataFrame, ts)::NamedTuple = (
    profiles = sources.profiles,
    vehicle_numbers = sources.vehicle_numbers,
    charging_shares = sources.charging_shares,
    allocations = allocations,
    der_ids = ev_der_ids(ts),
)

# NOTE: The 2023 and 2025 IASR EV workbooks list the same ten vehicle types in their number
# and profile sheets, and the same three categories in `BEV_PHEV_Charge_Type (%)`. This map
# assigns each vehicle type to its charge-type category in both editions.
const EV_VEHICLE_CATEGORY_BY_TYPE = Dict(
    "Articulated Truck" => "Buses and Trucks",
    "Bus" => "Buses and Trucks",
    "Large Light Commercial" => "Commercial",
    "Large Residential" => "Residential",
    "Medium Light Commercial" => "Commercial",
    "Medium Residential" => "Residential",
    "Motorcycle" => "Residential",
    "Rigid Truck" => "Buses and Trucks",
    "Small Light Commercial" => "Commercial",
    "Small Residential" => "Residential",
)

ev_is_blank_cell(value) =
    ismissing(value) || (value isa AbstractString && isempty(strip(value)))
ev_is_singleton_label_row(row) =
    !ev_is_blank_cell(row[1]) && all(ev_is_blank_cell, row[2:end])
ev_singleton_label(row) = strip(String(row[1]))
ev_nonblank_indices(values) = findall(value -> !ev_is_blank_cell(value), values)

function ev_is_blank_row(row)
    return all(ev_is_blank_cell, row)
end

function ev_read_non_empty_rows(workbook::XlsxWorkbook, spec::XlsxSourceSpec)
    raw_sheet = read_xlsx_cells(workbook, spec)
    return [
        collect(raw_sheet[row_index, :]) for
        row_index in axes(raw_sheet, 1) if !ev_is_blank_row(raw_sheet[row_index, :])
    ]
end

function ev_read_non_empty_rows_with_source_rows(
    workbook::XlsxWorkbook,
    spec::XlsxSourceSpec,
)
    raw_sheet = read_xlsx_cells(workbook, spec)
    range_start = match(r"^[A-Za-z]{1,3}(\d+)", something(spec.cell_range, ""))
    first_source_row = range_start === nothing ? 1 : parse(Int, range_start.captures[1])
    return [
        (
            source_row = first_source_row + row_index - 1,
            values = collect(raw_sheet[row_index, :]),
        ) for row_index in axes(raw_sheet, 1) if !ev_is_blank_row(raw_sheet[row_index, :])
    ]
end

function ev_ensure_columns!(
    columns::Dict{Symbol,Vector},
    column_order::Vector{Symbol},
    new_columns::Vector{Symbol},
    factory::Function,
)
    for column in new_columns
        if !haskey(columns, column)
            columns[column] = factory()
            push!(column_order, column)
        end
    end
end

ev_dataframe_from_columns(column_order::Vector{Symbol}, columns::Dict{Symbol,Vector}) =
    DataFrame([column => columns[column] for column in column_order])

function ev_is_state_header_row(row; state_code_by_name)
    return ev_is_singleton_label_row(row) &&
           haskey(state_code_by_name, ev_singleton_label(row))
end

function ev_is_time_header_row(row)
    first_cell_is_blank = ev_is_blank_cell(row[1])
    later_cells = row[2:end]
    has_time_cells = any(value -> !ev_is_blank_cell(value), later_cells)
    all_time_cells = all(value -> ev_is_blank_cell(value) || value isa Time, later_cells)
    return first_cell_is_blank && has_time_cells && all_time_cells
end

function ev_split_profile_label(label::AbstractString)
    pieces = split(strip(label), ","; limit = 2)
    vehicle_type = strip(first(pieces))
    charging_profile = length(pieces) == 2 ? strip(pieces[2]) : ""
    charging_profile = replace(charging_profile, r"\s*-\s*vehicle charging$" => "")
    return vehicle_type, charging_profile
end

ev_time_column_name(value::Time) = Symbol(Dates.format(value, "HH_MM"))

function ev_map_state_name_to_code(state_name::AbstractString; state_code_by_name)
    state_code = get(state_code_by_name, state_name, nothing)
    state_code === nothing &&
        error("State `$state_name` was not found in the EV state map.")
    return state_code
end

function ev_normalize_numbers_state_name(state_name::AbstractString)
    return strip(replace(state_name, r"\s*\(includes ACT\)$" => ""))
end

function ev_is_numbers_header_row(row)
    if ev_is_blank_cell(row[1]) || strip(String(row[1])) != "Vehicle Type"
        return false
    end

    return any(value -> !ev_is_blank_cell(value), row[2:end])
end

function ev_is_year_only_header_row(row)
    if !ev_is_blank_cell(row[1])
        return false
    end

    later_cells = row[2:end]
    has_year_cells = any(value -> !ev_is_blank_cell(value), later_cells)
    all_year_cells = all(
        value ->
            ev_is_blank_cell(value) ||
            (value isa AbstractString && occursin(r"^\d{4}-\d{2}$", strip(value))),
        later_cells,
    )

    return has_year_cells && all_year_cells
end

function ev_parse_year_header(row)
    indices = ev_nonblank_indices(row[2:end])
    labels = [replace(strip(String(row[index+1])), "-" => "_") for index in indices]
    return indices, labels
end

function ev_map_vehicle_type_to_category(vehicle_type::AbstractString)
    category = get(EV_VEHICLE_CATEGORY_BY_TYPE, vehicle_type, nothing)
    category === nothing &&
        error("Vehicle type `$vehicle_type` was not found in EV_VEHICLE_CATEGORY_BY_TYPE.")
    return category
end

function ev_split_charge_type_label(label::AbstractString)
    pieces = split(strip(label), "-"; limit = 2)
    category = strip(first(pieces))
    charging = length(pieces) == 2 ? strip(pieces[2]) : ""
    return category, charging
end

function ev_melt_year_columns_dataframe(
    df::DataFrame,
    id_columns::Vector{Symbol},
    value_name::Symbol;
    row_filter::Union{Nothing,Function} = nothing,
)
    year_columns = filter(name -> occursin(r"^\d{4}_\d{2}$", String(name)), names(df))
    long_df = stack(df, year_columns; variable_name = :year, value_name = value_name)
    long_df.year = String.(long_df.year)

    if !isnothing(row_filter)
        long_df = filter(row_filter, long_df)
    end

    return long_df[:, [id_columns..., :year, value_name]]
end

function ev_build_bev_phev_profile_dataframe(
    workbook::XlsxWorkbook,
    source_spec::XlsxSourceSpec;
    day_type::AbstractString,
    state_code_by_name,
)
    sheet_name = source_spec.worksheet
    non_empty_rows = ev_read_non_empty_rows_with_source_rows(workbook, source_spec)

    current_state = nothing
    profile_time_indices = Int[]
    profile_time_columns = Symbol[]
    column_order = Symbol[:state, :vehicle_type, :charging_profile, :day_type, :source_row]
    columns = Dict{Symbol,Vector}(
        :state => String[],
        :vehicle_type => String[],
        :charging_profile => String[],
        :day_type => String[],
        :source_row => Int[],
    )

    for source in non_empty_rows
        row = source.values
        if ev_is_state_header_row(row; state_code_by_name)
            current_state =
                ev_map_state_name_to_code(ev_singleton_label(row); state_code_by_name)
            continue
        end

        if ev_is_time_header_row(row)
            profile_time_indices = ev_nonblank_indices(row[2:end])
            profile_time_columns =
                [ev_time_column_name(row[index+1]) for index in profile_time_indices]
            isempty(profile_time_indices) &&
                error("No half-hour columns were found in sheet `$sheet_name`.")
            ev_ensure_columns!(
                columns,
                column_order,
                profile_time_columns,
                () -> Vector{Union{Missing,Float64}}(),
            )
            continue
        end

        if current_state === nothing ||
           isempty(profile_time_indices) ||
           ev_is_blank_cell(row[1])
            continue
        end

        vehicle_type, charging_profile = ev_split_profile_label(strip(String(row[1])))
        push!(columns[:state], current_state)
        push!(columns[:vehicle_type], vehicle_type)
        push!(columns[:charging_profile], charging_profile)
        push!(columns[:day_type], day_type)
        push!(columns[:source_row], source.source_row)

        for (relative_index, time_column) in zip(profile_time_indices, profile_time_columns)
            value = row[relative_index+1]
            push!(columns[time_column], ismissing(value) ? missing : Float64(value))
        end
    end

    return ev_dataframe_from_columns(column_order, columns)
end

function ev_build_vehicle_numbers_dataframe(
    workbook::XlsxWorkbook,
    source_spec::XlsxSourceSpec;
    scenario_id_by_name,
    state_code_by_name,
    value_type::Type = Int,
    value_transform::Function = value -> Int(round(Float64(value))),
)
    sheet_name = source_spec.worksheet
    non_empty_rows = ev_read_non_empty_rows_with_source_rows(workbook, source_spec)

    current_scenario = nothing
    current_state = nothing
    year_indices = Int[]
    year_columns = Symbol[]
    column_order = Symbol[:scenario, :state, :vehicle_type, :category, :source_row]
    columns = Dict{Symbol,Vector}(
        :scenario => Int[],
        :state => String[],
        :vehicle_type => String[],
        :category => String[],
        :source_row => Int[],
    )

    for source in non_empty_rows
        row = source.values
        if ev_is_singleton_label_row(row)
            label = ev_singleton_label(row)

            if haskey(scenario_id_by_name, label)
                current_scenario = scenario_id_by_name[label]
                current_state = nothing
                continue
            end

            normalized_state_name = ev_normalize_numbers_state_name(label)
            if haskey(state_code_by_name, normalized_state_name)
                current_state =
                    ev_map_state_name_to_code(normalized_state_name; state_code_by_name)
            end

            continue
        end

        if ev_is_numbers_header_row(row)
            year_indices, year_labels = ev_parse_year_header(row)
            year_columns = Symbol.(year_labels)
            ev_ensure_columns!(columns, column_order, year_columns, () -> value_type[])
            continue
        end

        if current_scenario === nothing ||
           current_state === nothing ||
           isempty(year_indices) ||
           ev_is_blank_cell(row[1])
            continue
        end

        vehicle_type = strip(String(row[1]))
        category = ev_map_vehicle_type_to_category(vehicle_type)
        push!(columns[:scenario], current_scenario)
        push!(columns[:state], current_state)
        push!(columns[:vehicle_type], vehicle_type)
        push!(columns[:category], category)
        push!(columns[:source_row], source.source_row)

        for (relative_index, year_column) in zip(year_indices, year_columns)
            value = row[relative_index+1]
            push!(columns[year_column], value_transform(value))
        end
    end

    return ev_dataframe_from_columns(column_order, columns)
end

function ev_melt_vehicle_numbers_dataframe(df::DataFrame, number_column::Symbol)
    id_columns = [:scenario, :state, :vehicle_type, :category]
    :source_row in propertynames(df) && push!(id_columns, :source_row)
    return ev_melt_year_columns_dataframe(df, id_columns, number_column)
end

function ev_build_bev_phev_charge_type_dataframe(
    workbook::XlsxWorkbook,
    source_spec::XlsxSourceSpec;
    scenario_id_by_name,
    state_code_by_name,
)
    non_empty_rows = ev_read_non_empty_rows_with_source_rows(workbook, source_spec)

    current_state = nothing
    current_scenario = nothing
    year_indices = Int[]
    year_labels = String[]
    columns = Dict{Symbol,Vector}(
        :state => String[],
        :scenario => Int[],
        :category => String[],
        :charging => String[],
        :year => String[],
        :share => Float64[],
        :source_row => Int[],
    )

    for source in non_empty_rows
        row = source.values
        if ev_is_singleton_label_row(row)
            label = ev_singleton_label(row)
            normalized_state_name = ev_normalize_numbers_state_name(label)

            if haskey(state_code_by_name, normalized_state_name)
                current_state =
                    ev_map_state_name_to_code(normalized_state_name; state_code_by_name)
                continue
            end

            if haskey(scenario_id_by_name, label)
                current_scenario = scenario_id_by_name[label]
            end

            continue
        end

        if ev_is_year_only_header_row(row)
            year_indices, year_labels = ev_parse_year_header(row)
            continue
        end

        if current_state === nothing ||
           current_scenario === nothing ||
           isempty(year_indices) ||
           ev_is_blank_cell(row[1])
            continue
        end

        category, charging = ev_split_charge_type_label(String(row[1]))

        for (relative_index, year_label) in zip(year_indices, year_labels)
            value = row[relative_index+1]
            push!(columns[:state], current_state)
            push!(columns[:scenario], current_scenario)
            push!(columns[:category], category)
            push!(columns[:charging], charging)
            push!(columns[:year], year_label)
            push!(columns[:share], Float64(value))
            push!(columns[:source_row], source.source_row)
        end
    end

    return DataFrame([
        :state => columns[:state],
        :scenario => columns[:scenario],
        :category => columns[:category],
        :charging => columns[:charging],
        :year => columns[:year],
        :share => columns[:share],
        :source_row => columns[:source_row],
    ])
end

"""Return the start year of `"2024-25"`/`"2024_25"`-style EV labels; reject non-consecutive second years."""
ev_financial_year(label::AbstractString)::Int =
    year(financial_year_bounds(replace(strip(label), '_' => '-')).start)

"""
Normalise BEV/PHEV half-hour charging profiles from `(day_type, spec)` source tables. A profile
row with any empty half-hour is an error.
"""
function ev_profiles(workbook, source_tables; state_code_by_name)::DataFrame
    rows = NamedTuple[]
    seen = Set{Tuple}()
    for (day_type, spec) in source_tables
        table = ev_build_bev_phev_profile_dataframe(
            workbook,
            spec;
            day_type = String(day_type),
            state_code_by_name,
        )
        _require_columns(table, _EV_SOURCE_HALF_HOUR_COLUMNS, "EV profile source")
        for row in eachrow(table)
            raw_values = [row[column] for column in _EV_SOURCE_HALF_HOUR_COLUMNS]
            any(ismissing, raw_values) && throw(
                ArgumentError(
                    "EV profile has an empty half-hour at source row $(row.source_row).",
                ),
            )
            key = (
                String(row.state),
                String(row.vehicle_type),
                String(row.charging_profile),
                day_type,
            )
            key in seen && throw(ArgumentError("EV profiles contain duplicate key $(key)."))
            push!(seen, key)
            push!(
                rows,
                merge(
                    (
                        state = String(row.state),
                        vehicle_type = String(row.vehicle_type),
                        category = ev_map_vehicle_type_to_category(
                            String(row.vehicle_type),
                        ),
                        charging_profile = String(row.charging_profile),
                        day_type = day_type,
                        source_row = Int(row.source_row),
                    ),
                    NamedTuple{_NORMALIZED_HALF_HOUR_COLUMNS}(Tuple(Float64.(raw_values))),
                ),
            )
        end
    end
    return DataFrame(rows)
end

"""Normalise vehicle counts from `(spec, value_column)` source tables, skipping empty cells."""
function ev_vehicle_numbers(
    workbook,
    source_tables;
    scenario_id_by_name,
    state_code_by_name,
)::DataFrame
    rows = NamedTuple[]
    for (spec, value_column) in source_tables
        table = ev_melt_vehicle_numbers_dataframe(
            ev_build_vehicle_numbers_dataframe(
                workbook,
                spec;
                scenario_id_by_name,
                state_code_by_name,
            ),
            value_column,
        )
        for row in eachrow(table)
            value = row[value_column]
            value === missing && continue
            push!(
                rows,
                (
                    scenario = Int(row.scenario),
                    state = String(row.state),
                    vehicle_type = String(row.vehicle_type),
                    category = String(row.category),
                    financial_year = ev_financial_year(String(row.year)),
                    number = Float64(value),
                    source_row = Int(row.source_row),
                ),
            )
        end
    end
    return DataFrame(rows)
end

"""Normalise BEV/PHEV charging-type shares, which must be unique and lie in [0, 1]."""
function ev_charging_shares(
    workbook,
    spec;
    scenario_id_by_name,
    state_code_by_name,
)::DataFrame
    table = ev_build_bev_phev_charge_type_dataframe(
        workbook,
        spec;
        scenario_id_by_name,
        state_code_by_name,
    )
    rows = NamedTuple[]
    seen = Set{Tuple}()
    for row in eachrow(table)
        key = (
            Int(row.scenario),
            String(row.state),
            String(row.category),
            String(row.charging),
            ev_financial_year(String(row.year)),
        )
        key in seen &&
            throw(ArgumentError("EV charging shares contain duplicate key $(key)."))
        push!(seen, key)
        share = Float64(row.share)
        isfinite(share) && 0.0 <= share <= 1.0 || throw(
            ArgumentError(
                "EV charging share is outside [0, 1] at source row $(row.source_row).",
            ),
        )
        push!(
            rows,
            (
                scenario = key[1],
                state = key[2],
                category = key[3],
                charging_profile = key[4],
                financial_year = key[5],
                share = share,
                source_row = Int(row.source_row),
            ),
        )
    end
    return DataFrame(rows)
end

function _ev_problem_dates(problems::DataFrame; tstep::Integer = 30)
    tstep in (30, 60) || throw(ArgumentError("EV schedule tstep must be 30 or 60 minutes"))
    _require_columns(problems, (:scenario, :dstart, :dend), "EV problems")
    isempty(problems) && return DateTime[], Int[], Int[]
    starts = DateTime.(problems.dstart)
    ends = DateTime.(problems.dend)
    any(ismissing, problems.scenario) &&
        throw(ArgumentError("EV problems contain a missing scenario"))
    any(ismissing, problems.dstart) &&
        throw(ArgumentError("EV problems contain a missing dstart"))
    any(ismissing, problems.dend) &&
        throw(ArgumentError("EV problems contain a missing dend"))
    all(starts .<= ends) ||
        throw(ArgumentError("EV problems contain a reversed date range"))
    all_times = collect(minimum(starts):Minute(tstep):maximum(ends))
    scenarios = sort(unique(Int.(problems.scenario)))
    financial_years = sort(
        unique(
            vcat(
                [financial_year_start_year(value) for value in starts],
                [financial_year_start_year(value) for value in ends],
            ),
        ),
    )
    return all_times, scenarios, financial_years
end

function _ev_profile_values(row, label::AbstractString)
    values = Vector{Float64}(undef, length(_NORMALIZED_HALF_HOUR_COLUMNS))
    for (index, column) in enumerate(_NORMALIZED_HALF_HOUR_COLUMNS)
        values[index] = _finite_value(getproperty(row, column), "$label $(column)")
    end
    return values
end

"""Build source-independent EV schedules from normalised profiles, vehicle counts, charging shares, subregional allocations and DER IDs.
Return `MOD_DER_PRED_MAX` rows with IDs starting at one; default `tstep=30` keeps half-hour values, `tstep=60` averages adjacent pairs."""
function build_ev_der_schedule(
    problems::DataFrame,
    profiles::DataFrame,
    vehicle_numbers::DataFrame,
    charging_shares::DataFrame,
    subregional_allocation::DataFrame,
    der_ids::DataFrame;
    tstep::Integer = 30,
)::DataFrame
    _require_columns(
        profiles,
        (_EV_PROFILE_COLUMNS..., :source_row, _NORMALIZED_HALF_HOUR_COLUMNS...),
        "EV profiles",
    )
    _require_columns(vehicle_numbers, _EV_NUMBER_COLUMNS, "EV vehicle numbers")
    _require_columns(charging_shares, _EV_SHARE_COLUMNS, "EV charging shares")
    _require_columns(
        subregional_allocation,
        _EV_ALLOCATION_COLUMNS,
        "EV subregional allocation",
    )
    _require_columns(der_ids, (:id_bus, :id_der), "EV DER IDs")

    all_times, scenario_ids, financial_years = _ev_problem_dates(problems; tstep)
    empty_schedule() = schema_to_dataframe(MOD_DER_PRED_MAX)
    isempty(all_times) && return empty_schedule()
    isempty(profiles) && return empty_schedule()
    intervals_per_day = 1440 ÷ tstep

    numbers_by_key = Dict{Tuple,Float64}()
    for row in eachrow(vehicle_numbers)
        key = (
            Int(row.scenario),
            String(row.state),
            String(row.vehicle_type),
            String(row.category),
            Int(row.financial_year),
        )
        value = _finite_value(row.number, "EV vehicle number")
        numbers_by_key[key] = get(numbers_by_key, key, 0.0) + value
    end

    shares_by_key = Dict{Tuple,Float64}()
    for row in eachrow(charging_shares)
        key = (
            Int(row.scenario),
            String(row.state),
            String(row.category),
            String(row.charging_profile),
            Int(row.financial_year),
        )
        haskey(shares_by_key, key) &&
            throw(ArgumentError("EV charging shares contain a duplicate key $(key)"))
        share = _unit_fraction(row.share, "EV charging share", row.source_row)
        shares_by_key[key] = share
    end

    der_id_by_bus = Dict{Int,Int}()
    for row in eachrow(der_ids)
        id_bus = Int(row.id_bus)
        haskey(der_id_by_bus, id_bus) &&
            throw(ArgumentError("EV DER IDs contain a duplicate bus id $(id_bus)"))
        der_id_by_bus[id_bus] = Int(row.id_der)
    end

    allocation_groups = Dict{Tuple,Vector{DataFrameRow}}()
    allocation_keys = Set{Tuple}()
    for row in eachrow(subregional_allocation)
        scenario = Int(row.scenario)
        financial_year = Int(row.financial_year)
        state = String(row.state)
        id_bus = Int(row.id_bus)
        key = (scenario, financial_year, state, id_bus)
        key in allocation_keys &&
            throw(ArgumentError("EV allocations contain a duplicate key $(key)"))
        push!(allocation_keys, key)
        share = _unit_fraction(row.share, "EV allocation share", row.source_row)
        push!(
            get!(allocation_groups, (scenario, financial_year, state), DataFrameRow[]),
            row,
        )
    end
    for (group_key, rows) in allocation_groups
        isapprox(sum(Float64(row.share) for row in rows), 1.0; atol = _RATIO_TOLERANCE) ||
            throw(ArgumentError("EV allocation shares for $(group_key) must sum to one"))
    end

    profile_indices = sort(
        collect(axes(profiles, 1)),
        by = index -> (
            String(profiles[index, :state]),
            String(profiles[index, :vehicle_type]),
            String(profiles[index, :category]),
            String(profiles[index, :charging_profile]),
            Symbol(profiles[index, :day_type]),
            profiles[index, :source_row] === missing ? index :
            Int(profiles[index, :source_row]),
        ),
    )
    state_profiles = Dict{Tuple,Vector{Float64}}()
    active_states = Set{Tuple}()
    for index in profile_indices
        profile = profiles[index, :]
        day_type = Symbol(profile.day_type)
        day_type in (:weekday, :weekend) ||
            throw(ArgumentError("EV profile day_type must be :weekday or :weekend"))
        values = _ev_profile_values(profile, "EV profile source row $(profile.source_row)")
        state = String(profile.state)
        vehicle_type = String(profile.vehicle_type)
        category = String(profile.category)
        charging_profile = String(profile.charging_profile)
        for scenario in scenario_ids, financial_year in financial_years
            number_key = (scenario, state, vehicle_type, category, financial_year)
            haskey(numbers_by_key, number_key) || continue
            push!(active_states, (scenario, financial_year, state))
            share_key = (scenario, state, category, charging_profile, financial_year)
            share = get(shares_by_key, share_key, 0.0)
            weight = numbers_by_key[number_key] * share
            profile_key = (scenario, financial_year, state, day_type)
            weighted = get!(state_profiles, profile_key, zeros(Float64, intervals_per_day))
            if tstep == 30
                for interval_index in eachindex(values)
                    weighted[interval_index] += values[interval_index] * weight
                end
            else
                for hour_index = 1:24
                    first_half_hour = values[2*hour_index-1] * weight
                    second_half_hour = values[2*hour_index] * weight
                    weighted[hour_index] += (first_half_hour + second_half_hour) / 2
                end
            end
        end
    end

    for active_key in active_states
        haskey(allocation_groups, active_key) || throw(
            ArgumentError(
                "EV allocations are missing scenario/FY/state group $(active_key)",
            ),
        )
    end

    result =
        DataFrame(id_der = Int[], scenario = Int[], date = DateTime[], value = Float64[])
    zero_profile = zeros(Float64, intervals_per_day)
    schedule_slots = [
        (hour(date) * 60 + minute(date)) ÷ tstep +
        1 +
        (dayofweek(date) <= 5 ? 0 : intervals_per_day) for date in all_times
    ]
    ordered_active = sort(collect(active_states))
    for (scenario, financial_year, state) in ordered_active
        first_interval = searchsortedfirst(all_times, DateTime(financial_year, 7, 1))
        next_year = searchsortedfirst(all_times, DateTime(financial_year + 1, 7, 1))
        first_interval == next_year && continue
        intervals = first_interval:(next_year-1)
        dates = view(all_times, intervals)
        slots = view(schedule_slots, intervals)
        profiles_by_day_type = vcat(
            get(state_profiles, (scenario, financial_year, state, :weekday), zero_profile),
            get(state_profiles, (scenario, financial_year, state, :weekend), zero_profile),
        )
        allocations = sort(
            allocation_groups[(scenario, financial_year, state)],
            by = row -> (row.output_order, row.id_bus),
        )
        for allocation in allocations
            id_bus = Int(allocation.id_bus)
            haskey(der_id_by_bus, id_bus) ||
                throw(ArgumentError("Missing EV DER mapping for bus id $(id_bus)"))
            share = Float64(allocation.share)
            predictions = round.(profiles_by_day_type ./ 1e3 .* share; digits = 3)
            append!(
                result,
                (
                    id_der = fill(der_id_by_bus[id_bus], length(intervals)),
                    scenario = fill(scenario, length(intervals)),
                    date = dates,
                    value = predictions[slots],
                ),
            )
        end
    end

    sort!(result, [:id_der, :scenario, :date])
    insertcols!(result, 1, :id => (1:nrow(result)))
    return result
end

"""Append normalized EV DER schedule rows with an offset from the target ID."""
function append_ev_der_schedule!(target::DataFrame, rows::DataFrame)::Nothing
    _require_columns(rows, (:id, :id_der, :scenario, :date, :value), "EV schedule")
    _require_columns(target, (:id, :id_der, :scenario, :date, :value), "DER schedule")
    next_id = _next_schedule_id(target)
    append!(
        target,
        (
            id = range(next_id; length = nrow(rows)),
            id_der = Int.(rows.id_der),
            scenario = Int.(rows.scenario),
            date = DateTime.(rows.date),
            value = [_finite_value(value, "EV schedule value") for value in rows.value],
        ),
    )
    return nothing
end

function _append_der_identity!(target, id_der, name, der_type, id_dem, cost_red_per_mwh)
    push!(
        target,
        [
            id_der,
            name,
            der_type,
            id_dem,
            true,
            false,
            0.0,
            true,
            0.0,
            Float64(cost_red_per_mwh),
            1,
        ],
    )
    return nothing
end

function populate_dsp_der_identities!(
    target::DataFrame,
    demand::DataFrame,
    bands::DataFrame,
    ids::AbstractDict,
)::Dict{Tuple{Int,String},Int}
    existing_names = Set(String.(target.name))
    der_ids = Dict{Tuple{Int,String},Int}()

    for row in eachrow(demand)
        Bool(row.controllable) || continue
        id_dem = Int(row.id_dem)
        for band in eachrow(bands)
            band_key = String(band.band_key)
            key = (id_dem, band_key)
            haskey(der_ids, key) && throw(ArgumentError("Duplicate DSP DER key $(key)."))
            der_name = "$(row.name)_$(band.band_key)"
            der_name in existing_names &&
                throw(ArgumentError("Duplicate DER name $(der_name)."))
            _append_der_identity!(
                target,
                ids[der_name],
                der_name,
                "DSP",
                id_dem,
                band.cost_red_per_mwh,
            )
            der_ids[key] = ids[der_name]
            push!(existing_names, der_name)
        end
    end
    return der_ids
end

function populate_ev_der_identities!(
    target::DataFrame,
    demand::DataFrame,
    bus_ids::AbstractDict{<:AbstractString,<:Integer},
    rows::DataFrame,
    ids::AbstractDict,
)::Dict{String,Int}
    isempty(rows) && return Dict{String,Int}()
    allunique(rows.output_order) ||
        throw(ArgumentError("EV output_order values must be unique."))
    allunique(rows.bus_name) || throw(ArgumentError("EV bus names must be unique."))
    allunique(rows.name) || throw(ArgumentError("EV DER names must be unique."))

    demand_by_bus = Dict{Int,Tuple{Int,String}}()
    for row in eachrow(demand)
        id_bus = Int(row.id_bus)
        haskey(demand_by_bus, id_bus) &&
            throw(ArgumentError("Demand rows contain duplicate bus id $(id_bus)."))
        demand_by_bus[id_bus] = (Int(row.id_dem), String(row.name))
    end

    existing_names = Set(String.(target.name))
    der_ids = Dict{String,Int}()
    for row in eachrow(sort(rows, :output_order))
        bus_name = String(row.bus_name)
        haskey(bus_ids, bus_name) || throw(
            ArgumentError(
                "EV row $(row.name) references missing bus $(bus_name) at source row $(row.source_row).",
            ),
        )
        id_bus = Int(bus_ids[bus_name])
        haskey(demand_by_bus, id_bus) || throw(
            ArgumentError(
                "EV row $(row.name) has no matching demand for bus $(bus_name) at source row $(row.source_row).",
            ),
        )
        der_name = String(row.name)
        der_name in existing_names &&
            throw(ArgumentError("Duplicate DER name $(der_name)."))
        demand_id = demand_by_bus[id_bus][1]
        _append_der_identity!(
            target,
            ids[der_name],
            der_name,
            "EV",
            demand_id,
            row.cost_red_per_mwh,
        )
        der_ids[bus_name] = ids[der_name]
        push!(existing_names, der_name)
    end
    return der_ids
end
