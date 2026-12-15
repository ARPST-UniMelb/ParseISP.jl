register_source_specs!(
    _isp2024_xlsx_source(
        id = :reserves_initial_regional_reserve,
        worksheet = "Reserves",
        cell_range = "B8:C13",
        title_range = "B2:B2",
        note_ranges = ["B3:B6", "B14:B14"],
        description = "Reserves, Initial regional reserve",
        source_family = :inputs_and_assumptions,
    ),
)
