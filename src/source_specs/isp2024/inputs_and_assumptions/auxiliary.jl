register_source_specs!(
    _isp2024_xlsx_source(
        id = :auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load,
        worksheet = "Auxiliary",
        cell_range = "B8:C20",
        title_range = "B7:C7",
        note_ranges = ["B3:B4", "B21:C23"],
        description = "Auxiliary, existing, committed, anticipated, and additional generators auxiliary load",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :auxiliary_new_entrant_auxiliary_load,
        worksheet = "Auxiliary",
        cell_range = "E8:F27",
        title_range = "E7:F7",
        note_ranges = ["B3:B4", "E28:F32"],
        description = "Auxiliary, new entrant auxiliary load",
        source_family = :inputs_and_assumptions,
    ),
)
