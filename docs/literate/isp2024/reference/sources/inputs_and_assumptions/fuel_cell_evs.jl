#src # NOTE: Purpose: Identify the source selection and meaning of the Fuel cell EVs worksheet.
# # 2024 ISP: Fuel cell EVs
#
# ## What this is
#
# The `Fuel cell EVs` worksheet gives the number of fuel cell electric vehicles (FCEVs) in use.
# These vehicles run on hydrogen, so the electricity in [`Battery & Plug-in EVs`](battery-plug-in-evs.md) does not include them.
# [`Sub-regional demand allocation`](sub-regional-demand-allocation.md) gives each subregion's share of these vehicles.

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

# ### Consultant forecast mapping
#
# The table is in `Fuel cell EVs!B6:E7`, and its title is in `B5`.

fuel_cell_evs_mapping = parse_table_set(
    "Fuel cell EVs",
    "consultant forecast mapping";
    title_range = "B5:B5",
    note_ranges = String[],
    table_range = "B6:E7",
)
show_table(fuel_cell_evs_mapping)

# ### FCEV (Uptake, Number of vehicles) — Progressive Change
#
# The table is in `Fuel cell EVs!B12:AH17`, its title is in `B11`, and its notes are in `B3` and `B8:B9`.

fuel_cell_evs_progressive_change = parse_table_set(
    "Fuel cell EVs",
    "FCEV (Uptake, Number of vehicles) — Progressive Change";
    title_range = "B11:B11",
    note_ranges = ["B3:B3", "B8:B9"],
    table_range = "B12:AH17",
)
show_table(fuel_cell_evs_progressive_change)

# ### FCEV (Uptake, Number of vehicles) — Step Change
#
# The table is in `Fuel cell EVs!B20:AH25`, its title is in `B19`, and its notes are in `B3` and `B8:B9`.

fuel_cell_evs_step_change = parse_table_set(
    "Fuel cell EVs",
    "FCEV (Uptake, Number of vehicles) — Step Change";
    title_range = "B19:B19",
    note_ranges = ["B3:B3", "B8:B9"],
    table_range = "B20:AH25",
)
show_table(fuel_cell_evs_step_change)

# ### FCEV (Uptake, Number of vehicles) — Green Energy Exports
#
# The table is in `Fuel cell EVs!B28:AH33`, its title is in `B27`, and its notes are in `B3` and `B8:B9`.

fuel_cell_evs_green_energy_exports = parse_table_set(
    "Fuel cell EVs",
    "FCEV (Uptake, Number of vehicles) — Green Energy Exports";
    title_range = "B27:B27",
    note_ranges = ["B3:B3", "B8:B9"],
    table_range = "B28:AH33",
)
show_table(fuel_cell_evs_green_energy_exports)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
