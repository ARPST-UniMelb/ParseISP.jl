register_source_specs!(
    _isp2026_xlsx_source(
        id = :distribution_cost_forecasts_distribution_cer_augmentation_cost_forecast,
        worksheet = "Distribution cost forecasts",
        cell_range = "B6:AJ84",
        title_range = "B5:AJ5",
        note_ranges = ["B2:B3"],
        description = "Distribution cost forecasts, Distribution CER augmentation cost forecast per DNSP (real 2025 dollars)",
        source_family = :inputs_and_assumptions,
    ),
)
