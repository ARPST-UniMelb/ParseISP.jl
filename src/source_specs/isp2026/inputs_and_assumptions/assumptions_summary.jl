register_source_specs!(
    _isp2026_xlsx_source(
        id = :assumptions_summary_version_history,
        worksheet = "Assumptions Summary",
        cell_range = "B7:D35",
        title_range = "B6:D6",
        description = "Assumptions Summary, Version history",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :assumptions_summary_worksheet_descriptions,
        worksheet = "Assumptions Summary",
        cell_range = "B38:E119",
        title_range = "B37:E37",
        note_ranges = ["B3:B3"],
        description = "Assumptions Summary, Worksheet descriptions",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :assumptions_summary_supporting_materials,
        worksheet = "Assumptions Summary",
        cell_range = "B122:E147",
        title_range = "B121:E121",
        note_ranges = ["B3:B3"],
        description = "Assumptions Summary, Supporting materials",
        source_family = :inputs_and_assumptions,
    ),
)
