# %% [markdown]
# ## DSP
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("DSP")
for cell_range in SHEET_BLOCKS["DSP"]:
    inspect_candidate("DSP", cell_range)
