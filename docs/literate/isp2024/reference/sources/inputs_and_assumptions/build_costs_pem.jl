#src # NOTE: Purpose: Identify the source selection and meaning of the Build Costs - PEM worksheet.
# # 2024 ISP: Build Costs - PEM
#
# ## What this is
#
# `Build Costs - PEM`.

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
# Text source ranges: title `Build Costs - PEM!B2:E2`; notes `Build Costs - PEM!B3:E3`.

build_costs_pem_overview_title = read_source_range("Build Costs - PEM", "B2:E2");
build_costs_pem_overview_notes =
    [read_source_range("Build Costs - PEM", cell_range) for cell_range in ["B3:E3"]];

# ### Scenario mapping
#
# Table set ranges: title `Build Costs - PEM!N2:Q2`; notes none; table `Build Costs - PEM!N3:Q4`.

build_costs_pem_scenario_mapping = parse_table_set(
    "Build Costs - PEM",
    "scenario mapping";
    title_range = "N2:Q2",
    note_ranges = String[],
    table_range = "N3:Q4",
)
show_table(build_costs_pem_scenario_mapping)

# ### Capital cost projections (\$/kW), real 2023 dollars — Build cost (\$/kW)
#
# Table set ranges: title `Build Costs - PEM!B6:AJ6`; notes `Build Costs - PEM!B2:B3`; table `Build Costs - PEM!B7:AJ10`.

build_costs_pem_build_cost = parse_table_set(
    "Build Costs - PEM",
    "Capital cost projections (\\\$/kW), real 2023 dollars — Build cost (\\\$/kW)";
    title_range = "B6:AJ6",
    note_ranges = ["B2:B3"],
    table_range = "B7:AJ10",
)
show_table(build_costs_pem_build_cost)

# ### Formula helpers
#
# Source block: role `helper`; range `Build Costs - PEM!A6:A11`.

build_costs_pem_formula_helpers = read_source_range("Build Costs - PEM", "A6:A11");

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
