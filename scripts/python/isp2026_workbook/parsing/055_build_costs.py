# %% [markdown]
# ## Build costs
#
# Capital Cost projections for new entrant generators.

# %% [markdown]
# ### New entrant capital-cost projections ($/kW, real 2025 dollars); F9:AI9 indices align with F10:AI10 financial-year headings; Technology¹ points to the BOTN (Cethana) note; unlabelled AJ values are retained
#
# Table set ranges: title `Build costs!B2:AJ2`; notes `Build costs!B3:AJ7`, `Build costs!F9:AI10`, `Build costs!B10:B10`, `Build costs!B73:B73`, `Build costs!B74:AJ77`; table `Build costs!B9:AJ73`.

# %%
build_costs_new_entrant_capital_cost_projections = parse_table_set(
    "Build costs",
    "New entrant capital-cost projections ($/kW, real 2025 dollars); F9:AI9 indices align with F10:AI10 financial-year headings; Technology¹ points to the BOTN (Cethana) note; unlabelled AJ values are retained",
    title_range="B2:AJ2",
    note_ranges=("B3:AJ7", "F9:AI10", "B10:B10", "B73:B73", "B74:AJ77"),
    table_range="B9:AJ73",
    header_rows=2,
)
show_table(build_costs_new_entrant_capital_cost_projections)
