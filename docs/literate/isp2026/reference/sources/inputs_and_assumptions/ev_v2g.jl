#src # NOTE: Purpose: Identify the source selection and meaning of the EV V2G worksheet.
# # 2026 ISP: EV V2G
#
# ## What this is
#
# `EV V2G`. Vehicle to Grid battery characteristics.
# [Electric vehicles](../../../../shared/source-material/electric-vehicles.md) explains the subject and how ParseISP uses it.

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
# Table set ranges: title `EV V2G!B8:E8`; notes none; table `EV V2G!B9:E10`.


ev_v2g_consultant_forecast_mapping = parse_table_set(
    "EV V2G",
    "Consultant forecast mapping";
    title_range = "B8:E8",
    note_ranges = String[],
    table_range = "B9:E10",
)
show_table(ev_v2g_consultant_forecast_mapping)

# ### Vehicle-to-grid capacity
#
# Table set ranges: title `EV V2G!B12:AH12`; notes `EV V2G!B13:AH13`; table `EV V2G!B14:AH62`.


ev_v2g_vehicle_to_grid_capacity = parse_table_set(
    "EV V2G",
    "Vehicle-to-grid capacity";
    title_range = "B12:AH12",
    note_ranges = ["B13:AH13"],
    table_range = "B14:AH62",
)
show_table(ev_v2g_vehicle_to_grid_capacity)

# ### Vehicle-to-grid depth
#
# Table set ranges: title `EV V2G!B64:AH64`; notes `EV V2G!B65:AH65`; table `EV V2G!B67:AH115`.


ev_v2g_vehicle_to_grid_depth = parse_table_set(
    "EV V2G",
    "Vehicle-to-grid depth";
    title_range = "B64:AH64",
    note_ranges = ["B65:AH65"],
    table_range = "B67:AH115",
)
show_table(ev_v2g_vehicle_to_grid_depth)

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
