#src # NOTE: Purpose: Identify the source selection and meaning of the Connections Forecasts worksheet.
# # 2026 ISP: Connections Forecasts
#
# ## What this is
#
# `Connections Forecasts`. Residential connections forecasts.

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

# ### Consultant forecast mapping; column E's Accelerated Transition* entry links to the WEM note
#
# Table set ranges: title `Connections Forecasts!B8:E8`; notes `Connections Forecasts!E9:E9`, `Connections Forecasts!B11:E11`; table `Connections Forecasts!B9:E10`.


connections_forecasts_consultant_forecast_mapping = parse_table_set(
    "Connections Forecasts",
    "Consultant forecast mapping; column E's Accelerated Transition* entry links to the WEM note";
    title_range = "B8:E8",
    note_ranges = ["E9:E9", "B11:E11"],
    table_range = "B9:E10",
)
show_table(connections_forecasts_consultant_forecast_mapping)

# ### Residential connections — Slower Growth
#
# Table set ranges: title `Connections Forecasts!B15:AH15`; notes `Connections Forecasts!B3:B4`, `Connections Forecasts!B6:B6`; table `Connections Forecasts!B16:AH22`.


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
# Table set ranges: title `Connections Forecasts!B24:AH24`; notes `Connections Forecasts!B3:B4`, `Connections Forecasts!B6:B6`; table `Connections Forecasts!B25:AH31`.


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
# Table set ranges: title `Connections Forecasts!B33:AH33`; notes `Connections Forecasts!B3:B4`, `Connections Forecasts!B6:B6`, `Connections Forecasts!B11:E11`; table `Connections Forecasts!B34:AH40`.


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
