register_source_specs!(
    _isp2026_xlsx_source(
        id = :fuel_price_summary_scenario_selection,
        worksheet = "Fuel Price Summary",
        cell_range = "B7:C9",
        note_ranges = ["B2:C3"],
        description = "Fuel Price Summary, Fuel-price scenario selection",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :fuel_price_summary_consultant_scenario_mapping,
        worksheet = "Fuel Price Summary",
        cell_range = "H7:U9",
        description = "Fuel Price Summary, mapping from ISP scenarios to gas and coal and biomass price scenarios",
        source_family = :inputs_and_assumptions,
    ),
)
