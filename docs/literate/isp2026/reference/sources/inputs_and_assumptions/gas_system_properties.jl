#src # NOTE: Purpose: Identify the source selection and meaning of the Gas System Properties worksheet.
# # 2026 ISP: Gas System Properties
#
# ## What this is
#
# `Gas System Properties`. Key properties of Natural Gas Pipelines, Processing Facilities, Storage Facilities, Reserves and Resources, Pipeline Transmission Tariffs, and Production Costs.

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
# Table set ranges: title `Gas System Properties!B7:F7`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B8:F9`; table `Gas System Properties!B11:F49`.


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
# Table set ranges: title `Gas System Properties!B51:G51`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B52:G53`; table `Gas System Properties!B55:G105`.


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
# Table set ranges: title `Gas System Properties!B108:H108`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B109:H110`, `Gas System Properties!B122:H122`; table `Gas System Properties!B112:H121`.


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
# Gives the aggregate developed and undeveloped 2P reserves and 2C resources reported from the Gas Bulletin Board.
# This catalogue preview describes the source; builds read this block only as a note on the basin specification, without a summary reader or output row.
#
# Table set ranges: title `Gas System Properties!B127:F127`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B124:F125`; table `Gas System Properties!B128:F130`.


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
# Lists 2P reserves and 2C resources for the ten named gas basins.
# The published Total at `B144:F144` and national summary at `B127:F130` are source-spec notes, outside the component data range.
#
# Table set ranges: title `Gas System Properties!B132:F132`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B124:F125`, `Gas System Properties!B144:F144`, `Gas System Properties!B127:F130`; table `Gas System Properties!B133:F143`.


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
# Table set ranges: title `Gas System Properties!B146:E146`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B147:E147`, `Gas System Properties!B169:E169`; table `Gas System Properties!B149:E168`.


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
# Table set ranges: title `Gas System Properties!B171:F171`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B172:F172`, `Gas System Properties!B185:F185`; table `Gas System Properties!B174:F184`.


gas_system_properties_gas_production_costs = parse_table_set(
    "Gas System Properties",
    "Gas production costs per GJ of sales gas";
    title_range = "B171:F171",
    note_ranges = ["B3:B3", "B172:F172", "B185:F185"],
    table_range = "B174:F184",
)
show_table(gas_system_properties_gas_production_costs)


# ## Static output use
#
# Runtime readers use six component/cost specifications through `ISP2026InputsWorkbook` and `read_xlsx_cells`.
# These six specifications name their `read_isp2026_*` consumers, so ordinary `tables = :used` loading includes their data and notes in one open; the separate summary catalogue specification has no runtime consumer.
# `read_isp2026_gas_sources` preserves the six heterogeneous data schemas; `normalize_isp2026_gas_sources` joins them into four static tables.
# Pipeline tariffs live on `GasPipeline`, processing/storage retain their own facility records, and costs live on the ten named `GasBasin` rows.
# Published totals and source attribution stay in the source-specification notes and this documentation; output tables omit provenance and national-summary columns.
# Gunnedah's production-cost attribution remains `EnergyQuest (adjusted for inflation)3`; other basins cite Rystad Energy and previous GSOO inputs.
# See [Static gas tables](../../output-tables.md#Static-gas-tables) for every output column, unit, null/raw rule, join and source limitation.
# Processing basin labels retain their geological detail while `id_gbas` refers to the source reserve/resource reporting group, including the combined `Bowen/Surat` row.
# Gas facilities expose vector `id_area`/`area_name` memberships, including NT=6. Processing/storage retain site locations; Pipeline omits redundant location text.
# Pipeline additionally exposes scalar `id_area_from`/`id_area_to` aligned with its forward tariff and capacity direction. The first directional tariff defines forward; both-direction tariffs retain the source capacity order. Seven explicit cross-border state pairs preserve the source-ordered membership vectors. Basin has no inferred area.
# No gas schedules or electrical assets are inferred from these tables.
#
# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
