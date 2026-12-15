# %% [markdown]
# ## Existing Gen Data Summary
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Existing Gen Data Summary")
for cell_range in SHEET_BLOCKS["Existing Gen Data Summary"]:
    inspect_candidate("Existing Gen Data Summary", cell_range)
