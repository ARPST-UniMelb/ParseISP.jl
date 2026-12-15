# %% [markdown]
# ## Assumptions Summary
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Assumptions Summary")
for cell_range in SHEET_BLOCKS["Assumptions Summary"]:
    inspect_candidate("Assumptions Summary", cell_range)
