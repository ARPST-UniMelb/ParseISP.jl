register_source_specs!(
    _isp2024_xlsx_source(
        id = :h2_gpg_emissions_reduction_kogan_gas,
        worksheet = "H2 GPG_emissions reduction ",
        cell_range = "A8:AH11",
        title_range = "B2:B2",
        note_ranges = ["B3:B7"],
        description = "H2 GPG_emissions reduction, Gas fired generation emissions reduction factor from hydrogen — Kogan Gas",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :h2_gpg_emissions_reduction_sa_hydrogen_turbine,
        worksheet = "H2 GPG_emissions reduction ",
        cell_range = "A15:AH18",
        title_range = "B2:B2",
        note_ranges = ["B3:B7"],
        description = "H2 GPG_emissions reduction, Gas fired generation emissions reduction factor from hydrogen — SA Hydrogen Turbine",
        source_family = :inputs_and_assumptions,
    ),
)
