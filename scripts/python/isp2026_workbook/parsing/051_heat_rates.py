# %% [markdown]
# ## Heat rates
#
# Efficiency of conversion of fuel to output for thermal generators.

# %% [markdown]
# ### Existing generator heat rates
#
# Table set ranges: title `Heat rates!B7:E7`; notes none; table `Heat rates!B8:E740`.

# %%
heat_rates_existing_generator_heat_rates = parse_table_set(
    "Heat rates",
    "Existing generator heat rates",
    title_range="B7:E7",
    note_ranges=(),
    table_range="B8:E740",
)
show_table(heat_rates_existing_generator_heat_rates)

# %% [markdown]
# ### New entrant heat rates
#
# Table set ranges: title `Heat rates!H7:I7`; notes `Heat rates!H30:I31`; table `Heat rates!H8:I29`.

# %%
heat_rates_new_entrant_heat_rates = parse_table_set(
    "Heat rates",
    "New entrant heat rates",
    title_range="H7:I7",
    note_ranges=("H30:I31",),
    table_range="H8:I29",
)
show_table(heat_rates_new_entrant_heat_rates)
