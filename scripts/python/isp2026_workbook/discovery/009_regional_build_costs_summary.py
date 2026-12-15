# %% [markdown]
# ## Regional Build Costs Summary
#
# Summary (calculated) of regional build costs for a selectable scenario / technology.

# %%
show_sheet_discovery("Regional Build Costs Summary")

# %% [markdown]
# ### Build-cost selection
#
# Records the scenario and technology controls used by the regional build-cost summary.
#
# Candidate source block: `B7:C10` (4 rows × 2 columns).

# %%
inspect_candidate("Regional Build Costs Summary", "B7:C10")

# %% [markdown]
# ### Regional build costs
#
# Summarises regional build costs after locational cost factors are applied.
#
# Candidate source block: `B12:AV75` (64 rows × 47 columns).

# %%
inspect_candidate("Regional Build Costs Summary", "B12:AV75")
