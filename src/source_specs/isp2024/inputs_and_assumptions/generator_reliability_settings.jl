register_source_specs!(
    _isp2024_xlsx_source(
        id = :generator_reliability_settings_existing_long_duration_outages,
        worksheet = "Generator Reliability Settings",
        cell_range = "B10:D14",
        title_range = "B9:D9",
        note_ranges = ["B3:B5"],
        description = "Generator Reliability Settings, existing long-duration outages",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :generator_reliability_settings_full_outage_rate_forecast,
        worksheet = "Generator Reliability Settings",
        cell_range = "B51:L56",
        title_range = "B50:B50",
        note_ranges = ["B6:B6", "B48:B48"],
        description = "Generator Reliability Settings, Outage rate projections — Existing generators Full Outage Rate Forecast (%)",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :generator_reliability_settings_partial_outage_rate_forecast,
        worksheet = "Generator Reliability Settings",
        cell_range = "B59:L64",
        title_range = "B58:B58",
        note_ranges = ["B6:B6", "B48:B48"],
        description = "Generator Reliability Settings, Outage rate projections — Existing generators Partial Outage Rate Forecast (%)",
        source_family = :inputs_and_assumptions,
    ),
)
