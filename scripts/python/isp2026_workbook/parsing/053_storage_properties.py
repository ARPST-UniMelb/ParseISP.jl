# %% [markdown]
# ## Storage properties
#
# Battery storage to power ratio and round-trip efficiency.

# %% [markdown]
# ### Battery properties
#
# Table set ranges: title `Storage properties!B2:J2`; notes `Storage properties!B14:J19`; table `Storage properties!B4:J13`.

# %%
storage_properties_battery_properties = parse_table_set(
    "Storage properties",
    "Battery properties",
    title_range="B2:J2",
    note_ranges=("B14:J19",),
    table_range="B4:J13",
    header_rows=2,
)
show_table(storage_properties_battery_properties)

# %% [markdown]
# ### Existing pumped-hydro properties
#
# Table set ranges: title `Storage properties!B21:E21`; notes `Storage properties!B31:E35`; table `Storage properties!B23:E30`.

# %%
storage_properties_existing_pumped_hydro_properties = parse_table_set(
    "Storage properties",
    "Existing pumped-hydro properties",
    title_range="B21:E21",
    note_ranges=("B31:E35",),
    table_range="B23:E30",
)
show_table(storage_properties_existing_pumped_hydro_properties)

# %% [markdown]
# ### New entrant pumped-hydro properties
#
# Table set ranges: title `Storage properties!G21:J21`; notes `Storage properties!G22:J22`; table `Storage properties!G23:J27`.

# %%
storage_properties_new_entrant_pumped_hydro_properties = parse_table_set(
    "Storage properties",
    "New entrant pumped-hydro properties",
    title_range="G21:J21",
    note_ranges=("G22:J22",),
    table_range="G23:J27",
)
show_table(storage_properties_new_entrant_pumped_hydro_properties)

# %% [markdown]
# ### On-site diesel storage
#
# Table set ranges: title `Storage properties!B38:C38`; notes `Storage properties!B39:C39`, `Storage properties!B43:C45`; table `Storage properties!B41:C42`.

# %%
storage_properties_on_site_diesel_storage = parse_table_set(
    "Storage properties",
    "On-site diesel storage",
    title_range="B38:C38",
    note_ranges=("B39:C39", "B43:C45"),
    table_range="B41:C42",
)
show_table(storage_properties_on_site_diesel_storage)
