# %% [markdown]
# ## EV V2G
#
# Vehicle to Grid battery characteristics.

# %% [markdown]
# ### Consultant forecast mapping
#
# Table set ranges: title `EV V2G!B8:E8`; notes none; table `EV V2G!B9:E10`.

# %%
ev_v2g_consultant_forecast_mapping = parse_table_set(
    "EV V2G",
    "Consultant forecast mapping",
    title_range="B8:E8",
    note_ranges=(),
    table_range="B9:E10",
)
show_table(ev_v2g_consultant_forecast_mapping)

# %% [markdown]
# ### Vehicle-to-grid capacity
#
# Table set ranges: title `EV V2G!B12:AH12`; notes `EV V2G!B13:AH13`; table `EV V2G!B14:AH62`.

# %%
ev_v2g_vehicle_to_grid_capacity = parse_table_set(
    "EV V2G",
    "Vehicle-to-grid capacity",
    title_range="B12:AH12",
    note_ranges=("B13:AH13",),
    table_range="B14:AH62",
)
show_table(ev_v2g_vehicle_to_grid_capacity)

# %% [markdown]
# ### Vehicle-to-grid depth
#
# Table set ranges: title `EV V2G!B64:AH64`; notes `EV V2G!B65:AH65`; table `EV V2G!B67:AH115`.

# %%
ev_v2g_vehicle_to_grid_depth = parse_table_set(
    "EV V2G",
    "Vehicle-to-grid depth",
    title_range="B64:AH64",
    note_ranges=("B65:AH65",),
    table_range="B67:AH115",
)
show_table(ev_v2g_vehicle_to_grid_depth)
