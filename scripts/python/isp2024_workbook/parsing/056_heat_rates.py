# %% [markdown]
# ## Heat rates

heat_rates_overview = read_text_section(
    "Heat rates", "overview", title_range="B2:B2", note_ranges=("B3:C5",)
)
show_text_section(heat_rates_overview)

heat_rates_existing_committed_anticipated_and_additional_generators = read_table_set(
    "Heat rates",
    "existing, committed, anticipated, and additional generators",
    title_range="B7:D7",
    note_ranges=("B3:B4", "B70:D73"),
    table_range="B8:D69",
)
show_table(heat_rates_existing_committed_anticipated_and_additional_generators)

heat_rates_new_entrant_heat_rates = read_table_set(
    "Heat rates",
    "new entrant heat rates",
    title_range="F7:G7",
    note_ranges=("B3:B4", "F15:G16"),
    table_range="F8:G14",
)
show_table(heat_rates_new_entrant_heat_rates)
