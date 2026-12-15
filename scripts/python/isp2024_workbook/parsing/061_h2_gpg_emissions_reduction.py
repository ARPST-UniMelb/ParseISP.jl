# %% [markdown]
# ## H2 GPG_emissions reduction
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Gas fired generation emissions reduction factor from hydrogen — Kogan Gas
#
# Table set: title `B2:B2`; notes `B3:B7`; table `A8:AH11`.

# %%
h2_gpg_emissions_reduction_kogan_gas = read_table_set(
    "H2 GPG_emissions reduction ",
    "Gas fired generation emissions reduction factor from hydrogen — Kogan Gas",
    title_range="B2:B2",
    note_ranges=("B3:B7",),
    table_range="A8:AH11",
)
show_table(h2_gpg_emissions_reduction_kogan_gas)

# %% [markdown]
# ### Gas fired generation emissions reduction factor from hydrogen — SA Hydrogen Turbine
#
# Table set: title `B2:B2`; notes `B3:B7`; table `A15:AH18`.

# %%
h2_gpg_emissions_reduction_sa_hydrogen_turbine = read_table_set(
    "H2 GPG_emissions reduction ",
    "Gas fired generation emissions reduction factor from hydrogen — SA Hydrogen Turbine",
    title_range="B2:B2",
    note_ranges=("B3:B7",),
    table_range="A15:AH18",
)
show_table(h2_gpg_emissions_reduction_sa_hydrogen_turbine)
