# %% [markdown]
# ## Build limits
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Build limits")
for cell_range in SHEET_BLOCKS["Build limits"]:
    inspect_candidate("Build limits", cell_range)
