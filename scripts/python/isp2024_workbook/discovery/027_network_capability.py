# %% [markdown]
# ## Network Capability
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Network Capability")
for cell_range in SHEET_BLOCKS["Network Capability"]:
    inspect_candidate("Network Capability", cell_range)
