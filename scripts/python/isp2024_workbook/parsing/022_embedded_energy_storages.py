# %% [markdown]
# ## Embedded energy storages
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Source notes 1
#
# Source text: title `B2:T2`; notes `B3:B3`.

# %%
embedded_energy_storages_text_01 = read_text_section(
    "Embedded energy storages",
    "source notes 1",
    title_range="B2:T2",
    note_ranges=("B3:B3",),
)
show_text_section(embedded_energy_storages_text_01)

# %% [markdown]
# ### Consultant forecast mapping
#
# Table set: title `B5:B5`; notes `B2:B3`; table `B6:E7`.

# %%
embedded_energy_storages_consultant_forecast_mapping = read_table_set(
    "Embedded energy storages",
    "Consultant forecast mapping",
    title_range="B5:B5",
    note_ranges=("B2:B3",),
    table_range="B6:E7",
)
show_table(embedded_energy_storages_consultant_forecast_mapping)

# %% [markdown]
# ### Embedded energy storages (small-scale batteries, MW)
#
# Source text: title `B9:B9`; notes `B10:B10`.

# %%
embedded_energy_storages_text_02 = read_text_section(
    "Embedded energy storages",
    "Embedded energy storages (small-scale batteries, MW)",
    title_range="B9:B9",
    note_ranges=("B10:B10",),
)
show_text_section(embedded_energy_storages_text_02)

# %% [markdown]
# ### Source notes 3
#
# Source text: title `B12:B12`; notes `B13:B13`.

# %%
embedded_energy_storages_text_03 = read_text_section(
    "Embedded energy storages",
    "source notes 3",
    title_range="B12:B12",
    note_ranges=("B13:B13",),
)
show_text_section(embedded_energy_storages_text_03)

# %% [markdown]
# ### Battery power (MW) of Embedded battery installations by NEM region — Progressive Change
#
# Table set: title `B15:B15`; notes `B2:B3, B9:B13`; table `B16:AH21`.

# %%
embedded_energy_storages_battery_power_progressive_change = read_table_set(
    "Embedded energy storages",
    "Battery power (MW) of Embedded battery installations by NEM region — Progressive Change",
    title_range="B15:B15",
    note_ranges=("B2:B3", "B9:B13"),
    table_range="B16:AH21",
)
show_table(embedded_energy_storages_battery_power_progressive_change)

# %% [markdown]
# ### Battery power (MW) of Embedded battery installations by NEM region — Step Change
#
# Table set: title `B23:B23`; notes `B2:B3, B9:B13`; table `B24:AH29`.

# %%
embedded_energy_storages_battery_power_step_change = read_table_set(
    "Embedded energy storages",
    "Battery power (MW) of Embedded battery installations by NEM region — Step Change",
    title_range="B23:B23",
    note_ranges=("B2:B3", "B9:B13"),
    table_range="B24:AH29",
)
show_table(embedded_energy_storages_battery_power_step_change)

# %% [markdown]
# ### Battery power (MW) of Embedded battery installations by NEM region — Green Energy Exports
#
# Table set: title `B31:B31`; notes `B2:B3, B9:B13`; table `B32:AH37`.

# %%
embedded_energy_storages_battery_power_green_energy_exports = read_table_set(
    "Embedded energy storages",
    "Battery power (MW) of Embedded battery installations by NEM region — Green Energy Exports",
    title_range="B31:B31",
    note_ranges=("B2:B3", "B9:B13"),
    table_range="B32:AH37",
)
show_table(embedded_energy_storages_battery_power_green_energy_exports)

# %% [markdown]
# ### Embedded energy storages (small-scale batteries, degraded MWh)
#
# Source text: title `B39:B39`; notes `none`.

# %%
embedded_energy_storages_text_04 = read_text_section(
    "Embedded energy storages",
    "Embedded energy storages (small-scale batteries, degraded MWh)",
    title_range="B39:B39",
    note_ranges=(),
)
show_text_section(embedded_energy_storages_text_04)

# %% [markdown]
# ### Source notes 5
#
# Source text: title `B41:B41`; notes `B42:B42`.

# %%
embedded_energy_storages_text_05 = read_text_section(
    "Embedded energy storages",
    "source notes 5",
    title_range="B41:B41",
    note_ranges=("B42:B42",),
)
show_text_section(embedded_energy_storages_text_05)

# %% [markdown]
# ### Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Progressive Change
#
# Table set: title `B44:B44`; notes `B2:B3, B39:B42`; table `B45:AH50`.

# %%
embedded_energy_storages_storage_capacity_progressive_change = read_table_set(
    "Embedded energy storages",
    "Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Progressive Change",
    title_range="B44:B44",
    note_ranges=("B2:B3", "B39:B42"),
    table_range="B45:AH50",
)
show_table(embedded_energy_storages_storage_capacity_progressive_change)

# %% [markdown]
# ### Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Step Change
#
# Table set: title `B52:B52`; notes `B2:B3, B39:B42`; table `B53:AH58`.

# %%
embedded_energy_storages_storage_capacity_step_change = read_table_set(
    "Embedded energy storages",
    "Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Step Change",
    title_range="B52:B52",
    note_ranges=("B2:B3", "B39:B42"),
    table_range="B53:AH58",
)
show_table(embedded_energy_storages_storage_capacity_step_change)

# %% [markdown]
# ### Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Green Energy Exports
#
# Table set: title `B60:B60`; notes `B2:B3, B39:B42`; table `B61:AH66`.

# %%
embedded_energy_storages_storage_capacity_green_energy_exports = read_table_set(
    "Embedded energy storages",
    "Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Green Energy Exports",
    title_range="B60:B60",
    note_ranges=("B2:B3", "B39:B42"),
    table_range="B61:AH66",
)
show_table(embedded_energy_storages_storage_capacity_green_energy_exports)
