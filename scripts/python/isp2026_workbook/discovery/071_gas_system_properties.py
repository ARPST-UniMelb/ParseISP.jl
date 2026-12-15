# %% [markdown]
# ## Gas System Properties
#
# Key properties of Natural Gas Pipelines, Processing Facilities, Storage Facilities, Reserves and Resources, Pipeline Transmission Tariffs, and Production Costs.

# %%
show_sheet_discovery("Gas System Properties")

# %% [markdown]
# ### Gas pipelines
#
# Candidate source block: `B7:F49` (43 rows × 5 columns).

# %%
inspect_candidate("Gas System Properties", "B7:F49")

# %% [markdown]
# ### Gas processing facilities
#
# Candidate source block: `B51:G105` (55 rows × 6 columns).

# %%
inspect_candidate("Gas System Properties", "B51:G105")

# %% [markdown]
# ### Gas storage facilities
#
# Candidate source block: `B108:H122` (15 rows × 7 columns).

# %%
inspect_candidate("Gas System Properties", "B108:H122")

# %% [markdown]
# ### Gas reserves and resources summary
#
# Gives the aggregate developed and undeveloped 2P reserves and 2C resources reported from the Gas Bulletin Board.
#
# Source block: `Gas System Properties!B127:F130` (4 rows × 5 columns).

# %%
inspect_candidate("Gas System Properties", "B127:F130")

# %% [markdown]
# ### Gas reserves and resources by basin
#
# Lists 2P reserves and 2C resources by gas basin.
#
# Source block: `Gas System Properties!B132:E144` (13 rows × 4 columns).

# %%
inspect_candidate("Gas System Properties", "B132:E144")

# %% [markdown]
# ### Pipeline transmission tariffs
#
# Candidate source block: `B146:E169` (24 rows × 4 columns).

# %%
inspect_candidate("Gas System Properties", "B146:E169")

# %% [markdown]
# ### Gas production costs
#
# Candidate source block: `B171:E185` (15 rows × 4 columns).

# %%
inspect_candidate("Gas System Properties", "B171:E185")
