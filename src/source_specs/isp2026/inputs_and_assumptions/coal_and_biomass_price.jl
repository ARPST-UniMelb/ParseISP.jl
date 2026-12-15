register_source_specs!(
    _isp2026_xlsx_source(
        id = :coal_and_biomass_price_coal_fuel_prices,
        worksheet = "Coal and Biomass price",
        cell_range = "B9:AG54",
        title_range = "B8:AG8",
        note_ranges = ["B2:B3"],
        description = "Coal and Biomass price, Coal fuel price (\$/GJ, real Jun 2025 dollars)",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :coal_and_biomass_price_biomass_fuel_prices,
        worksheet = "Coal and Biomass price",
        cell_range = "B58:AG61",
        title_range = "B57:AG57",
        note_ranges = ["B4:B4"],
        description = "Coal and Biomass price, Biomass fuel prices",
        source_family = :inputs_and_assumptions,
    ),
)
