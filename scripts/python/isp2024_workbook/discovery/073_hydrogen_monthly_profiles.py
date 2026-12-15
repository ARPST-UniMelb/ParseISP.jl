# %% [markdown]
# ## Hydrogen monthly profiles
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Hydrogen monthly profiles")
for cell_range in SHEET_BLOCKS["Hydrogen monthly profiles"]:
    inspect_candidate("Hydrogen monthly profiles", cell_range)
