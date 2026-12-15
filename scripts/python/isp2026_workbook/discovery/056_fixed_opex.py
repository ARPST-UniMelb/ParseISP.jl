# %% [markdown]
# ## Fixed OPEX
#
# Fixed operating cost regardless of output for each generator or generator class.

# %%
show_sheet_discovery("Fixed OPEX")

# %% [markdown]
# ### Existing generator fixed OPEX
#
# Candidate source block: `B5:E739` (735 rows × 4 columns).

# %%
inspect_candidate("Fixed OPEX", "B5:E739")

# %% [markdown]
# ### New entrant fixed OPEX
#
# Candidate source block: `G5:I32` (28 rows × 3 columns).

# %%
inspect_candidate("Fixed OPEX", "G5:I32")
