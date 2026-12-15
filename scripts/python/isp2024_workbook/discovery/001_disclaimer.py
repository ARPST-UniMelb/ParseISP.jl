# %% [markdown]
# ## Disclaimer
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Disclaimer")
for cell_range in SHEET_BLOCKS["Disclaimer"]:
    inspect_candidate("Disclaimer", cell_range)
