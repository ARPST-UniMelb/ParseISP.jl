# %% [markdown]
# ## Aggregated energy storages
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Distributed Energy Resources: Aggregated embedded energy storage systems
#
# Source text: title `B2:Q2`; notes `B3:B3`.

# %%
aggregated_energy_storages_text_01 = read_text_section(
    "Aggregated energy storages",
    "Distributed Energy Resources: Aggregated embedded energy storage systems",
    title_range="B2:Q2",
    note_ranges=("B3:B3",),
)
show_text_section(aggregated_energy_storages_text_01)

# %% [markdown]
# ### Aggregated embedded energy storages (small-scale batteries, MW)
#
# Source text: title `B5:B5`; notes `B6:B6`.

# %%
aggregated_energy_storages_text_02 = read_text_section(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, MW)",
    title_range="B5:B5",
    note_ranges=("B6:B6",),
)
show_text_section(aggregated_energy_storages_text_02)

# %% [markdown]
# ### Aggregated embedded energy storages (small-scale batteries, MW) — Progressive Change
#
# Table set: title `B9:B9`; notes `B2:Q2, B3:B3, B5:B5, B6:B6`; table `B10:AF15`.

# %%
aggregated_energy_storages_mw_progressive_change = read_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, MW) — Progressive Change",
    title_range="B9:B9",
    note_ranges=("B2:Q2", "B3:B3", "B5:B5", "B6:B6"),
    table_range="B10:AF15",
)
show_table(aggregated_energy_storages_mw_progressive_change)

# %% [markdown]
# ### Aggregated embedded energy storages (small-scale batteries, MW) — Step Change
#
# Table set: title `B17:B17`; notes `B2:Q2, B3:B3, B5:B5, B6:B6`; table `B18:AF23`.

# %%
aggregated_energy_storages_mw_step_change = read_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, MW) — Step Change",
    title_range="B17:B17",
    note_ranges=("B2:Q2", "B3:B3", "B5:B5", "B6:B6"),
    table_range="B18:AF23",
)
show_table(aggregated_energy_storages_mw_step_change)

# %% [markdown]
# ### Aggregated embedded energy storages (small-scale batteries, MW) — Green Energy Exports
#
# Table set: title `B25:B25`; notes `B2:Q2, B3:B3, B5:B5, B6:B6`; table `B26:AF31`.

# %%
aggregated_energy_storages_mw_green_energy_exports = read_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, MW) — Green Energy Exports",
    title_range="B25:B25",
    note_ranges=("B2:Q2", "B3:B3", "B5:B5", "B6:B6"),
    table_range="B26:AF31",
)
show_table(aggregated_energy_storages_mw_green_energy_exports)

# %% [markdown]
# ### Aggregated embedded energy storages (small-scale batteries, MW) — Aggregation trajectories (MW)
#
# Table set: title `B33:B33`; notes `B2:Q2, B3:B3, B5:B5, B6:B6`; table `B34:AF37`.

# %%
aggregated_energy_storages_mw_aggregation_trajectories = read_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, MW) — Aggregation trajectories (MW)",
    title_range="B33:B33",
    note_ranges=("B2:Q2", "B3:B3", "B5:B5", "B6:B6"),
    table_range="B34:AF37",
)
show_table(aggregated_energy_storages_mw_aggregation_trajectories)

# %% [markdown]
# ### Aggregated embedded energy storages (small-scale batteries, degraded MWh)
#
# Source text: title `B40:B40`; notes `B41:B41`.

# %%
aggregated_energy_storages_text_03 = read_text_section(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, degraded MWh)",
    title_range="B40:B40",
    note_ranges=("B41:B41",),
)
show_text_section(aggregated_energy_storages_text_03)

# %% [markdown]
# ### Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Progressive Change
#
# Table set: title `B43:B43`; notes `B2:Q2, B3:B3, B40:B40, B41:B41`; table `B44:AF49`.

# %%
aggregated_energy_storages_degraded_mwh_progressive_change = read_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Progressive Change",
    title_range="B43:B43",
    note_ranges=("B2:Q2", "B3:B3", "B40:B40", "B41:B41"),
    table_range="B44:AF49",
)
show_table(aggregated_energy_storages_degraded_mwh_progressive_change)

# %% [markdown]
# ### Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Step Change
#
# Table set: title `B51:B51`; notes `B2:Q2, B3:B3, B40:B40, B41:B41`; table `B52:AF57`.

# %%
aggregated_energy_storages_degraded_mwh_step_change = read_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Step Change",
    title_range="B51:B51",
    note_ranges=("B2:Q2", "B3:B3", "B40:B40", "B41:B41"),
    table_range="B52:AF57",
)
show_table(aggregated_energy_storages_degraded_mwh_step_change)

# %% [markdown]
# ### Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Green Energy Exports
#
# Table set: title `B59:B59`; notes `B2:Q2, B3:B3, B40:B40, B41:B41`; table `B60:AF65`.

# %%
aggregated_energy_storages_degraded_mwh_green_energy_exports = read_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Green Energy Exports",
    title_range="B59:B59",
    note_ranges=("B2:Q2", "B3:B3", "B40:B40", "B41:B41"),
    table_range="B60:AF65",
)
show_table(aggregated_energy_storages_degraded_mwh_green_energy_exports)

# %% [markdown]
# ### Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Aggregation trajectories (MWh)
#
# Table set: title `B67:B67`; notes `B2:Q2, B3:B3, B40:B40, B41:B41`; table `B68:AF71`.

# %%
aggregated_energy_storages_degraded_mwh_aggregation_trajectories = read_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Aggregation trajectories (MWh)",
    title_range="B67:B67",
    note_ranges=("B2:Q2", "B3:B3", "B40:B40", "B41:B41"),
    table_range="B68:AF71",
)
show_table(aggregated_energy_storages_degraded_mwh_aggregation_trajectories)
