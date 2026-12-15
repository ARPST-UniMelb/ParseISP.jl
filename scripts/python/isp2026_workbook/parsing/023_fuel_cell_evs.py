# %% [markdown]
# ## Fuel cell EVs
#
# Fuel cell electric vehicles uptake.

# %% [markdown]
# ### Consultant forecast mapping
#
# Table set ranges: title `Fuel cell EVs!B7:E7`; notes none; table `Fuel cell EVs!B8:E9`.

# %%
fuel_cell_evs_consultant_forecast_mapping = parse_table_set(
    "Fuel cell EVs",
    "Consultant forecast mapping",
    title_range="B7:E7",
    note_ranges=(),
    table_range="B8:E9",
)
show_table(fuel_cell_evs_consultant_forecast_mapping)

# %% [markdown]
# ### Fuel-cell EV uptake
#
# Table set ranges: title `Fuel cell EVs!B11:AH11`; notes `Fuel cell EVs!B12:AH12`; table `Fuel cell EVs!B14:AH62`.

# %%
fuel_cell_evs_fuel_cell_ev_uptake = parse_table_set(
    "Fuel cell EVs",
    "Fuel-cell EV uptake",
    title_range="B11:AH11",
    note_ranges=("B12:AH12",),
    table_range="B14:AH62",
)
show_table(fuel_cell_evs_fuel_cell_ev_uptake)
