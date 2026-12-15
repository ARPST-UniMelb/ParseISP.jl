# %% [markdown]
# ## Energy Policy Targets
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Energy Policy Targets")
for cell_range in SHEET_BLOCKS["Energy Policy Targets"]:
    inspect_candidate("Energy Policy Targets", cell_range)
