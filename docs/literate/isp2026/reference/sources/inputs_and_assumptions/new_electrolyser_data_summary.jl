#src # NOTE: Purpose: Identify the source selection and meaning of the New Electrolyser Data Summary worksheet.
# # 2026 ISP: New Electrolyser Data Summary
#
# ## What this is
#
# `New Electrolyser Data Summary`. Summary (calculated) of the new entrant electrolyser technical data.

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

# ### Generator Summary - New Entrants Electrolyser; scenario-dependent columns use row 6 scenario labels and row 7 financial-year headers
#
# Summarises technical and cost data for new entrant electrolysers.
#
# Table set ranges: title `New Electrolyser Data Summary!B2:AQ2`; notes `New Electrolyser Data Summary!B5:AQ7`; table `New Electrolyser Data Summary!B5:AQ67`.


new_electrolyser_data_summary_new_electrolyser_data_summary = parse_table_set(
    "New Electrolyser Data Summary",
    "Generator Summary - New Entrants Electrolyser; scenario-dependent columns use row 6 scenario labels and row 7 financial-year headers";
    title_range = "B2:AQ2",
    note_ranges = ["B5:AQ7"],
    table_range = "B5:AQ67",
    header_rows = 3,
)
show_table(new_electrolyser_data_summary_new_electrolyser_data_summary)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
