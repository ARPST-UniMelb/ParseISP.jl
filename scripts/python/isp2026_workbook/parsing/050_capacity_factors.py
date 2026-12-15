# %% [markdown]
# ## Capacity Factors
#
# Capacity factors for renewable generators in the renewable energy zones.

# %% [markdown]
# ### Capacity Factors, New renewable capacity factors by REZ or subregion, technology and reference year
#
# Table set ranges: title `Capacity Factors !B2:V2`; notes `Capacity Factors !B3:V5`; table `Capacity Factors !B7:V214`.

# %%
capacity_factors_new_renewable_capacity_factors_by_rez_or_subregion_and_technology = parse_table_set(
    "Capacity Factors ",
    "New renewable capacity factors by REZ or subregion, technology and reference year",
    title_range="B2:V2",
    note_ranges=("B3:V5",),
    table_range="B7:V214",
)
show_table(
    capacity_factors_new_renewable_capacity_factors_by_rez_or_subregion_and_technology
)
