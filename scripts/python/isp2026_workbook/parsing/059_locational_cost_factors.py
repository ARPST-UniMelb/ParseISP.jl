# %% [markdown]
# ## Locational Cost Factors
#
# Locational cost factors provide an indication of the variation in new entrants generators cost based on the shift in labour, equipment and shipping/delivery cost between regions.

# %% [markdown]
# ### Non-pumped-hydro locational cost factors
#
# Table set ranges: title `Locational Cost Factors!B9:H9`; notes `Locational Cost Factors!B3:B3`, `Locational Cost Factors!K10:K10`, `Locational Cost Factors!K52:K53`, `Locational Cost Factors!B76:H80`; table `Locational Cost Factors!B10:H75`.

# %%
locational_cost_factors_non_pumped_hydro_locational_cost_factors = parse_table_set(
    "Locational Cost Factors",
    "Non-pumped-hydro locational cost factors",
    title_range="B9:H9",
    note_ranges=("B3:B3", "K10:K10", "K52:K53", "B76:H80"),
    table_range="B10:H75",
)
show_table(locational_cost_factors_non_pumped_hydro_locational_cost_factors)

# %% [markdown]
# ### Pumped-hydro locational cost factors
#
# Table set ranges: title `Locational Cost Factors!B83:I83`; notes `Locational Cost Factors!B3:B4`, `Locational Cost Factors!B130:I132`; table `Locational Cost Factors!B84:I129`.

# %%
locational_cost_factors_pumped_hydro_locational_cost_factors = parse_table_set(
    "Locational Cost Factors",
    "Pumped-hydro locational cost factors",
    title_range="B83:I83",
    note_ranges=("B3:B4", "B130:I132"),
    table_range="B84:I129",
)
show_table(locational_cost_factors_pumped_hydro_locational_cost_factors)

# %% [markdown]
# ### Technology cost breakdown ratios
#
# Table set ranges: title `Locational Cost Factors!B134:G134`; notes `Locational Cost Factors!B5:B5`, `Locational Cost Factors!B157:G158`; table `Locational Cost Factors!B135:G156`.

# %%
locational_cost_factors_technology_cost_breakdown_ratios = parse_table_set(
    "Locational Cost Factors",
    "Technology cost breakdown ratios",
    title_range="B134:G134",
    note_ranges=("B5:B5", "B157:G158"),
    table_range="B135:G156",
)
show_table(locational_cost_factors_technology_cost_breakdown_ratios)

# %% [markdown]
# ### Technology-specific locational cost factors
#
# Table set ranges: title `Locational Cost Factors!B161:X161`; notes none; table `Locational Cost Factors!B162:X227`.

# %%
locational_cost_factors_technology_specific_locational_cost_factors = parse_table_set(
    "Locational Cost Factors",
    "Technology-specific locational cost factors",
    title_range="B161:X161",
    note_ranges=(),
    table_range="B162:X227",
)
show_table(locational_cost_factors_technology_specific_locational_cost_factors)
