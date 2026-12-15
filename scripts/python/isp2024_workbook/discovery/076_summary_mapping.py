# %% [markdown]
# ## Summary Mapping
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Summary Mapping")
for cell_range in SHEET_BLOCKS["Summary Mapping"]:
    inspect_candidate("Summary Mapping", cell_range)
