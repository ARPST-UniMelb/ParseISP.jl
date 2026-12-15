# %% [markdown]
# ## Generator Reliability Settings
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Generator Reliability Settings")
for cell_range in SHEET_BLOCKS["Generator Reliability Settings"]:
    inspect_candidate("Generator Reliability Settings", cell_range)
