# %% [markdown]
# ## PVNSG
#
# PV non-scheduled generation (PVNSG) capacity and generation forecast.

# %%
show_sheet_discovery("PVNSG")

# %% [markdown]
# ### Consultant forecast mapping
#
# Candidate source block: `B8:E10` (3 rows × 4 columns).

# %%
inspect_candidate("PVNSG", "B8:E10")

# %% [markdown]
# ### PVNSG capacity
#
# Candidate source block: `B12:AH63` (52 rows × 33 columns).

# %%
inspect_candidate("PVNSG", "B12:AH63")

# %% [markdown]
# ### PVNSG energy
#
# Candidate source block: `B65:AH116` (52 rows × 33 columns).

# %%
inspect_candidate("PVNSG", "B65:AH116")
