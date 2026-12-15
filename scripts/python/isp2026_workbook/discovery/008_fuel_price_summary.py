# %% [markdown]
# ## Fuel Price Summary
#
# Summary (calculated) of generator fuel costs.

# %%
show_sheet_discovery("Fuel Price Summary")

# %% [markdown]
# ### Gas price scenario selection
#
# Maps the ISP scenarios to the gas-price scenarios used in the fuel-price summary.
#
# Source block: `Fuel Price Summary!B8:S8` (1 row × 18 columns).

# %%
inspect_candidate("Fuel Price Summary", "B8:S8")

# %% [markdown]
# ### Coal and biomass price scenario selection
#
# Maps the ISP scenarios to the coal and biomass price scenarios used in the fuel-price summary.
#
# Source block: `Fuel Price Summary!B9:S9` (1 row × 18 columns).

# %%
inspect_candidate("Fuel Price Summary", "B9:S9")

# %% [markdown]
# ### Existing generator fuel prices
#
# Summarises fuel prices for existing, committed, anticipated, and additional generators.
#
# Candidate source block: `B11:AK738` (728 rows × 36 columns).

# %%
inspect_candidate("Fuel Price Summary", "B11:AK738")

# %% [markdown]
# ### New entrant fuel prices
#
# Summarises fuel prices for new entrant generation technologies.
#
# Candidate source block: `B743:AK1268` (526 rows × 36 columns).

# %%
inspect_candidate("Fuel Price Summary", "B743:AK1268")
