#src # NOTE: Purpose: Identify the source selection and meaning of the Heat rates worksheet.
# # 2024 ISP: Heat rates
#
# ## What this is
#
# `Heat rates`. Efficiency of conversion of fuel to output for thermal generators.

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
# Text source ranges: title `Heat rates!B2:B2`; notes `Heat rates!B3:C5`.

heat_rates_overview_title = read_source_range("Heat rates", "B2:B2");
heat_rates_overview_notes =
    [read_source_range("Heat rates", cell_range) for cell_range in ["B3:C5"]];

# ### Existing, committed, anticipated, and additional generators
#
# Table set ranges: title `Heat rates!B7:D7`; notes `Heat rates!B3:B4`, `Heat rates!B70:D73`; table `Heat rates!B8:D69`.

heat_rates_existing_committed_anticipated_and_additional_generators = parse_table_set(
    "Heat rates",
    "existing, committed, anticipated, and additional generators";
    title_range = "B7:D7",
    note_ranges = ["B3:B4", "B70:D73"],
    table_range = "B8:D69",
)
show_table(heat_rates_existing_committed_anticipated_and_additional_generators)

# ### New entrant heat rates
#
# Table set ranges: title `Heat rates!F7:G7`; notes `Heat rates!B3:B4`, `Heat rates!F15:G16`; table `Heat rates!F8:G14`.

heat_rates_new_entrant_heat_rates = parse_table_set(
    "Heat rates",
    "new entrant heat rates";
    title_range = "F7:G7",
    note_ranges = ["B3:B4", "F15:G16"],
    table_range = "F8:G14",
)
show_table(heat_rates_new_entrant_heat_rates)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
