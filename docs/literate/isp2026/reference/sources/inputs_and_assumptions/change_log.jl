#src # NOTE: Purpose: Identify the source selection and meaning of the Change Log worksheet.
# # 2026 ISP: Change Log
#
# ## What this is
#
# The `Change Log` sheet records the changes made across releases of the workbook: versions,
# dates, and what changed.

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

# ### version history
#
# Records workbook versions, dates, changes, and supporting detail.
#
# Table set ranges: title `Change Log!B2:D2`; notes none; table `Change Log!B3:D657`.

change_log_workbook_change_log = parse_table_set(
    "Change Log",
    "version history";
    title_range = "B2:D2",
    note_ranges = String[],
    table_range = "B3:D657",
)
show_table(change_log_workbook_change_log)

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
