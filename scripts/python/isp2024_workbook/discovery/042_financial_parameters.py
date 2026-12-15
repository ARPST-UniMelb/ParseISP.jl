# %% [markdown]
# ## Financial parameters
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Financial parameters")
for cell_range in SHEET_BLOCKS["Financial parameters"]:
    inspect_candidate("Financial parameters", cell_range)
