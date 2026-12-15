# %% [markdown]
# ## PVNSG
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("PVNSG")
for cell_range in SHEET_BLOCKS["PVNSG"]:
    inspect_candidate("PVNSG", cell_range)
