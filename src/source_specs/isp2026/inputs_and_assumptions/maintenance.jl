register_source_specs!(
    _isp2026_xlsx_source(
        id = :maintenance_existing_generator_maintenance_rates,
        worksheet = "Maintenance",
        cell_range = "B6:D23",
        title_range = "B5:D5",
        note_ranges = ["B2:B3", "B24:D29"],
        description = "Maintenance, Existing generator maintenance rates: proportion of time out (%) and equivalent average days per year on planned outage",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :maintenance_new_entrant_maintenance_rates,
        worksheet = "Maintenance",
        cell_range = "G6:I27",
        title_range = "G5:I5",
        note_ranges = ["B2:B3", "G28:I32"],
        description = "Maintenance, New entrant maintenance rates: proportion of time out (%) and equivalent average days per year on planned outage",
        source_family = :inputs_and_assumptions,
    ),
)
