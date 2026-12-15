# %% [markdown]
# ## Heat rates
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Heat rates")
for cell_range in SHEET_BLOCKS["Heat rates"]:
    inspect_candidate("Heat rates", cell_range)
