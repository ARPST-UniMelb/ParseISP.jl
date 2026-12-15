register_source_specs!(
    _isp2026_xlsx_source(
        id = :pvnsg_consultant_forecast_mapping,
        worksheet = "PVNSG",
        cell_range = "B9:E10",
        title_range = "B8:E8",
        note_ranges = ["B3:B3"],
        description = "PVNSG, Consultant forecast mapping",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :pvnsg_capacity,
        worksheet = "PVNSG",
        cell_range = "B15:AH63",
        title_range = "B12:AH12",
        note_ranges = ["R2:S2", "B3:B5", "B13:AH13"],
        description = "PVNSG, capacity (MW degraded)",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :pvnsg_energy,
        worksheet = "PVNSG",
        cell_range = "B68:AH116",
        title_range = "B65:AH65",
        note_ranges = ["R2:S2", "B3:B5", "B66:AH66"],
        description = "PVNSG, energy (GWh)",
        source_family = :inputs_and_assumptions,
    ),
)
