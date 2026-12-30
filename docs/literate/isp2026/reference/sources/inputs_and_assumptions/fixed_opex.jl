#src # NOTE: Purpose: Identify the source selection and meaning of the Fixed OPEX worksheet.
# # 2026 ISP: Fixed OPEX
#
# ## What this is
#
# The `Fixed OPEX` worksheet gives the operating and maintenance cost that a generator or storage unit has each year regardless of its output, in \$/kW per year and real 2025 dollars.
# The costs of existing and planned units already include a [locational cost factor](locational-cost-factors.md) (`Fixed OPEX!B738`), and the base values of new technologies do not.
# AEMO's capacity outlook model used the cost of another battery duration for several committed and anticipated batteries, and this worksheet gives the corrected costs (`Fixed OPEX!B739`).
# For batteries, the cost includes extended warranties for a 20-year battery life (`Fixed OPEX!G32`).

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
# The table is in `Fixed OPEX!B6:E733`, its title is in `B5:E5`, and its notes are in `B734:E739`.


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
# The table is in `Fixed OPEX!G6:I28`, its title is in `G5:I5`, and its notes are in `G29:I32`.


fixed_opex_new_entrant_fixed_opex = parse_table_set(
    "Fixed OPEX",
    "New entrant fixed OPEX";
    title_range = "G5:I5",
    note_ranges = ["G29:I32"],
    table_range = "G6:I28",
)
show_table(fixed_opex_new_entrant_fixed_opex)


# ## How ParseISP uses it
#
# ParseISP writes the costs of thermal and hydro generators to `Generator.cfom`, in \$/MW per year.
# For new thermal units, ParseISP multiplies the base value by the factor of the technology in their cost zone ([Locational Cost Factors](locational-cost-factors.md#How-ParseISP-uses-it)).
#
# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
