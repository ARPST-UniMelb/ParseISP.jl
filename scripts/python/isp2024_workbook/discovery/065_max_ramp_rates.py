# %% [markdown]
# ## Max Ramp Rates
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Max Ramp Rates")
for cell_range in SHEET_BLOCKS["Max Ramp Rates"]:
    inspect_candidate("Max Ramp Rates", cell_range)
