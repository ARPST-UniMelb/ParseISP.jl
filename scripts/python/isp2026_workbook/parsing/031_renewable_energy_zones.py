# %% [markdown]
# ## Renewable energy zones
#
# Renewable energy zones.

# %% [markdown]
# ### Candidate renewable energy zones
#
# Lists candidate REZ identifiers, names, NEM regions, and ISP sub-regions.
#
# Table set ranges: title `Renewable energy zones!B3:E3`; notes `Renewable energy zones!B4:E4`; table `Renewable energy zones!B6:E53`.

# %%
renewable_energy_zones_candidate_renewable_energy_zones = parse_table_set(
    "Renewable energy zones",
    "Candidate renewable energy zones",
    title_range="B3:E3",
    note_ranges=("B4:E4",),
    table_range="B6:E53",
)
show_table(renewable_energy_zones_candidate_renewable_energy_zones)
