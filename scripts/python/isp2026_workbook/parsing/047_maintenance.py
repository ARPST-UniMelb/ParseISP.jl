# %% [markdown]
# ## Maintenance
#
# The percentage of time per year that a generator is expected to be out of service for maintenance. De-rating applied to generators under maintenance, staged construction or to track age-related degradation.

# %% [markdown]
# ### Existing generator maintenance rates: proportion of time out (%) and equivalent average days per year on planned outage
#
# Table set ranges: title `Maintenance!B5:D5`; notes `Maintenance!B2:B3`, `Maintenance!B24:D29`; table `Maintenance!B6:D23`.

# %%
maintenance_existing_generator_maintenance_rates = parse_table_set(
    "Maintenance",
    "Existing generator maintenance rates: proportion of time out (%) and equivalent average days per year on planned outage",
    title_range="B5:D5",
    note_ranges=("B2:B3", "B24:D29"),
    table_range="B6:D23",
)
show_table(maintenance_existing_generator_maintenance_rates)

# %% [markdown]
# ### New entrant maintenance rates: proportion of time out (%) and equivalent average days per year on planned outage
#
# Table set ranges: title `Maintenance!G5:I5`; notes `Maintenance!B2:B3`, `Maintenance!G28:I32`; table `Maintenance!G6:I27`.

# %%
maintenance_new_entrant_maintenance_rates = parse_table_set(
    "Maintenance",
    "New entrant maintenance rates: proportion of time out (%) and equivalent average days per year on planned outage",
    title_range="G5:I5",
    note_ranges=("B2:B3", "G28:I32"),
    table_range="G6:I27",
)
show_table(maintenance_new_entrant_maintenance_rates)
