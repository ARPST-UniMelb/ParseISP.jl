# %% [markdown]
# ## Distribution network
#
# Inputs used to model distribution network opportunities to facilitate aggregate operation of consumer energy resources and other distributed resources.

# %% [markdown]
# ### Mid-scale generation and storage build limits (MW)
#
# Table set ranges: title `Distribution network!B11:G11`; notes `Distribution network!B7:B9`, `Distribution network!B12:G16`; table `Distribution network!B18:G38`.

# %%
distribution_network_mid_scale_generation_and_storage_build_limits = parse_table_set(
    "Distribution network",
    "Mid-scale generation and storage build limits (MW)",
    title_range="B11:G11",
    note_ranges=("B7:B9", "B12:G16"),
    table_range="B18:G38",
    header_rows=2,
)
show_table(distribution_network_mid_scale_generation_and_storage_build_limits)

# %% [markdown]
# ### Distribution CER augmentation tranche costs
#
# Table set ranges: title `Distribution network!B40:H40`; notes `Distribution network!B41:H41`; table `Distribution network!B43:H57`.

# %%
distribution_network_distribution_cer_augmentation_tranche_costs = parse_table_set(
    "Distribution network",
    "Distribution CER augmentation tranche costs",
    title_range="B40:H40",
    note_ranges=("B41:H41",),
    table_range="B43:H57",
    header_rows=2,
)
show_table(distribution_network_distribution_cer_augmentation_tranche_costs)

# %% [markdown]
# ### Average CER generation-limit time-of-day profile
#
# Table set ranges: title `Distribution network!B59:AZ59`; notes `Distribution network!B60:AZ62`, `Distribution network!B64:AZ64`; table `Distribution network!B65:AZ1433`.

# %%
distribution_network_average_cer_generation_limit_time_of_day_profile = parse_table_set(
    "Distribution network",
    "Average CER generation-limit time-of-day profile",
    title_range="B59:AZ59",
    note_ranges=("B60:AZ62", "B64:AZ64"),
    table_range="B65:AZ1433",
)
show_table(distribution_network_average_cer_generation_limit_time_of_day_profile)
