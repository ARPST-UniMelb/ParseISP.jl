# %% [markdown]
# ## Reserves
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Initial regional reserve
#
# Table set: title `B2:B2`; notes `B3:B6, B14:B14`; table `B8:C13`.

# %%
reserves_initial_regional_reserve = read_table_set(
    "Reserves",
    "Initial regional reserve",
    title_range="B2:B2",
    note_ranges=("B3:B6", "B14:B14"),
    table_range="B8:C13",
)
show_table(reserves_initial_regional_reserve)
