# %% [markdown]
# ## Build costs
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Capital-cost description
#
# Source text: title `B2:H2`; notes `B3:H11`.

# %%
build_costs_description = read_text_section(
    "Build costs",
    "capital-cost description",
    title_range="B2:H2",
    note_ranges=("B3:H11",),
)
show_text_section(build_costs_description)

# %% [markdown]
# ### GenCost scenario mapping

# %%
build_costs_gencost_mapping = read_table_set(
    "Build costs",
    "GenCost scenario mapping",
    title_range="I2:L2",
    note_ranges=(),
    table_range="I3:L4",
)
show_table(build_costs_gencost_mapping)

# %% [markdown]
# ### Build costs - Current Policies ($/kW)
#
# Table set: title `B14:B14`; notes `B2:B5, B7:B9`; table `A15:AI30`.

# %%
build_costs_current_policies = read_table_set(
    "Build costs",
    "Build costs - Current Policies ($/kW)",
    title_range="B14:B14",
    note_ranges=("B2:B5", "B7:B9"),
    table_range="A15:AI30",
)
show_table(build_costs_current_policies)

# %% [markdown]
# ### Build costs - Global NZE post 2050 ($/kW)
#
# Table set: title `B33:B33`; notes `B2:B5, B7:B9`; table `A34:AI49`.

# %%
build_costs_global_nze_post_2050 = read_table_set(
    "Build costs",
    "Build costs - Global NZE post 2050 ($/kW)",
    title_range="B33:B33",
    note_ranges=("B2:B5", "B7:B9"),
    table_range="A34:AI49",
)
show_table(build_costs_global_nze_post_2050)

# %% [markdown]
# ### Build costs - Global NZE by 2050 ($/kW)
#
# Table set: title `B52:B52`; notes `B2:B5, B7:B9`; table `A53:AI68`.

# %%
build_costs_global_nze_by_2050 = read_table_set(
    "Build costs",
    "Build costs - Global NZE by 2050 ($/kW)",
    title_range="B52:B52",
    note_ranges=("B2:B5", "B7:B9"),
    table_range="A53:AI68",
)
show_table(build_costs_global_nze_by_2050)

# %% [markdown]
# ### Build costs - Pumped hydro energy storage ($/kW)
#
# Table set: title `B71:B71`; notes `B2:B5, B7:B9, B11:B11, B77:B77`; table `A72:AI76`.

# %%
build_costs_pumped_hydro_energy_storage = read_table_set(
    "Build costs",
    "Build costs - Pumped hydro energy storage ($/kW)",
    title_range="B71:B71",
    note_ranges=("B2:B5", "B7:B9", "B11:B11", "B77:B77"),
    table_range="A72:AI76",
)
show_table(build_costs_pumped_hydro_energy_storage)

# %% [markdown]
# ### Layout artifact
#
# Source block: role `helper`; range `A71:A71`.

# %%
build_costs_layout_artifact = read_source_block(
    "Build costs", "layout artifact", role="helper", cell_range="A71:A71"
)
show_source_block(build_costs_layout_artifact)

# %% [markdown]
# ### Build cost by technology ($/kW) — OCGT (small GT)
#
# Table set: title `B80:B80`; notes `B2:B5, B7:B9`; table `A81:AI87`.

# %%
build_costs_by_technology_ocgt_small_gt = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — OCGT (small GT)",
    title_range="B80:B80",
    note_ranges=("B2:B5", "B7:B9"),
    table_range="A81:AI87",
)
show_table(build_costs_by_technology_ocgt_small_gt)

# %% [markdown]
# ### Build cost by technology ($/kW) — OCGT (large GT)
#
# Table set: title `None`; notes `B2:B5, B7:B9`; table `A89:AI95`.

# %%
build_costs_by_technology_ocgt_large_gt = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — OCGT (large GT)",
    title_range=None,
    note_ranges=("B2:B5", "B7:B9"),
    table_range="A89:AI95",
)
show_table(build_costs_by_technology_ocgt_large_gt)

# %% [markdown]
# ### Build cost by technology ($/kW) — CCGT
#
# Table set: title `None`; notes `B2:B5, B7:B9`; table `A97:AI103`.

