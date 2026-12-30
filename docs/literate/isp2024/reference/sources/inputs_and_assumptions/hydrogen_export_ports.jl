#src # NOTE: Purpose: Identify the source selection and meaning of the Hydrogen export ports worksheet.
# # 2024 ISP: Hydrogen export ports
#
# ## What this is
#
# The `Hydrogen export ports` worksheet gives the candidate ports for hydrogen exports.
# They apply to every scenario except Progressive Change (`Hydrogen export ports!B2`).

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

# ### Export Ports
#
# The table is in `Hydrogen export ports!B9:C14`, its title is in `B4`, and its notes are in `B2`, `B5:B7`, and `B15`.

hydrogen_export_ports = parse_table_set(
    "Hydrogen export ports",
    "Export Ports";
    title_range = "B4:B4",
    note_ranges = ["B2:B2", "B5:B7", "B15:B15"],
    table_range = "B9:C14",
)
show_table(hydrogen_export_ports)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
