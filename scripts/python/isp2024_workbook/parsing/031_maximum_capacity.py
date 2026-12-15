# %% [markdown]
# ## Maximum capacity
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Workbook description
#
# Source text: title `B2:B2`; notes `B3:B5`.

# %%
maximum_capacity_description = read_text_section(
    "Maximum capacity",
    "workbook description",
    title_range="B2:B2",
    note_ranges=("B3:B5",),
)
show_text_section(maximum_capacity_description)

# %% [markdown]
# ### Existing generators

# %%
maximum_capacity_existing = read_table_set(
    "Maximum capacity",
    "existing generators",
    title_range="B7:D7",
    note_ranges=("B261:D263",),
    table_range="B8:D260",
)
show_table(maximum_capacity_existing)

# %% [markdown]
# ### Committed projects

# %%
maximum_capacity_committed = read_table_set(
    "Maximum capacity",
    "committed projects",
    title_range="F7:I7",
    note_ranges=("F36:I36",),
    table_range="F8:I35",
)
show_table(maximum_capacity_committed)

# %% [markdown]
# ### Anticipated projects

# %%
maximum_capacity_anticipated = read_table_set(
    "Maximum capacity",
    "anticipated projects",
    title_range="K7:N7",
    note_ranges=("K25:N25",),
    table_range="K8:N24",
)
show_table(maximum_capacity_anticipated)

# %% [markdown]
# ### Existing, committed and anticipated batteries

# %%
maximum_capacity_batteries = read_table_set(
    "Maximum capacity",
    "existing committed and anticipated batteries",
    title_range="P7:U7",
    note_ranges=("P63:U64",),
    table_range="P8:U62",
)
show_table(maximum_capacity_batteries)

# %% [markdown]
# ### Generator nameplate capacity — Additional projects

# %%
maximum_capacity_additional = read_table_set(
    "Maximum capacity",
    "Generator nameplate capacity — Additional projects",
    title_range="W7:AB7",
    note_ranges=("B2:B2", "W22:AB22"),
    table_range="W8:AB21",
)
show_table(maximum_capacity_additional)

# %% [markdown]
# ### Generator nameplate capacity — New generation technologies

# %%
maximum_capacity_new_technologies = read_table_set(
    "Maximum capacity",
    "Generator nameplate capacity — New generation technologies",
    title_range="AD7:AG7",
    note_ranges=("B2:B2", "B5:B5", "AD28:AG28"),
    table_range="AD8:AG27",
)
show_table(maximum_capacity_new_technologies)
