# %% [markdown]
# ## Existing Gen Data Summary
#
# Summary (calculated) of the generator technical data.

# %% [markdown]
# ### Existing generation data summary
#
# Summarises technical data for existing, committed, anticipated, and additional generators.
#
# Table set ranges: title `Existing Gen Data Summary!B3:AT3`; notes `Existing Gen Data Summary!B4:AT7`; table `Existing Gen Data Summary!B10:AT738`.

# %%
existing_gen_data_summary_existing_generation_data_summary = parse_table_set(
    "Existing Gen Data Summary",
    "Existing generation data summary",
    title_range="B3:AT3",
    note_ranges=("B4:AT7",),
    table_range="B10:AT738",
    header_rows=3,
)
show_table(existing_gen_data_summary_existing_generation_data_summary)
