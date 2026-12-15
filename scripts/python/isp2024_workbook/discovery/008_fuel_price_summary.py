# %% [markdown]
# ## Fuel Price Summary
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Fuel Price Summary")
for cell_range in SHEET_BLOCKS["Fuel Price Summary"]:
    inspect_candidate("Fuel Price Summary", cell_range)
