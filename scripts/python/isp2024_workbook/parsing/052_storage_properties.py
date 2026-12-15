# %% [markdown]
# ## Storage properties
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Battery properties
#
# Table set: title `B2:B2`; notes `B14:B18`; table `B4:H13`.

# %%
storage_properties_table_01 = read_table_set(
    "Storage properties",
    "Battery properties",
    title_range="B2:B2",
    note_ranges=("B14:B18",),
    table_range="B4:H13",
)
show_table(storage_properties_table_01)

# %% [markdown]
# ### Pumped hydro properties
#
# Table set: title `B20:B20`; notes `B27:B31`; table `B22:K26`.

# %%
storage_properties_table_02 = read_table_set(
    "Storage properties",
    "Pumped hydro properties",
    title_range="B20:B20",
    note_ranges=("B27:B31",),
    table_range="B22:K26",
)
show_table(storage_properties_table_02)
