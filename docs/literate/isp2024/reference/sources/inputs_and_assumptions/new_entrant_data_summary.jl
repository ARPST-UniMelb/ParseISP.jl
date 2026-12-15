#src # NOTE: Purpose: Identify the source selection and meaning of the New Entrant Data Summary worksheet.
# # 2024 ISP: New Entrant Data Summary
#
# ## What this is
#
# `New Entrant Data Summary`. Summary (calculated) of the new entrant generation and storage technical data.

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

# ### Generator Summary - New Entrants
#
# Text source ranges: title `New Entrant Data Summary!B2:B2`; notes `New Entrant Data Summary!B3:B6`.

new_entrant_data_summary_text_01_title =
    read_source_range("New Entrant Data Summary", "B2:B2");
new_entrant_data_summary_text_01_notes =
    [read_source_range("New Entrant Data Summary", cell_range) for cell_range in ["B3:B6"]];

# ### New entrant generators
#
# Table set ranges: title `New Entrant Data Summary!B8:B8`; notes `New Entrant Data Summary!B3:B6`; table `New Entrant Data Summary!B9:X299`.

new_entrant_data_summary_generators = parse_table_set(
    "New Entrant Data Summary",
    "New entrant generators";
    title_range = "B8:B8",
    note_ranges = ["B3:B6"],
    table_range = "B9:X299",
    header_rows = 3,
)
show_table(new_entrant_data_summary_generators)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
