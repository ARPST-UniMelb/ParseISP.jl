# %% [markdown]
# ## Connection cost
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Connection cost")
for cell_range in SHEET_BLOCKS["Connection cost"]:
    inspect_candidate("Connection cost", cell_range)
