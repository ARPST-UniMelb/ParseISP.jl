# %% [markdown]
# ## Hydro Climate Factor
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Hydro Climate Factor")
for cell_range in SHEET_BLOCKS["Hydro Climate Factor"]:
    inspect_candidate("Hydro Climate Factor", cell_range)
