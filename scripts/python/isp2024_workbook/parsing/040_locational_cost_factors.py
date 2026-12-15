# %% [markdown]
# ## Locational Cost Factors
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Locational cost factors
#
# Source text: title `B2:B2`; notes `B3:B8`.

# %%
locational_cost_factors_text_01 = read_text_section(
    "Locational Cost Factors",
    "Locational cost factors",
    title_range="B2:B2",
    note_ranges=("B3:B8",),
)
show_text_section(locational_cost_factors_text_01)

# %% [markdown]
# ### Locational cost factors
#
# Table set: title `B10:B10`; notes `B27:B30`; table `B11:G26`.

# %%
locational_cost_factors = read_table_set(
    "Locational Cost Factors",
    "Locational cost factors",
    title_range="B10:B10",
    note_ranges=("B27:B30",),
    table_range="B11:G26",
)
show_table(locational_cost_factors)

# %% [markdown]
# ### Layout artifact
#
# Source block: role `helper`; range `H13:H13`.

# %%
locational_cost_factors_layout_artifact = read_source_block(
    "Locational Cost Factors", "layout artifact", role="helper", cell_range="H13:H13"
)
show_source_block(locational_cost_factors_layout_artifact)

# %% [markdown]
# ### Technology cost breakdown ratios
#
# Table set: title `B32:B32`; notes `B49:B50`; table `B33:F48`.

# %%
locational_cost_factors_technology_cost_breakdown_ratios = read_table_set(
    "Locational Cost Factors",
    "Technology cost breakdown ratios",
    title_range="B32:B32",
    note_ranges=("B49:B50",),
    table_range="B33:F48",
)
show_table(locational_cost_factors_technology_cost_breakdown_ratios)

# %% [markdown]
# ### Technology-specific locational cost factors
#
# Table set: title `B54:B54`; notes `B6:B6, B83:B84`; table `B55:U82`.

# %%
locational_cost_factors_technology_specific = read_table_set(
    "Locational Cost Factors",
    "Technology-specific locational cost factors",
    title_range="B54:B54",
    note_ranges=("B6:B6", "B83:B84"),
    table_range="B55:U82",
)
show_table(locational_cost_factors_technology_specific)
