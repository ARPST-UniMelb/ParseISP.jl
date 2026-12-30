#src # NOTE: Purpose: Identify the source selection and meaning of the Build Costs - PEM worksheet.
# # 2024 ISP: Build Costs - PEM
#
# ## What this is
#
# The `Build Costs - PEM` worksheet gives the capital cost of proton exchange membrane (PEM) electrolysers, in \$/kW and real 2023 dollars.
# The costs are overnight costs in low-cost zones (`Build Costs - PEM!B3`), and the cost in another place also needs its factor from [Costs Summary - PEM](costs-summary-pem.md).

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

# ### Scenario mapping
#
# The table is in `Build Costs - PEM!N3:Q4`, and its title is in `N2:Q2`.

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
# The table is in `Build Costs - PEM!B7:AJ10`, its title is in `B6:AJ6`, and its notes are in `B2:B3`.

build_costs_pem_build_cost = parse_table_set(
    "Build Costs - PEM",
    "Capital cost projections (\\\$/kW), real 2023 dollars — Build cost (\\\$/kW)";
    title_range = "B6:AJ6",
    note_ranges = ["B2:B3"],
    table_range = "B7:AJ10",
)
show_table(build_costs_pem_build_cost)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
