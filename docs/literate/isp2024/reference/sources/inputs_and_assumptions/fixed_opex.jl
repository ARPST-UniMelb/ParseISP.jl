#src # NOTE: Purpose: Identify the source selection and meaning of the Fixed OPEX worksheet.
# # 2024 ISP: Fixed OPEX
#
# ## What this is
#
# The `Fixed OPEX` worksheet gives the operating and maintenance cost that a generator or storage unit has each year regardless of its output, in \$/kW per year and real 2023 dollars.
# The costs of new technologies already include the `O&M costs` factor of [Locational Cost Factors](locational-cost-factors.md) (`Fixed OPEX!F29`), so multiplying them by it again counts it twice.
# Existing and planned wind farms, solar farms, batteries, and pumped hydro have the new-technology cost of a low-cost zone, wherever they are (`Fixed OPEX!B80`).
# For batteries, the cost includes extended warranties for a 20-year battery life (`Fixed OPEX!F31`).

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

# ### Existing, committed, anticipated, and additional generators (\$/kW/year, real 2023 dollars)
#
# The table is in `Fixed OPEX!B6:D77`, its title is in `B5:D5`, and its notes are in `B2:B3` and `B78:D84`.

fixed_opex_existing_committed_anticipated_and_additional_generators = parse_table_set(
    "Fixed OPEX",
    "existing, committed, anticipated, and additional generators (\\\$/kW/year, real 2023 dollars)";
    title_range = "B5:D5",
    note_ranges = ["B2:B3", "B78:D84"],
    table_range = "B6:D77",
    header_rows = 2,
)
show_table(fixed_opex_existing_committed_anticipated_and_additional_generators)

# ### New entrant technologies after applying locational cost factors (\$/kW sent out/year, real 2023 dollars)
#
# The table is in `Fixed OPEX!F6:U26`, its title is in `F5:U5`, and its notes are in `B2:B3` and `F27:U32`.

fixed_opex_new_entrant_fixed_opex = parse_table_set(
    "Fixed OPEX",
    "new entrant technologies after applying locational cost factors (\\\$/kW sent out/year, real 2023 dollars)";
    title_range = "F5:U5",
    note_ranges = ["B2:B3", "F27:U32"],
    table_range = "F6:U26",
    header_rows = 2,
)
show_table(fixed_opex_new_entrant_fixed_opex)

# ## How ParseISP uses it
#
# ParseISP writes the costs of thermal and hydro generators to `Generator.cfom`, in \$/MW per year.
# New thermal units have the cost of their cost zone.
#
# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
