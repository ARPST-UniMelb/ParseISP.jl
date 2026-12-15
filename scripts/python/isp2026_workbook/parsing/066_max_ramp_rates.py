# %% [markdown]
# ## Max Ramp Rates
#
# Maximum rates of change for thermal unit output up and down.

# %% [markdown]
# ### Existing thermal generator maximum ramp rates
#
# Table set ranges: title `Max Ramp Rates!B7:F7`; notes none; table `Max Ramp Rates!B8:F191`.

# %%
max_ramp_rates_existing_thermal_generator_maximum_ramp_rates = parse_table_set(
    "Max Ramp Rates",
    "Existing thermal generator maximum ramp rates",
    title_range="B7:F7",
    note_ranges=(),
    table_range="B8:F191",
)
show_table(max_ramp_rates_existing_thermal_generator_maximum_ramp_rates)

# %% [markdown]
# ### New entrant maximum ramp rates
#
# Table set ranges: title `Max Ramp Rates!H7:J7`; notes `Max Ramp Rates!H30:J30`; table `Max Ramp Rates!H8:J29`.

# %%
max_ramp_rates_new_entrant_maximum_ramp_rates = parse_table_set(
    "Max Ramp Rates",
    "New entrant maximum ramp rates",
    title_range="H7:J7",
    note_ranges=("H30:J30",),
    table_range="H8:J29",
)
show_table(max_ramp_rates_new_entrant_maximum_ramp_rates)
