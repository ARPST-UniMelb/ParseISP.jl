# %% [markdown]
# ## Locational Cost Factors
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Locational Cost Factors")
for cell_range in SHEET_BLOCKS["Locational Cost Factors"]:
    inspect_candidate("Locational Cost Factors", cell_range)
