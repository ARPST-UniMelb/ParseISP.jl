register_source_specs!(
    _isp2024_xlsx_source(
        id = :fixed_opex_existing_committed_anticipated_and_additional_generators,
        worksheet = "Fixed OPEX",
        cell_range = "B6:D77",
        title_range = "B5:D5",
        note_ranges = ["B2:B3", "B78:D84"],
        description = "Fixed OPEX, existing, committed, anticipated, and additional generators (\$/kW/year, real 2023 dollars)",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :fixed_opex_new_entrant_fixed_opex,
        worksheet = "Fixed OPEX",
        cell_range = "F6:U26",
        title_range = "F5:U5",
        note_ranges = ["B2:B3", "F27:U32"],
        description = "Fixed OPEX, new entrant technologies after applying locational cost factors (\$/kW sent out/year, real 2023 dollars)",
        source_family = :inputs_and_assumptions,
    ),
)
