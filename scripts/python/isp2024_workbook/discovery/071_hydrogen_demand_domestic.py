# %% [markdown]
# ## Hydrogen demand - Domestic
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Hydrogen demand - Domestic")
for cell_range in SHEET_BLOCKS["Hydrogen demand - Domestic"]:
    inspect_candidate("Hydrogen demand - Domestic", cell_range)
