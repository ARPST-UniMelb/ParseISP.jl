# %% [markdown]
# ## Build costs
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Build costs")
for cell_range in SHEET_BLOCKS["Build costs"]:
    inspect_candidate("Build costs", cell_range)
