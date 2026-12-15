register_source_specs!(
    _isp2026_xlsx_source(
        id = :retirement_generator_retirement_costs,
        worksheet = "Retirement",
        cell_range = "H12:I43",
        title_range = "H8:I8",
        note_ranges = ["B6:B6", "H9:I9", "H44:H50"],
        description = "Retirement, Generator retirement costs (\$/MW)",
        source_family = :inputs_and_assumptions,
    ),
)
