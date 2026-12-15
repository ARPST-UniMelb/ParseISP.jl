# %% [markdown]
# ## Fuel Price Summary
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Selected fuel-price scenarios
#
# Table set: title `None`; notes `B2:B3`; table `B7:C10`.

# %%
fuel_price_summary_selected_scenarios = read_table_set(
    "Fuel Price Summary",
    "selected fuel-price scenarios",
    title_range=None,
    note_ranges=("B2:B3",),
    table_range="B7:C10",
)
show_table(fuel_price_summary_selected_scenarios)

# %% [markdown]
# ### Consultant scenario mapping
#
# Table set: title `None`; notes `none`; table `I7:Q10`.

# %%
fuel_price_summary_consultant_mapping = read_table_set(
    "Fuel Price Summary",
    "consultant scenario mapping",
    title_range=None,
    note_ranges=(),
    table_range="I7:Q10",
)
show_table(fuel_price_summary_consultant_mapping)

# %% [markdown]
# ### Fuel Price ($/GJ) — Existing generators
#
# Table set: title `B12:B12`; notes `B2:B3`; table `B13:AL265`.

# %%
fuel_price_summary_existing_generators = read_table_set(
    "Fuel Price Summary",
    "Fuel Price ($/GJ) — Existing generators",
    title_range="B12:B12",
    note_ranges=("B2:B3",),
    table_range="B13:AL265",
)
show_table(fuel_price_summary_existing_generators)

# %% [markdown]
# ### Fuel Price ($/GJ) — Committed generators
#
# Table set: title `B267:B267`; notes `B2:B3`; table `B268:AL295`.

# %%
fuel_price_summary_committed_generators = read_table_set(
    "Fuel Price Summary",
    "Fuel Price ($/GJ) — Committed generators",
    title_range="B267:B267",
    note_ranges=("B2:B3",),
    table_range="B268:AL295",
)
show_table(fuel_price_summary_committed_generators)

# %% [markdown]
# ### Fuel Price ($/GJ) — Anticipated projects
#
# Table set: title `B297:B297`; notes `B2:B3, B315:B315`; table `B298:AL314`.

# %%
fuel_price_summary_anticipated_projects = read_table_set(
    "Fuel Price Summary",
    "Fuel Price ($/GJ) — Anticipated projects",
    title_range="B297:B297",
    note_ranges=("B2:B3", "B315:B315"),
    table_range="B298:AL314",
)
show_table(fuel_price_summary_anticipated_projects)

# %% [markdown]
# ### Fuel Price ($/GJ) — Existing, Committed and Anticipated batteries
#
# Table set: title `B317:B317`; notes `B2:B2`; table `B318:AL372`.

# %%
fuel_price_summary_existing_committed_and_anticipated_batteries = read_table_set(
    "Fuel Price Summary",
    "Fuel Price ($/GJ) — Existing, Committed and Anticipated batteries",
    title_range="B317:B317",
    note_ranges=("B2:B2",),
    table_range="B318:AL372",
)
show_table(fuel_price_summary_existing_committed_and_anticipated_batteries)

# %% [markdown]
# ### Fuel Price ($/GJ) — Additional projects
#
# Table set: title `B374:B374`; notes `B2:B2, B389:B389`; table `B375:AL388`.

# %%
fuel_price_summary_additional_projects = read_table_set(
    "Fuel Price Summary",
    "Fuel Price ($/GJ) — Additional projects",
    title_range="B374:B374",
    note_ranges=("B2:B2", "B389:B389"),
    table_range="B375:AL388",
)
show_table(fuel_price_summary_additional_projects)

# %% [markdown]
# ### Fuel Price ($/GJ) — New Entrant
#
# Table set: title `B391:B391`; notes `B2:B3`; table `B392:AL680`.

# %%
fuel_price_summary_new_entrant = read_table_set(
    "Fuel Price Summary",
    "Fuel Price ($/GJ) — New Entrant",
    title_range="B391:B391",
    note_ranges=("B2:B3",),
    table_range="B392:AL680",
)
show_table(fuel_price_summary_new_entrant)
