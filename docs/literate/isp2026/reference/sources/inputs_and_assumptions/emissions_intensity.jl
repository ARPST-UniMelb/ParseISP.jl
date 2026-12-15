#src # NOTE: Purpose: Identify the source selection and meaning of the Emissions intensity worksheet.
# # 2026 ISP: Emissions intensity
#
# ## What this is
#
# `Emissions intensity`. Emissions production per MWh of output for each generator or generator class.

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

# ### Existing generator emissions intensity
#
# Table set ranges: title `Emissions intensity!B4:E4`; notes `Emissions intensity!B5:E5`, `Emissions intensity!B735:E744`; table `Emissions intensity!B8:E734`.


emissions_intensity_existing_generator_emissions_intensity = parse_table_set(
    "Emissions intensity",
    "Existing generator emissions intensity";
    title_range = "B4:E4",
    note_ranges = ["B5:E5", "B735:E744"],
    table_range = "B8:E734",
)
show_table(emissions_intensity_existing_generator_emissions_intensity)

# ### New entrant emissions intensity
#
# Table set ranges: title `Emissions intensity!G4:H4`; notes `Emissions intensity!G5:H5`; table `Emissions intensity!G8:H29`.


emissions_intensity_new_entrant_emissions_intensity = parse_table_set(
    "Emissions intensity",
    "New entrant emissions intensity";
    title_range = "G4:H4",
    note_ranges = ["G5:H5"],
    table_range = "G8:H29",
)
show_table(emissions_intensity_new_entrant_emissions_intensity)

# ## How ParseISP uses it
#
# `static`. Read by `read_isp2026_generator_emissions_intensity`.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
