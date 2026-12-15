# %% [markdown]
# ## Rooftop PV

rooftop_pv_overview = read_text_section(
    "Rooftop PV", "overview", title_range="B2:B2", note_ranges=("B3:B5",)
)
show_text_section(rooftop_pv_overview)

rooftop_pv_source_note = read_text_section(
    "Rooftop PV", "source note", title_range="K2:K2", note_ranges=("L2:L2",)
)
show_text_section(rooftop_pv_source_note)

rooftop_pv_consultant_forecast_mapping = read_table_set(
    "Rooftop PV",
    "consultant forecast mapping",
    title_range="B6:B6",
    note_ranges=("B2:B4", "K2:L2"),
    table_range="B7:E8",
)
show_table(rooftop_pv_consultant_forecast_mapping)

rooftop_pv_capacity_overview = read_text_section(
    "Rooftop PV", "capacity overview", title_range="B10:B10", note_ranges=("B11:B11",)
)
show_text_section(rooftop_pv_capacity_overview)

rooftop_pv_capacity_progressive_change = read_table_set(
    "Rooftop PV",
    "Rooftop PV (Capacity, MW) — Progressive Change",
    title_range="B13:B13",
    note_ranges=("B2:B5", "K2:L2", "B10:B11"),
    table_range="B14:AG19",
)
show_table(rooftop_pv_capacity_progressive_change)

rooftop_pv_capacity_step_change = read_table_set(
    "Rooftop PV",
    "Rooftop PV (Capacity, MW) — Step Change",
    title_range="B21:B21",
    note_ranges=("B2:B5", "K2:L2", "B10:B11"),
    table_range="B22:AG27",
)
show_table(rooftop_pv_capacity_step_change)

rooftop_pv_capacity_green_energy_exports = read_table_set(
    "Rooftop PV",
    "Rooftop PV (Capacity, MW) — Green Energy Exports",
    title_range="B29:B29",
    note_ranges=("B2:B5", "K2:L2", "B10:B11"),
    table_range="B30:AG35",
)
show_table(rooftop_pv_capacity_green_energy_exports)

rooftop_pv_energy_overview = read_text_section(
    "Rooftop PV", "energy overview", title_range="B37:B37", note_ranges=("B38:B38",)
)
show_text_section(rooftop_pv_energy_overview)

rooftop_pv_energy_progressive_change = read_table_set(
    "Rooftop PV",
    "Rooftop PV (Energy, GWh) — Progressive Change",
    title_range="B40:B40",
    note_ranges=("B2:B5", "K2:L2", "B37:B38"),
    table_range="B41:AG46",
)
show_table(rooftop_pv_energy_progressive_change)

rooftop_pv_energy_step_change = read_table_set(
    "Rooftop PV",
    "Rooftop PV (Energy, GWh) — Step Change",
    title_range="B48:B48",
    note_ranges=("B2:B5", "K2:L2", "B37:B38"),
    table_range="B49:AG54",
)
show_table(rooftop_pv_energy_step_change)

rooftop_pv_energy_green_energy_exports = read_table_set(
    "Rooftop PV",
    "Rooftop PV (Energy, GWh) — Green Energy Exports",
    title_range="B56:B56",
    note_ranges=("B2:B5", "K2:L2", "B37:B38"),
    table_range="B57:AG62",
)
show_table(rooftop_pv_energy_green_energy_exports)
