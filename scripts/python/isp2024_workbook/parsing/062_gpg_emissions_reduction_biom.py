# %% [markdown]
# ## GPG emissions reduction - BioM
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Gas fired generation emissions reduction factor from biomethane
#
# Table set: title `B2:B2`; notes `B3:B6`; table `B8:AH11`.

# %%
gpg_emissions_reduction_biom_factor = read_table_set(
    "GPG emissions reduction - BioM",
    "Gas fired generation emissions reduction factor from biomethane",
    title_range="B2:B2",
    note_ranges=("B3:B6",),
    table_range="B8:AH11",
)
show_table(gpg_emissions_reduction_biom_factor)
