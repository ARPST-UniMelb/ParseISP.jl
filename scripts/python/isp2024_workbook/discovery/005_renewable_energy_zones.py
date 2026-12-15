# %% [markdown]
# ## Renewable Energy Zones
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Renewable Energy Zones")
for cell_range in SHEET_BLOCKS["Renewable Energy Zones"]:
    inspect_candidate("Renewable Energy Zones", cell_range)
