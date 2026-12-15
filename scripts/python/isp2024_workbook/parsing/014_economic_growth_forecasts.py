# %% [markdown]
# ## Economic Growth Forecasts
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Economic Growth Forecasts
#
# Source text: title `B2:L2`; notes `B3:B5`.

# %%
economic_growth_forecasts_text_01 = read_text_section(
    "Economic Growth Forecasts",
    "Economic Growth Forecasts",
    title_range="B2:L2",
    note_ranges=("B3:B5",),
)
show_text_section(economic_growth_forecasts_text_01)

# %% [markdown]
# ### Consultant forecast mapping
#
# Table set: title `B7:B7`; notes `none`; table `B8:E9`.

# %%
economic_growth_forecasts_consultant_forecast_mapping = read_table_set(
    "Economic Growth Forecasts",
    "Consultant forecast mapping",
    title_range="B7:B7",
    note_ranges=(),
    table_range="B8:E9",
)
show_table(economic_growth_forecasts_consultant_forecast_mapping)

# %% [markdown]
# ### Gross State Product ($ millions, real 2022-23)
#
# Source text: title `B11:B11`; notes `none`.

# %%
economic_growth_forecasts_text_02 = read_text_section(
    "Economic Growth Forecasts",
    "Gross State Product ($ millions, real 2022-23)",
    title_range="B11:B11",
    note_ranges=(),
)
show_text_section(economic_growth_forecasts_text_02)

# %% [markdown]
# ### Gross State Product ($ millions, real 2022-23) — Progressive Change
#
# Table set: title `B13:B13`; notes `B3:B5, B11:B11`; table `B14:AG19`.

# %%
economic_growth_forecasts_gross_state_product_progressive_change = read_table_set(
    "Economic Growth Forecasts",
    "Gross State Product ($ millions, real 2022-23) — Progressive Change",
    title_range="B13:B13",
    note_ranges=("B3:B5", "B11:B11"),
    table_range="B14:AG19",
)
show_table(economic_growth_forecasts_gross_state_product_progressive_change)

# %% [markdown]
# ### Gross State Product ($ millions, real 2022-23) — Step Change
#
# Table set: title `B21:B21`; notes `B3:B5, B11:B11`; table `B22:AG27`.

# %%
economic_growth_forecasts_gross_state_product_step_change = read_table_set(
    "Economic Growth Forecasts",
    "Gross State Product ($ millions, real 2022-23) — Step Change",
    title_range="B21:B21",
    note_ranges=("B3:B5", "B11:B11"),
    table_range="B22:AG27",
)
show_table(economic_growth_forecasts_gross_state_product_step_change)

# %% [markdown]
# ### Gross State Product ($ millions, real 2022-23) — Green Energy Exports
#
# Table set: title `B29:B29`; notes `B3:B5, B11:B11`; table `B30:AG35`.

# %%
economic_growth_forecasts_gross_state_product_green_energy_exports = read_table_set(
    "Economic Growth Forecasts",
    "Gross State Product ($ millions, real 2022-23) — Green Energy Exports",
    title_range="B29:B29",
    note_ranges=("B3:B5", "B11:B11"),
    table_range="B30:AG35",
)
show_table(economic_growth_forecasts_gross_state_product_green_energy_exports)

# %% [markdown]
# ### Household Disposable Income ($ millions, real 2022-23)
#
# Source text: title `B37:B37`; notes `none`.

# %%
economic_growth_forecasts_text_03 = read_text_section(
    "Economic Growth Forecasts",
    "Household Disposable Income ($ millions, real 2022-23)",
    title_range="B37:B37",
    note_ranges=(),
)
show_text_section(economic_growth_forecasts_text_03)

# %% [markdown]
# ### Household Disposable Income ($ millions, real 2022-23) — Progressive Change
#
# Table set: title `B39:B39`; notes `B3:B5, B37:B37`; table `B40:AG45`.

# %%
economic_growth_forecasts_household_disposable_income_progressive_change = (
    read_table_set(
        "Economic Growth Forecasts",
        "Household Disposable Income ($ millions, real 2022-23) — Progressive Change",
        title_range="B39:B39",
        note_ranges=("B3:B5", "B37:B37"),
        table_range="B40:AG45",
    )
)
show_table(economic_growth_forecasts_household_disposable_income_progressive_change)

# %% [markdown]
# ### Household Disposable Income ($ millions, real 2022-23) — Step Change
#
# Table set: title `B47:B47`; notes `B3:B5, B37:B37`; table `B48:AG53`.

# %%
economic_growth_forecasts_household_disposable_income_step_change = read_table_set(
    "Economic Growth Forecasts",
    "Household Disposable Income ($ millions, real 2022-23) — Step Change",
    title_range="B47:B47",
    note_ranges=("B3:B5", "B37:B37"),
    table_range="B48:AG53",
)
show_table(economic_growth_forecasts_household_disposable_income_step_change)

# %% [markdown]
# ### Household Disposable Income ($ millions, real 2022-23) — Green Energy Exports
#
# Table set: title `B55:B55`; notes `B3:B5, B37:B37`; table `B56:AG61`.

# %%
economic_growth_forecasts_household_disposable_income_green_energy_exports = (
    read_table_set(
        "Economic Growth Forecasts",
        "Household Disposable Income ($ millions, real 2022-23) — Green Energy Exports",
        title_range="B55:B55",
        note_ranges=("B3:B5", "B37:B37"),
        table_range="B56:AG61",
    )
)
show_table(economic_growth_forecasts_household_disposable_income_green_energy_exports)
