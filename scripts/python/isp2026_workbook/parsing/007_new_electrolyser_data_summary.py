# %% [markdown]
# ## New Electrolyser Data Summary
#
# Summary (calculated) of the new entrant electrolyser technical data.

# %% [markdown]
# ### Generator Summary - New Entrants Electrolyser; scenario-dependent columns use row 6 scenario labels and row 7 financial-year headers
#
# Summarises technical and cost data for new entrant electrolysers.
#
# Table set ranges: title `New Electrolyser Data Summary!B2:AQ2`; notes `New Electrolyser Data Summary!B5:AQ7`; table `New Electrolyser Data Summary!B5:AQ67`.

# %%
new_electrolyser_data_summary_new_electrolyser_data_summary = parse_table_set(
    "New Electrolyser Data Summary",
    "Generator Summary - New Entrants Electrolyser; scenario-dependent columns use row 6 scenario labels and row 7 financial-year headers",
    title_range="B2:AQ2",
    note_ranges=("B5:AQ7",),
    table_range="B5:AQ67",
    header_rows=3,
)
show_table(new_electrolyser_data_summary_new_electrolyser_data_summary)
