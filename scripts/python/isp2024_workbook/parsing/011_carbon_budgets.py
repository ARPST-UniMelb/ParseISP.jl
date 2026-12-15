# %% [markdown]
# ## Carbon Budgets
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Cumulative NEM-wide carbon budgets
#
# Table set: title `B2:B2`; notes `B3:B5, B11:B14`; table `B7:E10`.

# %%
carbon_budgets_cumulative_nem_wide = read_table_set(
    "Carbon Budgets",
    "Cumulative NEM-wide carbon budgets",
    title_range="B2:B2",
    note_ranges=("B3:B5", "B11:B14"),
    table_range="B7:E10",
)
show_table(carbon_budgets_cumulative_nem_wide)

# %% [markdown]
# ### Cumulative state-based carbon budgets
#
# Table set: title `B16:B16`; notes `B17:B19, B26:B27`; table `B21:E25`.

# %%
carbon_budgets_cumulative_state_based = read_table_set(
    "Carbon Budgets",
    "Cumulative state-based carbon budgets",
    title_range="B16:B16",
    note_ranges=("B17:B19", "B26:B27"),
    table_range="B21:E25",
)
show_table(carbon_budgets_cumulative_state_based)
