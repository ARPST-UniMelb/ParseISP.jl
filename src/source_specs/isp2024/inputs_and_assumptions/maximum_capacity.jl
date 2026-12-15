register_source_specs!(
    _isp2024_xlsx_source(
        id = :maximum_capacity_additional,
        consumer = :additional_storage_assets,
        worksheet = "Maximum capacity",
        cell_range = "W8:AB21",
        title_range = "W7:AB7",
        note_ranges = ["B2:B2", "W22:AB22"],
        description = "Maximum capacity, Generator nameplate capacity — Additional projects",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :maximum_capacity_new_technologies,
        worksheet = "Maximum capacity",
        cell_range = "AD8:AG27",
        title_range = "AD7:AG7",
        note_ranges = ["B2:B2", "B5:B5", "AD28:AG28"],
        description = "Maximum capacity, Generator nameplate capacity — New generation technologies",
        source_family = :inputs_and_assumptions,
        consumer = :thermal_new_entrant_assets,
    ),
)
