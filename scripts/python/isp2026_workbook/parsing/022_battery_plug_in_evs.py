# %% [markdown]
# ## Battery & Plug-in EVs
#
# Battery and plug-in electric vehicles uptake and energy consumption for driving purposes.

# %% [markdown]
# ### Consultant forecast mapping
#
# Table set ranges: title `Battery & Plug-in EVs!B7:E7`; notes `Battery & Plug-in EVs!L2:M2`, `Battery & Plug-in EVs!B3:B4`; table `Battery & Plug-in EVs!B8:E9`.

# %%
battery_and_plug_in_evs_consultant_forecast_mapping = parse_table_set(
    "Battery & Plug-in EVs",
    "Consultant forecast mapping",
    title_range="B7:E7",
    note_ranges=("L2:M2", "B3:B4"),
    table_range="B8:E9",
)
show_table(battery_and_plug_in_evs_consultant_forecast_mapping)

# %% [markdown]
# ### BEV and PHEV energy
#
# Table set ranges: title `Battery & Plug-in EVs!B11:AH11`; notes `Battery & Plug-in EVs!B12:AH12`; table `Battery & Plug-in EVs!B14:AH62`.

# %%
battery_and_plug_in_evs_bev_and_phev_energy = parse_table_set(
    "Battery & Plug-in EVs",
    "BEV and PHEV energy",
    title_range="B11:AH11",
    note_ranges=("B12:AH12",),
    table_range="B14:AH62",
)
show_table(battery_and_plug_in_evs_bev_and_phev_energy)

# %% [markdown]
# ### BEV and PHEV uptake
#
# Table set ranges: title `Battery & Plug-in EVs!B64:AH64`; notes `Battery & Plug-in EVs!B65:AH65`; table `Battery & Plug-in EVs!B67:AH115`.

# %%
battery_and_plug_in_evs_bev_and_phev_uptake = parse_table_set(
    "Battery & Plug-in EVs",
    "BEV and PHEV uptake",
    title_range="B64:AH64",
    note_ranges=("B65:AH65",),
    table_range="B67:AH115",
)
show_table(battery_and_plug_in_evs_bev_and_phev_uptake)
