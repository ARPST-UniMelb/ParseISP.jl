const ISP26_EV_SCENARIO_ID_BY_NAME =
    Dict(scenario.label => scenario.id for scenario in ISP26_SCENARIOS)
#! format: off
const ISP26_EV_STATE_CODE_BY_NAME = Dict(
    "Queensland"       => "QLD",
    "New South Wales"  => "NSW",
    "Victoria"         => "VIC",
    "Tasmania"         => "TAS",
    "South Australia"  => "SA",
    "WEM"              => "WEM",
)
#! format: on
const _ISP26_EV_SUBREGIONAL_COLUMNS = [:Region, :Subregion, :Scenario]
const _ISP26_EV_SUBREGIONAL_FINANCIAL_YEAR_COLUMNS =
    Symbol.([_ISP26_EV_SUBREGIONAL_FINANCIAL_YEARS...])

"""Read an EV worksheet as a named table and retain its Excel data-row numbers."""
function _read_isp2026_ev_table(
    inputs_workbook::ISP2026InputsWorkbook,
    spec::XlsxSourceSpec,
)
    table = read_xlsx_with_header(inputs_workbook, spec)
    first_source_row = _isp_cell_range_start_row(something(spec.cell_range, "")) + 1
    insertcols!(
        table,
        1,
        :source_row => collect(first_source_row:(nrow(table)+first_source_row-1)),
    )
    data_columns = setdiff(propertynames(table), (:source_row,))
    keep = [
        any(_isp_present(table[row, column]) for column in data_columns) for
        row = 1:nrow(table)
    ]
    return table[keep, :]
end

