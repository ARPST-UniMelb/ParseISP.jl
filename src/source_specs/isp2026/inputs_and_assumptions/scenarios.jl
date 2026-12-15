register_source_specs!(
    _isp2026_xlsx_source(
        id = :scenarios_scenario_parameters,
        worksheet = "Scenarios",
        cell_range = "B5:E28",
        title_range = "B2:E2",
        note_ranges = ["B3:E3", "B29:E29"],
        description = "Scenarios, Scenario parameters",
        source_family = :inputs_and_assumptions,
    ),
)
