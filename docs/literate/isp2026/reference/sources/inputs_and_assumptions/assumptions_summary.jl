#src # NOTE: Purpose: Identify the source selection and meaning of the Assumptions Summary worksheet.
# # 2026 ISP: Assumptions Summary
#
# ## What this is
#
# The `Assumptions Summary` worksheet lists the versions of the workbook, what each worksheet contains, and the sources of the values.
# The 2026 ISP workbook is version 7.8 of 25 June 2026 (`Assumptions Summary!B35`).
# Its costs and prices are in real June 2025 dollars, unless a worksheet says otherwise (`B4`).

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

# ### Version history
#
# The table is in `Assumptions Summary!B7:D35`, and its title is in `B6:D6`.

assumptions_summary_version_history = parse_table_set(
    "Assumptions Summary",
    "Version history";
    title_range = "B6:D6",
    note_ranges = String[],
    table_range = "B7:D35",
)
show_table(assumptions_summary_version_history)

# ### Worksheet descriptions
#
# The table is in `Assumptions Summary!B38:E119`, its title is in `B37:E37`, and its notes are in `B3`.

assumptions_summary_worksheet_descriptions = parse_table_set(
    "Assumptions Summary",
    "Worksheet descriptions";
    title_range = "B37:E37",
    note_ranges = ["B3:B3"],
    table_range = "B38:E119",
)
show_table(assumptions_summary_worksheet_descriptions)

# ### Supporting materials
#
# The table is in `Assumptions Summary!B122:E147`, its title is in `B121:E121`, and its notes are in `B3`.

assumptions_summary_supporting_materials = parse_table_set(
    "Assumptions Summary",
    "Supporting materials";
    title_range = "B121:E121",
    note_ranges = ["B3:B3"],
    table_range = "B122:E147",
)
show_table(assumptions_summary_supporting_materials)

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
