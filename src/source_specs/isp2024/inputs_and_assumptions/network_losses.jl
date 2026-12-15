register_source_specs!(
    _isp2024_xlsx_source(
        id = :network_losses_existing_flow_paths,
        worksheet = "Network losses",
        cell_range = "B7:I20",
        title_range = "B5:B5",
        note_ranges = ["B2:B3", "B6:I6", "B21:I23"],
        description = "Network losses, existing flow paths",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :network_losses_committed_anticipated_projects,
        worksheet = "Network losses",
        cell_range = "B27:I31",
        title_range = "B25:B25",
        note_ranges = ["B2:B3", "B23:B23", "B26:I26", "B32:I34"],
        description = "Network losses, committed anticipated projects",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :network_losses_development_options,
        worksheet = "Network losses",
        cell_range = "B38:I105",
        title_range = "B36:B36",
        note_ranges = ["B2:B3", "B23:B23", "B37:I37", "B107:I117"],
        description = "Network losses, development options",
        source_family = :inputs_and_assumptions,
    ),
)
