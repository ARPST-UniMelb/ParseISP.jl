# %% [markdown]
# ## Electrification
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Electrification")
for cell_range in SHEET_BLOCKS["Electrification"]:
    inspect_candidate("Electrification", cell_range)
