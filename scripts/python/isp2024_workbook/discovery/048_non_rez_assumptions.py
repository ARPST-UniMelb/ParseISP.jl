# %% [markdown]
# ## Non-REZ Assumptions
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Non-REZ Assumptions")
for cell_range in SHEET_BLOCKS["Non-REZ Assumptions"]:
    inspect_candidate("Non-REZ Assumptions", cell_range)
