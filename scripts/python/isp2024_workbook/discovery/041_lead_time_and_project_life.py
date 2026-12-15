# %% [markdown]
# ## Lead time and project life
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Lead time and project life")
for cell_range in SHEET_BLOCKS["Lead time and project life"]:
    inspect_candidate("Lead time and project life", cell_range)
