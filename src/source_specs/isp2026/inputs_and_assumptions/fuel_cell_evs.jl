register_source_specs!(
    _isp2026_xlsx_source(
        id = :fuel_cell_evs_consultant_forecast_mapping,
        worksheet = "Fuel cell EVs",
        cell_range = "B8:E9",
        title_range = "B7:E7",
        description = "Fuel cell EVs, Consultant forecast mapping",
        source_family = :inputs_and_assumptions,
    ),
)
