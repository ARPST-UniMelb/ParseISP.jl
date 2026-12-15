# %% [markdown]
# ## Seasonal ratings
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Seasonal ratings")
for cell_range in SHEET_BLOCKS["Seasonal ratings"]:
    inspect_candidate("Seasonal ratings", cell_range)
