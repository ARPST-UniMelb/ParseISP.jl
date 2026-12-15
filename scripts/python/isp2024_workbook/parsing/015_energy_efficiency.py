# %% [markdown]
# ## Energy Efficiency
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Energy Efficiency (GWh)
#
# Source text: title `B2:L2`; notes `B3:B4`.

# %%
energy_efficiency_text_01 = read_text_section(
    "Energy Efficiency",
    "Energy Efficiency (GWh)",
    title_range="B2:L2",
    note_ranges=("B3:B4",),
)
show_text_section(energy_efficiency_text_01)

# %% [markdown]
# ### Consultant forecast mapping
#
# Table set: title `B6:B6`; notes `B3:B3`; table `B7:F8`.

# %%
energy_efficiency_consultant_forecast_mapping = read_table_set(
    "Energy Efficiency",
    "Consultant forecast mapping",
    title_range="B6:B6",
    note_ranges=("B3:B3",),
    table_range="B7:F8",
)
show_table(energy_efficiency_consultant_forecast_mapping)

# %% [markdown]
# ### Residential Energy Efficiency (GWh)
#
# Source text: title `B10:B10`; notes `none`.

# %%
energy_efficiency_text_02 = read_text_section(
    "Energy Efficiency",
    "Residential Energy Efficiency (GWh)",
    title_range="B10:B10",
    note_ranges=(),
)
show_text_section(energy_efficiency_text_02)

# %% [markdown]
# ### Residential Energy Efficiency (GWh) — Progressive Change
#
# Table set: title `B12:B12`; notes `K2:L2, B3:B4, B10:B10`; table `B13:AG18`.

# %%
energy_efficiency_residential_progressive_change = read_table_set(
    "Energy Efficiency",
    "Residential Energy Efficiency (GWh) — Progressive Change",
    title_range="B12:B12",
    note_ranges=("K2:L2", "B3:B4", "B10:B10"),
    table_range="B13:AG18",
)
show_table(energy_efficiency_residential_progressive_change)

# %% [markdown]
# ### Residential Energy Efficiency (GWh) — Step Change
#
# Table set: title `B20:B20`; notes `K2:L2, B3:B4, B10:B10`; table `B21:AG26`.

# %%
energy_efficiency_residential_step_change = read_table_set(
    "Energy Efficiency",
    "Residential Energy Efficiency (GWh) — Step Change",
    title_range="B20:B20",
    note_ranges=("K2:L2", "B3:B4", "B10:B10"),
    table_range="B21:AG26",
)
show_table(energy_efficiency_residential_step_change)

# %% [markdown]
# ### Residential Energy Efficiency (GWh) — Green Energy Exports
#
# Table set: title `B28:B28`; notes `K2:L2, B3:B4, B10:B10`; table `B29:AG34`.

# %%
energy_efficiency_residential_green_energy_exports = read_table_set(
    "Energy Efficiency",
    "Residential Energy Efficiency (GWh) — Green Energy Exports",
    title_range="B28:B28",
    note_ranges=("K2:L2", "B3:B4", "B10:B10"),
    table_range="B29:AG34",
)
show_table(energy_efficiency_residential_green_energy_exports)

# %% [markdown]
# ### Green Energy Exports helper total

# %%
energy_efficiency_green_energy_exports_helper = read_source_block(
    "Energy Efficiency",
    "Green Energy Exports helper total",
    role="calculation",
    cell_range="H35:H35",
)
show_source_block(energy_efficiency_green_energy_exports_helper)

# %% [markdown]
# ### Residential Energy Efficiency (GWh) — Reduced Energy Efficiency (Sensitivity)
#
# Table set: title `B36:B36`; notes `K2:L2, B3:B4, B10:B10`; table `B37:AG42`.

# %%
energy_efficiency_residential_reduced_sensitivity = read_table_set(
    "Energy Efficiency",
    "Residential Energy Efficiency (GWh) — Reduced Energy Efficiency (Sensitivity)",
    title_range="B36:B36",
    note_ranges=("K2:L2", "B3:B4", "B10:B10"),
    table_range="B37:AG42",
)
show_table(energy_efficiency_residential_reduced_sensitivity)

# %% [markdown]
# ### Business Energy Efficiency (GWh)
#
# Source text: title `B44:B44`; notes `none`.

# %%
energy_efficiency_text_03 = read_text_section(
    "Energy Efficiency",
    "Business Energy Efficiency (GWh)",
    title_range="B44:B44",
    note_ranges=(),
)
show_text_section(energy_efficiency_text_03)

# %% [markdown]
# ### Business Energy Efficiency (GWh) — Progressive Change
#
# Table set: title `B46:B46`; notes `K2:L2, B3:B4, B44:B44`; table `B47:AG52`.

# %%
energy_efficiency_business_progressive_change = read_table_set(
    "Energy Efficiency",
    "Business Energy Efficiency (GWh) — Progressive Change",
    title_range="B46:B46",
    note_ranges=("K2:L2", "B3:B4", "B44:B44"),
    table_range="B47:AG52",
)
show_table(energy_efficiency_business_progressive_change)

# %% [markdown]
# ### Business Energy Efficiency (GWh) — Step Change
#
# Table set: title `B54:B54`; notes `K2:L2, B3:B4, B44:B44`; table `B55:AG60`.

# %%
energy_efficiency_business_step_change = read_table_set(
    "Energy Efficiency",
    "Business Energy Efficiency (GWh) — Step Change",
    title_range="B54:B54",
    note_ranges=("K2:L2", "B3:B4", "B44:B44"),
    table_range="B55:AG60",
)
show_table(energy_efficiency_business_step_change)

# %% [markdown]
# ### Business Energy Efficiency (GWh) — Green Energy Exports
#
# Table set: title `B62:B62`; notes `K2:L2, B3:B4, B44:B44`; table `B63:AG68`.

# %%
energy_efficiency_business_green_energy_exports = read_table_set(
    "Energy Efficiency",
    "Business Energy Efficiency (GWh) — Green Energy Exports",
    title_range="B62:B62",
    note_ranges=("K2:L2", "B3:B4", "B44:B44"),
    table_range="B63:AG68",
)
show_table(energy_efficiency_business_green_energy_exports)

# %% [markdown]
# ### Business Energy Efficiency (GWh) — Reduced Energy Efficiency (Sensitivity)
#
# Table set: title `B70:B70`; notes `K2:L2, B3:B4, B44:B44`; table `B71:AG76`.

# %%
energy_efficiency_business_reduced_sensitivity = read_table_set(
    "Energy Efficiency",
    "Business Energy Efficiency (GWh) — Reduced Energy Efficiency (Sensitivity)",
    title_range="B70:B70",
    note_ranges=("K2:L2", "B3:B4", "B44:B44"),
    table_range="B71:AG76",
)
show_table(energy_efficiency_business_reduced_sensitivity)
