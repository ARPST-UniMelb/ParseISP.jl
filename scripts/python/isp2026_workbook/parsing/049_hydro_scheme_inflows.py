# %% [markdown]
# ## Hydro Scheme Inflows
#
# Monthly aggregated inflow trends for reference years.

# %% [markdown]
# ### Secondary hydro scheme releases and outflows
#
# Four physical hydro tables share the section notes.

# %%
hydro_scheme_inflows_secondary_hydro_scheme_releases_and_outflows = [
    parse_table_set(
        "Hydro Scheme Inflows",
        "Secondary hydro scheme 1",
        title_range="B9:T9",
        note_ranges=("B5:T7",),
        table_range="B10:O25",
    ),
    parse_table_set(
        "Hydro Scheme Inflows",
        "Secondary hydro scheme 2",
        title_range="B27:T27",
        note_ranges=("B5:T7",),
        table_range="B28:O43",
    ),
    parse_table_set(
        "Hydro Scheme Inflows",
        "Secondary hydro scheme 3",
        title_range="B45:T45",
        note_ranges=("B5:T7",),
        table_range="B46:O61",
    ),
    parse_table_set(
        "Hydro Scheme Inflows",
        "Secondary hydro scheme 4",
        title_range="B63:T63",
        note_ranges=("B5:T7",),
        table_range="B64:O79",
    ),
]
for table_set in hydro_scheme_inflows_secondary_hydro_scheme_releases_and_outflows:
    show_table(table_set)

# %% [markdown]
# ### Run-of-river hydro outflows
#
# Kareeya and Barron Gorge are separate physical tables.

# %%
hydro_scheme_inflows_run_of_river_hydro_outflows = [
    parse_table_set(
        "Hydro Scheme Inflows",
        "Kareeya run-of-river hydro outflows",
        title_range="B86:T86",
        note_ranges=("B82:T84",),
        table_range="B87:O102",
    ),
    parse_table_set(
        "Hydro Scheme Inflows",
        "Barron Gorge run-of-river hydro outflows",
        title_range="B104:T104",
        note_ranges=("B82:T84", "B121:T121"),
        table_range="B105:O120",
    ),
]
for table_set in hydro_scheme_inflows_run_of_river_hydro_outflows:
    show_table(table_set)

# %% [markdown]
# ### Hydro Tasmania scheme

# %%
hydro_scheme_inflows_hydro_tasmania_scheme = parse_table_set(
    "Hydro Scheme Inflows",
    "Hydro Tasmania scheme",
    title_range="B123:T123",
    note_ranges=("B124:T125",),
    table_range="B126:O141",
)
show_table(hydro_scheme_inflows_hydro_tasmania_scheme)

# %% [markdown]
# ### Snowy Hydro weather-variability representation

# %%
hydro_scheme_inflows_snowy_hydro_weather_variability_representation = parse_table_set(
    "Hydro Scheme Inflows",
    "Snowy Hydro weather-variability representation",
    title_range="B143:T143",
    note_ranges=("B144:T146",),
    table_range="B147:O162",
)
show_table(hydro_scheme_inflows_snowy_hydro_weather_variability_representation)
