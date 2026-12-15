#src # NOTE: Purpose: Identify the source selection and meaning of the Hydrogen demand_Export&Steel worksheet.
# # 2024 ISP: Hydrogen demand_Export&Steel
#
# ## What this is
#
# `Hydrogen demand_Export&Steel`.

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

# ### Total hydrogen export from NEM electrolysers (Mt of H2)
#
# Text source ranges: title `Hydrogen demand_Export&Steel!B4:B4`; notes `Hydrogen demand_Export&Steel!B5:B5`.

hydrogen_demand_export_and_steel_text_02_title =
    read_source_range("Hydrogen demand_Export&Steel", "B4:B4");
hydrogen_demand_export_and_steel_text_02_notes = [
    read_source_range("Hydrogen demand_Export&Steel", cell_range) for
    cell_range in ["B5:B5"]
];

# ### Consultant forecast mapping
#
# Table set ranges: title `Hydrogen demand_Export&Steel!B7:B7`; notes none; table `Hydrogen demand_Export&Steel!B8:E9`.

hydrogen_demand_export_and_steel_consultant_forecast_mapping = parse_table_set(
    "Hydrogen demand_Export&Steel",
    "Consultant forecast mapping";
    title_range = "B7:B7",
    note_ranges = String[],
    table_range = "B8:E9",
)
show_table(hydrogen_demand_export_and_steel_consultant_forecast_mapping)

# ### Total hydrogen export from NEM electrolysers (Mt of H2) — Progressive Change
#
# Table set ranges: title `Hydrogen demand_Export&Steel!B11:B11`; notes `Hydrogen demand_Export&Steel!B4:B5`; table `Hydrogen demand_Export&Steel!B12:AH13`.

hydrogen_demand_export_and_steel_export_progressive_change = parse_table_set(
    "Hydrogen demand_Export&Steel",
    "Total hydrogen export from NEM electrolysers (Mt of H2) — Progressive Change";
    title_range = "B11:B11",
    note_ranges = ["B4:B5"],
    table_range = "B12:AH13",
)
show_table(hydrogen_demand_export_and_steel_export_progressive_change)

# ### Total hydrogen export from NEM electrolysers (Mt of H2) — Step Change
#
# Table set ranges: title `Hydrogen demand_Export&Steel!B15:B15`; notes `Hydrogen demand_Export&Steel!B4:B5`; table `Hydrogen demand_Export&Steel!B16:AH17`.

hydrogen_demand_export_and_steel_export_step_change = parse_table_set(
    "Hydrogen demand_Export&Steel",
    "Total hydrogen export from NEM electrolysers (Mt of H2) — Step Change";
    title_range = "B15:B15",
    note_ranges = ["B4:B5"],
    table_range = "B16:AH17",
)
show_table(hydrogen_demand_export_and_steel_export_step_change)

# ### Total hydrogen export from NEM electrolysers (Mt of H2) — Green Energy Exports
#
# Table set ranges: title `Hydrogen demand_Export&Steel!B19:B19`; notes `Hydrogen demand_Export&Steel!B4:B5`; table `Hydrogen demand_Export&Steel!B20:AH21`.

hydrogen_demand_export_and_steel_export_green_energy_exports = parse_table_set(
    "Hydrogen demand_Export&Steel",
    "Total hydrogen export from NEM electrolysers (Mt of H2) — Green Energy Exports";
    title_range = "B19:B19",
    note_ranges = ["B4:B5"],
    table_range = "B20:AH21",
)
show_table(hydrogen_demand_export_and_steel_export_green_energy_exports)

# ### Additional hydrogen demand for green steel production (Mt of H2)
#
# Text source ranges: title `Hydrogen demand_Export&Steel!B23:B23`; notes `Hydrogen demand_Export&Steel!B24:B24`.

hydrogen_demand_export_and_steel_text_03_title =
    read_source_range("Hydrogen demand_Export&Steel", "B23:B23");
hydrogen_demand_export_and_steel_text_03_notes = [
    read_source_range("Hydrogen demand_Export&Steel", cell_range) for
    cell_range in ["B24:B24"]
];

# ### Additional hydrogen demand for green steel production (Mt of H2) — Green Energy Exports
#
# Table set ranges: title `Hydrogen demand_Export&Steel!B26:B26`; notes `Hydrogen demand_Export&Steel!B23:B24`; table `Hydrogen demand_Export&Steel!B27:AH28`.

hydrogen_demand_export_and_steel_green_steel_hydrogen_green_energy_exports =
    parse_table_set(
        "Hydrogen demand_Export&Steel",
        "Additional hydrogen demand for green steel production (Mt of H2) — Green Energy Exports";
        title_range = "B26:B26",
        note_ranges = ["B23:B24"],
        table_range = "B27:AH28",
    )
show_table(hydrogen_demand_export_and_steel_green_steel_hydrogen_green_energy_exports)

# ### Electricity demand for green steel production (TWh)
#
# Text source ranges: title `Hydrogen demand_Export&Steel!B31:B31`; notes `Hydrogen demand_Export&Steel!B32:B33`.

hydrogen_demand_export_and_steel_text_04_title =
    read_source_range("Hydrogen demand_Export&Steel", "B31:B31");
hydrogen_demand_export_and_steel_text_04_notes = [
    read_source_range("Hydrogen demand_Export&Steel", cell_range) for
    cell_range in ["B32:B33"]
];

# ### Electricity demand for green steel production (TWh) — Green Energy Exports
#
# Table set ranges: title `Hydrogen demand_Export&Steel!B35:B35`; notes `Hydrogen demand_Export&Steel!B31:B33`; table `Hydrogen demand_Export&Steel!B36:AH37`.

hydrogen_demand_export_and_steel_green_steel_electricity_green_energy_exports =
    parse_table_set(
        "Hydrogen demand_Export&Steel",
        "Electricity demand for green steel production (TWh) — Green Energy Exports";
        title_range = "B35:B35",
        note_ranges = ["B31:B33"],
        table_range = "B36:AH37",
    )
show_table(hydrogen_demand_export_and_steel_green_steel_electricity_green_energy_exports)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
