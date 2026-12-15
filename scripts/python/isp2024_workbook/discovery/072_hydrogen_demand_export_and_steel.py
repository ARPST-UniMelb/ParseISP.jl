# %% [markdown]
# ## Hydrogen demand_Export&Steel
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Hydrogen demand_Export&Steel")
for cell_range in SHEET_BLOCKS["Hydrogen demand_Export&Steel"]:
    inspect_candidate("Hydrogen demand_Export&Steel", cell_range)
