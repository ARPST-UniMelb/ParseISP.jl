# %% [markdown]
# ## Existing Gen Data Summary
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Generator Summary - Existing, Committed and Anticipated generators
#
# Source text: title `B2:B2`; notes `B3:B7`.

# %%
existing_gen_data_summary_text_01 = read_text_section(
    "Existing Gen Data Summary",
    "Generator Summary - Existing, Committed and Anticipated generators",
    title_range="B2:B2",
    note_ranges=("B3:B7",),
)
show_text_section(existing_gen_data_summary_text_01)

# %% [markdown]
# ### Existing generators
#
# Table set: title `B9:B9`; notes `none`; table `B10:U264`.

# %%
existing_gen_data_summary_table_01 = read_table_set(
    "Existing Gen Data Summary",
    "Existing generators",
    title_range="B9:B9",
    note_ranges=(),
    table_range="B10:U264",
)
show_table(existing_gen_data_summary_table_01)

# %% [markdown]
# ### Committed generators
#
# Table set: title `B267:B267`; notes `none`; table `B268:U297`.

# %%
existing_gen_data_summary_table_02 = read_table_set(
    "Existing Gen Data Summary",
    "Committed generators",
    title_range="B267:B267",
    note_ranges=(),
    table_range="B268:U297",
)
show_table(existing_gen_data_summary_table_02)

# %% [markdown]
# ### Anticipated projects
#
# Table set: title `B300:B300`; notes `none`; table `A301:U319`.

# %%
existing_gen_data_summary_table_03 = read_table_set(
    "Existing Gen Data Summary",
    "Anticipated projects",
    title_range="B300:B300",
    note_ranges=(),
    table_range="A301:U319",
)
show_table(existing_gen_data_summary_table_03)

# %% [markdown]
# ### Existing, Committed and Anticipated batteries
#
# Table set: title `B321:B321`; notes `B2:B7`; table `B322:U378`.

# %%
existing_gen_data_summary_existing_committed_and_anticipated_batteries = read_table_set(
    "Existing Gen Data Summary",
    "Existing, Committed and Anticipated batteries",
    title_range="B321:B321",
    note_ranges=("B2:B7",),
    table_range="B322:U378",
)
show_table(existing_gen_data_summary_existing_committed_and_anticipated_batteries)

# %% [markdown]
# ### Additional projects
#
# Table set: title `B381:B381`; notes `none`; table `A382:U397`.

# %%
existing_gen_data_summary_table_05 = read_table_set(
    "Existing Gen Data Summary",
    "Additional projects",
    title_range="B381:B381",
    note_ranges=(),
    table_range="A382:U397",
)
show_table(existing_gen_data_summary_table_05)
