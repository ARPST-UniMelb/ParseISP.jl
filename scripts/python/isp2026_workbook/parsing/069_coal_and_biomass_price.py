# %% [markdown]
# ## Coal and Biomass price
#
# Coal fuel price for each coal generator.

# %% [markdown]
# ### Coal fuel price ($/GJ, real Jun 2025 dollars)
#
# Table set ranges: title `Coal and Biomass price!B8:AG8`; notes `Coal and Biomass price!B2:B3`; table `Coal and Biomass price!B9:AG54`.

# %%
coal_and_biomass_price_coal_fuel_prices = parse_table_set(
    "Coal and Biomass price",
    "Coal fuel price ($/GJ, real Jun 2025 dollars)",
    title_range="B8:AG8",
    note_ranges=("B2:B3",),
    table_range="B9:AG54",
)
show_table(coal_and_biomass_price_coal_fuel_prices)

# %% [markdown]
# ### Biomass fuel prices
#
# Table set ranges: title `Coal and Biomass price!B57:AG57`; notes `Coal and Biomass price!B4:B4`; table `Coal and Biomass price!B58:AG61`.

# %%
coal_and_biomass_price_biomass_fuel_prices = parse_table_set(
    "Coal and Biomass price",
    "Biomass fuel prices",
    title_range="B57:AG57",
    note_ranges=("B4:B4",),
    table_range="B58:AG61",
)
show_table(coal_and_biomass_price_biomass_fuel_prices)
