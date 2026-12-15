#src # NOTE: Purpose: Identify the source selection and meaning of the Fuel cell EVs worksheet.
# # 2026 ISP: Fuel cell EVs
#
# ## What this is
#
# `Fuel cell EVs`. Fuel cell electric vehicles uptake.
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
# Table set ranges: title `Fuel cell EVs!B7:E7`; notes none; table `Fuel cell EVs!B8:E9`.


fuel_cell_evs_consultant_forecast_mapping = parse_table_set(
    "Fuel cell EVs",
    "Consultant forecast mapping";
    title_range = "B7:E7",
    note_ranges = String[],
    table_range = "B8:E9",
)
show_table(fuel_cell_evs_consultant_forecast_mapping)

# ### Fuel-cell EV uptake
#
# Table set ranges: title `Fuel cell EVs!B11:AH11`; notes `Fuel cell EVs!B12:AH12`; table `Fuel cell EVs!B14:AH62`.


fuel_cell_evs_fuel_cell_ev_uptake = parse_table_set(
    "Fuel cell EVs",
    "Fuel-cell EV uptake";
    title_range = "B11:AH11",
    note_ranges = ["B12:AH12"],
    table_range = "B14:AH62",
)
show_table(fuel_cell_evs_fuel_cell_ev_uptake)

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
