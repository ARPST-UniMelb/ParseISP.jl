# %% [markdown]
# ## Gas System Properties
#
# Key properties of Natural Gas Pipelines, Processing Facilities, Storage Facilities, Reserves and Resources, Pipeline Transmission Tariffs, and Production Costs.

# %% [markdown]
# ### Gas pipelines
#
# Table set ranges: title `Gas System Properties!B7:F7`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B8:F9`; table `Gas System Properties!B11:F49`.

# %%
gas_system_properties_gas_pipelines = parse_table_set(
    "Gas System Properties",
    "Gas pipelines",
    title_range="B7:F7",
    note_ranges=("B3:B3", "B8:F9"),
    table_range="B11:F49",
)
show_table(gas_system_properties_gas_pipelines)

# %% [markdown]
# ### Gas processing facilities
#
# Table set ranges: title `Gas System Properties!B51:G51`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B52:G53`; table `Gas System Properties!B55:G105`.

# %%
gas_system_properties_gas_processing_facilities = parse_table_set(
    "Gas System Properties",
    "Gas processing facilities",
    title_range="B51:G51",
    note_ranges=("B3:B3", "B52:G53"),
    table_range="B55:G105",
)
show_table(gas_system_properties_gas_processing_facilities)

# %% [markdown]
# ### Gas storage facilities
#
# Table set ranges: title `Gas System Properties!B108:H108`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B109:H110`, `Gas System Properties!B122:H122`; table `Gas System Properties!B112:H121`.

# %%
gas_system_properties_gas_storage_facilities = parse_table_set(
    "Gas System Properties",
    "Gas storage facilities",
    title_range="B108:H108",
    note_ranges=("B3:B3", "B109:H110", "B122:H122"),
    table_range="B112:H121",
)
show_table(gas_system_properties_gas_storage_facilities)

# %% [markdown]
# ### Gas reserves and resources summary (PJ)
#
# Gives the aggregate developed and undeveloped 2P reserves and 2C resources reported from the Gas Bulletin Board.
#
# Table set ranges: title `Gas System Properties!B127:F127`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B124:F125`; table `Gas System Properties!B128:F130`.

# %%
gas_system_properties_gas_reserves_and_resources_summary = parse_table_set(
    "Gas System Properties",
    "Gas reserves and resources summary (PJ)",
    title_range="B127:F127",
    note_ranges=("B3:B3", "B124:F125"),
    table_range="B128:F130",
    header_rows=2,
)
show_table(gas_system_properties_gas_reserves_and_resources_summary)

# %% [markdown]
# ### Gas reserves and resources by basin (PJ)
#
# Lists 2P reserves and 2C resources by gas basin.
#
# Table set ranges: title `Gas System Properties!B132:F132`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B124:F125`; table `Gas System Properties!B133:F144`.

# %%
gas_system_properties_gas_reserves_and_resources_by_basin = parse_table_set(
    "Gas System Properties",
    "Gas reserves and resources by basin (PJ)",
    title_range="B132:F132",
    note_ranges=("B3:B3", "B124:F125"),
    table_range="B133:F144",
)
show_table(gas_system_properties_gas_reserves_and_resources_by_basin)

# %% [markdown]
# ### Pipeline transmission tariffs
#
# Table set ranges: title `Gas System Properties!B146:E146`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B147:E147`, `Gas System Properties!B169:E169`; table `Gas System Properties!B149:E168`.

# %%
gas_system_properties_pipeline_transmission_tariffs = parse_table_set(
    "Gas System Properties",
    "Pipeline transmission tariffs",
    title_range="B146:E146",
    note_ranges=("B3:B3", "B147:E147", "B169:E169"),
    table_range="B149:E168",
)
show_table(gas_system_properties_pipeline_transmission_tariffs)

# %% [markdown]
# ### Gas production costs per GJ of sales gas
#
# Table set ranges: title `Gas System Properties!B171:F171`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B172:F172`, `Gas System Properties!B185:F185`; table `Gas System Properties!B174:F184`.

# %%
gas_system_properties_gas_production_costs = parse_table_set(
    "Gas System Properties",
    "Gas production costs per GJ of sales gas",
    title_range="B171:F171",
    note_ranges=("B3:B3", "B172:F172", "B185:F185"),
    table_range="B174:F184",
)
show_table(gas_system_properties_gas_production_costs)
