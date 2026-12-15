register_source_specs!(
    _isp2026_xlsx_source(
        id = :rooftop_pv_consultant_forecast_mapping,
        worksheet = "Rooftop PV",
        cell_range = "B9:E10",
        title_range = "B8:E8",
        note_ranges = ["B2:B4", "M2:N2"],
        description = "Rooftop PV, Consultant forecast mapping",
        source_family = :inputs_and_assumptions,
    ),
)
