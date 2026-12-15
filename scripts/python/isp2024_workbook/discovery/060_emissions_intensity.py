# %% [markdown]
# ## Emissions intensity
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Emissions intensity")
for cell_range in SHEET_BLOCKS["Emissions intensity"]:
    inspect_candidate("Emissions intensity", cell_range)
