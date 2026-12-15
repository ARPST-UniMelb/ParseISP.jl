#src # NOTE: Purpose: Identify the source selection and meaning of the Emissions intensity worksheet.
# # 2024 ISP: Emissions intensity
#
# ## What this is
#
# `Emissions intensity`. Existing, Committed, Anticipated, Additional generators (Scope 1 emissions intensity, kg/MWh as-generated).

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

# ### Overview
#
# Text source ranges: title `Emissions intensity!B2:B2`; notes none.

emissions_intensity_overview_title = read_source_range("Emissions intensity", "B2:B2");

# ### Existing emissions intensity
#
# Table set ranges: title `Emissions intensity!B4:D4`; notes `Emissions intensity!B5:D5`, `Emissions intensity!B74:D79`; table `Emissions intensity!B7:D73`.

emissions_intensity_existing_emissions_intensity = parse_table_set(
    "Emissions intensity",
    "existing emissions intensity";
    title_range = "B4:D4",
    note_ranges = ["B5:D5", "B74:D79"],
    table_range = "B7:D73",
)
show_table(emissions_intensity_existing_emissions_intensity)

# ### New entrant emissions intensity
#
# Table set ranges: title `Emissions intensity!F4:I4`; notes `Emissions intensity!F5:I5`, `Emissions intensity!F27:I27`; table `Emissions intensity!F7:G26`.

emissions_intensity_new_entrant_emissions_intensity = parse_table_set(
    "Emissions intensity",
    "new entrant emissions intensity";
    title_range = "F4:I4",
    note_ranges = ["F5:I5", "F27:I27"],
    table_range = "F7:G26",
)
show_table(emissions_intensity_new_entrant_emissions_intensity)

# ## How ParseISP uses it
#
# `static`. Read by `generator_emissions_intensity`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
