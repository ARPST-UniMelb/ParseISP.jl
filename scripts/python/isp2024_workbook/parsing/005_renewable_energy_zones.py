# %% [markdown]
# ## Renewable Energy Zones

renewable_energy_zones_candidate_renewable_energy_zones = read_table_set(
    "Renewable Energy Zones",
    "candidate renewable energy zones",
    title_range="B2:B2",
    note_ranges=("B3:B5",),
    table_range="B7:G50",
)
show_table(renewable_energy_zones_candidate_renewable_energy_zones)

renewable_energy_zones_rez_map = read_text_section(
    "Renewable Energy Zones", "rez map", title_range="I2:I2", note_ranges=("I41:O47",)
)
show_text_section(renewable_energy_zones_rez_map)

renewable_energy_zones_regional_cost_zone_map = read_text_section(
    "Renewable Energy Zones",
    "regional cost zone map",
    title_range="Q2:Q2",
    note_ranges=("Q41:W45",),
)
show_text_section(renewable_energy_zones_regional_cost_zone_map)

renewable_energy_zones_rez_notes = read_text_section(
    "Renewable Energy Zones",
    "rez notes",
    title_range="B52:B52",
    note_ranges=("B53:B59",),
)
show_text_section(renewable_energy_zones_rez_notes)
