# %% [markdown]
# ## Hydrogen demand - Domestic
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Source notes 1
#
# Source text: title `B2:B2`; notes `B3:B6`.

# %%
hydrogen_demand_domestic_text_01 = read_text_section(
    "Hydrogen demand - Domestic",
    "source notes 1",
    title_range="B2:B2",
    note_ranges=("B3:B6",),
)
show_text_section(hydrogen_demand_domestic_text_01)

# %% [markdown]
# ### Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Consultant forecast mapping
#
# Table set: title `B8:B8`; notes `B2:B4`; table `B9:E10`.

# %%
hydrogen_demand_domestic_consultant_forecast_mapping = read_table_set(
    "Hydrogen demand - Domestic",
    "Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Consultant forecast mapping",
    title_range="B8:B8",
    note_ranges=("B2:B4",),
    table_range="B9:E10",
)
show_table(hydrogen_demand_domestic_consultant_forecast_mapping)

# %% [markdown]
# ### Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Progressive Change
#
# Table set: title `B12:B12`; notes `B2:B6`; table `B13:AI22`.

# %%
hydrogen_demand_domestic_progressive_change = read_table_set(
    "Hydrogen demand - Domestic",
    "Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Progressive Change",
    title_range="B12:B12",
    note_ranges=("B2:B6",),
    table_range="B13:AI22",
)
show_table(hydrogen_demand_domestic_progressive_change)

# %% [markdown]
# ### Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Step Change
#
# Table set: title `B25:B25`; notes `B2:B6`; table `B26:AI35`.

# %%
hydrogen_demand_domestic_step_change = read_table_set(
    "Hydrogen demand - Domestic",
    "Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Step Change",
    title_range="B25:B25",
    note_ranges=("B2:B6",),
    table_range="B26:AI35",
)
show_table(hydrogen_demand_domestic_step_change)

# %% [markdown]
# ### Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Green Energy Exports
#
# Table set: title `B38:B38`; notes `B2:B6`; table `B39:AI48`.

# %%
hydrogen_demand_domestic_green_energy_exports = read_table_set(
    "Hydrogen demand - Domestic",
    "Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Green Energy Exports",
    title_range="B38:B38",
    note_ranges=("B2:B6",),
    table_range="B39:AI48",
)
show_table(hydrogen_demand_domestic_green_energy_exports)

# %% [markdown]
# ### Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Electrification Alternatives Sensitivity
#
# Table set: title `B51:B51`; notes `B2:B6`; table `B52:AI61`.

# %%
hydrogen_demand_domestic_electrification_alternatives_sensitivity = read_table_set(
    "Hydrogen demand - Domestic",
    "Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Electrification Alternatives Sensitivity",
    title_range="B51:B51",
    note_ranges=("B2:B6",),
    table_range="B52:AI61",
)
show_table(hydrogen_demand_domestic_electrification_alternatives_sensitivity)
