# %% [markdown]
# ## Water for Hydrogen
#
# Projections of treated water required for electrolytic hydrogen production.

# %% [markdown]
# ### Water required for hydrogen production (ML of water/annum)
#
# Table set ranges: title `Water for Hydrogen!B2:AH2`; notes `Water for Hydrogen!B3:AH5`; table `Water for Hydrogen!B7:AH52`.

# %%
water_for_hydrogen_water_required_for_hydrogen_production = parse_table_set(
    "Water for Hydrogen",
    "Water required for hydrogen production (ML of water/annum)",
    title_range="B2:AH2",
    note_ranges=("B3:AH5",),
    table_range="B7:AH52",
)
show_table(water_for_hydrogen_water_required_for_hydrogen_production)
