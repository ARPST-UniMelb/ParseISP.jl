# %% [markdown]
# ## Emissions intensity

emissions_intensity_overview = read_text_section(
    "Emissions intensity", "overview", title_range="B2:B2", note_ranges=()
)
show_text_section(emissions_intensity_overview)

emissions_intensity_existing_emissions_intensity = read_table_set(
    "Emissions intensity",
    "existing emissions intensity",
    title_range="B4:D4",
    note_ranges=("B5:D5", "B74:D79"),
    table_range="B7:D73",
)
show_table(emissions_intensity_existing_emissions_intensity)

emissions_intensity_new_entrant_emissions_intensity = read_table_set(
    "Emissions intensity",
    "new entrant emissions intensity",
    title_range="F4:I4",
    note_ranges=("F5:I5", "F27:I27"),
    table_range="F7:G26",
)
show_table(emissions_intensity_new_entrant_emissions_intensity)
