register_source_specs!(
    _isp2026_xlsx_source(
        id = :battery_and_plug_in_evs_consultant_forecast_mapping,
        worksheet = "Battery & Plug-in EVs",
        cell_range = "B8:E9",
        title_range = "B7:E7",
        note_ranges = ["L2:M2", "B3:B4"],
        description = "Battery & Plug-in EVs, Consultant forecast mapping",
        source_family = :inputs_and_assumptions,
    ),
)
