# %% [markdown]
# ## Generator Reliability Settings
#
# Defines a generators' unplanned outage rate, mean time to repair after an outage, and the derating experienced during a partial outage.

# %% [markdown]
# ### Existing generator long-duration outages
#
# Table set ranges: title `Generator Reliability Settings!B9:M9`; notes none; table `Generator Reliability Settings!B10:M16`.

# %%
generator_reliability_settings_existing_generator_long_duration_outages = (
    parse_table_set(
        "Generator Reliability Settings",
        "Existing generator long-duration outages",
        title_range="B9:M9",
        note_ranges=(),
        table_range="B10:M16",
    )
)
show_table(generator_reliability_settings_existing_generator_long_duration_outages)

# %% [markdown]
# ### Existing generator outage rates and MTTR
#
# Table set ranges: title `Generator Reliability Settings!B21:M21`; notes `Generator Reliability Settings!B58:M60`; table `Generator Reliability Settings!B22:M57`.

# %%
generator_reliability_settings_existing_generator_outage_rates_and_mttr = (
    parse_table_set(
        "Generator Reliability Settings",
        "Existing generator outage rates and MTTR",
        title_range="B21:M21",
        note_ranges=("B58:M60",),
        table_range="B22:M57",
    )
)
show_table(generator_reliability_settings_existing_generator_outage_rates_and_mttr)

# %% [markdown]
# ### New entrant reliability settings
#
# Table set ranges: title `Generator Reliability Settings!B62:H62`; notes `Generator Reliability Settings!B85:H90`; table `Generator Reliability Settings!B63:H84`.

# %%
generator_reliability_settings_new_entrant_reliability_settings = parse_table_set(
    "Generator Reliability Settings",
    "New entrant reliability settings",
    title_range="B62:H62",
    note_ranges=("B85:H90",),
    table_range="B63:H84",
)
show_table(generator_reliability_settings_new_entrant_reliability_settings)
