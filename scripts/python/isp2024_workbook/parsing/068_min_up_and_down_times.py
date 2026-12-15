# %% [markdown]
# ## Min Up&Down Times

min_up_down_times_overview = read_text_section(
    "Min Up&Down Times", "overview", title_range="B2:B2", note_ranges=("B3:B5",)
)
show_text_section(min_up_down_times_overview)

min_up_down_times_existing_minimum_up_and_down_times = read_table_set(
    "Min Up&Down Times",
    "existing minimum up and down times",
    title_range="B7:E7",
    note_ranges=(),
    table_range="B8:E25",
)
show_table(min_up_down_times_existing_minimum_up_and_down_times)

min_up_down_times_new_entrant_minimum_up_and_down_times = read_table_set(
    "Min Up&Down Times",
    "new entrant minimum up and down times in hours",
    title_range="G7:H7",
    note_ranges=("B2:B5", "G13:H13"),
    table_range="G8:H12",
)
show_table(min_up_down_times_new_entrant_minimum_up_and_down_times)
