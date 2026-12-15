# %% [markdown]
# ## Network capability
#
# Maximum forward and reverse flow path capability for capacity expansion modelling.

# %%
show_sheet_discovery("Network capability")

# %% [markdown]
# ### Flow-path transfer capability
#
# Contains the 18 verified flow-path capability data rows; workbook headers are in rows 6–7.
#
# Candidate source block: `B8:K25` (18 rows × 10 columns).

# %%
inspect_candidate("Network capability", "B8:K25")

# %% [markdown]
# ### Interconnector transfer capability
#
# Candidate source block: `B34:K42` (9 rows × 10 columns).

# %%
inspect_candidate("Network capability", "B34:K42")

# %% [markdown]
# ### Committed-project transfer capability uplift
#
# Candidate source block: `B51:N60` (10 rows × 13 columns).

# %%
inspect_candidate("Network capability", "B51:N60")

# %% [markdown]
# ### Sydney Ring generator coefficients
#
# Candidate source block: `B75:V84` (10 rows × 21 columns).

# %%
inspect_candidate("Network capability", "B75:V84")

# %% [markdown]
# ### Reference temperatures
#
# Candidate source block: `B89:E94` (6 rows × 4 columns).

# %%
inspect_candidate("Network capability", "B89:E94")

# %% [markdown]
# ### Murraylink dynamic temperature-dependent transfer capability
#
# Candidate source block: `B99:D115` (17 rows × 3 columns).

# %%
inspect_candidate("Network capability", "B99:D115")

# %% [markdown]
# ### Basslink static daily energy throughput limit
#
# Candidate source block: `B122:C134` (13 rows × 2 columns).

# %%
inspect_candidate("Network capability", "B122:C134")

# %% [markdown]
# ### Committed and anticipated project timing
#
# Candidate source block: `B139:C148` (10 rows × 2 columns).

# %%
inspect_candidate("Network capability", "B139:C148")
