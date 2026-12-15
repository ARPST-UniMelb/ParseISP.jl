# %% [markdown]
# ## Elec. Retail Price Indices
#
# Provides residential electricity retail price indices relative to the base year.

# %% [markdown]
# ### NEM residential electricity price index
#
# Provides residential retail price indices by ISP scenario.
#
# Table set ranges: title `Elec. Retail Price Indices!B8:AG8`; notes `Elec. Retail Price Indices!B3:B6`, `Elec. Retail Price Indices!B13:B13`; table `Elec. Retail Price Indices!B9:AG12`.

# %%
elec_retail_price_indices_nem_residential_electricity_price_index = parse_table_set(
    "Elec. Retail Price Indices",
    "NEM residential electricity price index",
    title_range="B8:AG8",
    note_ranges=("B3:B6", "B13:B13"),
    table_range="B9:AG12",
)
show_table(elec_retail_price_indices_nem_residential_electricity_price_index)
