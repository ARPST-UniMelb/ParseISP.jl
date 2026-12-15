register_source_specs!(
    _isp2024_xlsx_source(
        id = :new_entrant_data_summary_generators,
        worksheet = "New Entrant Data Summary",
        cell_range = "B9:X299",
        title_range = "B8:B8",
        note_ranges = ["B3:B6"],
        description = "New Entrant Data Summary, New entrant generators",
        source_family = :inputs_and_assumptions,
        consumer = :thermal_new_entrant_assets,
    ),
)
