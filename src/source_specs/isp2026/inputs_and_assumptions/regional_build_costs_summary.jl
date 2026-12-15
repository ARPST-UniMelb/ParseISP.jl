register_source_specs!(
    _isp2026_xlsx_source(
        id = :regional_build_costs_summary_build_cost_selection,
        worksheet = "Regional Build Costs Summary",
        cell_range = "B9:C10",
        title_range = "B7:C7",
        description = "Regional Build Costs Summary, Build-cost selection",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :regional_build_costs_summary_regional_build_costs,
        worksheet = "Regional Build Costs Summary",
        cell_range = "B12:AJ75",
        title_range = "B2:B2",
        note_ranges = ["B3:B4"],
        description = "Regional Build Costs Summary, Regional build costs (\$/kW, real 2025 dollars) for the saved drop-down selection (B10:C10)",
        source_family = :inputs_and_assumptions,
    ),
)
