#src # NOTE: Purpose: Identify the source selection and meaning of the Assumptions Summary worksheet.
# # 2026 ISP: Assumptions Summary
#
# ## What this is
#
# `Assumptions Summary`. Provides workbook metadata, worksheet descriptions, and supporting materials.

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
# Records workbook version numbers, dates, and descriptions.
#
# Table set ranges: title `Assumptions Summary!B6:D6`; notes none; table `Assumptions Summary!B7:D35`.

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
# Maps worksheets to assumption groups, descriptions, and sources.
#
# Table set ranges: title `Assumptions Summary!B37:E37`; notes `Assumptions Summary!B3:B3`; table `Assumptions Summary!B38:E119`.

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
# Lists supporting source materials referenced by the workbook.
#
# Table set ranges: title `Assumptions Summary!B121:E121`; notes `Assumptions Summary!B3:B3`; table `Assumptions Summary!B122:E147`.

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
