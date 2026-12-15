# %% [markdown]
# ## Generator Reliability Settings

generator_reliability_settings_overview = read_text_section(
    "Generator Reliability Settings",
    "overview",
    title_range="B2:C2",
    note_ranges=("B3:B7",),
)
show_text_section(generator_reliability_settings_overview)

generator_reliability_settings_existing_long_duration_outages = read_table_set(
    "Generator Reliability Settings",
    "existing long-duration outages",
    title_range="B9:D9",
    note_ranges=("B3:B5",),
    table_range="B10:D14",
)
show_table(generator_reliability_settings_existing_long_duration_outages)

generator_reliability_settings_existing_generator_outages = read_table_set(
    "Generator Reliability Settings",
    "existing generator outages",
    title_range="B18:G18",
    note_ranges=("B29:G36",),
    table_range="B19:G28",
)
show_table(generator_reliability_settings_existing_generator_outages)

generator_reliability_settings_new_entrant_outages = read_table_set(
    "Generator Reliability Settings",
    "new entrant outages",
    title_range="I18:N18",
    note_ranges=("I41:N46",),
    table_range="I19:N40",
)
show_table(generator_reliability_settings_new_entrant_outages)

generator_reliability_settings_forecast_full_outage_rates = read_text_section(
    "Generator Reliability Settings",
    "forecast full outage rates",
    title_range="B48:B48",
    note_ranges=(),
)
show_text_section(generator_reliability_settings_forecast_full_outage_rates)

generator_reliability_settings_full_outage_rate_forecast = read_table_set(
    "Generator Reliability Settings",
    "Outage rate projections — Existing generators Full Outage Rate Forecast (%)",
    title_range="B50:B50",
    note_ranges=("B6:B6", "B48:B48"),
    table_range="B51:L56",
)
show_table(generator_reliability_settings_full_outage_rate_forecast)

generator_reliability_settings_partial_outage_rate_forecast = read_table_set(
    "Generator Reliability Settings",
    "Outage rate projections — Existing generators Partial Outage Rate Forecast (%)",
    title_range="B58:B58",
    note_ranges=("B6:B6", "B48:B48"),
    table_range="B59:L64",
)
show_table(generator_reliability_settings_partial_outage_rate_forecast)
