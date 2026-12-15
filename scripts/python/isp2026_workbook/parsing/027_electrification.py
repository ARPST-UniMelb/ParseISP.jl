# %% [markdown]
# ## Electrification
#
# Electrification in all sectors excluding road transportation.

# %% [markdown]
# ### Consultant forecast mapping
#
# Table set ranges: title `Electrification!B7:E7`; notes `Electrification!B2:B5`, `Electrification!B10:E10`; table `Electrification!B8:E9`.

# %%
electrification_consultant_forecast_mapping = parse_table_set(
    "Electrification",
    "Consultant forecast mapping",
    title_range="B7:E7",
    note_ranges=("B2:B5", "B10:E10"),
    table_range="B8:E9",
)
show_table(electrification_consultant_forecast_mapping)

# %% [markdown]
# ### Electrification (TWh) — Slower Growth
#
# Table set ranges: title `Electrification!B12:AF12`; notes `Electrification!B2:B5`; table `Electrification!B13:AF19`.

# %%
electrification_electrification_slower_growth = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Slower Growth",
    title_range="B12:AF12",
    note_ranges=("B2:B5",),
    table_range="B13:AF19",
)
show_table(electrification_electrification_slower_growth)

# %% [markdown]
# ### Electrification (TWh) — Step Change
#
# Table set ranges: title `Electrification!B21:AF21`; notes `Electrification!B2:B5`; table `Electrification!B22:AF28`.

# %%
electrification_electrification_step_change = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Step Change",
    title_range="B21:AF21",
    note_ranges=("B2:B5",),
    table_range="B22:AF28",
)
show_table(electrification_electrification_step_change)

# %% [markdown]
# ### Electrification (TWh) — Accelerated Transition, with the WEM row using High-scenario data based on Green Energy Exports
#
# Table set ranges: title `Electrification!B30:AF30`; notes `Electrification!B2:B5`, `Electrification!B10:E10`; table `Electrification!B31:AF37`.

# %%
electrification_electrification_accelerated_transition = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Accelerated Transition, with the WEM row using High-scenario data based on Green Energy Exports",
    title_range="B30:AF30",
    note_ranges=("B2:B5", "B10:E10"),
    table_range="B31:AF37",
)
show_table(electrification_electrification_accelerated_transition)
