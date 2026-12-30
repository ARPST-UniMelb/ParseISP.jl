const ISP24_EV_SCENARIO_ID_BY_NAME = Dict(
    scenario_name => scenario_id for
    (scenario_name, scenario_id) in ISP24_SCENARIO_ID_BY_NAME
)
const ISP24_EV_STATE_CODE_BY_NAME =
    Dict(state_name => state_code for (state_code, state_name) in NAME_BY_AREA)

function ev_build_subregional_demand_allocation_dataframe(
    inputs_workbook::ISP2024InputsWorkbook;
    source_spec::XlsxSourceSpec = EV_2024_SUBREGIONAL_DEMAND_ALLOCATION_SOURCE,
)
    non_empty_rows = ev_read_non_empty_rows(inputs_workbook, source_spec)

    current_scenario = nothing
    current_state = nothing
    year_indices = Int[]
    year_columns = Symbol[]
    column_order = Symbol[:state, :subregion, :scenario]
    columns =
        Dict{Symbol,Vector}(:state => String[], :subregion => String[], :scenario => Int[])

    for row in non_empty_rows
        if ev_is_singleton_label_row(row)
            label = ev_singleton_label(row)
            if haskey(ISP24_EV_SCENARIO_ID_BY_NAME, label)
                current_scenario = ISP24_EV_SCENARIO_ID_BY_NAME[label]
            end
            continue
        end

        if ev_is_year_only_header_row(row)
            year_indices, year_labels = ev_parse_year_header(row)
            year_columns = Symbol.(year_labels)
            ev_ensure_columns!(columns, column_order, year_columns, () -> Float64[])
            continue
        end

        if ev_is_blank_cell(row[1]) || current_scenario === nothing || isempty(year_indices)
            continue
        end

        label = strip(String(row[1]))
        subregion = subregion_code(label)

        if haskey(NAME_BY_AREA, subregion)
            current_state = ev_map_state_name_to_code(
                NAME_BY_AREA[subregion];
                state_code_by_name = ISP24_EV_STATE_CODE_BY_NAME,
            )
        end

        current_state === nothing &&
            error("Could not determine state for subregional label `$label`.")

        push!(columns[:state], current_state)
        push!(columns[:subregion], subregion)
        push!(columns[:scenario], current_scenario)

        for (relative_index, year_column) in zip(year_indices, year_columns)
            value = row[relative_index+1]
            push!(columns[year_column], Float64(value))
        end
    end

    return ev_dataframe_from_columns(column_order, columns)
end

function ev_melt_subregional_demand_allocation_dataframe(df::DataFrame)
    return ev_melt_year_columns_dataframe(
        df,
        [:state, :subregion, :scenario],
        :share;
        # Drop multi-subregion (QLD, NSW, SA) state-total summary rows to avoid
        # double-counting, while keeping single-subregion TAS and VIC.
        row_filter = row ->
            !(row.state == row.subregion && row.share == 1.0 && row.state ∉ ("TAS", "VIC")),
    )
end

function ev_assign_subregional_bus_ids!(subregional_df::DataFrame, ts)
    bus_id_by_name = Dict(row.name => row.id_bus for row in eachrow(ts.bus))
    missing_subregions = unique(
        filter(subregion -> !haskey(bus_id_by_name, subregion), subregional_df.subregion),
    )

    isempty(missing_subregions) || error(
        "No matching bus found for subregions: $(join(string.(missing_subregions), ", ")).",
    )

    subregional_df.id_bus =
        [bus_id_by_name[subregion] for subregion in subregional_df.subregion]
    return subregional_df
end

function _isp2024_ev_allocation_source(inputs_workbook::ISP2024InputsWorkbook)::DataFrame
    return ev_melt_subregional_demand_allocation_dataframe(
        ev_build_subregional_demand_allocation_dataframe(
            inputs_workbook;
            source_spec = EV_2024_SUBREGIONAL_DEMAND_ALLOCATION_SOURCE,
        ),
    )
end

