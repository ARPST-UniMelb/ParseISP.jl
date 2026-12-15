# %% [markdown]
# ## Assumptions Summary

assumptions_summary_overview = read_text_section(
    "Assumptions Summary", "overview", title_range="B2:B2", note_ranges=("B3:B4",)
)
show_text_section(assumptions_summary_overview)

assumptions_summary_version_history = read_table_set(
    "Assumptions Summary",
    "version history",
    title_range="B6:B6",
    note_ranges=(),
    table_range="B7:D28",
)
show_table(assumptions_summary_version_history)

assumptions_summary_worksheet_descriptions = read_table_set(
    "Assumptions Summary",
    "worksheet descriptions",
    title_range="B33:B33",
    note_ranges=("B3:B3",),
    table_range="B34:E107",
)
show_table(assumptions_summary_worksheet_descriptions)

assumptions_summary_supporting_materials = read_table_set(
    "Assumptions Summary",
    "supporting materials",
    title_range="B109:E109",
    note_ranges=("B3:B3",),
    table_range="B110:E133",
)
show_table(assumptions_summary_supporting_materials)
