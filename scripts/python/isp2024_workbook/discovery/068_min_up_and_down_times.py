# %% [markdown]
# ## Min Up&Down Times
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Min Up&Down Times")
for cell_range in SHEET_BLOCKS["Min Up&Down Times"]:
    inspect_candidate("Min Up&Down Times", cell_range)
