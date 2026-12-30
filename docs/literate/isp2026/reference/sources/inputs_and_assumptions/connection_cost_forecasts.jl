#src # NOTE: Purpose: Identify the source selection and meaning of the Connection cost forecasts worksheet.
# # 2026 ISP: Connection cost forecasts
#
# ## What this is
#
# The `Connection cost forecasts` worksheet gives the projected [connection cost](connection-cost.md) of new projects, in real 2025 dollars for a whole connection and not per kW.
# `Connection cost` gives the cost per kW for Step Change in FY2025–26, and the cost per kW in another scenario or year is that value multiplied by the ratio of the two forecasts.
# For North West NSW in Step Change, \$186/kW in FY2025–26 becomes 186 × 78.3 / 74.2 = \$196/kW in FY2029–30.
# The costs already include AEMO's projected cost changes from year to year (`Connection cost forecasts!B4:B6`), so applying an escalation rate again counts them twice.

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

# ### Connection costs forecast per REZ (real 2025 dollars) — Wind and solar connection-cost forecasts
#
# The table is in `Connection cost forecasts!B9:AJ144`, its title is in `B8:AJ8`, and its notes are in `B2:B6`.


connection_cost_forecasts_wind_and_solar_connection_cost_forecasts = parse_table_set(
    "Connection cost forecasts",
    "Connection costs forecast per REZ (real 2025 dollars) — Wind and solar connection-cost forecasts";
    title_range = "B8:AJ8",
    note_ranges = ["B2:B6"],
    table_range = "B9:AJ144",
)
show_table(connection_cost_forecasts_wind_and_solar_connection_cost_forecasts)

# ### Other-generation connection-cost forecasts (real 2025 dollars)
#
# The table is in `Connection cost forecasts!B148:AJ388`, its title is in `B147:AJ147`, and its notes are in `B3:B4` and `B6`.


connection_cost_forecasts_other_generation_connection_cost_forecasts = parse_table_set(
    "Connection cost forecasts",
    "Other-generation connection-cost forecasts (real 2025 dollars)";
    title_range = "B147:AJ147",
    note_ranges = ["B3:B4", "B6:B6"],
    table_range = "B148:AJ388",
)
show_table(connection_cost_forecasts_other_generation_connection_cost_forecasts)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
