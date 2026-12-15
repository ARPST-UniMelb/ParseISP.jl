register_source_specs!(
    _isp2026_xlsx_source(
        id = :appliance_uptake_forecasts_residential_appliance_uptake_slower_growth,
        worksheet = "Appliance Uptake Forecasts",
        cell_range = "B14:AG20",
        title_range = "B13:AG13",
        note_ranges = ["B3:B6", "B8:B8", "B10:B11"],
        description = "Appliance Uptake Forecasts, Residential appliance uptake forecasts (TWh) — Slower Growth",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :appliance_uptake_forecasts_residential_appliance_uptake_step_change,
        worksheet = "Appliance Uptake Forecasts",
        cell_range = "B23:AG29",
        title_range = "B22:AG22",
        note_ranges = ["B3:B6", "B8:B8", "B10:B11"],
        description = "Appliance Uptake Forecasts, Residential appliance uptake forecasts (TWh) — Step Change",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :appliance_uptake_forecasts_residential_appliance_uptake_accelerated_transition,
        worksheet = "Appliance Uptake Forecasts",
        cell_range = "B32:AG38",
        title_range = "B31:AG31",
        note_ranges = ["B3:B6", "B8:B8", "B10:B11", "B38:B38", "B39:B39"],
        description = "Appliance Uptake Forecasts, Residential appliance uptake forecasts (TWh) — Accelerated Transition; the WEM* row is qualified by the High-scenario note",
        source_family = :inputs_and_assumptions,
    ),
)
