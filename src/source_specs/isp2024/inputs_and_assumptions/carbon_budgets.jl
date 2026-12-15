register_source_specs!(
    _isp2024_xlsx_source(
        id = :carbon_budgets_cumulative_nem_wide,
        worksheet = "Carbon Budgets",
        cell_range = "B7:E10",
        title_range = "B2:B2",
        note_ranges = ["B3:B5", "B11:B14"],
        description = "Carbon Budgets, Cumulative NEM-wide carbon budgets",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :carbon_budgets_cumulative_state_based,
        worksheet = "Carbon Budgets",
        cell_range = "B21:E25",
        title_range = "B16:B16",
        note_ranges = ["B17:B19", "B26:B27"],
        description = "Carbon Budgets, Cumulative state-based carbon budgets",
        source_family = :inputs_and_assumptions,
    ),
)
