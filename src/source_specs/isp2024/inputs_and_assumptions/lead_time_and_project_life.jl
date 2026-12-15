register_source_specs!(
    _isp2024_xlsx_source(
        id = :lead_time_and_project_life,
        worksheet = "Lead time and project life",
        cell_range = "B7:H26",
        title_range = "B2:B2",
        note_ranges = ["B3:B5", "B27:B34"],
        description = "Lead time and project life, development, construction and total lead times, and economic and technical lives by technology (years)",
        source_family = :inputs_and_assumptions,
    ),
)
