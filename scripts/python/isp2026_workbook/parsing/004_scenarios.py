# %% [markdown]
# ## Scenarios
#
# Summary of scenario dimensions and parameters.

# %% [markdown]
# ### Scenario parameters
#
# Compares the main parameter settings across the three ISP scenarios.
#
# Table set ranges: title `Scenarios!B2:E2`; notes `Scenarios!B3:E3`, `Scenarios!B29:E29`; table `Scenarios!B5:E28`.

# %%
scenarios_scenario_parameters = parse_table_set(
    "Scenarios",
    "Scenario parameters",
    title_range="B2:E2",
    note_ranges=("B3:E3", "B29:E29"),
    table_range="B5:E28",
)
show_table(scenarios_scenario_parameters)
