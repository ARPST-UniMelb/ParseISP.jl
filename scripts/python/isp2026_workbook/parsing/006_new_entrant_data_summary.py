# %% [markdown]
# ## New Entrant Data Summary
#
# Summary (calculated) of the new entrant generation and storage technical data.

# %% [markdown]
# ### New entrant data summary
#
# Summarises technical and cost data for new entrant generation and storage technologies.
#
# Table set ranges: title `New Entrant Data Summary!B3:BB3`; notes `New Entrant Data Summary!B4:BB5`; table `New Entrant Data Summary!B9:BB535`.

# %%
new_entrant_data_summary_new_entrant_data_summary = parse_table_set(
    "New Entrant Data Summary",
    "New entrant data summary",
    title_range="B3:BB3",
    note_ranges=("B4:BB5",),
    table_range="B9:BB535",
    header_rows=3,
)
show_table(new_entrant_data_summary_new_entrant_data_summary)
