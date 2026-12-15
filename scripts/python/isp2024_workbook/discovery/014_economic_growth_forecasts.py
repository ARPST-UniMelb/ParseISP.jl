# %% [markdown]
# ## Economic Growth Forecasts
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Economic Growth Forecasts")
for cell_range in SHEET_BLOCKS["Economic Growth Forecasts"]:
    inspect_candidate("Economic Growth Forecasts", cell_range)
