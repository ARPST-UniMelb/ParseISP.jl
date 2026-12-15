# %% [markdown]
# ## Retirement
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Retirement")
for cell_range in SHEET_BLOCKS["Retirement"]:
    inspect_candidate("Retirement", cell_range)
