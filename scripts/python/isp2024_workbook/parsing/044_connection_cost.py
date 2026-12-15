# %% [markdown]
# ## Connection cost
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Initial connection costs ($/kW)
#
# Source text: title `B2:B2`; notes `B3:B4`.

# %%
connection_cost_text_01 = read_text_section(
    "Connection cost",
    "Initial connection costs ($/kW)",
    title_range="B2:B2",
    note_ranges=("B3:B4",),
)
show_text_section(connection_cost_text_01)

# %% [markdown]
# ### Initial connection costs ($/kW) — Connection Costs for Wind and Solar
#
# Table set: title `B6:B6`; notes `B2:B4, B53:B56`; table `B7:I51`.

# %%
connection_cost_wind_and_solar = read_table_set(
    "Connection cost",
    "Initial connection costs ($/kW) — Connection Costs for Wind and Solar",
    title_range="B6:B6",
    note_ranges=("B2:B4", "B53:B56"),
    table_range="B7:I51",
)
show_table(connection_cost_wind_and_solar)

# %% [markdown]
# ### Source notes 2
#
# Source text: title `B53:B53`; notes `B54:B56`.

# %%
connection_cost_text_02 = read_text_section(
    "Connection cost", "source notes 2", title_range="B53:B53", note_ranges=("B54:B56",)
)
show_text_section(connection_cost_text_02)

# %% [markdown]
# ### Initial connection costs ($/kW) — Other generation - regional connection costs derived from connection voltage1 ($/kW)
#
# Table set: title `B58:B58`; notes `B2:B4, B66:B69`; table `B59:Q64`.

# %%
connection_cost_other_generation_regional = read_table_set(
    "Connection cost",
    "Initial connection costs ($/kW) — Other generation - regional connection costs derived from connection voltage1 ($/kW)",
    title_range="B58:B58",
    note_ranges=("B2:B4", "B66:B69"),
    table_range="B59:Q64",
)
show_table(connection_cost_other_generation_regional)

# %% [markdown]
# ### Source notes 3
#
# Source text: title `B66:B66`; notes `B67:B69`.

# %%
connection_cost_text_03 = read_text_section(
    "Connection cost", "source notes 3", title_range="B66:B66", note_ranges=("B67:B69",)
)
show_text_section(connection_cost_text_03)
