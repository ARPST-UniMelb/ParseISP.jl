register_source_specs!(
    _isp2026_xlsx_source(
        id = :onsg_sub_regional_onsg_capacity,
        worksheet = "ONSG",
        cell_range = "B10:AH55",
        title_range = "B8:AH8",
        note_ranges = ["B2:B4", "Q2:R2"],
        description = "ONSG, Sub-regional installed capacity (MW)",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :onsg_regional_onsg_capacity,
        worksheet = "ONSG",
        cell_range = "B59:AG74",
        title_range = "B57:AG57",
        note_ranges = ["B2:B4", "Q2:R2"],
        description = "ONSG, Regional installed capacity (MW)",
        source_family = :inputs_and_assumptions,
    ),
)
