#src # NOTE: Purpose: Identify the source selection and meaning of the Variable OPEX worksheet.
# # 2024 ISP: Variable OPEX
#
# ## What this is
#
# The `Variable OPEX` worksheet gives the operating and maintenance cost for each MWh sent out (`Variable OPEX!D6`), without fuel (`Variable OPEX!B3`), in real 2023 dollars.
# The costs of new technologies already include the `O&M costs` factor of [Locational Cost Factors](locational-cost-factors.md) (`Variable OPEX!F29`), so multiplying them by it again counts it twice.
# Wind and solar have 0 because AEMO includes their variable cost in [Fixed OPEX](fixed-opex.md) (`Variable OPEX!F30`).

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

# ### Existing, committed, anticipated, and additional generators (\$/MWh sent out, real 2023 dollars)
#
# The table is in `Variable OPEX!B6:D77`, its title is in `B5:D5`, and its notes are in `B2:B3` and `B78:D83`.

variable_opex_existing_committed_anticipated_and_additional_generators = parse_table_set(
    "Variable OPEX",
    "existing, committed, anticipated, and additional generators (\\\$/MWh sent out, real 2023 dollars)";
    title_range = "B5:D5",
    note_ranges = ["B2:B3", "B78:D83"],
    table_range = "B6:D77",
    header_rows = 2,
)
show_table(variable_opex_existing_committed_anticipated_and_additional_generators)

# ### New entrant technologies after applying locational cost factors (\$/MWh sent out, real 2023 dollars)
#
# The table is in `Variable OPEX!F6:U26`, its title is in `F5:U5`, and its notes are in `B2:B3` and `F27:U31`.

variable_opex_new_entrant_variable_opex = parse_table_set(
    "Variable OPEX",
    "new entrant technologies after applying locational cost factors (\\\$/MWh sent out, real 2023 dollars)";
    title_range = "F5:U5",
    note_ranges = ["B2:B3", "F27:U31"],
    table_range = "F6:U26",
    header_rows = 2,
)
show_table(variable_opex_new_entrant_variable_opex)

# ## How ParseISP uses it
#
# ParseISP writes the costs of generators to `Generator.cvom`, and `Generator.cvar` includes them too.
# New thermal units have the cost of their cost zone.
# [Operating cost](../../../tutorials/operating-cost.md) shows how to combine this cost with the fuel cost, which is for energy generated.
#
# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
