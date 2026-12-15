# %% [markdown]
# ## Fuel cell EVs
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Fuel cell EVs")
for cell_range in SHEET_BLOCKS["Fuel cell EVs"]:
    inspect_candidate("Fuel cell EVs", cell_range)
