#src # NOTE: Purpose: Identify the source selection and meaning of the EV V2G worksheet.
# # 2026 ISP: EV V2G
#
# ## What this is
#
# The `EV V2G` worksheet gives the power (`Capacity`, in MW) and the energy (`Depth`, in MWh) of the electric vehicle batteries that a retailer or aggregator can discharge to the grid, known as vehicle-to-grid (V2G).
# AEMO models V2G as storage, in addition to the customer batteries in [`Aggregated energy storages`](aggregated-energy-storages.md) (`EV V2G!B4`).
# The `VPP_CER_<subregion>` rows of `ESS` already contain both, so adding this worksheet to them counts V2G twice.
# The `WEM` rows are for Western Australia, which is not in the NEM.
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
# The table is in `EV V2G!B9:E10`, and its title is in `B8:E8`.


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
# The table is in `EV V2G!B14:AH62`, its title is in `B12:AH12`, and its notes are in `B13:AH13`.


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
# The table is in `EV V2G!B67:AH115`, its title is in `B64:AH64`, and its notes are in `B65:AH65`.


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
