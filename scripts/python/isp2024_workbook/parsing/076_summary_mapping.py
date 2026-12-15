# %% [markdown]
# ## Summary Mapping
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Summary Mapping
#
# Table set: title `B2:B2`; notes `none`; table `B4:AG258`.

# %%
summary_mapping_table_01 = read_table_set(
    "Summary Mapping",
    "Summary Mapping",
    title_range="B2:B2",
    note_ranges=(),
    table_range="B4:AG258",
)
show_table(summary_mapping_table_01)

# %% [markdown]
# ### Table 2
#
# Table set: title `None`; notes `none`; table `B261:AG290`.

# %%
summary_mapping_table_02 = read_table_set(
    "Summary Mapping",
    "table 2",
    title_range=None,
    note_ranges=(),
    table_range="B261:AG290",
)
show_table(summary_mapping_table_02)

# %% [markdown]
# ### Table 3
#
# Table set: title `None`; notes `none`; table `B293:AG311`.

# %%
summary_mapping_table_03 = read_table_set(
    "Summary Mapping",
    "table 3",
    title_range=None,
    note_ranges=(),
    table_range="B293:AG311",
)
show_table(summary_mapping_table_03)

# %% [markdown]
# ### Table 4
#
# Table set: title `None`; notes `none`; table `B314:AG370`.

# %%
summary_mapping_table_04 = read_table_set(
    "Summary Mapping",
    "table 4",
    title_range=None,
    note_ranges=(),
    table_range="B314:AG370",
)
show_table(summary_mapping_table_04)

# %% [markdown]
# ### Table 5
#
# Table set: title `None`; notes `none`; table `B372:AG387`.

# %%
summary_mapping_table_05 = read_table_set(
    "Summary Mapping",
    "table 5",
    title_range=None,
    note_ranges=(),
    table_range="B372:AG387",
)
show_table(summary_mapping_table_05)

# %% [markdown]
# ### Table 6
#
# Table set: title `None`; notes `none`; table `B390:AG680`.

# %%
summary_mapping_table_06 = read_table_set(
    "Summary Mapping",
    "table 6",
    title_range=None,
    note_ranges=(),
    table_range="B390:AG680",
)
show_table(summary_mapping_table_06)
