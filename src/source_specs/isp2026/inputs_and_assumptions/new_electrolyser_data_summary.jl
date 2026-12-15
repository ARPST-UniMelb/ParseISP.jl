register_source_specs!(
    _isp2026_xlsx_source(
        id = :new_electrolyser_data_summary,
        worksheet = "New Electrolyser Data Summary",
        cell_range = "B5:AQ67",
        title_range = "B2:AQ2",
        note_ranges = ["B5:AQ7"],
        description = "New Electrolyser Data Summary, Generator Summary - New Entrants Electrolyser; scenario-dependent columns use row 6 scenario labels and row 7 financial-year headers",
        source_family = :inputs_and_assumptions,
    ),
)
