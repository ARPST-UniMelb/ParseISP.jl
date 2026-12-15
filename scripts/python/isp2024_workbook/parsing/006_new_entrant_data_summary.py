# %% [markdown]
# ## New Entrant Data Summary
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Generator Summary - New Entrants
#
# Source text: title `B2:B2`; notes `B3:B6`.

# %%
new_entrant_data_summary_text_01 = read_text_section(
    "New Entrant Data Summary",
    "Generator Summary - New Entrants",
    title_range="B2:B2",
    note_ranges=("B3:B6",),
)
show_text_section(new_entrant_data_summary_text_01)

# %% [markdown]
# ### New entrant generators
#
# Table set: title `B8:B8`; notes `B3:B6`; table `B9:X299`.

# %%
new_entrant_data_summary_generators = read_table_set(
    "New Entrant Data Summary",
    "New entrant generators",
    title_range="B8:B8",
    note_ranges=("B3:B6",),
    table_range="B9:X299",
)
show_table(new_entrant_data_summary_generators)
