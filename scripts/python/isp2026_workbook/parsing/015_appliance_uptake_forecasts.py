# %% [markdown]
# ## Appliance Uptake Forecasts
#
# Residential appliance uptake forecasts, impacts relative to base year.

# %% [markdown]
# ### Residential appliance uptake forecasts (TWh) — Slower Growth
#
# Table set ranges: title `Appliance Uptake Forecasts!B13:AG13`; notes `Appliance Uptake Forecasts!B3:B6`, `Appliance Uptake Forecasts!B8:B8`, `Appliance Uptake Forecasts!B10:B11`; table `Appliance Uptake Forecasts!B14:AG20`.

# %%
appliance_uptake_forecasts_residential_appliance_uptake_slower_growth = parse_table_set(
    "Appliance Uptake Forecasts",
    "Residential appliance uptake forecasts (TWh) — Slower Growth",
    title_range="B13:AG13",
    note_ranges=("B3:B6", "B8:B8", "B10:B11"),
    table_range="B14:AG20",
)
show_table(appliance_uptake_forecasts_residential_appliance_uptake_slower_growth)

# %% [markdown]
# ### Residential appliance uptake forecasts (TWh) — Step Change
#
# Table set ranges: title `Appliance Uptake Forecasts!B22:AG22`; notes `Appliance Uptake Forecasts!B3:B6`, `Appliance Uptake Forecasts!B8:B8`, `Appliance Uptake Forecasts!B10:B11`; table `Appliance Uptake Forecasts!B23:AG29`.

# %%
appliance_uptake_forecasts_residential_appliance_uptake_step_change = parse_table_set(
    "Appliance Uptake Forecasts",
    "Residential appliance uptake forecasts (TWh) — Step Change",
    title_range="B22:AG22",
    note_ranges=("B3:B6", "B8:B8", "B10:B11"),
    table_range="B23:AG29",
)
show_table(appliance_uptake_forecasts_residential_appliance_uptake_step_change)

# %% [markdown]
# ### Residential appliance uptake forecasts (TWh) — Accelerated Transition; the WEM* row is qualified by the High-scenario note
#
# Table set ranges: title `Appliance Uptake Forecasts!B31:AG31`; notes `Appliance Uptake Forecasts!B3:B6`, `Appliance Uptake Forecasts!B8:B8`, `Appliance Uptake Forecasts!B10:B11`, `Appliance Uptake Forecasts!B38:B38`, `Appliance Uptake Forecasts!B39:B39`; table `Appliance Uptake Forecasts!B32:AG38`.

# %%
appliance_uptake_forecasts_residential_appliance_uptake_accelerated_transition = parse_table_set(
    "Appliance Uptake Forecasts",
    "Residential appliance uptake forecasts (TWh) — Accelerated Transition; the WEM* row is qualified by the High-scenario note",
    title_range="B31:AG31",
    note_ranges=("B3:B6", "B8:B8", "B10:B11", "B38:B38", "B39:B39"),
    table_range="B32:AG38",
)
show_table(
    appliance_uptake_forecasts_residential_appliance_uptake_accelerated_transition
)
