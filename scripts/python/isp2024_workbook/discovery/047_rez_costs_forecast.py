# %% [markdown]
# ## REZ Costs forecast
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("REZ Costs forecast")
for cell_range in SHEET_BLOCKS["REZ Costs forecast"]:
    inspect_candidate("REZ Costs forecast", cell_range)
