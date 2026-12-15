#src # NOTE: Purpose: Identify the source selection and meaning of the Variable OPEX worksheet.
# # 2026 ISP: Variable OPEX
#
# ## What this is
#
# `Variable OPEX`. Variable operating cost per MWh of output for each generator or generator class.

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

# ### Existing generator variable OPEX
#
# Table set ranges: title `Variable OPEX!B5:E5`; notes `Variable OPEX!B734:E738`; table `Variable OPEX!B6:E733`.


variable_opex_existing_generator_variable_opex = parse_table_set(
    "Variable OPEX",
    "Existing generator variable OPEX";
    title_range = "B5:E5",
    note_ranges = ["B734:E738"],
    table_range = "B6:E733",
)
show_table(variable_opex_existing_generator_variable_opex)

# ### New entrant variable OPEX
#
# Table set ranges: title `Variable OPEX!G5:H5`; notes none; table `Variable OPEX!G6:H32`.


variable_opex_new_entrant_variable_opex = parse_table_set(
    "Variable OPEX",
    "New entrant variable OPEX";
    title_range = "G5:H5",
    note_ranges = String[],
    table_range = "G6:H32",
)
show_table(variable_opex_new_entrant_variable_opex)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
