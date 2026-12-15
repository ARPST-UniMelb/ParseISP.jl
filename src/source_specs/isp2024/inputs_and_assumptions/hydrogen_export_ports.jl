register_source_specs!(
    _isp2024_xlsx_source(
        id = :hydrogen_export_ports,
        worksheet = "Hydrogen export ports",
        cell_range = "B9:C14",
        title_range = "B4:B4",
        note_ranges = ["B2:B2", "B5:B7", "B15:B15"],
        description = "Hydrogen export ports, Export Ports",
        source_family = :inputs_and_assumptions,
    ),
)
