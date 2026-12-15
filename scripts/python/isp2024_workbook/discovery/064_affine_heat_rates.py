# %% [markdown]
# ## Affine Heat rates
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Affine Heat rates")
for cell_range in SHEET_BLOCKS["Affine Heat rates"]:
    inspect_candidate("Affine Heat rates", cell_range)
