# %% [markdown]
# ## Economic Growth Forecasts
#
# Forecasts of Gross State Product (GSP) and Household Disposable Income (HDI).

# %% [markdown]
# ### Consultant forecast mapping
#
# Maps ISP scenarios to the consultant economic-growth scenarios.
#
# Table set ranges: title `Economic Growth Forecasts!B5:E5`; notes `Economic Growth Forecasts!B8:E8`; table `Economic Growth Forecasts!B6:E7`.

# %%
economic_growth_forecasts_consultant_forecast_mapping = parse_table_set(
    "Economic Growth Forecasts",
    "Consultant forecast mapping",
    title_range="B5:E5",
    note_ranges=("B8:E8",),
    table_range="B6:E7",
)
show_table(economic_growth_forecasts_consultant_forecast_mapping)

# %% [markdown]
# ### Gross State Product ($ millions, real 2024-25) — Slower Growth
#
# Table set ranges: title `Economic Growth Forecasts!B12:AG12`; notes `Economic Growth Forecasts!B3:B3`, `Economic Growth Forecasts!B10:B10`; table `Economic Growth Forecasts!B13:AG19`.

# %%
economic_growth_forecasts_gross_state_product_slower_growth = parse_table_set(
    "Economic Growth Forecasts",
    "Gross State Product ($ millions, real 2024-25) — Slower Growth",
    title_range="B12:AG12",
    note_ranges=("B3:B3", "B10:B10"),
    table_range="B13:AG19",
)
show_table(economic_growth_forecasts_gross_state_product_slower_growth)

# %% [markdown]
# ### Gross State Product ($ millions, real 2024-25) — Step Change
#
# Table set ranges: title `Economic Growth Forecasts!B21:AG21`; notes `Economic Growth Forecasts!B3:B3`, `Economic Growth Forecasts!B10:B10`; table `Economic Growth Forecasts!B22:AG28`.

# %%
economic_growth_forecasts_gross_state_product_step_change = parse_table_set(
    "Economic Growth Forecasts",
    "Gross State Product ($ millions, real 2024-25) — Step Change",
    title_range="B21:AG21",
    note_ranges=("B3:B3", "B10:B10"),
    table_range="B22:AG28",
)
show_table(economic_growth_forecasts_gross_state_product_step_change)

# %% [markdown]
# ### Gross State Product ($ millions, real 2024-25) — Accelerated Transition
#
# Table set ranges: title `Economic Growth Forecasts!B30:AG30`; notes `Economic Growth Forecasts!B3:B3`, `Economic Growth Forecasts!B10:B10`; table `Economic Growth Forecasts!B31:AG37`.

# %%
economic_growth_forecasts_gross_state_product_accelerated_transition = parse_table_set(
    "Economic Growth Forecasts",
    "Gross State Product ($ millions, real 2024-25) — Accelerated Transition",
    title_range="B30:AG30",
    note_ranges=("B3:B3", "B10:B10"),
    table_range="B31:AG37",
)
show_table(economic_growth_forecasts_gross_state_product_accelerated_transition)

# %% [markdown]
# ### Household Disposable Income ($ millions, real 2024-25) — Slower Growth
#
# Table set ranges: title `Economic Growth Forecasts!B41:AG41`; notes `Economic Growth Forecasts!B3:B3`, `Economic Growth Forecasts!B39:B39`; table `Economic Growth Forecasts!B42:AG48`.

# %%
economic_growth_forecasts_household_disposable_income_slower_growth = parse_table_set(
    "Economic Growth Forecasts",
    "Household Disposable Income ($ millions, real 2024-25) — Slower Growth",
    title_range="B41:AG41",
    note_ranges=("B3:B3", "B39:B39"),
    table_range="B42:AG48",
)
show_table(economic_growth_forecasts_household_disposable_income_slower_growth)

# %% [markdown]
# ### Household Disposable Income ($ millions, real 2024-25) — Step Change
#
# Table set ranges: title `Economic Growth Forecasts!B50:AG50`; notes `Economic Growth Forecasts!B3:B3`, `Economic Growth Forecasts!B39:B39`; table `Economic Growth Forecasts!B51:AG57`.

# %%
economic_growth_forecasts_household_disposable_income_step_change = parse_table_set(
    "Economic Growth Forecasts",
    "Household Disposable Income ($ millions, real 2024-25) — Step Change",
    title_range="B50:AG50",
    note_ranges=("B3:B3", "B39:B39"),
    table_range="B51:AG57",
)
show_table(economic_growth_forecasts_household_disposable_income_step_change)

# %% [markdown]
# ### Household Disposable Income ($ millions, real 2024-25) — Accelerated Transition
#
# Table set ranges: title `Economic Growth Forecasts!B59:AG59`; notes `Economic Growth Forecasts!B3:B3`, `Economic Growth Forecasts!B39:B39`; table `Economic Growth Forecasts!B60:AG66`.

# %%
economic_growth_forecasts_household_disposable_income_accelerated_transition = parse_table_set(
    "Economic Growth Forecasts",
    "Household Disposable Income ($ millions, real 2024-25) — Accelerated Transition",
    title_range="B59:AG59",
    note_ranges=("B3:B3", "B39:B39"),
    table_range="B60:AG66",
)
show_table(economic_growth_forecasts_household_disposable_income_accelerated_transition)
