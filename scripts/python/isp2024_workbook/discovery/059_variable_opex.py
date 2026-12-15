# %% [markdown]
# ## Variable OPEX
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Variable OPEX")
for cell_range in SHEET_BLOCKS["Variable OPEX"]:
    inspect_candidate("Variable OPEX", cell_range)
