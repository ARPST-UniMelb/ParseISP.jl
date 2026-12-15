# %% [markdown]
# ## Power System Constraints
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Power System Constraints")
for cell_range in SHEET_BLOCKS["Power System Constraints"]:
    inspect_candidate("Power System Constraints", cell_range)
