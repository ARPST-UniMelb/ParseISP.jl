# %% [markdown]
# ## Costs Summary - PEM
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Locational Cost Factors - Hydrogen Technologies
#
# Source text: title `B2:B2`; notes `B3:B6`.

# %%
costs_summary_pem_text_01 = read_text_section(
    "Costs Summary - PEM",
    "Locational Cost Factors - Hydrogen Technologies",
    title_range="B2:B2",
    note_ranges=("B3:B6",),
)
show_text_section(costs_summary_pem_text_01)

# %% [markdown]
# ### Locational cost factors
#
# Table set: title `B8:B8`; notes `B25:B27`; table `B9:F24`.

# %%
costs_summary_pem_locational_cost_factors = read_table_set(
    "Costs Summary - PEM",
    "Locational cost factors",
    title_range="B8:B8",
    note_ranges=("B25:B27",),
    table_range="B9:F24",
)
show_table(costs_summary_pem_locational_cost_factors)

# %% [markdown]
# ### Technology cost breakdown ratios
#
# Table set: title `B35:B35`; notes `B38:B39`; table `B36:F37`.

# %%
costs_summary_pem_technology_cost_breakdown_ratios = read_table_set(
    "Costs Summary - PEM",
    "Technology cost breakdown ratios",
    title_range="B35:B35",
    note_ranges=("B38:B39",),
    table_range="B36:F37",
)
show_table(costs_summary_pem_technology_cost_breakdown_ratios)

# %% [markdown]
# ### Technology-specific locational cost factors
#
# Table set: title `B42:B42`; notes `B5:B5, C43:C43`; table `B44:C50`.

# %%
costs_summary_pem_technology_specific_locational_cost_factors = read_table_set(
    "Costs Summary - PEM",
    "Technology-specific locational cost factors",
    title_range="B42:B42",
    note_ranges=("B5:B5", "C43:C43"),
    table_range="B44:C50",
)
show_table(costs_summary_pem_technology_specific_locational_cost_factors)

# %% [markdown]
# ### Hydrogen technology build costs, after application of locational cost factors ($/kW) — technology and scenario drop-down selection
#
# Table set: title `B52:B52`; notes `B53:B55`; table `B58:C59`.

# %%
costs_summary_pem_build_cost_selection = read_table_set(
    "Costs Summary - PEM",
    "Hydrogen technology build costs, after application of locational cost factors ($/kW) — technology and scenario drop-down selection",
    title_range="B52:B52",
    note_ranges=("B53:B55",),
    table_range="B58:C59",
)
show_table(costs_summary_pem_build_cost_selection)

# %% [markdown]
# ### Hydrogen technology build costs, after application of locational cost factors ($/kW) — build costs by location for the saved drop-down selection (B59:C59)
#
# Table set: title `None`; notes `none`; table `B61:AL73`.

# %%
costs_summary_pem_build_costs_by_location = read_table_set(
    "Costs Summary - PEM",
    "Hydrogen technology build costs, after application of locational cost factors ($/kW) — build costs by location for the saved drop-down selection (B59:C59)",
    title_range=None,
    note_ranges=(),
    table_range="B61:AL73",
)
show_table(costs_summary_pem_build_costs_by_location)

# %% [markdown]
# ### Hydrogen technology Fixed OPEX, after application of locational cost factors ($/kW/year) — for the saved drop-down selection (B59:C59)
#
# Table set: title `B76:B76`; notes `B77:B77, B92:B93`; table `B79:AL91`.

# %%
costs_summary_pem_fixed_opex = read_table_set(
    "Costs Summary - PEM",
    "Hydrogen technology Fixed OPEX, after application of locational cost factors ($/kW/year) — for the saved drop-down selection (B59:C59)",
    title_range="B76:B76",
    note_ranges=("B77:B77", "B92:B93"),
    table_range="B79:AL91",
)
show_table(costs_summary_pem_fixed_opex)

# %% [markdown]
# ### Hydrogen technology Variable OPEX, after application of locational cost factors (workbook unit conflict: caption B96 states $/MWh sent out; column header C98 states $/kW/year)
#
# Table set: title `B96:B96`; notes `B101:B103`; table `B98:Q100`.

# %%
costs_summary_pem_variable_opex = read_table_set(
    "Costs Summary - PEM",
    "Hydrogen technology Variable OPEX, after application of locational cost factors (workbook unit conflict: caption B96 states $/MWh sent out; column header C98 states $/kW/year)",
    title_range="B96:B96",
    note_ranges=("B101:B103",),
    table_range="B98:Q100",
)
show_table(costs_summary_pem_variable_opex)
