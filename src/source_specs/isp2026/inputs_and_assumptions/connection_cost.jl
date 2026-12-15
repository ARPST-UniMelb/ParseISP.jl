register_source_specs!(
    _isp2026_xlsx_source(
        id = :connection_cost_wind_and_solar_connection_costs,
        worksheet = "Connection cost",
        cell_range = "B7:J57",
        title_range = "B6:J6",
        note_ranges = ["B2:B4", "B58:J61"],
        description = "Connection cost, Initial connection costs (\$/kW), Wind and solar connection costs",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :connection_cost_other_generation_regional_connection_costs,
        worksheet = "Connection cost",
        cell_range = "B63:R69",
        title_range = "B62:R62",
        note_ranges = ["B2:B4", "B64:R64", "B70:R73"],
        description = "Connection cost, Initial other-generation regional connection costs (\$/kW) by region. Row 64 records table note markers by technology column (C/E: 2; G/H/N: 3).",
        source_family = :inputs_and_assumptions,
    ),
)
