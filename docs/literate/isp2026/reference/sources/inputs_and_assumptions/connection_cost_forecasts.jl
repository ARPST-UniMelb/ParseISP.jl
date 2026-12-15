#src # NOTE: Purpose: Identify the source selection and meaning of the Connection cost forecasts worksheet.
# # 2026 ISP: Connection cost forecasts
#
# ## What this is
#
# `Connection cost forecasts`. Forecast of transmission connection costs.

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
# Table set ranges: title `Connection cost forecasts!B8:AJ8`; notes `Connection cost forecasts!B2:B6`; table `Connection cost forecasts!B9:AJ144`.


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
# Table set ranges: title `Connection cost forecasts!B147:AJ147`; notes `Connection cost forecasts!B3:B4`, `Connection cost forecasts!B6:B6`; table `Connection cost forecasts!B148:AJ388`.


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
