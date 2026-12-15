# %% [markdown]
# ## Build Cost - Hydrogen pipeline
#
# Projections of cost to build hydrogen pipelines in a given REZ.

# %% [markdown]
# ### Hydrogen pipeline build costs (workbook unit conflict: $/kW versus $/MW)
#
# Table set ranges: title `Build Cost - Hydrogen pipeline!B2:AJ2`; notes `Build Cost - Hydrogen pipeline!B3:AJ4`, `Build Cost - Hydrogen pipeline!B6:AJ6`; table `Build Cost - Hydrogen pipeline!B7:AJ156`.

# %%
build_cost_hydrogen_pipeline_hydrogen_pipeline_build_costs = parse_table_set(
    "Build Cost - Hydrogen pipeline",
    "Hydrogen pipeline build costs (workbook unit conflict: $/kW versus $/MW)",
    title_range="B2:AJ2",
    note_ranges=("B3:AJ4", "B6:AJ6"),
    table_range="B7:AJ156",
)
show_table(build_cost_hydrogen_pipeline_hydrogen_pipeline_build_costs)
