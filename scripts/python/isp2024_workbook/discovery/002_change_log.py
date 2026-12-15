# %% [markdown]
# ## Change Log
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Change Log")
for cell_range in SHEET_BLOCKS["Change Log"]:
    inspect_candidate("Change Log", cell_range)
