#src # NOTE: Purpose: Identify the source selection and meaning of the Change Log worksheet.
# # 2026 ISP: Change Log
#
# ## What this is
#
# The `Change Log` worksheet lists what AEMO changed in each version of the workbook since February 2019.
# The version number is only in the first row of its changes, and version 7.8, for the final 2026 ISP, starts in `Change Log!B624`.
# An entry can be out of date, because a later version can change the same values again.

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
# The table is in `Change Log!B3:D657`, and its title is in `B2:D2`.

change_log_workbook_change_log = parse_table_set(
    "Change Log",
    "Version history";
    title_range = "B2:D2",
    note_ranges = String[],
    table_range = "B3:D657",
)
show_table(change_log_workbook_change_log)

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
