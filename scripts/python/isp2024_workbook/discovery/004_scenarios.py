# %% [markdown]
# ## Scenarios
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Scenarios")
for cell_range in SHEET_BLOCKS["Scenarios"]:
    inspect_candidate("Scenarios", cell_range)
