#src # NOTE: Purpose: Identify the source selection and meaning of the Existing Gen Data Summary worksheet.
# # 2026 ISP: Existing Gen Data Summary
#
# ## What this is
#
# `Existing Gen Data Summary`. Summary (calculated) of the generator technical data.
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

# ### Existing generation data summary
#
# Summarises technical data for existing, committed, anticipated, and additional generators.
#
# Table set ranges: title `Existing Gen Data Summary!B3:AT3`; notes `Existing Gen Data Summary!B4:AT7`; table `Existing Gen Data Summary!B10:AT738`.


existing_gen_data_summary_existing_generation_data_summary = parse_table_set(
    "Existing Gen Data Summary",
    "Existing generation data summary";
    title_range = "B3:AT3",
    note_ranges = ["B4:AT7"],
    table_range = "B10:AT738",
    header_rows = 3,
)
show_table(existing_gen_data_summary_existing_generation_data_summary)

# ## How ParseISP uses it
#
# The build does not read this table. ParseISP reads each value from the sheet that this
# summary looks it up from. `read_isp2026_existing_generator_summary` reads the table for
# inspection.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
