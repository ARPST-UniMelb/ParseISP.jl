register_source_specs!(
    _isp2026_xlsx_source(
        id = :ev_v2g_consultant_forecast_mapping,
        worksheet = "EV V2G",
        cell_range = "B9:E10",
        title_range = "B8:E8",
        description = "EV V2G, Consultant forecast mapping",
        source_family = :inputs_and_assumptions,
    ),
)
