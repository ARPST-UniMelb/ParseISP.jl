register_source_specs!(
    _isp2026_xlsx_source(
        id = :locational_cost_factors_non_pumped_hydro_locational_cost_factors,
        worksheet = "Locational Cost Factors",
        cell_range = "B10:H75",
        title_range = "B9:H9",
        note_ranges = ["B3:B3", "K10:K10", "K52:K53", "B76:H80"],
        description = "Locational Cost Factors, Non-pumped-hydro locational cost factors",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :locational_cost_factors_pumped_hydro_locational_cost_factors,
        worksheet = "Locational Cost Factors",
        cell_range = "B84:I129",
        title_range = "B83:I83",
        note_ranges = ["B3:B4", "B130:I132"],
        description = "Locational Cost Factors, Pumped-hydro locational cost factors",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :locational_cost_factors_technology_cost_breakdown_ratios,
        worksheet = "Locational Cost Factors",
        cell_range = "B135:G156",
        title_range = "B134:G134",
        note_ranges = ["B5:B5", "B157:G158"],
        description = "Locational Cost Factors, Technology cost breakdown ratios",
        source_family = :inputs_and_assumptions,
    ),
)
