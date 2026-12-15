# %% [markdown]
# ## GPG Min Stable Level

gpg_min_stable_level_overview = read_text_section(
    "GPG Min Stable Level", "overview", title_range="B2:B2", note_ranges=("B3:C6",)
)
show_text_section(gpg_min_stable_level_overview)

gpg_min_stable_level_existing_minimum_stable_levels = read_table_set(
    "GPG Min Stable Level",
    "existing minimum stable levels",
    title_range="B8:E8",
    note_ranges=(),
    table_range="B9:E34",
)
show_table(gpg_min_stable_level_existing_minimum_stable_levels)

gpg_min_stable_level_new_entrant_minimum_stable_levels = read_table_set(
    "GPG Min Stable Level",
    "new entrant minimum stable levels (% of nameplate)",
    title_range="G8:H8",
    note_ranges=("B5:B5", "G13:H13"),
    table_range="G9:H12",
)
show_table(gpg_min_stable_level_new_entrant_minimum_stable_levels)
