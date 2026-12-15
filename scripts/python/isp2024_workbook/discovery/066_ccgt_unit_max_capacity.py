# %% [markdown]
# ## CCGT Unit Max Capacity
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("CCGT Unit Max Capacity")
for cell_range in SHEET_BLOCKS["CCGT Unit Max Capacity"]:
    inspect_candidate("CCGT Unit Max Capacity", cell_range)
