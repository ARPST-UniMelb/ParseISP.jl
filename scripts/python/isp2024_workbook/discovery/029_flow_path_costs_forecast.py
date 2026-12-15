# %% [markdown]
# ## Flow Path costs forecast
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Flow Path costs forecast")
for cell_range in SHEET_BLOCKS["Flow Path costs forecast"]:
    inspect_candidate("Flow Path costs forecast", cell_range)
