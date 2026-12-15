#src # NOTE: Purpose: Identify the source selection and meaning of the Battery & Plug-in EVs worksheet.
# # 2026 ISP: Battery & Plug-in EVs
#
# ## What this is
#
# The `Battery & Plug-in EVs` sheet gives battery and plug-in electric vehicle uptake and
# energy consumption for driving purposes, by region and scenario.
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
# Table set ranges: title `Battery & Plug-in EVs!B7:E7`; notes `Battery & Plug-in EVs!L2:M2`, `Battery & Plug-in EVs!B3:B4`; table `Battery & Plug-in EVs!B8:E9`.


battery_and_plug_in_evs_consultant_forecast_mapping = parse_table_set(
    "Battery & Plug-in EVs",
    "Consultant forecast mapping";
    title_range = "B7:E7",
    note_ranges = ["L2:M2", "B3:B4"],
    table_range = "B8:E9",
)
show_table(battery_and_plug_in_evs_consultant_forecast_mapping)

# ### BEV and PHEV energy
#
# Table set ranges: title `Battery & Plug-in EVs!B11:AH11`; notes `Battery & Plug-in EVs!B12:AH12`; table `Battery & Plug-in EVs!B14:AH62`.


battery_and_plug_in_evs_bev_and_phev_energy = parse_table_set(
    "Battery & Plug-in EVs",
    "BEV and PHEV energy";
    title_range = "B11:AH11",
    note_ranges = ["B12:AH12"],
    table_range = "B14:AH62",
)
show_table(battery_and_plug_in_evs_bev_and_phev_energy)

# ### BEV and PHEV uptake
#
# Table set ranges: title `Battery & Plug-in EVs!B64:AH64`; notes `Battery & Plug-in EVs!B65:AH65`; table `Battery & Plug-in EVs!B67:AH115`.


battery_and_plug_in_evs_bev_and_phev_uptake = parse_table_set(
    "Battery & Plug-in EVs",
    "BEV and PHEV uptake";
    title_range = "B64:AH64",
    note_ranges = ["B65:AH65"],
    table_range = "B67:AH115",
)
show_table(battery_and_plug_in_evs_bev_and_phev_uptake)

# ## How ParseISP uses it
#
# `schedule`. Read by `read_isp2026_ev_subregional_energy`.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
