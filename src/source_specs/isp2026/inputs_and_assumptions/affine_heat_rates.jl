register_source_specs!(
    _isp2026_xlsx_source(
        id = :affine_heat_rates_existing_generator_affine_heat_rates,
        worksheet = "Affine Heat rates",
        cell_range = "B7:F190",
        title_range = "B6:F6",
        note_ranges = ["B3:B4", "B191:F192"],
        description = "Affine Heat rates, Existing generators — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :affine_heat_rates_new_entrant_affine_heat_rates,
        worksheet = "Affine Heat rates",
        cell_range = "H7:K28",
        title_range = "H6:K6",
        note_ranges = ["B3:B3", "H29:K29"],
        description = "Affine Heat rates, New entrant technologies — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)",
        source_family = :inputs_and_assumptions,
    ),
)
