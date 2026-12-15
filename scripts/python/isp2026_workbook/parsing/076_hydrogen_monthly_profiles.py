# %% [markdown]
# ## Hydrogen monthly profiles
#
# Projections of monthly profiles of export/commodities hydrogen demand.

# %% [markdown]
# ### NEM monthly hydrogen consumption profiles (%)
#
# Table set ranges: title `Hydrogen monthly profiles!B2:AG2`; notes `Hydrogen monthly profiles!B3:AG6`; table `Hydrogen monthly profiles!B8:AG44`.

# %%
hydrogen_monthly_profiles_hydrogen_monthly_consumption_profiles = parse_table_set(
    "Hydrogen monthly profiles",
    "NEM monthly hydrogen consumption profiles (%)",
    title_range="B2:AG2",
    note_ranges=("B3:AG6",),
    table_range="B8:AG44",
)
show_table(hydrogen_monthly_profiles_hydrogen_monthly_consumption_profiles)
