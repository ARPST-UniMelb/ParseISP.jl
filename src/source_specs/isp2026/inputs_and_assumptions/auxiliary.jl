register_source_specs!(
    _isp2026_xlsx_source(
        id = :auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load,
        worksheet = "Auxiliary",
        cell_range = "B6:E732",
        title_range = "B5:E5",
        note_ranges = ["B3:B3", "B733:E736"],
        description = "Auxiliary, Existing, committed, anticipated, and additional generators auxiliary load (% of generation)",
        source_family = :inputs_and_assumptions,
        consumer = :read_isp2026_generator_auxiliary_load,
        columns = _isp2026_generation_columns(_ISP26_GENERATOR_AUXILIARY_LOAD_COLUMNS),
    ),
    _isp2026_xlsx_source(
        id = :auxiliary_new_entrant_auxiliary_load,
        worksheet = "Auxiliary",
        cell_range = "G6:H27",
        title_range = "G5:H5",
        note_ranges = ["B3:B3", "G28:H29"],
        description = "Auxiliary, New entrant auxiliary load",
        source_family = :inputs_and_assumptions,
        consumer = :build_isp2026_new_entrant_economics,
    ),
)
