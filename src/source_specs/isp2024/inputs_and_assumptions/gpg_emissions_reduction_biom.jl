register_source_specs!(
    _isp2024_xlsx_source(
        id = :gpg_emissions_reduction_biom_factor,
        worksheet = "GPG emissions reduction - BioM",
        cell_range = "B8:AH11",
        title_range = "B2:B2",
        note_ranges = ["B3:B6"],
        description = "GPG emissions reduction - BioM, Gas fired generation emissions reduction factor from biomethane",
        source_family = :inputs_and_assumptions,
    ),
)
