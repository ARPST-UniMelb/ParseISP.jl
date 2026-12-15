register_source_specs!(
    _isp2024_xlsx_source(
        id = :build_costs_pem_scenario_mapping,
        worksheet = "Build Costs - PEM",
        cell_range = "N3:Q4",
        title_range = "N2:Q2",
        description = "Build Costs - PEM, scenario mapping",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :build_costs_pem_build_cost,
        worksheet = "Build Costs - PEM",
        cell_range = "B7:AJ10",
        title_range = "B6:AJ6",
        note_ranges = ["B2:B3"],
        description = "Build Costs - PEM, Capital cost projections (\$/kW), real 2023 dollars — Build cost (\$/kW)",
        source_family = :inputs_and_assumptions,
    ),
)
