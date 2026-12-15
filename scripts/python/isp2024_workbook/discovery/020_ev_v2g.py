# %% [markdown]
# ## EV V2G
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("EV V2G")
for cell_range in SHEET_BLOCKS["EV V2G"]:
    inspect_candidate("EV V2G", cell_range)
