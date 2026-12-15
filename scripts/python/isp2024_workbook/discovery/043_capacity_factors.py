# %% [markdown]
# ## Capacity Factors
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Capacity Factors ")
for cell_range in SHEET_BLOCKS["Capacity Factors "]:
    inspect_candidate("Capacity Factors ", cell_range)
