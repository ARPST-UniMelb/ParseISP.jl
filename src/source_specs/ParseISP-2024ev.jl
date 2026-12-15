const ISP24_EV_WORKBOOK = "2023-iasr-ev-workbook.xlsx"

function _isp2024_ev_source(;
    id,
    workbook,
    worksheet,
    cell_range,
    description,
    title_range = nothing,
    note_ranges = String[],
)
    return _isp2024_xlsx_source(
        id = id,
        workbook = workbook,
        worksheet = worksheet,
        cell_range = cell_range,
        description = description,
        title_range = title_range,
        note_ranges = note_ranges,
        source_family = :electric_vehicles,
        consumer = :ev_schedules,
    )
end

const EV_2024_BEV_PHEV_PROFILE_WEEKEND_SOURCE = _isp2024_ev_source(
    id = :ev_bev_phev_profile_weekend,
    workbook = ISP24_EV_WORKBOOK,
    worksheet = "BEV_PHEV_Profile_kW (Weekend)",
    cell_range = "B:AY",
    description = "Weekend BEV and PHEV charging profiles by state and vehicle type.",
)
const EV_2024_BEV_PHEV_PROFILE_WEEKDAY_SOURCE = _isp2024_ev_source(
    id = :ev_bev_phev_profile_weekday,
    workbook = ISP24_EV_WORKBOOK,
    worksheet = "BEV_PHEV_Profile_kW (Weekday)",
    cell_range = "B:AY",
    description = "Weekday BEV and PHEV charging profiles by state and vehicle type.",
)
const EV_2024_BEV_PHEV_CHARGE_TYPE_SOURCE = _isp2024_ev_source(
    id = :ev_bev_phev_charge_type,
    workbook = ISP24_EV_WORKBOOK,
    worksheet = "BEV_PHEV_Charge_Type (%)",
    cell_range = "B:BF",
    description = "BEV and PHEV charging-type shares by state, scenario, category and year.",
)
const EV_2024_BEV_NUMBERS_SOURCE = _isp2024_ev_source(
    id = :bev_numbers,
    workbook = ISP24_EV_WORKBOOK,
    worksheet = "BEV_Numbers",
    cell_range = "B:AZ",
    description = "BEV numbers by scenario, state, vehicle type and year.",
)
const EV_2024_PHEV_NUMBERS_SOURCE = _isp2024_ev_source(
    id = :phev_numbers,
    workbook = ISP24_EV_WORKBOOK,
    worksheet = "PHEV_Numbers",
    cell_range = "B:AZ",
    description = "PHEV numbers by scenario, state, vehicle type and year.",
)
const EV_2024_SUBREGIONAL_DEMAND_ALLOCATION_SOURCE = _isp2024_ev_source(
    id = :ev_subregional_demand_allocation,
    workbook = "2024-isp-inputs-and-assumptions-workbook.xlsx",
    worksheet = "Sub-regional demand allocation",
    cell_range = "B127:AG182",
    description = "Sub-regional demand allocation, Regional --> Sub-regional demand allocations — Aggregated BEV and PHEV (Energy, % of regional allocation) by subregion, scenario and financial year",
    title_range = "B127:B127",
    note_ranges = ["B3:B3", "B128:B128"],
)

register_source_specs!(
    EV_2024_BEV_PHEV_PROFILE_WEEKEND_SOURCE,
    EV_2024_BEV_PHEV_PROFILE_WEEKDAY_SOURCE,
    EV_2024_BEV_PHEV_CHARGE_TYPE_SOURCE,
    EV_2024_BEV_NUMBERS_SOURCE,
    EV_2024_PHEV_NUMBERS_SOURCE,
    EV_2024_SUBREGIONAL_DEMAND_ALLOCATION_SOURCE,
)
