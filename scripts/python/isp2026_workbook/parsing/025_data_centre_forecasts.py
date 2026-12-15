# %% [markdown]
# ## Data Centre Forecasts
#
# Forecast of electricity consumption from data centre growth.

# %% [markdown]
# ### Consultant forecast mapping
#
# Table set ranges: title `Data Centre Forecasts!B6:E6`; notes `Data Centre Forecasts!B3:B4`; table `Data Centre Forecasts!B7:E8`.

# %%
data_centre_forecasts_consultant_forecast_mapping = parse_table_set(
    "Data Centre Forecasts",
    "Consultant forecast mapping",
    title_range="B6:E6",
    note_ranges=("B3:B4",),
    table_range="B7:E8",
)
show_table(data_centre_forecasts_consultant_forecast_mapping)

# %% [markdown]
# ### Data-centre demand (TWh) — Slower Growth
#
# Table set ranges: title `Data Centre Forecasts!B10:AF10`; notes `Data Centre Forecasts!B3:B4`; table `Data Centre Forecasts!B11:AF16`.

# %%
data_centre_forecasts_data_centre_demand_slower_growth = parse_table_set(
    "Data Centre Forecasts",
    "Data-centre demand (TWh) — Slower Growth",
    title_range="B10:AF10",
    note_ranges=("B3:B4",),
    table_range="B11:AF16",
)
show_table(data_centre_forecasts_data_centre_demand_slower_growth)

# %% [markdown]
# ### Data-centre demand (TWh) — Step Change
#
# Table set ranges: title `Data Centre Forecasts!B18:AF18`; notes `Data Centre Forecasts!B3:B4`; table `Data Centre Forecasts!B19:AF24`.

# %%
data_centre_forecasts_data_centre_demand_step_change = parse_table_set(
    "Data Centre Forecasts",
    "Data-centre demand (TWh) — Step Change",
    title_range="B18:AF18",
    note_ranges=("B3:B4",),
    table_range="B19:AF24",
)
show_table(data_centre_forecasts_data_centre_demand_step_change)

# %% [markdown]
# ### Data-centre demand (TWh) — Accelerated Transition
#
# Table set ranges: title `Data Centre Forecasts!B26:AF26`; notes `Data Centre Forecasts!B3:B4`; table `Data Centre Forecasts!B27:AF32`.

# %%
data_centre_forecasts_data_centre_demand_accelerated_transition = parse_table_set(
    "Data Centre Forecasts",
    "Data-centre demand (TWh) — Accelerated Transition",
    title_range="B26:AF26",
    note_ranges=("B3:B4",),
    table_range="B27:AF32",
)
show_table(data_centre_forecasts_data_centre_demand_accelerated_transition)
