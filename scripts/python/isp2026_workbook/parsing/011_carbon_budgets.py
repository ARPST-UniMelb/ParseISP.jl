# %% [markdown]
# ## Carbon Budgets
#
# Global mean temperature increases by 2100 aligned with each scenario, and cumulative carbon budgets over the period to 2050.

# %% [markdown]
# ### NEM-wide carbon budgets
#
# Sets cumulative NEM-wide carbon budgets by scenario.
#
# Table set ranges: title `Carbon Budgets!B2:E2`; notes `Carbon Budgets!B3:E3`; table `Carbon Budgets!B5:E9`.

# %%
carbon_budgets_nem_wide_carbon_budgets = parse_table_set(
    "Carbon Budgets",
    "NEM-wide carbon budgets",
    title_range="B2:E2",
    note_ranges=("B3:E3",),
    table_range="B5:E9",
)
show_table(carbon_budgets_nem_wide_carbon_budgets)

# %% [markdown]
# ### State carbon targets
#
# Records jurisdictional carbon targets used by the workbook.
#
# Table set ranges: title `Carbon Budgets!B12:G12`; notes `Carbon Budgets!B13:G13`, `Carbon Budgets!B20:G21`; table `Carbon Budgets!B15:G19`.

# %%
carbon_budgets_state_carbon_targets = parse_table_set(
    "Carbon Budgets",
    "State carbon targets",
    title_range="B12:G12",
    note_ranges=("B13:G13", "B20:G21"),
    table_range="B15:G19",
)
show_table(carbon_budgets_state_carbon_targets)

# %% [markdown]
# ### Converted state carbon budgets
#
# Expresses state carbon targets in the workbook carbon-budget form.
#
# Table set ranges: title `Carbon Budgets!B12:G12`; notes `Carbon Budgets!B23:D23`, `Carbon Budgets!B30:D31`; table `Carbon Budgets!B25:D29`.

# %%
carbon_budgets_converted_state_carbon_budgets = parse_table_set(
    "Carbon Budgets",
    "Converted state carbon budgets",
    title_range="B12:G12",
    note_ranges=("B23:D23", "B30:D31"),
    table_range="B25:D29",
)
show_table(carbon_budgets_converted_state_carbon_budgets)
