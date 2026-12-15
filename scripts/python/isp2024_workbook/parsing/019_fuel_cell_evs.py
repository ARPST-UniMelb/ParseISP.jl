# %% [markdown]
# ## Fuel cell EVs
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Distributed Energy Resources: Fuel Cell Electric Vehicles (FCEVs)
#
# Source text: title `B2:B2`; notes `B3:B3`.

# %%
fuel_cell_evs_text_01 = read_text_section(
    "Fuel cell EVs",
    "Distributed Energy Resources: Fuel Cell Electric Vehicles (FCEVs)",
    title_range="B2:B2",
    note_ranges=("B3:B3",),
)
show_text_section(fuel_cell_evs_text_01)

# %% [markdown]
# ### Consultant forecast mapping
#
# Table set: title `B5:B5`; notes `none`; table `B6:E7`.

# %%
fuel_cell_evs_mapping = read_table_set(
    "Fuel cell EVs",
    "consultant forecast mapping",
    title_range="B5:B5",
    note_ranges=(),
    table_range="B6:E7",
)
show_table(fuel_cell_evs_mapping)

# %% [markdown]
# ### FCEV uptake description
#
# Source text: title `B8:B8`; notes `B9:B9`.

# %%
fuel_cell_evs_uptake_description = read_text_section(
    "Fuel cell EVs",
    "FCEV uptake description",
    title_range="B8:B8",
    note_ranges=("B9:B9",),
)
show_text_section(fuel_cell_evs_uptake_description)

# %% [markdown]
# ### FCEV (Uptake, Number of vehicles) — Progressive Change

# %%
fuel_cell_evs_progressive_change = read_table_set(
    "Fuel cell EVs",
    "FCEV (Uptake, Number of vehicles) — Progressive Change",
    title_range="B11:B11",
    note_ranges=("B3:B3", "B8:B9"),
    table_range="B12:AH17",
)
show_table(fuel_cell_evs_progressive_change)

# %% [markdown]
# ### FCEV (Uptake, Number of vehicles) — Step Change

# %%
fuel_cell_evs_step_change = read_table_set(
    "Fuel cell EVs",
    "FCEV (Uptake, Number of vehicles) — Step Change",
    title_range="B19:B19",
    note_ranges=("B3:B3", "B8:B9"),
    table_range="B20:AH25",
)
show_table(fuel_cell_evs_step_change)

# %% [markdown]
# ### FCEV (Uptake, Number of vehicles) — Green Energy Exports

# %%
fuel_cell_evs_green_energy_exports = read_table_set(
    "Fuel cell EVs",
    "FCEV (Uptake, Number of vehicles) — Green Energy Exports",
    title_range="B27:B27",
    note_ranges=("B3:B3", "B8:B9"),
    table_range="B28:AH33",
)
show_table(fuel_cell_evs_green_energy_exports)
