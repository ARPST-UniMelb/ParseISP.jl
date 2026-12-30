#src # NOTE: Purpose: Identify the source selection and meaning of the Change Log worksheet.
# # 2024 ISP: Change Log
#
# ## What this is
#
# The `Change Log` worksheet lists what AEMO changed in each version of the workbook since February 2019.
# The version number is only in the first row of its changes, and version 6, for the final 2024 ISP, starts in `Change Log!B424`.
# An entry can be out of date, because a later version can change the same values again.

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
# The table is in `Change Log!B3:D442`, and its title is in `B2:D2`.

change_log_version_history = parse_table_set(
    "Change Log",
    "version history";
    title_range = "B2:D2",
    note_ranges = String[],
    table_range = "B3:D442",
)
show_table(change_log_version_history)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
