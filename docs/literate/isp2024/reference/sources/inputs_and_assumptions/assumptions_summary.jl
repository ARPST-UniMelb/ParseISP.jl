#src # NOTE: Purpose: Identify the source selection and meaning of the Assumptions Summary worksheet.
# # 2024 ISP: Assumptions Summary
#
# ## What this is
#
# `Assumptions Summary`. Provides workbook metadata, worksheet descriptions, and supporting materials.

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
# Text source ranges: title `Assumptions Summary!B2:B2`; notes `Assumptions Summary!B3:B4`.

assumptions_summary_overview_title = read_source_range("Assumptions Summary", "B2:B2");
assumptions_summary_overview_notes =
    [read_source_range("Assumptions Summary", cell_range) for cell_range in ["B3:B4"]];

# ### Version history
#
# Table set ranges: title `Assumptions Summary!B6:B6`; notes none; table `Assumptions Summary!B7:D28`.

assumptions_summary_version_history = parse_table_set(
    "Assumptions Summary",
    "version history";
    title_range = "B6:B6",
    note_ranges = String[],
    table_range = "B7:D28",
)
show_table(assumptions_summary_version_history)

# ### Worksheet descriptions
#
# Table set ranges: title `Assumptions Summary!B33:B33`; notes `Assumptions Summary!B3:B3`; table `Assumptions Summary!B34:E107`.

assumptions_summary_worksheet_descriptions = parse_table_set(
    "Assumptions Summary",
    "worksheet descriptions";
    title_range = "B33:B33",
    note_ranges = ["B3:B3"],
    table_range = "B34:E107",
)
show_table(assumptions_summary_worksheet_descriptions)

# ### Supporting materials
#
# Table set ranges: title `Assumptions Summary!B109:E109`; notes `Assumptions Summary!B3:B3`; table `Assumptions Summary!B110:E133`.

assumptions_summary_supporting_materials = parse_table_set(
    "Assumptions Summary",
    "supporting materials";
    title_range = "B109:E109",
    note_ranges = ["B3:B3"],
    table_range = "B110:E133",
)
show_table(assumptions_summary_supporting_materials)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
