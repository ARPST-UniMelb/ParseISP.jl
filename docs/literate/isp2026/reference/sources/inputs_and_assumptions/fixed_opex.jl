#src # NOTE: Purpose: Identify the source selection and meaning of the Fixed OPEX worksheet.
# # 2026 ISP: Fixed OPEX
#
# ## What this is
#
# `Fixed OPEX`. Fixed operating cost regardless of output for each generator or generator class.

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

# ### Existing generator fixed OPEX
#
# Table set ranges: title `Fixed OPEX!B5:E5`; notes `Fixed OPEX!B734:E739`; table `Fixed OPEX!B6:E733`.


fixed_opex_existing_generator_fixed_opex = parse_table_set(
    "Fixed OPEX",
    "Existing generator fixed OPEX";
    title_range = "B5:E5",
    note_ranges = ["B734:E739"],
    table_range = "B6:E733",
)
show_table(fixed_opex_existing_generator_fixed_opex)

# ### New entrant fixed OPEX
#
# Table set ranges: title `Fixed OPEX!G5:I5`; notes `Fixed OPEX!G29:I32`; table `Fixed OPEX!G6:I28`.


fixed_opex_new_entrant_fixed_opex = parse_table_set(
    "Fixed OPEX",
    "New entrant fixed OPEX";
    title_range = "G5:I5",
    note_ranges = ["G29:I32"],
    table_range = "G6:I28",
)
show_table(fixed_opex_new_entrant_fixed_opex)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
