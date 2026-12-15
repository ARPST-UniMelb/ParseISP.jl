# %% [markdown]
# ## Retirement
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Workbook description
#
# Source text: title `B2:I2`; notes `B3:I4`.

# %%
retirement_description = read_text_section(
    "Retirement", "workbook description", title_range="B2:I2", note_ranges=("B3:I4",)
)
show_text_section(retirement_description)

# %% [markdown]
# ### Expected closure years
#
# Table set: title `B5:E5`; notes `B6:E7, B461:E461`; table `B9:E460`.

# %%
retirement_closure_years = read_table_set(
    "Retirement",
    "expected closure years",
    title_range="B5:E5",
    note_ranges=("B6:E7", "B461:E461"),
    table_range="B9:E460",
)
show_table(retirement_closure_years)

# %% [markdown]
# ### Retirement costs
#
# Table set: title `H5:I5`; notes `H6:I6`; table `H9:I16`.

# %%
retirement_costs = read_table_set(
    "Retirement",
    "retirement costs",
    title_range="H5:I5",
    note_ranges=("H6:I6",),
    table_range="H9:I16",
)
show_table(retirement_costs)
