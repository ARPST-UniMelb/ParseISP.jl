# %% [markdown]
# ## Carbon Budgets
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Carbon Budgets")
for cell_range in SHEET_BLOCKS["Carbon Budgets"]:
    inspect_candidate("Carbon Budgets", cell_range)
