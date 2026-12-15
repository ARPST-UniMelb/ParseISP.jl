# %% [markdown]
# ## Costs Summary - PEM
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Costs Summary - PEM")
for cell_range in SHEET_BLOCKS["Costs Summary - PEM"]:
    inspect_candidate("Costs Summary - PEM", cell_range)
