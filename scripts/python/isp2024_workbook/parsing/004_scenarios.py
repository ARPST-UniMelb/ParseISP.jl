# %% [markdown]
# ## Scenarios

scenarios_scenario_definitions = read_table_set(
    "Scenarios",
    "scenario definitions",
    title_range="B2:B2",
    note_ranges=("B3:B3", "B30:B31"),
    table_range="B5:E29",
)
show_table(scenarios_scenario_definitions)

scenarios_calculation_helper = read_source_block(
    "Scenarios", "calculation helper", role="calculation", cell_range="D203:D206"
)
show_source_block(scenarios_calculation_helper)
