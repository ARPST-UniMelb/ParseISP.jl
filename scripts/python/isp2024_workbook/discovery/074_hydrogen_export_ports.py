# %% [markdown]
# ## Hydrogen export ports
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Hydrogen export ports")
for cell_range in SHEET_BLOCKS["Hydrogen export ports"]:
    inspect_candidate("Hydrogen export ports", cell_range)
