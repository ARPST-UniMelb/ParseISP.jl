register_source_specs!(
    _isp2024_xlsx_source(
        id = :scenarios_scenario_definitions,
        worksheet = "Scenarios",
        cell_range = "B5:E29",
        title_range = "B2:B2",
        note_ranges = ["B3:B3", "B30:B31"],
        description = "Scenarios, scenario definitions",
        source_family = :inputs_and_assumptions,
    ),
)