# %%
build_costs_by_technology_ccgt = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — CCGT",
    title_range=None,
    note_ranges=("B2:B5", "B7:B9"),
    table_range="A97:AI103",
)
show_table(build_costs_by_technology_ccgt)

# %% [markdown]
# ### Build cost by technology ($/kW) — CCGT with CCS
#
# Table set: title `None`; notes `B2:B5, B7:B9`; table `A105:AI111`.

# %%
build_costs_by_technology_ccgt_with_ccs = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — CCGT with CCS",
    title_range=None,
    note_ranges=("B2:B5", "B7:B9"),
    table_range="A105:AI111",
)
show_table(build_costs_by_technology_ccgt_with_ccs)

# %% [markdown]
# ### Build cost by technology ($/kW) — Hydrogen reciprocating engines
#
# Table set: title `None`; notes `B2:B5, B7:B9`; table `A113:AI119`.

# %%
build_costs_by_technology_hydrogen_reciprocating_engines = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — Hydrogen reciprocating engines",
    title_range=None,
    note_ranges=("B2:B5", "B7:B9"),
    table_range="A113:AI119",
)
show_table(build_costs_by_technology_hydrogen_reciprocating_engines)

# %% [markdown]
# ### Build cost by technology ($/kW) — Biomass
#
# Table set: title `None`; notes `B2:B5, B7:B9`; table `A121:AI127`.

# %%
build_costs_by_technology_biomass = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — Biomass",
    title_range=None,
    note_ranges=("B2:B5", "B7:B9"),
    table_range="A121:AI127",
)
show_table(build_costs_by_technology_biomass)

# %% [markdown]
# ### Build cost by technology ($/kW) — Large scale Solar PV
#
# Table set: title `None`; notes `B2:B5, B7:B9`; table `A129:AI135`.

# %%
build_costs_by_technology_large_scale_solar_pv = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — Large scale Solar PV",
    title_range=None,
    note_ranges=("B2:B5", "B7:B9"),
    table_range="A129:AI135",
)
show_table(build_costs_by_technology_large_scale_solar_pv)

# %% [markdown]
# ### Build cost by technology ($/kW) — Solar Thermal (15hrs Storage)
#
# Table set: title `None`; notes `B2:B5, B7:B9`; table `A137:AI143`.

# %%
build_costs_by_technology_solar_thermal = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — Solar Thermal (15hrs Storage)",
    title_range=None,
    note_ranges=("B2:B5", "B7:B9"),
    table_range="A137:AI143",
)
show_table(build_costs_by_technology_solar_thermal)

# %% [markdown]
# ### Build cost by technology ($/kW) — Battery storage (1hr storage)
#
# Table set: title `None`; notes `B2:B5, B6:B6, B7:B9`; table `A145:AI151`.

# %%
build_costs_by_technology_battery_storage_1hr_storage = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — Battery storage (1hr storage)",
    title_range=None,
    note_ranges=("B2:B5", "B6:B6", "B7:B9"),
    table_range="A145:AI151",
)
show_table(build_costs_by_technology_battery_storage_1hr_storage)

# %% [markdown]
# ### Build cost by technology ($/kW) — Battery storage (2hrs storage)
#
# Table set: title `None`; notes `B2:B5, B6:B6, B7:B9`; table `A153:AI159`.

# %%
build_costs_by_technology_battery_storage_2hrs_storage = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — Battery storage (2hrs storage)",
    title_range=None,
    note_ranges=("B2:B5", "B6:B6", "B7:B9"),
    table_range="A153:AI159",
)
show_table(build_costs_by_technology_battery_storage_2hrs_storage)

# %% [markdown]
# ### Build cost by technology ($/kW) — Battery storage (4hrs storage)
#
# Table set: title `None`; notes `B2:B5, B6:B6, B7:B9`; table `A161:AI167`.

# %%
build_costs_by_technology_battery_storage_4hrs_storage = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — Battery storage (4hrs storage)",
    title_range=None,
    note_ranges=("B2:B5", "B6:B6", "B7:B9"),
    table_range="A161:AI167",
)
show_table(build_costs_by_technology_battery_storage_4hrs_storage)

