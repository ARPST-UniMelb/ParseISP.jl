# %% [markdown]
# ## Build limits - PHES
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Build limits - PHES")
for cell_range in SHEET_BLOCKS["Build limits - PHES"]:
    inspect_candidate("Build limits - PHES", cell_range)
