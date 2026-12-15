# %% [markdown]
# ## Connection Costs forecast
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Connection Costs forecast")
for cell_range in SHEET_BLOCKS["Connection Costs forecast"]:
    inspect_candidate("Connection Costs forecast", cell_range)
