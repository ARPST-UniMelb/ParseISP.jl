register_source_specs!(
    _isp2024_xlsx_source(
        id = :regional_build_costs_summary_large_scale_renewables_selection,
        worksheet = "Regional Build Costs Summary",
        cell_range = "B9:C10",
        title_range = "B7:B7",
        description = "Regional Build Costs Summary, Large-scale renewables — technology and scenario drop-down selection",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :regional_build_costs_summary_large_scale_renewables_build_costs,
        worksheet = "Regional Build Costs Summary",
        cell_range = "B12:AM55",
        note_ranges = ["B2:B4"],
        description = "Regional Build Costs Summary, Large-scale renewables — regional build costs (\$/kW, real 2023 dollars) for the saved drop-down selection (B10:C10)",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :regional_build_costs_summary_thermal_generation_and_storage_selection,
        worksheet = "Regional Build Costs Summary",
        cell_range = "B60:C61",
        title_range = "B58:B58",
        description = "Regional Build Costs Summary, Thermal generation and storage — technology and scenario drop-down selection",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :regional_build_costs_summary_thermal_generation_and_storage_build_costs,
        worksheet = "Regional Build Costs Summary",
        cell_range = "B63:AM75",
        note_ranges = ["B2:B4"],
        description = "Regional Build Costs Summary, Thermal generation and storage — regional build costs (\$/kW, real 2023 dollars) for the saved drop-down selection (B61:C61)",
        source_family = :inputs_and_assumptions,
    ),
)
