# %% [markdown]
# ## Other hydrogen assumptions
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Other hydrogen assumptions")
for cell_range in SHEET_BLOCKS["Other hydrogen assumptions"]:
    inspect_candidate("Other hydrogen assumptions", cell_range)
