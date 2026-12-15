register_source_specs!(
    _isp2026_xlsx_source(
        id = :seasonal_ratings_new_generation_technology_seasonal_ratings,
        consumer = :read_isp2026_technology_seasonal_ratings,
        worksheet = "Seasonal ratings",
        cell_range = "B11:E32",
        title_range = "B9:E9",
        note_ranges = ["B6:B7", "C11:E11", "B33:E36"],
        description = "Seasonal ratings, New generation technology seasonal ratings (% of nameplate); seasonal definitions apply to columns C:E, and the hot-day rule applies to Summer Peak (column C)",
        source_family = :inputs_and_assumptions,
    ),
)
