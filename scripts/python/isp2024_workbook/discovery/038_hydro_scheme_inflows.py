# %% [markdown]
# ## Hydro Scheme Inflows
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Hydro Scheme Inflows")
for cell_range in SHEET_BLOCKS["Hydro Scheme Inflows"]:
    inspect_candidate("Hydro Scheme Inflows", cell_range)
