register_source_specs!(
    _isp2024_xlsx_source(
        id = :retirement_costs,
        worksheet = "Retirement",
        cell_range = "H9:I16",
        title_range = "H5:I5",
        note_ranges = ["H6:I6"],
        description = "Retirement, retirement costs",
        source_family = :inputs_and_assumptions,
    ),
)
