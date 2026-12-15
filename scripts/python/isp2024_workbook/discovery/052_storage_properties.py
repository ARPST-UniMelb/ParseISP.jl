# %% [markdown]
# ## Storage properties
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Storage properties")
for cell_range in SHEET_BLOCKS["Storage properties"]:
    inspect_candidate("Storage properties", cell_range)
