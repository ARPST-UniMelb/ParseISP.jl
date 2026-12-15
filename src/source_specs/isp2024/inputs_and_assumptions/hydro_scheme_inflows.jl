register_source_specs!(
    _isp2024_xlsx_source(
        id = :hydro_scheme_inflows_queensland_and_victoria_schemes,
        worksheet = "Hydro Scheme Inflows",
        cell_range = "B6:O11",
        title_range = "B4:B4",
        note_ranges = ["B2:B2", "B5:B5"],
        description = "Hydro Scheme Inflows, Hydroelectric Storage Inflows (GWh) — Queensland and Victoria schemes",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :hydro_scheme_inflows_tasmania,
        worksheet = "Hydro Scheme Inflows",
        cell_range = "B69:O82",
        title_range = "B67:B67",
        note_ranges = ["B2:B2", "B68:B68"],
        description = "Hydro Scheme Inflows, Hydroelectric Storage Inflows (GWh) — Tasmania",
        source_family = :inputs_and_assumptions,
    ),
)
