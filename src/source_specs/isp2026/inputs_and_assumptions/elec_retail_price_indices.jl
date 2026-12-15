register_source_specs!(
    _isp2026_xlsx_source(
        id = :elec_retail_price_indices_nem_residential_electricity_price_index,
        worksheet = "Elec. Retail Price Indices",
        cell_range = "B9:AG12",
        title_range = "B8:AG8",
        note_ranges = ["B3:B6", "B13:B13"],
        description = "Elec. Retail Price Indices, NEM residential electricity price index",
        source_family = :inputs_and_assumptions,
    ),
)
