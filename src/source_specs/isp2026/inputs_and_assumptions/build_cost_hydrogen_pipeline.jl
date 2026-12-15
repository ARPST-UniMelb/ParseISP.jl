register_source_specs!(
    _isp2026_xlsx_source(
        id = :build_cost_hydrogen_pipeline_build_costs,
        worksheet = "Build Cost - Hydrogen pipeline",
        cell_range = "B7:AJ156",
        title_range = "B2:AJ2",
        note_ranges = ["B3:AJ4", "B6:AJ6"],
        description = "Build Cost - Hydrogen pipeline, Hydrogen pipeline build costs (workbook unit conflict: \$/kW versus \$/MW)",
        source_family = :inputs_and_assumptions,
    ),
)
