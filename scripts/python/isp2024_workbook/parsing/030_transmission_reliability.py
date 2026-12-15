# %% [markdown]
# ## Transmission Reliability
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Transmission Reliability
#
# Table set: title `B2:B2`; notes `B3:B4`; table `B6:G11`.

# %%
transmission_reliability_table_01 = read_table_set(
    "Transmission Reliability",
    "Transmission Reliability",
    title_range="B2:B2",
    note_ranges=("B3:B4",),
    table_range="B6:G11",
)
show_table(transmission_reliability_table_01)
