# %% [markdown]
# ## Lead time and project life
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Development, construction and total lead times, and economic and technical lives by technology (years)
#
# Table set: title `B2:B2`; notes `B3:B5, B27:B34`; table `B7:H26`.

# %%
lead_time_and_project_life = read_table_set(
    "Lead time and project life",
    "development, construction and total lead times, and economic and technical lives by technology (years)",
    title_range="B2:B2",
    note_ranges=("B3:B5", "B27:B34"),
    table_range="B7:H26",
)
show_table(lead_time_and_project_life)

# %% [markdown]
# ### Source notes 1
#
# Source text: title `B31:B31`; notes `B32:B34`.

# %%
lead_time_and_project_life_text_01 = read_text_section(
    "Lead time and project life",
    "source notes 1",
    title_range="B31:B31",
    note_ranges=("B32:B34",),
)
show_text_section(lead_time_and_project_life_text_01)
