#src # NOTE: Purpose: Identify the source selection and meaning of the Assumptions Summary worksheet.
# # 2024 ISP: Assumptions Summary
#
# ## What this is
#
# The `Assumptions Summary` worksheet lists the versions of the workbook, what each worksheet contains, and the sources of the values.
# The 2024 ISP workbook is version 6 of 19 July 2024 (`Assumptions Summary!B28`).
# Its costs and prices are in real June 2023 dollars, unless a worksheet says otherwise (`B4`).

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

# ### Version history
#
# The table is in `Assumptions Summary!B7:D28`, and its title is in `B6`.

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
# The table is in `Assumptions Summary!B34:E107`, its title is in `B33`, and its notes are in `B3`.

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
# The table is in `Assumptions Summary!B110:E133`, its title is in `B109:E109`, and its notes are in `B3`.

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
