# %% [markdown]
# ## Fixed OPEX
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Fixed OPEX")
for cell_range in SHEET_BLOCKS["Fixed OPEX"]:
    inspect_candidate("Fixed OPEX", cell_range)
