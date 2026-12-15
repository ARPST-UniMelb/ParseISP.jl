# %% [markdown]
# ## GPG emissions reduction - BioM
#
# Factors projecting emissions reduction from GPG due to blending of biomethane into fuel gas.

# %% [markdown]
# ### GPG biomethane-blending emissions factor
#
# Table set ranges: title `GPG emissions reduction - BioM!B2:AF2`; notes `GPG emissions reduction - BioM!B3:AF6`, `GPG emissions reduction - BioM!B12:AF12`; table `GPG emissions reduction - BioM!B8:AF11`.

# %%
gpg_emissions_reduction_biom_gpg_biomethane_blending_emissions_factor = parse_table_set(
    "GPG emissions reduction - BioM",
    "GPG biomethane-blending emissions factor",
    title_range="B2:AF2",
    note_ranges=("B3:AF6", "B12:AF12"),
    table_range="B8:AF11",
)
show_table(gpg_emissions_reduction_biom_gpg_biomethane_blending_emissions_factor)
