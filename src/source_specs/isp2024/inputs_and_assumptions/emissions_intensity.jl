register_source_specs!(
    _isp2024_xlsx_source(
        id = :emissions_intensity_new_entrant_emissions_intensity,
        worksheet = "Emissions intensity",
        cell_range = "F7:G26",
        title_range = "F4:I4",
        note_ranges = ["F5:I5", "F27:I27"],
        description = "Emissions intensity, new entrant emissions intensity",
        source_family = :inputs_and_assumptions,
    ),
)
