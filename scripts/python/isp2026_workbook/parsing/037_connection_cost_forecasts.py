# %% [markdown]
# ## Connection cost forecasts
#
# Forecast of transmission connection costs.

# %% [markdown]
# ### Connection costs forecast per REZ (real 2025 dollars) — Wind and solar connection-cost forecasts
#
# Table set ranges: title `Connection cost forecasts!B8:AJ8`; notes `Connection cost forecasts!B2:B6`; table `Connection cost forecasts!B9:AJ144`.

# %%
connection_cost_forecasts_wind_and_solar_connection_cost_forecasts = parse_table_set(
    "Connection cost forecasts",
    "Connection costs forecast per REZ (real 2025 dollars) — Wind and solar connection-cost forecasts",
    title_range="B8:AJ8",
    note_ranges=("B2:B6",),
    table_range="B9:AJ144",
)
show_table(connection_cost_forecasts_wind_and_solar_connection_cost_forecasts)

# %% [markdown]
# ### Other-generation connection-cost forecasts (real 2025 dollars)
#
# Table set ranges: title `Connection cost forecasts!B147:AJ147`; notes `Connection cost forecasts!B3:B4`, `Connection cost forecasts!B6:B6`; table `Connection cost forecasts!B148:AJ388`.

# %%
connection_cost_forecasts_other_generation_connection_cost_forecasts = parse_table_set(
    "Connection cost forecasts",
    "Other-generation connection-cost forecasts (real 2025 dollars)",
    title_range="B147:AJ147",
    note_ranges=("B3:B4", "B6:B6"),
    table_range="B148:AJ388",
)
show_table(connection_cost_forecasts_other_generation_connection_cost_forecasts)
