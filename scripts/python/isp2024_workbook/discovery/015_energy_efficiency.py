# %% [markdown]
# ## Energy Efficiency
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Energy Efficiency")
for cell_range in SHEET_BLOCKS["Energy Efficiency"]:
    inspect_candidate("Energy Efficiency", cell_range)
