# %% [markdown]
# ## Battery & Plug-in EVs
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Battery & Plug-in EVs")
for cell_range in SHEET_BLOCKS["Battery & Plug-in EVs"]:
    inspect_candidate("Battery & Plug-in EVs", cell_range)
