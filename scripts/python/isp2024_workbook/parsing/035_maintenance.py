# %% [markdown]
# ## Maintenance

maintenance_overview = read_text_section(
    "Maintenance", "overview", title_range="B2:B2", note_ranges=("B3:B3",)
)
show_text_section(maintenance_overview)

maintenance_existing_generator_maintenance = read_table_set(
    "Maintenance",
    "Maintenance rate (% of year out of service) and equivalent average planned-outage days per year — Existing generators",
    title_range="B6:D6",
    note_ranges=("B3:B3", "B20:D25"),
    table_range="B7:D19",
)
show_table(maintenance_existing_generator_maintenance)

maintenance_new_entrant_maintenance = read_table_set(
    "Maintenance",
    "Maintenance rate (% of year out of service) and equivalent average planned-outage days per year — New entrant technologies",
    title_range="G6:I6",
    note_ranges=("B3:B3", "G27:I31"),
    table_range="G7:I26",
)
show_table(maintenance_new_entrant_maintenance)
