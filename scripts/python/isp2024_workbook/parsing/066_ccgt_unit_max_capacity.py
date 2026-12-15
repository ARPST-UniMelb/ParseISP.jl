# %% [markdown]
# ## CCGT Unit Max Capacity
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### CCGTs Modelled as separate gas and steam turbines  (Time-Sequential Model)
#
# Source text: title `B2:B2`; notes `B3:B4`.

# %%
ccgt_unit_max_capacity_text_01 = read_text_section(
    "CCGT Unit Max Capacity",
    "CCGTs Modelled as separate gas and steam turbines  (Time-Sequential Model)",
    title_range="B2:B2",
    note_ranges=("B3:B4",),
)
show_text_section(ccgt_unit_max_capacity_text_01)

# %% [markdown]
# ### CCGTs Modelled as separate gas and steam turbines (Time-Sequential Model) — Existing generators
#
# Table set: title `B6:B6`; notes `B2:B4`; table `B7:E23`.

# %%
ccgt_unit_max_capacity_existing_generators = read_table_set(
    "CCGT Unit Max Capacity",
    "CCGTs Modelled as separate gas and steam turbines (Time-Sequential Model) — Existing generators",
    title_range="B6:B6",
    note_ranges=("B2:B4",),
    table_range="B7:E23",
)
show_table(ccgt_unit_max_capacity_existing_generators)
