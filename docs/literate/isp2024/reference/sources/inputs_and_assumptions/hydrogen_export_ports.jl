#src # NOTE: Purpose: Identify the source selection and meaning of the Hydrogen export ports worksheet.
# # 2024 ISP: Hydrogen export ports
#
# ## What this is
#
# `Hydrogen export ports`.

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

# ### Source notes 1
#
# Text source ranges: title `Hydrogen export ports!B2:B2`; notes none.

hydrogen_export_ports_text_01_title = read_source_range("Hydrogen export ports", "B2:B2");

# ### Export Ports
#
# Table set ranges: title `Hydrogen export ports!B4:B4`; notes `Hydrogen export ports!B2:B2`, `Hydrogen export ports!B5:B7`, `Hydrogen export ports!B15:B15`; table `Hydrogen export ports!B9:C14`.

hydrogen_export_ports = parse_table_set(
    "Hydrogen export ports",
    "Export Ports";
    title_range = "B4:B4",
    note_ranges = ["B2:B2", "B5:B7", "B15:B15"],
    table_range = "B9:C14",
)
show_table(hydrogen_export_ports)

# ### Candidate hydrogen export ports and REZs
#
# Text source ranges: title `Hydrogen export ports!F4:F4`; notes none.

hydrogen_export_ports_text_03_title = read_source_range("Hydrogen export ports", "F4:F4");

# ### Source notes 2
#
# Text source ranges: title `Hydrogen export ports!F50:F50`; notes none.

hydrogen_export_ports_text_02_title = read_source_range("Hydrogen export ports", "F50:F50");

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
