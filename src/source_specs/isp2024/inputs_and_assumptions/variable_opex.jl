register_source_specs!(
    _isp2024_xlsx_source(
        id = :variable_opex_existing_committed_anticipated_and_additional_generators,
        worksheet = "Variable OPEX",
        cell_range = "B6:D77",
        title_range = "B5:D5",
        note_ranges = ["B2:B3", "B78:D83"],
        description = "Variable OPEX, existing, committed, anticipated, and additional generators (\$/MWh sent out, real 2023 dollars)",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :variable_opex_new_entrant_variable_opex,
        worksheet = "Variable OPEX",
        cell_range = "F6:U26",
        title_range = "F5:U5",
        note_ranges = ["B2:B3", "F27:U31"],
        description = "Variable OPEX, new entrant technologies after applying locational cost factors (\$/MWh sent out, real 2023 dollars)",
        source_family = :inputs_and_assumptions,
    ),
)
