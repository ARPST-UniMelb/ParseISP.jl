register_source_specs!(
    _isp2024_xlsx_source(
        id = :ev_v2g_battery_characteristics,
        worksheet = "EV V2G",
        cell_range = "B8:C9",
        title_range = "B2:B2",
        note_ranges = ["B3:B6"],
        description = "EV V2G, Distributed Energy Resources: Vehicle to Grid battery characteristics",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :ev_v2g_consultant_forecast_mapping,
        worksheet = "EV V2G",
        cell_range = "B12:E13",
        title_range = "B11:B11",
        description = "EV V2G, Consultant forecast mapping",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :ev_v2g_vehicle_to_grid,
        worksheet = "EV V2G",
        cell_range = "B18:F468",
        title_range = "B15:B15",
        note_ranges = ["B3:B6"],
        description = "EV V2G, Vehicle to grid (Capacity and depth)",
        source_family = :inputs_and_assumptions,
    ),
)
