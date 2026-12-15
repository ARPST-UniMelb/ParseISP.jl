register_source_specs!(
    _isp2024_xlsx_source(
        id = :heat_rates_existing_committed_anticipated_and_additional_generators,
        worksheet = "Heat rates",
        cell_range = "B8:D69",
        title_range = "B7:D7",
        note_ranges = ["B3:B4", "B70:D73"],
        description = "Heat rates, existing, committed, anticipated, and additional generators",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :heat_rates_new_entrant_heat_rates,
        worksheet = "Heat rates",
        cell_range = "F8:G14",
        title_range = "F7:G7",
        note_ranges = ["B3:B4", "F15:G16"],
        description = "Heat rates, new entrant heat rates",
        source_family = :inputs_and_assumptions,
    ),
)
