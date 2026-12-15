# %% [markdown]
# ## Variable OPEX
#
# Variable operating cost per MWh of output for each generator or generator class.

# %%
show_sheet_discovery("Variable OPEX")

# %% [markdown]
# ### Existing generator variable OPEX
#
# Candidate source block: `B5:E738` (734 rows × 4 columns).

# %%
inspect_candidate("Variable OPEX", "B5:E738")

# %% [markdown]
# ### New entrant variable OPEX
#
# Candidate source block: `G5:H32` (28 rows × 2 columns).

# %%
inspect_candidate("Variable OPEX", "G5:H32")
