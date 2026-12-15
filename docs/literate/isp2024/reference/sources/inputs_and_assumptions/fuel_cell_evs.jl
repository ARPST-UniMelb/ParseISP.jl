#src # NOTE: Purpose: Identify the source selection and meaning of the Fuel cell EVs worksheet.
# # 2024 ISP: Fuel cell EVs
#
# ## What this is
#
# `Fuel cell EVs`. Fuel cell electric vehicles uptake.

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

# ### Distributed Energy Resources: Fuel Cell Electric Vehicles (FCEVs)
#
# Text source ranges: title `Fuel cell EVs!B2:B2`; notes `Fuel cell EVs!B3:B3`.

fuel_cell_evs_text_01_title = read_source_range("Fuel cell EVs", "B2:B2");
fuel_cell_evs_text_01_notes =
    [read_source_range("Fuel cell EVs", cell_range) for cell_range in ["B3:B3"]];

# ### Consultant forecast mapping
#
# Table set ranges: title `Fuel cell EVs!B5:B5`; notes none; table `Fuel cell EVs!B6:E7`.

fuel_cell_evs_mapping = parse_table_set(
    "Fuel cell EVs",
    "consultant forecast mapping";
    title_range = "B5:B5",
    note_ranges = String[],
    table_range = "B6:E7",
)
show_table(fuel_cell_evs_mapping)

# ### FCEV uptake description
#
# Text source ranges: title `Fuel cell EVs!B8:B8`; notes `Fuel cell EVs!B9:B9`.

fuel_cell_evs_uptake_description_title = read_source_range("Fuel cell EVs", "B8:B8");
fuel_cell_evs_uptake_description_notes =
    [read_source_range("Fuel cell EVs", cell_range) for cell_range in ["B9:B9"]];

# ### FCEV (Uptake, Number of vehicles) — Progressive Change
#
# Table set ranges: title `Fuel cell EVs!B11:B11`; notes `Fuel cell EVs!B3:B3`, `Fuel cell EVs!B8:B9`; table `Fuel cell EVs!B12:AH17`.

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
# Table set ranges: title `Fuel cell EVs!B19:B19`; notes `Fuel cell EVs!B3:B3`, `Fuel cell EVs!B8:B9`; table `Fuel cell EVs!B20:AH25`.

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
# Table set ranges: title `Fuel cell EVs!B27:B27`; notes `Fuel cell EVs!B3:B3`, `Fuel cell EVs!B8:B9`; table `Fuel cell EVs!B28:AH33`.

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
