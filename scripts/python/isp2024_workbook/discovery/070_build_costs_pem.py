# %% [markdown]
# ## Build Costs - PEM
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Build Costs - PEM")
for cell_range in SHEET_BLOCKS["Build Costs - PEM"]:
    inspect_candidate("Build Costs - PEM", cell_range)
