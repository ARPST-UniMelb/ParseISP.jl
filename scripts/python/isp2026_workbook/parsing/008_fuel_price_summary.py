# %% [markdown]
# ## Fuel Price Summary
#
# Summary (calculated) of generator fuel costs.

# %% [markdown]
# ### Fuel-price scenario selection
#
# Records the workbook scenario selected for gas and coal/biomass prices.
#
# Table set ranges: title none; notes `Fuel Price Summary!B2:C3`; table `Fuel Price Summary!B7:C9`.

# %%
fuel_price_summary_scenario_selection = parse_table_set(
    "Fuel Price Summary",
    "Fuel-price scenario selection",
    title_range=None,
    note_ranges=("B2:C3",),
    table_range="B7:C9",
    column_names=["Mapping field", "Workbook selection"],
)
show_table(fuel_price_summary_scenario_selection)

# %% [markdown]
# ### mapping from ISP scenarios to gas and coal and biomass price scenarios
#
# Maps workbook scenarios to the gas and coal/biomass price scenarios.
#
# Table set ranges: title none; notes none; table `Fuel Price Summary!H7:U9`.

# %%
fuel_price_summary_consultant_scenario_mapping = parse_table_set(
    "Fuel Price Summary",
    "mapping from ISP scenarios to gas and coal and biomass price scenarios",
    title_range=None,
    note_ranges=(),
    table_range="H7:U9",
    column_names=[
        "Consultant mapping field",
        "Step Change",
        "Slower Growth",
        "Accelerated Transition",
    ],
)
show_table(fuel_price_summary_consultant_scenario_mapping)

# %% [markdown]
# ### Existing generator fuel prices
#
# Table set ranges: title `Fuel Price Summary!B11:AK11`; notes none; table `Fuel Price Summary!B12:AK738`.

# %%
fuel_price_summary_existing_generator_fuel_prices = parse_table_set(
    "Fuel Price Summary",
    "Existing generator fuel prices",
    title_range="B11:AK11",
    note_ranges=(),
    table_range="B12:AK738",
)
show_table(fuel_price_summary_existing_generator_fuel_prices)

# %% [markdown]
# ### New entrant fuel prices
#
# Table set ranges: title `Fuel Price Summary!B743:AK743`; notes none; table `Fuel Price Summary!B744:AK1268`.

# %%
fuel_price_summary_new_entrant_fuel_prices = parse_table_set(
    "Fuel Price Summary",
    "New entrant fuel prices",
    title_range="B743:AK743",
    note_ranges=(),
    table_range="B744:AK1268",
)
show_table(fuel_price_summary_new_entrant_fuel_prices)
