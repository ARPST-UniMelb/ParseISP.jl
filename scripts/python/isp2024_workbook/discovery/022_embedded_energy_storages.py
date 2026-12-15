# %% [markdown]
# ## Embedded energy storages
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Embedded energy storages")
for cell_range in SHEET_BLOCKS["Embedded energy storages"]:
    inspect_candidate("Embedded energy storages", cell_range)
