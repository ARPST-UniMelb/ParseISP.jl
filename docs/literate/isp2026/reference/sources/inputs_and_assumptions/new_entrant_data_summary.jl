#src # NOTE: Purpose: Identify the source selection and meaning of the New Entrant Data Summary worksheet.
# # 2026 ISP: New Entrant Data Summary
#
# ## What this is
#
# `New Entrant Data Summary`. Summary (calculated) of the new entrant generation and storage technical data.
# [Existing generation and storage](../../../../shared/source-material/existing-generation-and-storage.md) explains the subject and how ParseISP uses it.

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

# ### New entrant data summary
#
# Summarises technical and cost data for new entrant generation and storage technologies.
#
# Table set ranges: title `New Entrant Data Summary!B3:BB3`; notes `New Entrant Data Summary!B4:BB5`; table `New Entrant Data Summary!B9:BB535`.


new_entrant_data_summary_new_entrant_data_summary = parse_table_set(
    "New Entrant Data Summary",
    "New entrant data summary";
    title_range = "B3:BB3",
    note_ranges = ["B4:BB5"],
    table_range = "B9:BB535",
    header_rows = 3,
)
show_table(new_entrant_data_summary_new_entrant_data_summary)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
