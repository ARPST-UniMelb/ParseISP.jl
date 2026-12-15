# %% [markdown]
# ## Generation limits
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Generator operating limits
#
# Source text: title `B2:B2`; notes `none`.

# %%
generation_limits_text_01 = read_text_section(
    "Generation limits",
    "Generator operating limits",
    title_range="B2:B2",
    note_ranges=(),
)
show_text_section(generation_limits_text_01)

# %% [markdown]
# ### Source notes 2
#
# Source text: title `B4:B4`; notes `B5:I5`.

# %%
generation_limits_text_02 = read_text_section(
    "Generation limits", "source notes 2", title_range="B4:B4", note_ranges=("B5:I5",)
)
show_text_section(generation_limits_text_02)

# %% [markdown]
# ### Coal minimum stable level
#
# Table set: title `B7:B7`; notes `none`; table `B8:D52`.

# %%
generation_limits_table_01 = read_table_set(
    "Generation limits",
    "Coal minimum stable level",
    title_range="B7:B7",
    note_ranges=(),
    table_range="B8:D52",
)
show_table(generation_limits_table_01)
