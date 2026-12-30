#src # NOTE: Purpose: Identify the source selection and meaning of the Connection Costs forecast worksheet.
# # 2024 ISP: Connection Costs forecast
#
# ## What this is
#
# The `Connection Costs forecast` worksheet gives the projected [connection cost](connection-cost.md) of wind and solar farms, in real 2023 dollars for a whole connection and not per kW.
# In [`Connection cost`](connection-cost.md), AEMO gives a cost per kW (`Connection cost!H7`) for connection capacities in MVA (`Connection cost!E7`).
# Following AEMO's convention, a connection costing \$35.4 million for 300 MVA costs about \$118/kW.
# The system strength tables give the cost of a synchronous condenser of each size, and not of a connection.
# The costs already include AEMO's projected cost changes from year to year (`Connection Costs forecast!B4:B6`), so applying an escalation rate again counts them twice.
# `Green Energy Scenario` is Green Energy Exports (`Connection Costs forecast!B6`).
# Some offshore zones have no cost, because it comes from AEMO's 2023 Transmission Expansion Options Report (`Connection Costs forecast!B57`).

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd()) #hide
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads") #hide
if !isdefined(Main, :WorkbookDocs) #hide
    Base.include(Main, joinpath(working_directory, "docs", "workbook_helpers.jl")) #hide
end #hide
using Main.WorkbookDocs #hide
workbook_path = #hide
    joinpath(download_root, "2024-isp-inputs-and-assumptions-workbook.xlsx") #hide
isfile(workbook_path) || error("2024 ISP inputs workbook not found: $workbook_path") #hide
ensure_workbook!(workbook_path) #hide

# ## How it is read

# ### Step Change/ Green Energy Scenario — Connection Costs for Wind and Solar
#
# The table is in `Connection Costs forecast!B10:AM54`, its title is in `B9`, and its notes are in `B2:B6`, `B8`, and `B56:B59`.

connection_costs_forecast_step_change_green_energy_wind_and_solar = parse_table_set(
    "Connection Costs forecast",
    "Step Change/ Green Energy Scenario — Connection Costs for Wind and Solar";
    title_range = "B9:B9",
    note_ranges = ["B2:B6", "B8:B8", "B56:B59"],
    table_range = "B10:AM54",
)
show_table(connection_costs_forecast_step_change_green_energy_wind_and_solar)

# ### Step Change/ Green Energy Scenario — System strength services cost options
#
# The table is in `Connection Costs forecast!B63:AM67`, its title is in `B62`, and its notes are in `B3:B4`, `B6`, and `B8`.

connection_costs_forecast_step_change_green_energy_system_strength_services =
    parse_table_set(
        "Connection Costs forecast",
        "Step Change/ Green Energy Scenario — System strength services cost options";
        title_range = "B62:B62",
        note_ranges = ["B3:B4", "B6:B6", "B8:B8"],
        table_range = "B63:AM67",
    )
show_table(connection_costs_forecast_step_change_green_energy_system_strength_services)

# ### Step Change/ Green Energy Scenario — Non-REZ connection costs
#
# The table is in `Connection Costs forecast!B71:AM73`, its title is in `B70`, and its notes are in `B3:B4`, `B6`, `B8`, and `B75:B77`.

connection_costs_forecast_step_change_green_energy_non_rez = parse_table_set(
    "Connection Costs forecast",
    "Step Change/ Green Energy Scenario — Non-REZ connection costs";
    title_range = "B70:B70",
    note_ranges = ["B3:B4", "B6:B6", "B8:B8", "B75:B77"],
    table_range = "B71:AM73",
)
show_table(connection_costs_forecast_step_change_green_energy_non_rez)

# ### Progressive Change Scenario — Connection Costs for Wind and Solar
#
# The table is in `Connection Costs forecast!B82:AM126`, its title is in `B81`, and its notes are in `B2:B6`, `B80`, and `B128:B131`.

connection_costs_forecast_progressive_change_wind_and_solar = parse_table_set(
    "Connection Costs forecast",
    "Progressive Change Scenario — Connection Costs for Wind and Solar";
    title_range = "B81:B81",
    note_ranges = ["B2:B6", "B80:B80", "B128:B131"],
    table_range = "B82:AM126",
)
show_table(connection_costs_forecast_progressive_change_wind_and_solar)

# ### Progressive Change Scenario — System strength services cost options
#
# The table is in `Connection Costs forecast!B135:AM139`, its title is in `B134`, and its notes are in `B3:B4`, `B6`, and `B80`.

connection_costs_forecast_progressive_change_system_strength_services = parse_table_set(
    "Connection Costs forecast",
    "Progressive Change Scenario — System strength services cost options";
    title_range = "B134:B134",
    note_ranges = ["B3:B4", "B6:B6", "B80:B80"],
    table_range = "B135:AM139",
)
show_table(connection_costs_forecast_progressive_change_system_strength_services)

# ### Progressive Change Scenario — Non-REZ connection costs
#
# The table is in `Connection Costs forecast!B143:AM145`, its title is in `B142`, and its notes are in `B3:B4`, `B6`, `B80`, and `B147:B149`.

connection_costs_forecast_progressive_change_non_rez = parse_table_set(
    "Connection Costs forecast",
    "Progressive Change Scenario — Non-REZ connection costs";
    title_range = "B142:B142",
    note_ranges = ["B3:B4", "B6:B6", "B80:B80", "B147:B149"],
    table_range = "B143:AM145",
)
show_table(connection_costs_forecast_progressive_change_non_rez)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
