# %% [markdown]
# ## Generation limits
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Generation limits")
for cell_range in SHEET_BLOCKS["Generation limits"]:
    inspect_candidate("Generation limits", cell_range)
