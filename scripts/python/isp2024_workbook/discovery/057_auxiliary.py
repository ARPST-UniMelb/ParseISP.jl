# %% [markdown]
# ## Auxiliary
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Auxiliary")
for cell_range in SHEET_BLOCKS["Auxiliary"]:
    inspect_candidate("Auxiliary", cell_range)