function _isp2024_ev_allocations(source::DataFrame, ts)::DataFrame
    table = copy(source)
    ev_assign_subregional_bus_ids!(table, ts)
    rows = NamedTuple[]
    for (source_row, row) in enumerate(eachrow(table))
        push!(
            rows,
            (
                scenario = Int(row.scenario),
                financial_year = ev_financial_year(String(row.year)),
                state = String(row.state),
                id_bus = Int(row.id_bus),
                share = Float64(row.share),
                output_order = source_row,
                source_row = source_row,
            ),
        )
    end
    return DataFrame(rows)
end

# NOTE: EV demand reduction contains the four static charging types only, as AEMO's regional `EV`
# trace does in the 2026 ISP. The workbook's Vehicle to Grid and Vehicle to Home profiles are the
# energy that these cars use for driving, not the energy that they later discharge
# (`BEV_PHEV_Profile_kW (Weekday)`, `B4`). The hours of these two profiles are only indicative, and
# Vehicle to Grid charging does "not have static time of day profiles" (`B5`).
# `VPP_CER_<subregion>` includes the batteries of Vehicle to Grid cars, not their driving energy.
# NOTE: The 2024 ISP demand traces that ParseISP reads have no `EV` component, so the workbook's
# indicative profiles stay in use, without monthly changes or network losses.
_isp2024_ev_profiles(ev::ISP2024EVWorkbook)::DataFrame = filter!(
    :charging_profile => !in(("Vehicle to Grid", "Vehicle to Home")),
    ev_profiles(
        ev,
        (
            (:weekend, EV_2024_BEV_PHEV_PROFILE_WEEKEND_SOURCE),
            (:weekday, EV_2024_BEV_PHEV_PROFILE_WEEKDAY_SOURCE),
        );
        state_code_by_name = ISP24_EV_STATE_CODE_BY_NAME,
    ),
)

_isp2024_ev_vehicle_numbers(ev::ISP2024EVWorkbook)::DataFrame = ev_vehicle_numbers(
    ev,
    (
        (EV_2024_BEV_NUMBERS_SOURCE, :number_bev),
        (EV_2024_PHEV_NUMBERS_SOURCE, :number_phev),
    );
    scenario_id_by_name = ISP24_EV_SCENARIO_ID_BY_NAME,
    state_code_by_name = ISP24_EV_STATE_CODE_BY_NAME,
)

_isp2024_ev_charging_shares(ev::ISP2024EVWorkbook)::DataFrame = ev_charging_shares(
    ev,
    EV_2024_BEV_PHEV_CHARGE_TYPE_SOURCE;
    scenario_id_by_name = ISP24_EV_SCENARIO_ID_BY_NAME,
    state_code_by_name = ISP24_EV_STATE_CODE_BY_NAME,
)

"""Read the EV workbook once and build 2024 ISP EV inputs before static identities exist.
`inputs_workbook` is the shared inputs-workbook read."""
function _build_isp2024_ev_inputs(
    paths::NamedTuple,
    inputs_workbook::ISP2024InputsWorkbook,
)::NamedTuple
    ev = read_isp2024_ev_workbook(paths.ev_workbook)
    return (
        profiles = _isp2024_ev_profiles(ev),
        vehicle_numbers = _isp2024_ev_vehicle_numbers(ev),
        charging_shares = _isp2024_ev_charging_shares(ev),
        allocation_source = _isp2024_ev_allocation_source(inputs_workbook),
    )
end

_isp_bind_ev_inputs(::ISP24, sources::NamedTuple, ts)::NamedTuple =
    bind_ev_inputs(sources, _isp2024_ev_allocations(sources.allocation_source, ts), ts)

_populate_isp_ev_der_schedule!(
    ::ISP24,
    target::DataFrame,
    problems::DataFrame,
    ev::NamedTuple,
    tstep::Integer,
) = append_ev_der_schedule!(
    target,
    build_ev_der_schedule(
        problems,
        ev.profiles,
        ev.vehicle_numbers,
        ev.charging_shares,
        ev.allocations,
        ev.der_ids;
        tstep,
    ),
)
