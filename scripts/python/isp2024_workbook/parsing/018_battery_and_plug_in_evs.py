# %% [markdown]
# ## Battery & Plug-in EVs
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Source notes 1
#
# Source text: title `B2:Q2`; notes `B3:B4`.

# %%
battery_and_plug_in_evs_text_01 = read_text_section(
    "Battery & Plug-in EVs",
    "source notes 1",
    title_range="B2:Q2",
    note_ranges=("B3:B4",),
)
show_text_section(battery_and_plug_in_evs_text_01)

# %% [markdown]
# ### Consultant forecast mapping
#
# Table set: title `B7:B7`; notes `none`; table `B8:E9`.

# %%
battery_and_plug_in_evs_consultant_forecast_mapping = read_table_set(
    "Battery & Plug-in EVs",
    "Consultant forecast mapping",
    title_range="B7:B7",
    note_ranges=(),
    table_range="B8:E9",
)
show_table(battery_and_plug_in_evs_consultant_forecast_mapping)

# %% [markdown]
# ### Aggregated BEV and PHEV (Energy, GWh)
#
# Source text: title `B11:B11`; notes `B12:B12`.

# %%
battery_and_plug_in_evs_text_02 = read_text_section(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Energy, GWh)",
    title_range="B11:B11",
    note_ranges=("B12:B12",),
)
show_text_section(battery_and_plug_in_evs_text_02)

# %% [markdown]
# ### Aggregated BEV and PHEV (Energy, GWh) — Progressive Change
#
# Table set: title `B14:B14`; notes `P2:Q2, B3:B4, B11:B12`; table `B15:AH20`.

# %%
battery_and_plug_in_evs_energy_progressive_change = read_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Energy, GWh) — Progressive Change",
    title_range="B14:B14",
    note_ranges=("P2:Q2", "B3:B4", "B11:B12"),
    table_range="B15:AH20",
)
show_table(battery_and_plug_in_evs_energy_progressive_change)

# %% [markdown]
# ### Aggregated BEV and PHEV (Energy, GWh) — Step Change
#
# Table set: title `B22:B22`; notes `P2:Q2, B3:B4, B11:B12`; table `B23:AH28`.

# %%
battery_and_plug_in_evs_energy_step_change = read_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Energy, GWh) — Step Change",
    title_range="B22:B22",
    note_ranges=("P2:Q2", "B3:B4", "B11:B12"),
    table_range="B23:AH28",
)
show_table(battery_and_plug_in_evs_energy_step_change)

# %% [markdown]
# ### Aggregated BEV and PHEV (Energy, GWh) — Green Energy Exports
#
# Table set: title `B30:B30`; notes `P2:Q2, B3:B4, B11:B12`; table `B31:AH36`.

# %%
battery_and_plug_in_evs_energy_green_energy_exports = read_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Energy, GWh) — Green Energy Exports",
    title_range="B30:B30",
    note_ranges=("P2:Q2", "B3:B4", "B11:B12"),
    table_range="B31:AH36",
)
show_table(battery_and_plug_in_evs_energy_green_energy_exports)

# %% [markdown]
# ### Aggregated BEV and PHEV (Uptake, Number of vehicles)
#
# Source text: title `B38:B38`; notes `B39:B39`.

# %%
battery_and_plug_in_evs_text_03 = read_text_section(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Uptake, Number of vehicles)",
    title_range="B38:B38",
    note_ranges=("B39:B39",),
)
show_text_section(battery_and_plug_in_evs_text_03)

# %% [markdown]
# ### Aggregated BEV and PHEV (Uptake, Number of vehicles) — Progressive Change
#
# Table set: title `B41:B41`; notes `P2:Q2, B3:B4, B38:B39`; table `B42:AH47`.

# %%
battery_and_plug_in_evs_uptake_progressive_change = read_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Uptake, Number of vehicles) — Progressive Change",
    title_range="B41:B41",
    note_ranges=("P2:Q2", "B3:B4", "B38:B39"),
    table_range="B42:AH47",
)
show_table(battery_and_plug_in_evs_uptake_progressive_change)

# %% [markdown]
# ### Aggregated BEV and PHEV (Uptake, Number of vehicles) — Step Change
#
# Table set: title `B49:B49`; notes `P2:Q2, B3:B4, B38:B39`; table `B50:AH55`.

# %%
battery_and_plug_in_evs_uptake_step_change = read_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Uptake, Number of vehicles) — Step Change",
    title_range="B49:B49",
    note_ranges=("P2:Q2", "B3:B4", "B38:B39"),
    table_range="B50:AH55",
)
show_table(battery_and_plug_in_evs_uptake_step_change)

# %% [markdown]
# ### Aggregated BEV and PHEV (Uptake, Number of vehicles) — Green Energy Exports
#
# Table set: title `B57:B57`; notes `P2:Q2, B3:B4, B38:B39`; table `B58:AH63`.

# %%
battery_and_plug_in_evs_uptake_green_energy_exports = read_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Uptake, Number of vehicles) — Green Energy Exports",
    title_range="B57:B57",
    note_ranges=("P2:Q2", "B3:B4", "B38:B39"),
    table_range="B58:AH63",
)
show_table(battery_and_plug_in_evs_uptake_green_energy_exports)
