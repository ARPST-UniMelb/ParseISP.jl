# %% [markdown]
# ## Connection Costs forecast
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Connection costs forecast per REZ (real 2023 dollars)
#
# Source text: title `B2:B2`; notes `B3:B6`.

# %%
connection_costs_forecast_text_01 = read_text_section(
    "Connection Costs forecast",
    "Connection costs forecast per REZ (real 2023 dollars)",
    title_range="B2:B2",
    note_ranges=("B3:B6",),
)
show_text_section(connection_costs_forecast_text_01)

# %% [markdown]
# ### Step Change/ Green Energy Scenario — Connection Costs for Wind and Solar
#
# Table set: title `B9:B9`; notes `B2:B6, B8:B8, B56:B59`; table `B10:AM54`.

# %%
connection_costs_forecast_step_change_green_energy_wind_and_solar = read_table_set(
    "Connection Costs forecast",
    "Step Change/ Green Energy Scenario — Connection Costs for Wind and Solar",
    title_range="B9:B9",
    note_ranges=("B2:B6", "B8:B8", "B56:B59"),
    table_range="B10:AM54",
)
show_table(connection_costs_forecast_step_change_green_energy_wind_and_solar)

# %% [markdown]
# ### Source notes 2
#
# Source text: title `B56:B56`; notes `B57:B59`.

# %%
connection_costs_forecast_text_02 = read_text_section(
    "Connection Costs forecast",
    "source notes 2",
    title_range="B56:B56",
    note_ranges=("B57:B59",),
)
show_text_section(connection_costs_forecast_text_02)

# %% [markdown]
# ### Step Change/ Green Energy Scenario — System strength services cost options
#
# Table set: title `B62:B62`; notes `B3:B4, B6:B6, B8:B8`; table `B63:AM67`.

# %%
connection_costs_forecast_step_change_green_energy_system_strength_services = (
    read_table_set(
        "Connection Costs forecast",
        "Step Change/ Green Energy Scenario — System strength services cost options",
        title_range="B62:B62",
        note_ranges=("B3:B4", "B6:B6", "B8:B8"),
        table_range="B63:AM67",
    )
)
show_table(connection_costs_forecast_step_change_green_energy_system_strength_services)

# %% [markdown]
# ### Step Change/ Green Energy Scenario — Non-REZ connection costs
#
# Table set: title `B70:B70`; notes `B3:B4, B6:B6, B8:B8, B75:B77`; table `B71:AM73`.

# %%
connection_costs_forecast_step_change_green_energy_non_rez = read_table_set(
    "Connection Costs forecast",
    "Step Change/ Green Energy Scenario — Non-REZ connection costs",
    title_range="B70:B70",
    note_ranges=("B3:B4", "B6:B6", "B8:B8", "B75:B77"),
    table_range="B71:AM73",
)
show_table(connection_costs_forecast_step_change_green_energy_non_rez)

# %% [markdown]
# ### Source notes 3
#
# Source text: title `B75:B75`; notes `B76:B77`.

# %%
connection_costs_forecast_text_03 = read_text_section(
    "Connection Costs forecast",
    "source notes 3",
    title_range="B75:B75",
    note_ranges=("B76:B77",),
)
show_text_section(connection_costs_forecast_text_03)

# %% [markdown]
# ### Progressive Change Scenario — Connection Costs for Wind and Solar
#
# Table set: title `B81:B81`; notes `B2:B6, B80:B80, B128:B131`; table `B82:AM126`.

# %%
connection_costs_forecast_progressive_change_wind_and_solar = read_table_set(
    "Connection Costs forecast",
    "Progressive Change Scenario — Connection Costs for Wind and Solar",
    title_range="B81:B81",
    note_ranges=("B2:B6", "B80:B80", "B128:B131"),
    table_range="B82:AM126",
)
show_table(connection_costs_forecast_progressive_change_wind_and_solar)

# %% [markdown]
# ### Source notes 4
#
# Source text: title `B128:B128`; notes `B129:B131`.

# %%
connection_costs_forecast_text_04 = read_text_section(
    "Connection Costs forecast",
    "source notes 4",
    title_range="B128:B128",
    note_ranges=("B129:B131",),
)
show_text_section(connection_costs_forecast_text_04)

# %% [markdown]
# ### Progressive Change Scenario — System strength services cost options
#
# Table set: title `B134:B134`; notes `B3:B4, B6:B6, B80:B80`; table `B135:AM139`.

# %%
connection_costs_forecast_progressive_change_system_strength_services = read_table_set(
    "Connection Costs forecast",
    "Progressive Change Scenario — System strength services cost options",
    title_range="B134:B134",
    note_ranges=("B3:B4", "B6:B6", "B80:B80"),
    table_range="B135:AM139",
)
show_table(connection_costs_forecast_progressive_change_system_strength_services)

# %% [markdown]
# ### Progressive Change Scenario — Non-REZ connection costs
#
# Table set: title `B142:B142`; notes `B3:B4, B6:B6, B80:B80, B147:B149`; table `B143:AM145`.

# %%
connection_costs_forecast_progressive_change_non_rez = read_table_set(
    "Connection Costs forecast",
    "Progressive Change Scenario — Non-REZ connection costs",
    title_range="B142:B142",
    note_ranges=("B3:B4", "B6:B6", "B80:B80", "B147:B149"),
    table_range="B143:AM145",
)
show_table(connection_costs_forecast_progressive_change_non_rez)

# %% [markdown]
# ### Source notes 5
#
# Source text: title `B147:B147`; notes `B148:B149`.

# %%
connection_costs_forecast_text_05 = read_text_section(
    "Connection Costs forecast",
    "source notes 5",
    title_range="B147:B147",
    note_ranges=("B148:B149",),
)
show_text_section(connection_costs_forecast_text_05)
