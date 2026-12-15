# %% [markdown]
# ## EV V2G
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Distributed Energy Resources: Vehicle to Grid battery characteristics
#
# Table set: title `B2:B2`; notes `B3:B6`; table `B8:C9`.

# %%
ev_v2g_battery_characteristics = read_table_set(
    "EV V2G",
    "Distributed Energy Resources: Vehicle to Grid battery characteristics",
    title_range="B2:B2",
    note_ranges=("B3:B6",),
    table_range="B8:C9",
)
show_table(ev_v2g_battery_characteristics)

# %% [markdown]
# ### Consultant forecast mapping
#
# Table set: title `B11:B11`; notes `none`; table `B12:E13`.

# %%
ev_v2g_consultant_forecast_mapping = read_table_set(
    "EV V2G",
    "Consultant forecast mapping",
    title_range="B11:B11",
    note_ranges=(),
    table_range="B12:E13",
)
show_table(ev_v2g_consultant_forecast_mapping)

# %% [markdown]
# ### Vehicle to grid (Capacity and depth)
#
# Table set: title `B15:B15`; notes `B3:B6`; table `B18:F468`.

# %%
ev_v2g_vehicle_to_grid = read_table_set(
    "EV V2G",
    "Vehicle to grid (Capacity and depth)",
    title_range="B15:B15",
    note_ranges=("B3:B6",),
    table_range="B18:F468",
)
show_table(ev_v2g_vehicle_to_grid)
