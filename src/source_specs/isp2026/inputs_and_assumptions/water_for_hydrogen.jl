register_source_specs!(
    _isp2026_xlsx_source(
        id = :water_for_hydrogen_water_required_for_hydrogen_production,
        worksheet = "Water for Hydrogen",
        cell_range = "B7:AH52",
        title_range = "B2:AH2",
        note_ranges = ["B3:AH5"],
        description = "Water for Hydrogen, Water required for hydrogen production (ML of water/annum)",
        source_family = :inputs_and_assumptions,
    ),
)
