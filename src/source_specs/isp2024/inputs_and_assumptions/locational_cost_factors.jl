register_source_specs!(
    _isp2024_xlsx_source(
        id = :locational_cost_factors,
        worksheet = "Locational Cost Factors",
        cell_range = "B11:G26",
        title_range = "B10:B10",
        note_ranges = ["B27:B30"],
        description = "Locational Cost Factors, Locational cost factors",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :locational_cost_factors_technology_cost_breakdown_ratios,
        worksheet = "Locational Cost Factors",
        cell_range = "B33:F48",
        title_range = "B32:B32",
        note_ranges = ["B49:B50"],
        description = "Locational Cost Factors, Technology cost breakdown ratios",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :locational_cost_factors_technology_specific,
        worksheet = "Locational Cost Factors",
        cell_range = "B55:U82",
        title_range = "B54:B54",
        note_ranges = ["B6:B6", "B83:B84"],
        description = "Locational Cost Factors, Technology-specific locational cost factors",
        source_family = :inputs_and_assumptions,
    ),
)
