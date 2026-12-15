# %% [markdown]
# ## Regional Build Costs Summary
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Regional Build Costs Summary")
for cell_range in SHEET_BLOCKS["Regional Build Costs Summary"]:
    inspect_candidate("Regional Build Costs Summary", cell_range)
