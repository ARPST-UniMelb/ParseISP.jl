# %% [markdown]
# ## Aggregated energy storages
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Aggregated energy storages")
for cell_range in SHEET_BLOCKS["Aggregated energy storages"]:
    inspect_candidate("Aggregated energy storages", cell_range)
