# %% [markdown]
# ## Embedded energy storages
#
# Embedded consumer energy storage (battery) forecast.

# %% [markdown]
# ### Forecast mapping
#
# Table set ranges: title `Embedded energy storages!B7:E7`; notes none; table `Embedded energy storages!B8:E9`.

# %%
embedded_energy_storages_forecast_mapping = parse_table_set(
    "Embedded energy storages",
    "Forecast mapping",
    title_range="B7:E7",
    note_ranges=(),
    table_range="B8:E9",
)
show_table(embedded_energy_storages_forecast_mapping)

# %% [markdown]
# ### Embedded energy storages (small-scale batteries, MW)
#
# Table set ranges: title `Embedded energy storages!B11:AH11`; notes `Embedded energy storages!B2:B5`, `Embedded energy storages!T2:U2`, `Embedded energy storages!B12:AH12`; table `Embedded energy storages!B14:AH62`.

# %%
embedded_energy_storages_embedded_energy_storage_capacity = parse_table_set(
    "Embedded energy storages",
    "Embedded energy storages (small-scale batteries, MW)",
    title_range="B11:AH11",
    note_ranges=("B2:B5", "T2:U2", "B12:AH12"),
    table_range="B14:AH62",
)
show_table(embedded_energy_storages_embedded_energy_storage_capacity)

# %% [markdown]
# ### Embedded energy storages (small-scale batteries, degraded MWh)
#
# Table set ranges: title `Embedded energy storages!B65:AH65`; notes `Embedded energy storages!B2:B5`, `Embedded energy storages!T2:U2`, `Embedded energy storages!B66:AH66`; table `Embedded energy storages!B68:AH116`.

# %%
embedded_energy_storages_embedded_energy_storage_degraded_energy = parse_table_set(
    "Embedded energy storages",
    "Embedded energy storages (small-scale batteries, degraded MWh)",
    title_range="B65:AH65",
    note_ranges=("B2:B5", "T2:U2", "B66:AH66"),
    table_range="B68:AH116",
)
show_table(embedded_energy_storages_embedded_energy_storage_degraded_energy)
