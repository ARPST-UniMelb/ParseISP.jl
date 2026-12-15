# %% [markdown]
# ## Sub-regional demand allocation
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Sub-regional demand allocation")
for cell_range in SHEET_BLOCKS["Sub-regional demand allocation"]:
    inspect_candidate("Sub-regional demand allocation", cell_range)
