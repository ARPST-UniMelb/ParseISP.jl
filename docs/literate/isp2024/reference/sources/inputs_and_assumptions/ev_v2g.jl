#src # NOTE: Purpose: Identify the source selection and meaning of the EV V2G worksheet.
# # 2024 ISP: EV V2G
#
# ## What this is
#
# The `EV V2G` worksheet gives the power (`V2G_capacity (MW)`) and the energy (`V2G_depth (MWh)`) of the electric vehicle batteries that a retailer or aggregator can discharge to the grid, known as vehicle-to-grid (V2G).
# `FYE` is the year in which the financial year ends, so 2050 is FY2049–50.
# AEMO models V2G as storage, in addition to the customer batteries in [`Aggregated energy storages`](aggregated-energy-storages.md) (`EV V2G!B4`).
# The `VPP_CER_<subregion>` rows of `ESS` already contain both, so adding this worksheet to them counts V2G twice.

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

# ### Distributed Energy Resources: Vehicle to Grid battery characteristics
#
# The table is in `EV V2G!B8:C9`, its title is in `B2`, and its notes are in `B3:B6`.

ev_v2g_battery_characteristics = parse_table_set(
    "EV V2G",
    "Distributed Energy Resources: Vehicle to Grid battery characteristics";
    title_range = "B2:B2",
    note_ranges = ["B3:B6"],
    table_range = "B8:C9",
)
show_table(ev_v2g_battery_characteristics)

# ### Consultant forecast mapping
#
# The table is in `EV V2G!B12:E13`, and its title is in `B11`.

ev_v2g_consultant_forecast_mapping = parse_table_set(
    "EV V2G",
    "Consultant forecast mapping";
    title_range = "B11:B11",
    note_ranges = String[],
    table_range = "B12:E13",
)
show_table(ev_v2g_consultant_forecast_mapping)

# ### Vehicle to grid (Capacity and depth)
#
# The table is in `EV V2G!B18:F468`, its title is in `B15`, and its notes are in `B3:B6`.

ev_v2g_vehicle_to_grid = parse_table_set(
    "EV V2G",
    "Vehicle to grid (Capacity and depth)";
    title_range = "B15:B15",
    note_ranges = ["B3:B6"],
    table_range = "B18:F468",
)
show_table(ev_v2g_vehicle_to_grid)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
