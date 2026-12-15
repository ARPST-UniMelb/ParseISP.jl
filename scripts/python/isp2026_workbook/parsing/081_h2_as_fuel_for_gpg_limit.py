# %% [markdown]
# ## H2 as fuel for GPG Limit
#
# Maximum fuel limit applied to hydrogen for GPG.

# %% [markdown]
# ### Maximum hydrogen consumption as a fuel for GPG (Mt of H2/annum) by region, scenario and financial year
#
# Table set ranges: title `H2 as fuel for GPG Limit!B2:AG2`; notes `H2 as fuel for GPG Limit!B3:AG4`; table `H2 as fuel for GPG Limit!B6:AG21`.

# %%
h2_as_fuel_for_gpg_limit_hydrogen_as_gpg_fuel_limit = parse_table_set(
    "H2 as fuel for GPG Limit",
    "Maximum hydrogen consumption as a fuel for GPG (Mt of H2/annum) by region, scenario and financial year",
    title_range="B2:AG2",
    note_ranges=("B3:AG4",),
    table_range="B6:AG21",
)
show_table(h2_as_fuel_for_gpg_limit_hydrogen_as_gpg_fuel_limit)
