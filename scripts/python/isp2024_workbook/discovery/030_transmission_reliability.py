# %% [markdown]
# ## Transmission Reliability
#
# Exhaustive literal-workbook row-block discovery.

# %%
show_sheet_discovery("Transmission Reliability")
for cell_range in SHEET_BLOCKS["Transmission Reliability"]:
    inspect_candidate("Transmission Reliability", cell_range)
