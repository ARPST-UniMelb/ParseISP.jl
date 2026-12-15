# %% [markdown]
# ## Maintenance
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Maintenance")
for cell_range in SHEET_BLOCKS["Maintenance"]:
    inspect_candidate("Maintenance", cell_range)
