register_source_specs!(
    _isp2024_xlsx_source(
        id = :affine_heat_rates_existing_affine_heat_rates,
        worksheet = "Affine Heat rates",
        cell_range = "B7:F184",
        title_range = "B6:F6",
        note_ranges = ["B3:B4", "B185:F185"],
        description = "Affine Heat rates, existing affine heat rates",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :affine_heat_rates_new_entrant_affine_heat_rates,
        worksheet = "Affine Heat rates",
        cell_range = "H7:K13",
        title_range = "H6:K6",
        note_ranges = ["B3:B3", "H14:K14"],
        description = "Affine Heat rates, new entrant affine heat rates",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :affine_heat_rates_committed_anticipated_affine_heat_rates,
        worksheet = "Affine Heat rates",
        cell_range = "B188:F193",
        title_range = "B187:F187",
        note_ranges = ["B3:B3", "B194:F194"],
        description = "Affine Heat rates, committed anticipated affine heat rates",
        source_family = :inputs_and_assumptions,
    ),
)
