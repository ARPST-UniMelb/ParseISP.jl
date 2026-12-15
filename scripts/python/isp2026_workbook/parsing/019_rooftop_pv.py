# %% [markdown]
# ## Rooftop PV
#
# Rooftop PV capacity and generation forecast.

# %% [markdown]
# ### Consultant forecast mapping
#
# Table set ranges: title `Rooftop PV!B8:E8`; notes `Rooftop PV!B2:B4`, `Rooftop PV!M2:N2`; table `Rooftop PV!B9:E10`.

# %%
rooftop_pv_consultant_forecast_mapping = parse_table_set(
    "Rooftop PV",
    "Consultant forecast mapping",
    title_range="B8:E8",
    note_ranges=("B2:B4", "M2:N2"),
    table_range="B9:E10",
)
show_table(rooftop_pv_consultant_forecast_mapping)

# %% [markdown]
# ### Rooftop PV capacity
#
# Table set ranges: title `Rooftop PV!B12:AH12`; notes `Rooftop PV!B13:AH13`; table `Rooftop PV!B15:AH63`.

# %%
rooftop_pv_rooftop_pv_capacity = parse_table_set(
    "Rooftop PV",
    "Rooftop PV capacity",
    title_range="B12:AH12",
    note_ranges=("B13:AH13",),
    table_range="B15:AH63",
)
show_table(rooftop_pv_rooftop_pv_capacity)

# %% [markdown]
# ### Rooftop PV energy
#
# Table set ranges: title `Rooftop PV!B65:AH65`; notes `Rooftop PV!B66:AH66`; table `Rooftop PV!B68:AH116`.

# %%
rooftop_pv_rooftop_pv_energy = parse_table_set(
    "Rooftop PV",
    "Rooftop PV energy",
    title_range="B65:AH65",
    note_ranges=("B66:AH66",),
    table_range="B68:AH116",
)
show_table(rooftop_pv_rooftop_pv_energy)
