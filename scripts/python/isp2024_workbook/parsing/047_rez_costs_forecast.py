# %% [markdown]
# ## REZ Costs forecast
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### REZ Augmentation Costs forecast (real 2023 dollars)
#
# Source text: title `B2:B2`; notes `B3:B5`.

# %%
rez_costs_forecast_text_01 = read_text_section(
    "REZ Costs forecast",
    "REZ Augmentation Costs forecast (real 2023 dollars)",
    title_range="B2:B2",
    note_ranges=("B3:B5",),
)
show_text_section(rez_costs_forecast_text_01)

# %% [markdown]
# ### Step Change/ Green Energy Scenario — QLD
#
# Table set: title `B8:B8`; notes `B2:B5, B7:B7`; table `B9:AK30`.

# %%
rez_costs_forecast_step_change_green_energy_qld = read_table_set(
    "REZ Costs forecast",
    "Step Change/ Green Energy Scenario — QLD",
    title_range="B8:B8",
    note_ranges=("B2:B5", "B7:B7"),
    table_range="B9:AK30",
)
show_table(rez_costs_forecast_step_change_green_energy_qld)

# %% [markdown]
# ### Step Change/ Green Energy Scenario — NSW
#
# Table set: title `B32:B32`; notes `B2:B5`; table `B33:AK62`.

# %%
rez_costs_forecast_step_change_green_energy_nsw = read_table_set(
    "REZ Costs forecast",
    "Step Change/ Green Energy Scenario — NSW",
    title_range="B32:B32",
    note_ranges=("B2:B5",),
    table_range="B33:AK62",
)
show_table(rez_costs_forecast_step_change_green_energy_nsw)

# %% [markdown]
# ### Step Change/ Green Energy Scenario — SA
#
# Table set: title `B64:B64`; notes `B2:B5`; table `B65:AK87`.

# %%
rez_costs_forecast_step_change_green_energy_sa = read_table_set(
    "REZ Costs forecast",
    "Step Change/ Green Energy Scenario — SA",
    title_range="B64:B64",
    note_ranges=("B2:B5",),
    table_range="B65:AK87",
)
show_table(rez_costs_forecast_step_change_green_energy_sa)

# %% [markdown]
# ### Step Change/ Green Energy Scenario — TAS
#
# Table set: title `B89:B89`; notes `B2:B5`; table `B90:AK100`.

# %%
rez_costs_forecast_step_change_green_energy_tas = read_table_set(
    "REZ Costs forecast",
    "Step Change/ Green Energy Scenario — TAS",
    title_range="B89:B89",
    note_ranges=("B2:B5",),
    table_range="B90:AK100",
)
show_table(rez_costs_forecast_step_change_green_energy_tas)

# %% [markdown]
# ### Step Change/ Green Energy Scenario — VIC
#
# Table set: title `B102:B102`; notes `B2:B5`; table `B103:AK124`.

# %%
rez_costs_forecast_step_change_green_energy_vic = read_table_set(
    "REZ Costs forecast",
    "Step Change/ Green Energy Scenario — VIC",
    title_range="B102:B102",
    note_ranges=("B2:B5",),
    table_range="B103:AK124",
)
show_table(rez_costs_forecast_step_change_green_energy_vic)

# %% [markdown]
# ### Step Change/ Green Energy Scenario — Preparatory activities
#
# Table set: title `B128:B128`; notes `B2:B5, B127:B127`; table `B129:AJ139`.

# %%
rez_costs_forecast_step_change_green_energy_preparatory_activities = read_table_set(
    "REZ Costs forecast",
    "Step Change/ Green Energy Scenario — Preparatory activities",
    title_range="B128:B128",
    note_ranges=("B2:B5", "B127:B127"),
    table_range="B129:AJ139",
)
show_table(rez_costs_forecast_step_change_green_energy_preparatory_activities)

# %% [markdown]
# ### Progressive Change Scenario — QLD
#
# Table set: title `B142:B142`; notes `B2:B5, B141:B141`; table `B143:AK164`.

# %%
rez_costs_forecast_progressive_change_qld = read_table_set(
    "REZ Costs forecast",
    "Progressive Change Scenario — QLD",
    title_range="B142:B142",
    note_ranges=("B2:B5", "B141:B141"),
    table_range="B143:AK164",
)
show_table(rez_costs_forecast_progressive_change_qld)

# %% [markdown]
# ### Progressive Change Scenario — NSW
#
# Table set: title `B166:B166`; notes `B2:B5`; table `B167:AK196`.

# %%
rez_costs_forecast_progressive_change_nsw = read_table_set(
    "REZ Costs forecast",
    "Progressive Change Scenario — NSW",
    title_range="B166:B166",
    note_ranges=("B2:B5",),
    table_range="B167:AK196",
)
show_table(rez_costs_forecast_progressive_change_nsw)

# %% [markdown]
# ### Progressive Change Scenario — SA
#
# Table set: title `B198:B198`; notes `B2:B5`; table `B199:AK221`.

# %%
rez_costs_forecast_progressive_change_sa = read_table_set(
    "REZ Costs forecast",
    "Progressive Change Scenario — SA",
    title_range="B198:B198",
    note_ranges=("B2:B5",),
    table_range="B199:AK221",
)
show_table(rez_costs_forecast_progressive_change_sa)

# %% [markdown]
# ### Progressive Change Scenario — TAS
#
# Table set: title `B223:B223`; notes `B2:B5`; table `B224:AK234`.

# %%
rez_costs_forecast_progressive_change_tas = read_table_set(
    "REZ Costs forecast",
    "Progressive Change Scenario — TAS",
    title_range="B223:B223",
    note_ranges=("B2:B5",),
    table_range="B224:AK234",
)
show_table(rez_costs_forecast_progressive_change_tas)

# %% [markdown]
# ### Progressive Change Scenario — VIC
#
# Table set: title `B236:B236`; notes `B2:B5`; table `B237:AK258`.

# %%
rez_costs_forecast_progressive_change_vic = read_table_set(
    "REZ Costs forecast",
    "Progressive Change Scenario — VIC",
    title_range="B236:B236",
    note_ranges=("B2:B5",),
    table_range="B237:AK258",
)
show_table(rez_costs_forecast_progressive_change_vic)

# %% [markdown]
# ### Progressive Change Scenario — Preparatory activities
#
# Table set: title `B262:B262`; notes `B2:B5, B261:B261`; table `B263:AK273`.

# %%
rez_costs_forecast_progressive_change_preparatory_activities = read_table_set(
    "REZ Costs forecast",
    "Progressive Change Scenario — Preparatory activities",
    title_range="B262:B262",
    note_ranges=("B2:B5", "B261:B261"),
    table_range="B263:AK273",
)
show_table(rez_costs_forecast_progressive_change_preparatory_activities)
