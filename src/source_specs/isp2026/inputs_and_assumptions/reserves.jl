register_source_specs!(
    _isp2026_xlsx_source(
        id = :reserves_initial_regional_reserves,
        worksheet = "Reserves",
        cell_range = "B8:C13",
        title_range = "B2:C2",
        note_ranges = ["B3:C6", "B14:C14"],
        description = "Reserves, Initial regional reserve requirements (MW)",
        source_family = :inputs_and_assumptions,
    ),
)
