# %% [markdown]
# ## Hydrogen demand_Export&Steel
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Total hydrogen export from NEM electrolysers (Mt of H2)
#
# Source text: title `B4:B4`; notes `B5:B5`.

# %%
hydrogen_demand_export_and_steel_text_02 = read_text_section(
    "Hydrogen demand_Export&Steel",
    "Total hydrogen export from NEM electrolysers (Mt of H2)",
    title_range="B4:B4",
    note_ranges=("B5:B5",),
)
show_text_section(hydrogen_demand_export_and_steel_text_02)

# %% [markdown]
# ### Consultant forecast mapping
#
# Table set: title `B7:B7`; notes `none`; table `B8:E9`.

# %%
hydrogen_demand_export_and_steel_consultant_forecast_mapping = read_table_set(
    "Hydrogen demand_Export&Steel",
    "Consultant forecast mapping",
    title_range="B7:B7",
    note_ranges=(),
    table_range="B8:E9",
)
show_table(hydrogen_demand_export_and_steel_consultant_forecast_mapping)

# %% [markdown]
# ### Total hydrogen export from NEM electrolysers (Mt of H2) — Progressive Change
#
# Table set: title `B11:B11`; notes `B4:B5`; table `B12:AH13`.

# %%
hydrogen_demand_export_and_steel_export_progressive_change = read_table_set(
    "Hydrogen demand_Export&Steel",
    "Total hydrogen export from NEM electrolysers (Mt of H2) — Progressive Change",
    title_range="B11:B11",
    note_ranges=("B4:B5",),
    table_range="B12:AH13",
)
show_table(hydrogen_demand_export_and_steel_export_progressive_change)

# %% [markdown]
# ### Total hydrogen export from NEM electrolysers (Mt of H2) — Step Change
#
# Table set: title `B15:B15`; notes `B4:B5`; table `B16:AH17`.

# %%
hydrogen_demand_export_and_steel_export_step_change = read_table_set(
    "Hydrogen demand_Export&Steel",
    "Total hydrogen export from NEM electrolysers (Mt of H2) — Step Change",
    title_range="B15:B15",
    note_ranges=("B4:B5",),
    table_range="B16:AH17",
)
show_table(hydrogen_demand_export_and_steel_export_step_change)

# %% [markdown]
# ### Total hydrogen export from NEM electrolysers (Mt of H2) — Green Energy Exports
#
# Table set: title `B19:B19`; notes `B4:B5`; table `B20:AH21`.

# %%
hydrogen_demand_export_and_steel_export_green_energy_exports = read_table_set(
    "Hydrogen demand_Export&Steel",
    "Total hydrogen export from NEM electrolysers (Mt of H2) — Green Energy Exports",
    title_range="B19:B19",
    note_ranges=("B4:B5",),
    table_range="B20:AH21",
)
show_table(hydrogen_demand_export_and_steel_export_green_energy_exports)

# %% [markdown]
# ### Additional hydrogen demand for green steel production (Mt of H2)
#
# Source text: title `B23:B23`; notes `B24:B24`.

# %%
hydrogen_demand_export_and_steel_text_03 = read_text_section(
    "Hydrogen demand_Export&Steel",
    "Additional hydrogen demand for green steel production (Mt of H2)",
    title_range="B23:B23",
    note_ranges=("B24:B24",),
)
show_text_section(hydrogen_demand_export_and_steel_text_03)

# %% [markdown]
# ### Additional hydrogen demand for green steel production (Mt of H2) — Green Energy Exports
#
# Table set: title `B26:B26`; notes `B23:B24`; table `B27:AH28`.

# %%
hydrogen_demand_export_and_steel_green_steel_hydrogen_green_energy_exports = read_table_set(
    "Hydrogen demand_Export&Steel",
    "Additional hydrogen demand for green steel production (Mt of H2) — Green Energy Exports",
    title_range="B26:B26",
    note_ranges=("B23:B24",),
    table_range="B27:AH28",
)
show_table(hydrogen_demand_export_and_steel_green_steel_hydrogen_green_energy_exports)

# %% [markdown]
# ### Electricity demand for green steel production (TWh)
#
# Source text: title `B31:B31`; notes `B32:B33`.

# %%
hydrogen_demand_export_and_steel_text_04 = read_text_section(
    "Hydrogen demand_Export&Steel",
    "Electricity demand for green steel production (TWh)",
    title_range="B31:B31",
    note_ranges=("B32:B33",),
)
show_text_section(hydrogen_demand_export_and_steel_text_04)

# %% [markdown]
# ### Electricity demand for green steel production (TWh) — Green Energy Exports
#
# Table set: title `B35:B35`; notes `B31:B33`; table `B36:AH37`.

# %%
hydrogen_demand_export_and_steel_green_steel_electricity_green_energy_exports = (
    read_table_set(
        "Hydrogen demand_Export&Steel",
        "Electricity demand for green steel production (TWh) — Green Energy Exports",
        title_range="B35:B35",
        note_ranges=("B31:B33",),
        table_range="B36:AH37",
    )
)
show_table(
    hydrogen_demand_export_and_steel_green_steel_electricity_green_energy_exports
)
