# %% [markdown]
# ## Gas, Liquid fuel, H2 price
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Gas, Liquid fuel, H2 price")
for cell_range in SHEET_BLOCKS["Gas, Liquid fuel, H2 price"]:
    inspect_candidate("Gas, Liquid fuel, H2 price", cell_range)
