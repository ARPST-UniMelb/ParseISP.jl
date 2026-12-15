register_source_specs!(
    _isp2024_xlsx_source(
        id = :change_log_version_history,
        worksheet = "Change Log",
        cell_range = "B3:D442",
        title_range = "B2:D2",
        description = "Change Log, version history",
        source_family = :inputs_and_assumptions,
    ),
)
