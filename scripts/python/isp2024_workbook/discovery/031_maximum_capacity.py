# %% [markdown]
# ## Maximum capacity
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Maximum capacity")
for cell_range in SHEET_BLOCKS["Maximum capacity"]:
    inspect_candidate("Maximum capacity", cell_range)
