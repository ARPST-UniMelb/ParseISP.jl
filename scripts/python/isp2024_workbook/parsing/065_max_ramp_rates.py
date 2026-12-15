# %% [markdown]
# ## Max Ramp Rates

max_ramp_rates_overview = read_text_section(
    "Max Ramp Rates", "overview", title_range="B2:B2", note_ranges=("B3:B5",)
)
show_text_section(max_ramp_rates_overview)

max_ramp_rates_existing_maximum_ramp_rates = read_table_set(
    "Max Ramp Rates",
    "existing maximum ramp rates",
    title_range="B7:F7",
    note_ranges=(),
    table_range="B8:F72",
)
show_table(max_ramp_rates_existing_maximum_ramp_rates)

max_ramp_rates_new_entrant_maximum_ramp_rates = read_table_set(
    "Max Ramp Rates",
    "new entrant maximum ramp rates",
    title_range="H7:J7",
    note_ranges=("B4:B5", "H15:J15"),
    table_range="H8:J14",
)
show_table(max_ramp_rates_new_entrant_maximum_ramp_rates)