read_isp2026_ev_subregional_energy(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_ev_table(
        inputs_workbook,
        source_spec(:isp2026_ev_subregional_energy, 2026),
    )

read_isp2026_ev_v2g_capacity(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_ev_table(inputs_workbook, source_spec(:isp2026_ev_v2g_capacity, 2026))

read_isp2026_ev_v2g_depth(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_ev_table(inputs_workbook, source_spec(:isp2026_ev_v2g_depth, 2026))

function _isp2026_ev_text(value, field::Symbol, row::Integer)
    value === missing &&
        throw(ArgumentError("2026 ISP EV $(field) is missing at source row $(row)."))
    text = strip(String(value))
    isempty(text) &&
        throw(ArgumentError("2026 ISP EV $(field) is empty at source row $(row)."))
    return text
end

_isp2026_ev_numeric(value, field::Symbol, row::Integer; allow_missing = true) =
    _finite_value(value, "2026 ISP EV $(field) at source row $(row)"; allow_missing)

function _isp2026_ev_source_row(table::AbstractDataFrame, row, index::Integer)
    :source_row in propertynames(table) && row.source_row !== missing ?
    Int(row.source_row) : index
end

function _normalize_isp2026_ev_subregional_long(
    table::AbstractDataFrame,
    source_family::AbstractString,
    value_unit::AbstractString,
)
    required =
        [_ISP26_EV_SUBREGIONAL_COLUMNS..., _ISP26_EV_SUBREGIONAL_FINANCIAL_YEAR_COLUMNS...]
    _require_columns(table, required, "2026 ISP EV source")
    nrow(table) > 0 ||
        throw(ArgumentError("2026 ISP EV $(value_unit) source contains no data rows."))

    seen = Set{Tuple{String,String}}()
    rows = NamedTuple[]
    for (index, row) in enumerate(eachrow(table))
        source_row = _isp2026_ev_source_row(table, row, index)
        region = _isp2026_ev_text(row.Region, :region, source_row)
        subregion = _isp2026_ev_text(row.Subregion, :subregion, source_row)
        scenario = _isp2026_ev_text(row.Scenario, :scenario, source_row)
        subregion == "WEM" ||
            subregion in _ISP26_BUS_NAMES ||
            throw(
                ArgumentError(
                    "2026 ISP EV source has unknown NEM subregion `$(subregion)` at source row $(source_row).",
                ),
            )
        key = (scenario, subregion)
        key in seen && throw(
            ArgumentError(
                "2026 ISP EV $(value_unit) source has duplicate key " *
                "($(scenario), $(subregion)) at source row $(source_row).",
            ),
        )
        push!(seen, key)
        for financial_year in _ISP26_EV_SUBREGIONAL_FINANCIAL_YEAR_COLUMNS
            push!(
                rows,
                (
                    source_family = String(source_family),
                    source_row = source_row,
                    scenario = scenario,
                    region = region,
                    subregion = subregion,
                    financial_year = String(financial_year),
                    value = _isp2026_ev_numeric(
                        row[financial_year],
                        financial_year,
                        source_row;
                        allow_missing = true,
                    ),
                ),
            )
        end
    end

    result = DataFrame(rows)
    sort!(result, [:scenario, :subregion, :financial_year])
    return result
end

normalize_isp2026_ev_subregional_energy(table::AbstractDataFrame)::DataFrame =
    _normalize_isp2026_ev_subregional_long(
        table,
        "bev_phev_energy_gwh",
        "subregional energy",
    )

normalize_isp2026_ev_v2g_capacity(table::AbstractDataFrame)::DataFrame =
    _normalize_isp2026_ev_subregional_long(table, "v2g_capacity_mw", "V2G capacity")

normalize_isp2026_ev_v2g_depth(table::AbstractDataFrame)::DataFrame =
    _normalize_isp2026_ev_subregional_long(table, "v2g_depth_mwh", "V2G depth")

function select_isp2026_ev_nem_subregions(
    table::AbstractDataFrame;
    bus_names = _ISP26_BUS_NAMES,
)::DataFrame
    _require_columns(
        table,
        [
            :source_family,
            :source_row,
            :scenario,
            :region,
            :subregion,
            :financial_year,
            :value,
        ],
        "2026 ISP EV source",
    )
    expected = Set(String.(bus_names))
    selected = DataFrame(table[String.(table.subregion) .!= "WEM", :])
    unknown = sort!(collect(setdiff(Set(String.(selected.subregion)), expected)))
    isempty(unknown) || throw(
        ArgumentError(
            "2026 ISP EV source contains subregions outside the accepted NEM Bus mapping: " *
            join(unknown, ", "),
        ),
    )
    sort!(selected, [:scenario, :subregion, :financial_year])
    return selected
end

function select_isp2026_ev_nem_state_rows(table::DataFrame)::DataFrame
    _require_columns(table, (:state,), "2026 ISP detailed EV source")
    allowed = Set(("QLD", "NSW", "VIC", "TAS", "SA", "WEM"))
    unknown = setdiff(Set(String.(table.state)), allowed)
    isempty(unknown) || throw(
        ArgumentError(
            "2026 ISP detailed EV source contains unknown states: " *
            "$(join(sort!(collect(unknown)), ", ")).",
        ),
    )
    return DataFrame(table[String.(table.state) .!= "WEM", :])
end

function _isp2026_ev_bus_metadata(buses::AbstractDataFrame)
    _require_columns(buses, (:id_bus, :name), "2026 ISP EV Bus identities")
    allunique(buses.id_bus) || throw(ArgumentError("2026 ISP EV Bus IDs must be unique."))
    allunique(buses.name) || throw(ArgumentError("2026 ISP EV Bus names must be unique."))
    state_by_subregion = _ISP26_BUS_NEM_REGION
    id_by_subregion = Dict(String(row.name) => Int(row.id_bus) for row in eachrow(buses))
    order_by_subregion =
        Dict(String(row.name) => Int(row.output_order) for row in ISP26_BUS_CONVENTION)
    Set(keys(id_by_subregion)) == Set(_ISP26_BUS_NAMES) || throw(
        ArgumentError(
            "2026 ISP EV Bus identities must match the canonical 15-Bus NEM set.",
        ),
    )
    return state_by_subregion, id_by_subregion, order_by_subregion
end

function build_isp2026_ev_subregional_allocations(
    energy::AbstractDataFrame,
    buses::AbstractDataFrame,
)::DataFrame
    selected = select_isp2026_ev_nem_subregions(energy)
    state_by_subregion, id_by_subregion, order_by_subregion =
        _isp2026_ev_bus_metadata(buses)
    groups = Dict{Tuple,Vector{NamedTuple}}()
    seen = Set{Tuple}()
    for row in eachrow(selected)
        source_row = Int(row.source_row)
        scenario = isp2026_scenario_id(String(row.scenario))
        financial_year = ev_financial_year(String(row.financial_year))
        subregion = String(row.subregion)
        state = String(row.region)
        state == state_by_subregion[subregion] || throw(
            ArgumentError(
                "2026 ISP EV subregion $(subregion) is assigned to region $(state) " *
                "at source row $(source_row); expected $(state_by_subregion[subregion]).",
            ),
        )
        value = _isp2026_ev_numeric(
            row.value,
            :subregional_energy_gwh,
            source_row;
            allow_missing = false,
        )
        value >= 0.0 || throw(
            ArgumentError(
                "2026 ISP EV subregional energy is negative at source row $(source_row).",
            ),
        )
        key = (scenario, financial_year, state, subregion)
        key in seen && throw(
            ArgumentError("2026 ISP EV energy contains duplicate allocation key $(key)."),
        )
        push!(seen, key)
        push!(
            get!(groups, (scenario, financial_year, state), NamedTuple[]),
            (subregion = subregion, value = value, source_row = source_row),
        )
    end

    expected_groups = Set(
        (scenario.id, ev_financial_year(String(financial_year)), state) for
        scenario in ISP26_SCENARIOS for
        financial_year in _ISP26_EV_SUBREGIONAL_FINANCIAL_YEARS for
        state in ("QLD", "NSW", "VIC", "TAS", "SA")
    )
    Set(keys(groups)) == expected_groups || throw(
        ArgumentError(
            "2026 ISP EV energy does not cover every scenario/FY/NEM-region allocation group.",
        ),
    )

    rows = NamedTuple[]
    for group_key in sort(collect(keys(groups)))
        group_rows = groups[group_key]
        total = sum(row.value for row in group_rows)
        total > 0.0 || throw(
            ArgumentError(
                "2026 ISP EV energy allocation group $(group_key) has zero total energy.",
            ),
        )
        expected_subregions = Set(
            subregion for (subregion, state) in state_by_subregion if state == group_key[3]
        )
        Set(row.subregion for row in group_rows) == expected_subregions || throw(
            ArgumentError(
                "2026 ISP EV energy allocation group $(group_key) does not cover its canonical Buses.",
            ),
        )
        for row in sort(group_rows, by = item -> order_by_subregion[item.subregion])
            push!(
                rows,
                (
                    scenario = group_key[1],
                    financial_year = group_key[2],
                    state = group_key[3],
                    id_bus = id_by_subregion[row.subregion],
                    share = row.value / total,
                    output_order = length(rows) + 1,
                    source_row = row.source_row,
                ),
            )
        end
    end
    return DataFrame(rows)
end

_isp2026_ev_profiles(ev::ISP2026EVWorkbook)::DataFrame = ev_profiles(
    ev,
    (
        (:weekend, source_spec(:isp2026_ev_profile_weekend, 2026)),
        (:weekday, source_spec(:isp2026_ev_profile_weekday, 2026)),
    );
    state_code_by_name = ISP26_EV_STATE_CODE_BY_NAME,
)

function _isp2026_ev_vehicle_numbers(
    ev::ISP2026EVWorkbook;
    sheets = ("BEV_Numbers", "PHEV_Numbers"),
)::DataFrame
    value_columns = Dict(
        "BEV_Numbers" => :number_bev,
        "PHEV_Numbers" => :number_phev,
        "FCEV_Numbers" => :number_fcev,
    )
    for sheet_name in sheets
        haskey(value_columns, sheet_name) || throw(
            ArgumentError(
                "Unsupported scheduled/reconciled EV number sheet $(repr(sheet_name)).",
            ),
        )
    end
    return ev_vehicle_numbers(
        ev,
        [
            (source_spec(Symbol(lowercase(sheet)), 2026), value_columns[sheet]) for
            sheet in sheets
        ];
        scenario_id_by_name = ISP26_EV_SCENARIO_ID_BY_NAME,
        state_code_by_name = ISP26_EV_STATE_CODE_BY_NAME,
    )
end

_isp2026_ev_charging_shares(ev::ISP2026EVWorkbook)::DataFrame = ev_charging_shares(
    ev,
    source_spec(:isp2026_ev_charge_type, 2026);
    scenario_id_by_name = ISP26_EV_SCENARIO_ID_BY_NAME,
    state_code_by_name = ISP26_EV_STATE_CODE_BY_NAME,
)

"""Return regional TOU Dynamic (`EVVPP`) charging energy in GWh by `(scenario, state,
financial year start)`: each vehicle category's `BEV_PHEV_Consumption (GWh)` times its
`TOU Dynamic Charging` share."""
function _isp2026_evvpp_regional_energy(ev::ISP2026EVWorkbook, charging_shares::DataFrame)
    consumption = select_isp2026_ev_nem_state_rows(
        ev_melt_vehicle_numbers_dataframe(
            ev_build_vehicle_numbers_dataframe(
                ev,
                source_spec(:isp2026_ev_consumption_gwh, 2026);
                scenario_id_by_name = ISP26_EV_SCENARIO_ID_BY_NAME,
                state_code_by_name = ISP26_EV_STATE_CODE_BY_NAME,
                value_type = Float64,
                value_transform = value -> Float64(value),
            ),
            :consumption_gwh,
        ),
    )
    dynamic = Dict(
        (
            Int(row.scenario),
            String(row.state),
            String(row.category),
            Int(row.financial_year),
        ) => Float64(row.share) for row in eachrow(charging_shares) if
        row.charging_profile == "TOU Dynamic Charging"
    )
    share_years = Set(Int.(charging_shares.financial_year))
    energy = Dict{Tuple{Int,String,Int},Float64}()
    for row in eachrow(consumption)
        financial_year = ev_financial_year(String(row.year))
        financial_year in share_years || continue
        key = (Int(row.scenario), String(row.state), financial_year)
        energy[key] =
            get(energy, key, 0.0) +
            Float64(row.consumption_gwh) *
            dynamic[(key[1], key[2], String(row.category), financial_year)]
    end
    return energy
end

"""Read the 2026 ISP EV source tables once, before static identities exist. `inputs_workbook` is
the shared inputs-workbook read."""
function _build_isp2026_ev_inputs(input_root::AbstractString, inputs_workbook)::NamedTuple
    ev = read_isp2026_ev_workbook(input_root)
    charging_shares = select_isp2026_ev_nem_state_rows(_isp2026_ev_charging_shares(ev))
    return (
        energy = normalize_isp2026_ev_subregional_energy(
            read_isp2026_ev_subregional_energy(inputs_workbook),
        ),
        evvpp_energy_gwh = _isp2026_evvpp_regional_energy(ev, charging_shares),
    )
end

"""Return each subregion's share of its region's EV energy by `(scenario, subregion, financial
year start)`."""
function _isp2026_ev_energy_shares(energy::DataFrame, buses::DataFrame)
    name_by_bus = Dict(Int(row.id_bus) => String(row.name) for row in eachrow(buses))
    return Dict(
        (Int(row.scenario), name_by_bus[Int(row.id_bus)], Int(row.financial_year)) =>
            Float64(row.share) for
        row in eachrow(build_isp2026_ev_subregional_allocations(energy, buses))
    )
end

"""Bind already-read 2026 ISP EV sources to the final Bus identities for EVVPP: each
subregion's EV energy `shares` and `energy` (MWh) by `(scenario, subregion, financial year
start)`, each region's `state` and reference-node Bus `ref_by_region`, and `evvpp_ids`."""
function _isp2026_bind_evvpp_inputs(sources::NamedTuple, ts)::NamedTuple
    shares = _isp2026_ev_energy_shares(sources.energy, ts.bus)
    state = _ISP26_BUS_NEM_REGION
    energy = Dict(
        key =>
            sources.evvpp_energy_gwh[(key[1], state[key[2]], key[3])] * share * 1000.0
        for (key, share) in shares
    )
    allocations = reference_bus_allocations(ts.bus)
    return (;
        shares,
        energy,
        state,
        ref_by_region = Dict(zip(allocations.region, allocations.subregion)),
        evvpp_ids = DataFrame(
            subregion = chopprefix.(String.(ts.evvpp.name), "EVVPP_"),
            id_evvpp = Int.(ts.evvpp.id_evvpp),
        ),
    )
end

function _isp_bind_ev_inputs(::ISP26, sources::NamedTuple, ts)::NamedTuple
    subregions = select(ts.bus, :id_bus, :name => :subregion)
    return (
        traces = sources.traces,
        shares = _isp2026_ev_energy_shares(sources.energy, ts.bus),
        der_ids = sort!(innerjoin(ev_der_ids(ts), subregions; on = :id_bus), :id_der),
    )
end

# NOTE: AEMO publishes half-hourly EV charging for each region only. The 2026 PLEXOS models have
# no EV object, because the load of each subregion (`OPSO_MODELLING_PVLITE`) already contains the
# charging. The 2024 ISP inputs workbook converts regional EV forecasts to subregions by EV energy
# (`Sub-regional demand allocation`, `B3` and `B127`). Version 7.2 replaced that sheet with the EV
# energy of each subregion (`Change Log`, row 511; `Battery & Plug-in EVs`, `B14:AH62`). This
# energy covers all charging types together, so the split assumes that the subregions of a region
# have the same mix of charging types.
"""Split regional `EV` traces into subregions by EV energy share, in MW to three decimals."""
function _isp2026_ev_der_profiles(traces::DataFrame, shares::AbstractDict)::DataFrame
    parts = map(ISP26_BUS_CONVENTION) do bus
        part = traces[traces.subregion .== bus.nem_region, :]
        share = [
            shares[(scenario, bus.name, financial_year_start_year(date))] for
            (scenario, date) in zip(part.scenario, part.date)
        ]
        for column in _NORMALIZED_HALF_HOUR_COLUMNS
            part[!, column] = round.(part[!, column] .* share; digits = 3)
        end
        part.subregion .= bus.name
        return part
    end
    return vcat(parts...)
end

# NOTE: The `EV` trace holds the four static charging types. AEMO models TOU Dynamic charging in
# `EVVPP` and Vehicle to Grid as PLEXOS batteries, and publishes no half-hourly trace of the
# energy that Vehicle to Grid and Vehicle to Home cars use for driving.
function _populate_isp_ev_der_schedule!(
    ::ISP26,
    target::DataFrame,
    problems::DataFrame,
    ev::NamedTuple,
    tstep::Integer,
)
    dates = Date(minimum(problems.dstart)):Day(1):Date(maximum(problems.dend))
    return _populate_trace_schedule!(
        target,
        sort(problems, [:scenario, :dstart]),
        ev.der_ids,
        _isp2026_ev_der_profiles(ev.traces[in(dates).(ev.traces.date), :], ev.shares),
        :id_der,
        "EV DER IDs",
        "EV profiles";
        _ISP26_EV_TRACE...,
        tstep,
    )
end
