# %% [markdown]
# ## Reserves
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Reserves")
for cell_range in SHEET_BLOCKS["Reserves"]:
    inspect_candidate("Reserves", cell_range)
