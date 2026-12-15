# %% [markdown]
# ## Hydrogen demand-Export&Commod
#
# Projections of demand for export hydrogen and green commodities production.

# %% [markdown]
# ### Total REZ-based hydrogen export from NEM electrolysers (Mt of H2/annum)
#
# Table set ranges: title `Hydrogen demand-Export&Commod!B2:AH2`; notes `Hydrogen demand-Export&Commod!B3:AH5`; table `Hydrogen demand-Export&Commod!B7:AH52`.

# %%
hydrogen_demand_export_and_commod_hydrogen_export_demand = parse_table_set(
    "Hydrogen demand-Export&Commod",
    "Total REZ-based hydrogen export from NEM electrolysers (Mt of H2/annum)",
    title_range="B2:AH2",
    note_ranges=("B3:AH5",),
    table_range="B7:AH52",
)
show_table(hydrogen_demand_export_and_commod_hydrogen_export_demand)

# %% [markdown]
# ### Additional REZ-based hydrogen demand for green commodities (Mt of H2/annum)
#
# Table set ranges: title `Hydrogen demand-Export&Commod!B54:AH54`; notes `Hydrogen demand-Export&Commod!B55:AH58`; table `Hydrogen demand-Export&Commod!B60:AH105`.

# %%
hydrogen_demand_export_and_commod_hydrogen_demand_for_green_commodities = (
    parse_table_set(
        "Hydrogen demand-Export&Commod",
        "Additional REZ-based hydrogen demand for green commodities (Mt of H2/annum)",
        title_range="B54:AH54",
        note_ranges=("B55:AH58",),
        table_range="B60:AH105",
    )
)
show_table(hydrogen_demand_export_and_commod_hydrogen_demand_for_green_commodities)

# %% [markdown]
# ### REZ-based Electricity demand for green steel production (TWh/annum)
#
# Table set ranges: title `Hydrogen demand-Export&Commod!B107:AH107`; notes `Hydrogen demand-Export&Commod!B108:AH109`; table `Hydrogen demand-Export&Commod!B111:AH156`.

# %%
hydrogen_demand_export_and_commod_electricity_demand_for_green_steel = parse_table_set(
    "Hydrogen demand-Export&Commod",
    "REZ-based Electricity demand for green steel production (TWh/annum)",
    title_range="B107:AH107",
    note_ranges=("B108:AH109",),
    table_range="B111:AH156",
)
show_table(hydrogen_demand_export_and_commod_electricity_demand_for_green_steel)
