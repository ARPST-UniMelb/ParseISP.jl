# %% [markdown]
# ## GPG Min Stable Level
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("GPG Min Stable Level")
for cell_range in SHEET_BLOCKS["GPG Min Stable Level"]:
    inspect_candidate("GPG Min Stable Level", cell_range)