# %% [markdown]
# ### Build cost by technology ($/kW) — Battery storage (8hrs storage)
#
# Table set: title `None`; notes `B2:B5, B6:B6, B7:B9`; table `A169:AI175`.

# %%
build_costs_by_technology_battery_storage_8hrs_storage = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — Battery storage (8hrs storage)",
    title_range=None,
    note_ranges=("B2:B5", "B6:B6", "B7:B9"),
    table_range="A169:AI175",
)
show_table(build_costs_by_technology_battery_storage_8hrs_storage)

# %% [markdown]
# ### Build cost by technology ($/kW) — Wind
#
# Table set: title `None`; notes `B2:B5, B7:B9`; table `A177:AI183`.

# %%
build_costs_by_technology_wind = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — Wind",
    title_range=None,
    note_ranges=("B2:B5", "B7:B9"),
    table_range="A177:AI183",
)
show_table(build_costs_by_technology_wind)

# %% [markdown]
# ### Build cost by technology ($/kW) — Wind - offshore (fixed)
#
# Table set: title `None`; notes `B2:B5, B7:B9`; table `A185:AI191`.

# %%
build_costs_by_technology_wind_offshore_fixed = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — Wind - offshore (fixed)",
    title_range=None,
    note_ranges=("B2:B5", "B7:B9"),
    table_range="A185:AI191",
)
show_table(build_costs_by_technology_wind_offshore_fixed)

# %% [markdown]
# ### Build cost by technology ($/kW) — Wind - offshore (floating)
#
# Table set: title `None`; notes `B2:B5, B7:B9`; table `A193:AI199`.

# %%
build_costs_by_technology_wind_offshore_floating = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — Wind - offshore (floating)",
    title_range=None,
    note_ranges=("B2:B5", "B7:B9"),
    table_range="A193:AI199",
)
show_table(build_costs_by_technology_wind_offshore_floating)

# %% [markdown]
# ### Build cost by technology ($/kW) — Pumped Hydro (8hrs storage)
#
# Table set: title `None`; notes `B2:B5, B7:B9, B11:B11`; table `A201:AI205`.

# %%
build_costs_by_technology_pumped_hydro_8hrs_storage = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — Pumped Hydro (8hrs storage)",
    title_range=None,
    note_ranges=("B2:B5", "B7:B9", "B11:B11"),
    table_range="A201:AI205",
)
show_table(build_costs_by_technology_pumped_hydro_8hrs_storage)

# %% [markdown]
# ### Build cost by technology ($/kW) — Pumped Hydro (24hrs storage)
#
# Table set: title `None`; notes `B2:B5, B7:B9, B11:B11`; table `A207:AI211`.

# %%
build_costs_by_technology_pumped_hydro_24hrs_storage = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — Pumped Hydro (24hrs storage)",
    title_range=None,
    note_ranges=("B2:B5", "B7:B9", "B11:B11"),
    table_range="A207:AI211",
)
show_table(build_costs_by_technology_pumped_hydro_24hrs_storage)

# %% [markdown]
# ### Build cost by technology ($/kW) — Pumped Hydro (48hrs storage)
#
# Table set: title `None`; notes `B2:B5, B7:B9, B11:B11`; table `A213:AI217`.

# %%
build_costs_by_technology_pumped_hydro_48hrs_storage = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — Pumped Hydro (48hrs storage)",
    title_range=None,
    note_ranges=("B2:B5", "B7:B9", "B11:B11"),
    table_range="A213:AI217",
)
show_table(build_costs_by_technology_pumped_hydro_48hrs_storage)

# %% [markdown]
# ### Build cost by technology ($/kW) — BOTN - Cethana
#
# Table set: title `None`; notes `B2:B5, B7:B9, B77:B77`; table `A219:AI223`.

# %%
build_costs_by_technology_botn_cethana = read_table_set(
    "Build costs",
    "Build cost by technology ($/kW) — BOTN - Cethana",
    title_range=None,
    note_ranges=("B2:B5", "B7:B9", "B77:B77"),
    table_range="A219:AI223",
)
show_table(build_costs_by_technology_botn_cethana)
