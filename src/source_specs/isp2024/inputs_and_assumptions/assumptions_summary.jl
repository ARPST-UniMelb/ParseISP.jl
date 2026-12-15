register_source_specs!(
    _isp2024_xlsx_source(
        id = :assumptions_summary_version_history,
        worksheet = "Assumptions Summary",
        cell_range = "B7:D28",
        title_range = "B6:B6",
        description = "Assumptions Summary, version history",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :assumptions_summary_worksheet_descriptions,
        worksheet = "Assumptions Summary",
        cell_range = "B34:E107",
        title_range = "B33:B33",
        description = "Assumptions Summary, worksheet descriptions",
        note_ranges = ["B3:B3"],
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :assumptions_summary_supporting_materials,
        worksheet = "Assumptions Summary",
        cell_range = "B110:E133",
        title_range = "B109:E109",
        description = "Assumptions Summary, supporting materials",
        note_ranges = ["B3:B3"],
        source_family = :inputs_and_assumptions,
    ),
)
