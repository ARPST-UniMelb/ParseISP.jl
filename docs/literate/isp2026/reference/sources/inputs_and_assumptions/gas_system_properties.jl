#src # NOTE: Purpose: Identify the source selection and meaning of the Gas System Properties worksheet.
# # 2026 ISP: Gas System Properties
#
# ## What this is
#
# The `Gas System Properties` worksheet describes gas pipelines, processing facilities, and storage facilities, and gives reserves, resources, transmission tariffs, and production costs.
# The lists of pipelines and facilities are not complete, because they contain only what proponents gave to AEMO (`Gas System Properties!B9`, `B53`, and `B110`).
# The production costs leave out transport, and AEMO does not intend them as gas sale prices (`Gas System Properties!B185`).

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd()) #hide
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads") #hide
if !isdefined(Main, :WorkbookDocs) #hide
    Base.include(Main, joinpath(working_directory, "docs", "workbook_helpers.jl")) #hide
end #hide
using Main.WorkbookDocs #hide
workbook_path = #hide
    joinpath(download_root, "2026-isp-inputs-and-assumptions-workbook.xlsm") #hide
isfile(workbook_path) || error("2026 ISP inputs workbook not found: $workbook_path") #hide
ensure_workbook!(workbook_path) #hide

# ## How it is read

# ### Gas pipelines
#
# The table is in `Gas System Properties!B11:F49`, its title is in `B7:F7`, and its notes are in `B3` and `B8:F9`.


gas_system_properties_gas_pipelines = parse_table_set(
    "Gas System Properties",
    "Gas pipelines";
    title_range = "B7:F7",
    note_ranges = ["B3:B3", "B8:F9"],
    table_range = "B11:F49",
)
show_table(gas_system_properties_gas_pipelines)

# ### Gas processing facilities
#
# The table is in `Gas System Properties!B55:G105`, its title is in `B51:G51`, and its notes are in `B3` and `B52:G53`.


gas_system_properties_gas_processing_facilities = parse_table_set(
    "Gas System Properties",
    "Gas processing facilities";
    title_range = "B51:G51",
    note_ranges = ["B3:B3", "B52:G53"],
    table_range = "B55:G105",
)
show_table(gas_system_properties_gas_processing_facilities)

# ### Gas storage facilities
#
# The table is in `Gas System Properties!B112:H121`, its title is in `B108:H108`, and its notes are in `B3`, `B109:H110`, and `B122:H122`.


gas_system_properties_gas_storage_facilities = parse_table_set(
    "Gas System Properties",
    "Gas storage facilities";
    title_range = "B108:H108",
    note_ranges = ["B3:B3", "B109:H110", "B122:H122"],
    table_range = "B112:H121",
)
show_table(gas_system_properties_gas_storage_facilities)

# ### Gas reserves and resources summary (PJ)
#
# `2P` values are reserves, and `2C` values are resources.
#
# The table is in `Gas System Properties!B128:F130`, its title is in `B127:F127`, and its notes are in `B3` and `B124:F125`.


gas_system_properties_gas_reserves_and_resources_summary = parse_table_set(
    "Gas System Properties",
    "Gas reserves and resources summary (PJ)";
    title_range = "B127:F127",
    note_ranges = ["B3:B3", "B124:F125"],
    table_range = "B128:F130",
    header_rows = 2,
)
show_table(gas_system_properties_gas_reserves_and_resources_summary)

# ### Gas reserves and resources by basin (PJ)
#
# The table does not include the `Total` row in `B144:F144`.
#
# The table is in `Gas System Properties!B133:F143`, its title is in `B132:F132`, and its notes are in `B3`, `B124:F125`, `B144:F144`, and `B127:F130`.


gas_system_properties_gas_reserves_and_resources_by_basin = parse_table_set(
    "Gas System Properties",
    "Gas reserves and resources by basin (PJ)";
    title_range = "B132:F132",
    note_ranges = ["B3:B3", "B124:F125", "B144:F144", "B127:F130"],
    table_range = "B133:F143",
)
show_table(gas_system_properties_gas_reserves_and_resources_by_basin)

# ### Pipeline transmission tariffs
#
# The table is in `Gas System Properties!B149:E168`, its title is in `B146:E146`, and its notes are in `B3`, `B147:E147`, and `B169:E169`.


gas_system_properties_pipeline_transmission_tariffs = parse_table_set(
    "Gas System Properties",
    "Pipeline transmission tariffs";
    title_range = "B146:E146",
    note_ranges = ["B3:B3", "B147:E147", "B169:E169"],
    table_range = "B149:E168",
)
show_table(gas_system_properties_pipeline_transmission_tariffs)

# ### Gas production costs per GJ of sales gas
#
# The table is in `Gas System Properties!B174:F184`, its title is in `B171:F171`, and its notes are in `B3`, `B172:F172`, and `B185:F185`.


gas_system_properties_gas_production_costs = parse_table_set(
    "Gas System Properties",
    "Gas production costs per GJ of sales gas";
    title_range = "B171:F171",
    note_ranges = ["B3:B3", "B172:F172", "B185:F185"],
    table_range = "B174:F184",
)
show_table(gas_system_properties_gas_production_costs)


# ## How ParseISP uses it
#
# ParseISP writes the tables to `GasPipeline`, `GasProcessing`, `GasStorage`, and `GasBasin`, except the reserves and resources summary, which gives only the total of all basins.
# `GasPipeline` includes the transmission tariffs, and `GasBasin` contains the reserves, resources, and production costs of each basin.
# [Static gas tables](../../output-tables.md#Static-gas-tables) gives the output columns, units, missing-value rules, joins, and source limitations.
#
# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
