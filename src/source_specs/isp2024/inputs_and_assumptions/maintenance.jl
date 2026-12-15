register_source_specs!(
    _isp2024_xlsx_source(
        id = :maintenance_existing_generator_maintenance,
        worksheet = "Maintenance",
        cell_range = "B7:D19",
        title_range = "B6:D6",
        note_ranges = ["B3:B3", "B20:D25"],
        description = "Maintenance, Maintenance rate (% of year out of service) and equivalent average planned-outage days per year — Existing generators",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :maintenance_new_entrant_maintenance,
        worksheet = "Maintenance",
        cell_range = "G7:I26",
        title_range = "G6:I6",
        note_ranges = ["B3:B3", "G27:I31"],
        description = "Maintenance, Maintenance rate (% of year out of service) and equivalent average planned-outage days per year — New entrant technologies",
        source_family = :inputs_and_assumptions,
    ),
)
