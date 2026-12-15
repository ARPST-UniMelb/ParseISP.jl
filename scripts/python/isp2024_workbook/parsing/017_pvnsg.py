# %% [markdown]
# ## PVNSG

pvnsg_overview = read_text_section(
    "PVNSG", "overview", title_range="B2:B2", note_ranges=("B3:B5",)
)
show_text_section(pvnsg_overview)

pvnsg_source_note = read_text_section(
    "PVNSG", "source note", title_range="P2:P2", note_ranges=("Q2:Q2",)
)
show_text_section(pvnsg_source_note)

pvnsg_consultant_forecast_mapping = read_table_set(
    "PVNSG",
    "consultant forecast mapping",
    title_range="B6:B6",
    note_ranges=("B2:B4", "P2:Q2"),
    table_range="B7:E8",
)
show_table(pvnsg_consultant_forecast_mapping)

pvnsg_capacity_overview = read_text_section(
    "PVNSG", "capacity overview", title_range="B10:B10", note_ranges=("B11:B11",)
)
show_text_section(pvnsg_capacity_overview)

pvnsg_capacity_progressive_change = read_table_set(
    "PVNSG",
    "Capacity (MW) — Progressive Change",
    title_range="B13:B13",
    note_ranges=("B2:B5", "P2:Q2", "B10:B11"),
    table_range="B14:AG19",
)
show_table(pvnsg_capacity_progressive_change)

pvnsg_capacity_step_change = read_table_set(
    "PVNSG",
    "Capacity (MW) — Step Change",
    title_range="B21:B21",
    note_ranges=("B2:B5", "P2:Q2", "B10:B11"),
    table_range="B22:AG27",
)
show_table(pvnsg_capacity_step_change)

pvnsg_capacity_green_energy_exports = read_table_set(
    "PVNSG",
    "Capacity (MW) — Green Energy Exports",
    title_range="B29:B29",
    note_ranges=("B2:B5", "P2:Q2", "B10:B11"),
    table_range="B30:AG35",
)
show_table(pvnsg_capacity_green_energy_exports)

pvnsg_energy_overview = read_text_section(
    "PVNSG", "energy overview", title_range="B37:B37", note_ranges=("B38:B38",)
)
show_text_section(pvnsg_energy_overview)

pvnsg_energy_progressive_change = read_table_set(
    "PVNSG",
    "Energy (GWh) — Progressive Change",
    title_range="B40:B40",
    note_ranges=("B2:B5", "P2:Q2", "B37:B38"),
    table_range="B41:AG46",
)
show_table(pvnsg_energy_progressive_change)

pvnsg_energy_step_change = read_table_set(
    "PVNSG",
    "Energy (GWh) — Step Change",
    title_range="B48:B48",
    note_ranges=("B2:B5", "P2:Q2", "B37:B38"),
    table_range="B49:AG54",
)
show_table(pvnsg_energy_step_change)

pvnsg_energy_green_energy_exports = read_table_set(
    "PVNSG",
    "Energy (GWh) — Green Energy Exports",
    title_range="B56:B56",
    note_ranges=("B2:B5", "P2:Q2", "B37:B38"),
    table_range="B57:AG62",
)
show_table(pvnsg_energy_green_energy_exports)
