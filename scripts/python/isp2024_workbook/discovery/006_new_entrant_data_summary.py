# %% [markdown]
# ## New Entrant Data Summary
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("New Entrant Data Summary")
for cell_range in SHEET_BLOCKS["New Entrant Data Summary"]:
    inspect_candidate("New Entrant Data Summary", cell_range)
