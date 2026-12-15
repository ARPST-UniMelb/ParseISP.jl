register_source_specs!(
    _isp2026_xlsx_source(
        id = :connection_cost_forecasts_wind_and_solar_connection_cost_forecasts,
        worksheet = "Connection cost forecasts",
        cell_range = "B9:AJ144",
        title_range = "B8:AJ8",
        note_ranges = ["B2:B6"],
        description = "Connection cost forecasts, Connection costs forecast per REZ (real 2025 dollars) — Wind and solar connection-cost forecasts",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :connection_cost_forecasts_other_generation_connection_cost_forecasts,
        worksheet = "Connection cost forecasts",
        cell_range = "B148:AJ388",
        title_range = "B147:AJ147",
        note_ranges = ["B3:B4", "B6:B6"],
        description = "Connection cost forecasts, Other-generation connection-cost forecasts (real 2025 dollars)",
        source_family = :inputs_and_assumptions,
    ),
)
