register_source_specs!(
    _isp2026_xlsx_source(
        id = :build_costs_new_entrant_capital_cost_projections,
        worksheet = "Build costs",
        cell_range = "B9:AJ73",
        title_range = "B2:AJ2",
        note_ranges = ["B3:AJ7", "F9:AI10", "B10:B10", "B73:B73", "B74:AJ77"],
        description = "Build costs, New entrant capital-cost projections (\$/kW, real 2025 dollars); F9:AI9 indices align with F10:AI10 financial-year headings; Technology¹ points to the BOTN (Cethana) note; unlabelled AJ values are retained",
        source_family = :inputs_and_assumptions,
    ),
)
