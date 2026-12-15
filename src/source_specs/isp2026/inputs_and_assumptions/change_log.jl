register_source_specs!(
    _isp2026_xlsx_source(
        id = :change_log_workbook_change_log,
        worksheet = "Change Log",
        cell_range = "B3:D657",
        title_range = "B2:D2",
        description = "Change Log, version history",
        source_family = :inputs_and_assumptions,
    ),
)
