#src # NOTE: Purpose: Identify the source selection and meaning of the Connections Forecasts worksheet.
# # 2026 ISP: Connections Forecasts
#
# ## What this is
#
# The `Connections Forecasts` worksheet gives the total number of residential electricity connections, and not only the new connections of each year.
# The FY2023–24 column is 0 in every row, so the forecast starts in FY2024–25.
# AEMO uses the number of connections to forecast the growth of demand, so the demand schedules already include its effect ([Growth, heating, and cooling](../../demand-components.md#Growth,-heating,-and-cooling)).
# The `WEM` rows are for Western Australia, which is not in the NEM, and in Accelerated Transition they are based on another scenario, Green Energy Exports (`Connections Forecasts!B11`).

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

# ### Consultant forecast mapping
#
# The table is in `Connections Forecasts!B9:E10`, its title is in `B8:E8`, and its notes are in `E9` and `B11:E11`.


connections_forecasts_consultant_forecast_mapping = parse_table_set(
    "Connections Forecasts",
    "Consultant forecast mapping";
    title_range = "B8:E8",
    note_ranges = ["E9:E9", "B11:E11"],
    table_range = "B9:E10",
)
show_table(connections_forecasts_consultant_forecast_mapping)

# ### Residential connections — Slower Growth
#
# The table is in `Connections Forecasts!B16:AH22`, its title is in `B15:AH15`, and its notes are in `B3:B4` and `B6`.


connections_forecasts_residential_connections_slower_growth = parse_table_set(
    "Connections Forecasts",
    "Residential connections — Slower Growth";
    title_range = "B15:AH15",
    note_ranges = ["B3:B4", "B6:B6"],
    table_range = "B16:AH22",
)
show_table(connections_forecasts_residential_connections_slower_growth)

# ### Residential connections — Step Change
#
# The table is in `Connections Forecasts!B25:AH31`, its title is in `B24:AH24`, and its notes are in `B3:B4` and `B6`.


connections_forecasts_residential_connections_step_change = parse_table_set(
    "Connections Forecasts",
    "Residential connections — Step Change";
    title_range = "B24:AH24",
    note_ranges = ["B3:B4", "B6:B6"],
    table_range = "B25:AH31",
)
show_table(connections_forecasts_residential_connections_step_change)

# ### Residential connections — Accelerated Transition
#
# The table is in `Connections Forecasts!B34:AH40`, its title is in `B33:AH33`, and its notes are in `B3:B4`, `B6`, and `B11:E11`.


connections_forecasts_residential_connections_accelerated_transition = parse_table_set(
    "Connections Forecasts",
    "Residential connections — Accelerated Transition";
    title_range = "B33:AH33",
    note_ranges = ["B3:B4", "B6:B6", "B11:E11"],
    table_range = "B34:AH40",
)
show_table(connections_forecasts_residential_connections_accelerated_transition)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
