# %% [markdown]
# ## Rooftop PV
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Rooftop PV")
for cell_range in SHEET_BLOCKS["Rooftop PV"]:
    inspect_candidate("Rooftop PV", cell_range)
