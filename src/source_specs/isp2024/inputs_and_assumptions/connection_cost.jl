register_source_specs!(
    _isp2024_xlsx_source(
        id = :connection_cost_wind_and_solar,
        worksheet = "Connection cost",
        cell_range = "B7:I51",
        title_range = "B6:B6",
        note_ranges = ["B2:B4", "B53:B56"],
        description = "Connection cost, Initial connection costs (\$/kW) — Connection Costs for Wind and Solar",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :connection_cost_other_generation_regional,
        worksheet = "Connection cost",
        cell_range = "B59:Q64",
        title_range = "B58:B58",
        note_ranges = ["B2:B4", "B66:B69"],
        description = "Connection cost, Initial connection costs (\$/kW) — Other generation - regional connection costs derived from connection voltage1 (\$/kW)",
        source_family = :inputs_and_assumptions,
    ),
)
