#src # NOTE: Purpose: Identify the source selection and meaning of the Variable OPEX worksheet.
# # 2026 ISP: Variable OPEX
#
# ## What this is
#
# The `Variable OPEX` worksheet gives the operating and maintenance cost for each MWh sent out (`Variable OPEX!E6`), without fuel (`Variable OPEX!B3`), in real 2025 dollars.
# The costs of existing and planned units already include a [locational cost factor](locational-cost-factors.md) (`Variable OPEX!B738`), and the base values of new technologies do not.
# Wind, solar, pumped hydro, and electrolysers have 0 because AEMO includes their variable cost in [Fixed OPEX](fixed-opex.md) (`Variable OPEX!G31:G32`).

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
# The table is in `Variable OPEX!B6:E733`, its title is in `B5:E5`, and its notes are in `B734:E738`.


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
# The table is in `Variable OPEX!G6:H28`, its title is in `G5:H5`, and its notes are in `G29:H32`.


variable_opex_new_entrant_variable_opex = parse_table_set(
    "Variable OPEX",
    "New entrant variable OPEX";
    title_range = "G5:H5",
    note_ranges = ["G29:H32"],
    table_range = "G6:H28",
)
show_table(variable_opex_new_entrant_variable_opex)


# ## How ParseISP uses it
#
# ParseISP writes the costs of generators to `Generator.cvom`, and `Generator.cvar` includes them too.
# For new thermal units, ParseISP multiplies the base value by the factor of the technology in their cost zone ([Locational Cost Factors](locational-cost-factors.md#How-ParseISP-uses-it)).
# [Operating cost](../../../tutorials/operating-cost.md) shows how to combine this cost with the fuel cost, which is for energy generated.
#
# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
