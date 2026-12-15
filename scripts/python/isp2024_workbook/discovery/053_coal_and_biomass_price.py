# %% [markdown]
# ## Coal and Biomass price
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Coal and Biomass price")
for cell_range in SHEET_BLOCKS["Coal and Biomass price"]:
    inspect_candidate("Coal and Biomass price", cell_range)
