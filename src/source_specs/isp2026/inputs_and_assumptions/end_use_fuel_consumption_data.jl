register_source_specs!(
    _isp2026_xlsx_source(
        id = :end_use_fuel_consumption_data_end_use_fuel_consumption_slower_growth,
        worksheet = "End use fuel consumption data",
        cell_range = "B6:AF15",
        title_range = "B4:AF4",
        note_ranges = ["B2:B2", "B39:B39"],
        description = "End use fuel consumption data, End-use fuel consumption by scenario (petajoules [PJ]/year) — Slower Growth",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :end_use_fuel_consumption_data_end_use_fuel_consumption_step_change,
        worksheet = "End use fuel consumption data",
        cell_range = "B17:AF26",
        title_range = "B4:AF4",
        note_ranges = ["B2:B2", "B39:B39"],
        description = "End use fuel consumption data, End-use fuel consumption by scenario (petajoules [PJ]/year) — Step Change",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :end_use_fuel_consumption_data_end_use_fuel_consumption_accelerated_transition,
        worksheet = "End use fuel consumption data",
        cell_range = "B28:AF37",
        title_range = "B4:AF4",
        note_ranges = ["B2:B2", "B39:B39"],
        description = "End use fuel consumption data, End-use fuel consumption by scenario (petajoules [PJ]/year) — Accelerated Transition",
        source_family = :inputs_and_assumptions,
    ),
)
