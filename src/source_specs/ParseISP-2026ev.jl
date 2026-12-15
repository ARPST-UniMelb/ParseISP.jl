const _ISP26_EV_WORKBOOK = "aemo-2025-iasr-ev-workbook.xlsx"
#! format: off
const _ISP26_EV_SUBREGIONAL_FINANCIAL_YEARS = [
    _ISP26_FY_2025_2050..., "2050-51", "2051-52", "2052-53", "2053-54", "2054-55",
]
const _ISP26_EV_NUMBER_SHEETS = (
    :BEV_Numbers, :PHEV_Numbers, :FCEV_Numbers, :Hybrid_Numbers, :ICE_Numbers,
)
#! format: on

function _isp2026_ev_subregional_spec(;
    id,
    worksheet,
    cell_range,
    title_range,
    note_ranges,
    description,
    unit,
    consumer,
)
    return _isp2026_xlsx_source(
        id = id,
        worksheet = worksheet,
        cell_range = cell_range,
        title_range = title_range,
        note_ranges = note_ranges,
        description = description,
        columns = _isp2026_outlook_columns(
            ["Region", "Subregion", "Scenario"],
            _ISP26_EV_SUBREGIONAL_FINANCIAL_YEARS,
            unit,
        ),
        source_family = :electric_vehicles,
        consumer = consumer,
    )
end

function _isp2026_ev_source_spec(;
    id,
    worksheet,
    cell_range,
    description,
    consumer = nothing,
)
    return _isp2026_xlsx_source(
        id = id,
        workbook = _ISP26_EV_WORKBOOK,
        worksheet = worksheet,
        cell_range = cell_range,
        description = description,
        source_family = :electric_vehicles,
        consumer = consumer,
    )
end

register_source_specs!(
    _isp2026_ev_subregional_spec(
        id = :isp2026_ev_subregional_energy,
        consumer = :read_isp2026_ev_subregional_energy,
        worksheet = "Battery & Plug-in EVs",
        cell_range = "B14:AH62",
        title_range = "B11:AH11",
        note_ranges = ["L2:M2", "B3:B4", "B12:AH12"],
        description = "Battery & Plug-in EVs, Distributed Energy Resources: Battery Electric Vehicles (BEVs) and Plug-in Hybrid Electric Vehicles (PHEVs) — Aggregated BEV and PHEV (Energy, GWh) by subregion, scenario and financial year",
        unit = "GWh",
    ),
    _isp2026_ev_subregional_spec(
        id = :isp2026_ev_subregional_uptake,
        consumer = :read_isp2026_ev_subregional_uptake,
        worksheet = "Battery & Plug-in EVs",
        cell_range = "B67:AH115",
        title_range = "B64:AH64",
        note_ranges = ["L2:M2", "B3:B4", "B65:AH65"],
        description = "Battery & Plug-in EVs, Distributed Energy Resources: Battery Electric Vehicles (BEVs) and Plug-in Hybrid Electric Vehicles (PHEVs) — Aggregated BEV and PHEV (Uptake, Number of vehicles) in use by subregion, scenario and financial year",
        unit = "vehicles",
    ),
    _isp2026_ev_subregional_spec(
        id = :isp2026_fcev_subregional_uptake,
        consumer = :read_isp2026_fcev_subregional_uptake,
        worksheet = "Fuel cell EVs",
        cell_range = "B14:AH62",
        title_range = "B11:AH11",
        note_ranges = ["L2:M2", "B3:B4", "B12:AH12"],
        description = "Fuel cell EVs, Distributed Energy Resources: Fuel Cell Electric Vehicles (FCEVs) — FCEV (Uptake, Number of vehicles) by subregion, scenario and financial year",
        unit = "vehicles",
    ),
    _isp2026_ev_subregional_spec(
        id = :isp2026_ev_v2g_capacity,
        consumer = :read_isp2026_ev_v2g_capacity,
        worksheet = "EV V2G",
        cell_range = "B14:AH62",
        title_range = "B12:AH12",
        note_ranges = ["B3:B5", "B13:AH13"],
        description = "EV V2G, Distributed Energy Resources: Vehicle to Grid battery characteristics — Capacity (participating battery capacity, MW) by subregion, scenario and financial year",
        unit = "MW",
    ),
    _isp2026_ev_subregional_spec(
        id = :isp2026_ev_v2g_depth,
        consumer = :read_isp2026_ev_v2g_depth,
        worksheet = "EV V2G",
        cell_range = "B67:AH115",
        title_range = "B64:AH64",
        note_ranges = ["B3:B5", "B65:AH65"],
        description = "EV V2G, Distributed Energy Resources: Vehicle to Grid battery characteristics — Depth (available energy storage depth, MWh) by subregion, scenario and financial year",
        unit = "MWh",
    ),
    (
        _isp2026_ev_source_spec(
            id = Symbol(lowercase(String(sheet))),
            worksheet = String(sheet),
            cell_range = "B1:AG303",
            description = "2025 IASR EV vehicle-number source sheet $(sheet).",
            consumer = :_isp2026_ev_vehicle_numbers,
        ) for sheet in _ISP26_EV_NUMBER_SHEETS
    )...,
    _isp2026_ev_source_spec(
        id = :isp2026_ev_consumption_gwh,
        worksheet = "BEV_PHEV_Consumption (GWh)",
        cell_range = "B1:AY261",
        description = "2025 IASR BEV/PHEV consumption source in GWh.",
        consumer = :_isp2026_evvpp_regional_energy,
    ),
    _isp2026_ev_source_spec(
        id = :isp2026_ev_charge_type,
        consumer = :_isp2026_ev_charging_shares,
        worksheet = "BEV_PHEV_Charge_Type (%)",
        cell_range = "B1:AG400",
        description = "2025 IASR BEV/PHEV charge-type shares.",
    ),
    _isp2026_ev_source_spec(
        id = :isp2026_ev_profile_weekday,
        consumer = :_isp2026_ev_profiles,
        worksheet = "BEV_PHEV_Profile_kW (Weekday)",
        cell_range = "B1:AY296",
        description = "2025 IASR indicative weekday charging profiles in kW/vehicle.",
    ),
    _isp2026_ev_source_spec(
        id = :isp2026_ev_profile_weekend,
        consumer = :_isp2026_ev_profiles,
        worksheet = "BEV_PHEV_Profile_kW (Weekend)",
        cell_range = "B1:AY296",
        description = "2025 IASR indicative weekend charging profiles in kW/vehicle.",
    ),
)
