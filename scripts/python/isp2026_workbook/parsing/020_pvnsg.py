# %% [markdown]
# ## PVNSG
#
# PV non-scheduled generation (PVNSG) capacity and generation forecast.

# %% [markdown]
# ### Consultant forecast mapping
#
# Table set ranges: title `PVNSG!B8:E8`; notes `PVNSG!B3:B3`; table `PVNSG!B9:E10`.

# %%
pvnsg_consultant_forecast_mapping = parse_table_set(
    "PVNSG",
    "Consultant forecast mapping",
    title_range="B8:E8",
    note_ranges=("B3:B3",),
    table_range="B9:E10",
)
show_table(pvnsg_consultant_forecast_mapping)

# %% [markdown]
# ### capacity (MW degraded)
#
# Table set ranges: title `PVNSG!B12:AH12`; notes `PVNSG!R2:S2`, `PVNSG!B3:B5`, `PVNSG!B13:AH13`; table `PVNSG!B15:AH63`.

# %%
pvnsg_pvnsg_capacity = parse_table_set(
    "PVNSG",
    "capacity (MW degraded)",
    title_range="B12:AH12",
    note_ranges=("R2:S2", "B3:B5", "B13:AH13"),
    table_range="B15:AH63",
)
show_table(pvnsg_pvnsg_capacity)

# %% [markdown]
# ### energy (GWh)
#
# Table set ranges: title `PVNSG!B65:AH65`; notes `PVNSG!R2:S2`, `PVNSG!B3:B5`, `PVNSG!B66:AH66`; table `PVNSG!B68:AH116`.

# %%
pvnsg_pvnsg_energy = parse_table_set(
    "PVNSG",
    "energy (GWh)",
    title_range="B65:AH65",
    note_ranges=("R2:S2", "B3:B5", "B66:AH66"),
    table_range="B68:AH116",
)
show_table(pvnsg_pvnsg_energy)
