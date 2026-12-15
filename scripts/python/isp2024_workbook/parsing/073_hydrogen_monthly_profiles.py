# %% [markdown]
# ## Hydrogen monthly profiles
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### NEM monthly hydrogen consumption profiles
#
# Source text: title `B2:B2`; notes `B3:B5`.

# %%
hydrogen_monthly_profiles_text_01 = read_text_section(
    "Hydrogen monthly profiles",
    "NEM monthly hydrogen consumption profiles",
    title_range="B2:B2",
    note_ranges=("B3:B5",),
)
show_text_section(hydrogen_monthly_profiles_text_01)

# %% [markdown]
# ### NEM monthly hydrogen consumption profiles — Consultant forecast mapping
#
# Table set: title `B7:B7`; notes `B2:B5`; table `B8:E9`.

# %%
hydrogen_monthly_profiles_consultant_forecast_mapping = read_table_set(
    "Hydrogen monthly profiles",
    "NEM monthly hydrogen consumption profiles — Consultant forecast mapping",
    title_range="B7:B7",
    note_ranges=("B2:B5",),
    table_range="B8:E9",
)
show_table(hydrogen_monthly_profiles_consultant_forecast_mapping)

# %% [markdown]
# ### NEM monthly hydrogen consumption profiles — Progressive Change
#
# Table set: title `B11:B11`; notes `B2:B5`; table `B12:AH24`.

# %%
hydrogen_monthly_profiles_progressive_change = read_table_set(
    "Hydrogen monthly profiles",
    "NEM monthly hydrogen consumption profiles — Progressive Change",
    title_range="B11:B11",
    note_ranges=("B2:B5",),
    table_range="B12:AH24",
)
show_table(hydrogen_monthly_profiles_progressive_change)

# %% [markdown]
# ### NEM monthly hydrogen consumption profiles — Step Change
#
# Table set: title `B27:B27`; notes `B2:B5`; table `B28:AH40`.

# %%
hydrogen_monthly_profiles_step_change = read_table_set(
    "Hydrogen monthly profiles",
    "NEM monthly hydrogen consumption profiles — Step Change",
    title_range="B27:B27",
    note_ranges=("B2:B5",),
    table_range="B28:AH40",
)
show_table(hydrogen_monthly_profiles_step_change)

# %% [markdown]
# ### NEM monthly hydrogen consumption profiles — Green Energy Exports
#
# Table set: title `B43:B43`; notes `B2:B5`; table `B44:AH56`.

# %%
hydrogen_monthly_profiles_green_energy_exports = read_table_set(
    "Hydrogen monthly profiles",
    "NEM monthly hydrogen consumption profiles — Green Energy Exports",
    title_range="B43:B43",
    note_ranges=("B2:B5",),
    table_range="B44:AH56",
)
show_table(hydrogen_monthly_profiles_green_energy_exports)
