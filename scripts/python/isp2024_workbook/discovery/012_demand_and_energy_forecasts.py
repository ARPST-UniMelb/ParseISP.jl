# %% [markdown]
# ## Demand and Energy Forecasts
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Demand and Energy Forecasts")
for cell_range in SHEET_BLOCKS["Demand and Energy Forecasts"]:
    inspect_candidate("Demand and Energy Forecasts", cell_range)
