# %% [markdown]
# ## Regional Build Costs Summary
#
# Summary (calculated) of regional build costs for a selectable scenario / technology.

# %% [markdown]
# ### Build-cost selection
#
# Records the scenario and technology controls used by the regional build-cost summary.
#
# Table set ranges: title `Regional Build Costs Summary!B7:C7`; notes none; table `Regional Build Costs Summary!B9:C10`.

# %%
regional_build_costs_summary_build_cost_selection = parse_table_set(
    "Regional Build Costs Summary",
    "Build-cost selection",
    title_range="B7:C7",
    note_ranges=(),
    table_range="B9:C10",
)
show_table(regional_build_costs_summary_build_cost_selection)

# %% [markdown]
# ### Regional build costs ($/kW, real 2025 dollars) for the saved drop-down selection (B10:C10)
#
# Summarises regional build costs after locational cost factors are applied.
#
# Table set ranges: title `Regional Build Costs Summary!B2:B2`; notes `Regional Build Costs Summary!B3:B4`; table `Regional Build Costs Summary!B12:AJ75`.

# %%
regional_build_costs_summary_regional_build_costs = parse_table_set(
    "Regional Build Costs Summary",
    "Regional build costs ($/kW, real 2025 dollars) for the saved drop-down selection (B10:C10)",
    title_range="B2:B2",
    note_ranges=("B3:B4",),
    table_range="B12:AJ75",
)
show_table(regional_build_costs_summary_regional_build_costs)
