register_source_specs!(
    _isp2026_xlsx_source(
        id = :carbon_budgets_nem_wide_carbon_budgets,
        worksheet = "Carbon Budgets",
        cell_range = "B5:E9",
        title_range = "B2:E2",
        note_ranges = ["B3:E3"],
        description = "Carbon Budgets, NEM-wide carbon budgets",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :carbon_budgets_state_carbon_targets,
        worksheet = "Carbon Budgets",
        cell_range = "B15:G19",
        title_range = "B12:G12",
        note_ranges = ["B13:G13", "B20:G21"],
        description = "Carbon Budgets, State carbon targets",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :carbon_budgets_converted_state_carbon_budgets,
        worksheet = "Carbon Budgets",
        cell_range = "B25:D29",
        title_range = "B12:G12",
        note_ranges = ["B23:D23", "B30:D31"],
        description = "Carbon Budgets, Converted state carbon budgets",
        source_family = :inputs_and_assumptions,
    ),
)
