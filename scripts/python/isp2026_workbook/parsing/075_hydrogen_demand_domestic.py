# %% [markdown]
# ## Hydrogen demand - Domestic
#
# Projections of domestic hydrogen demand.

# %% [markdown]
# ### Total additional REZ-based electrolytic domestic hydrogen consumption, excluding Green commodities (Mt of H2/annum) by NEM ISP subregion, region and scenario for financial years 2025-26 to 2054-55
#
# Table set ranges: title `Hydrogen demand - Domestic!B2:AH2`; notes `Hydrogen demand - Domestic!B3:AH6`; table `Hydrogen demand - Domestic!B8:AH53`.

# %%
hydrogen_demand_domestic_domestic_hydrogen_demand = parse_table_set(
    "Hydrogen demand - Domestic",
    "Total additional REZ-based electrolytic domestic hydrogen consumption, excluding Green commodities (Mt of H2/annum) by NEM ISP subregion, region and scenario for financial years 2025-26 to 2054-55",
    title_range="B2:AH2",
    note_ranges=("B3:AH6",),
    table_range="B8:AH53",
)
show_table(hydrogen_demand_domestic_domestic_hydrogen_demand)
