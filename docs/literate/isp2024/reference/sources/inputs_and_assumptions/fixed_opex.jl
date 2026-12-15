#src # NOTE: Purpose: Identify the source selection and meaning of the Fixed OPEX worksheet.
# # 2024 ISP: Fixed OPEX
#
# ## What this is
#
# `Fixed OPEX`. Fixed operating cost regardless of output for each generator or generator class.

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

# ### Overview
#
# Text source ranges: title `Fixed OPEX!B2:B2`; notes `Fixed OPEX!B3:B3`.

fixed_opex_overview_title = read_source_range("Fixed OPEX", "B2:B2");
fixed_opex_overview_notes =
    [read_source_range("Fixed OPEX", cell_range) for cell_range in ["B3:B3"]];

# ### Existing, committed, anticipated, and additional generators (\$/kW/year, real 2023 dollars)
#
# Table set ranges: title `Fixed OPEX!B5:D5`; notes `Fixed OPEX!B2:B3`, `Fixed OPEX!B78:D84`; table `Fixed OPEX!B6:D77`.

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
# Table set ranges: title `Fixed OPEX!F5:U5`; notes `Fixed OPEX!B2:B3`, `Fixed OPEX!F27:U32`; table `Fixed OPEX!F6:U26`.

fixed_opex_new_entrant_fixed_opex = parse_table_set(
    "Fixed OPEX",
    "new entrant technologies after applying locational cost factors (\\\$/kW sent out/year, real 2023 dollars)";
    title_range = "F5:U5",
    note_ranges = ["B2:B3", "F27:U32"],
    table_range = "F6:U26",
    header_rows = 2,
)
show_table(fixed_opex_new_entrant_fixed_opex)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
