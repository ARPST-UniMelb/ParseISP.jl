#src # NOTE: Purpose: Identify the source selection and meaning of the Regional Build Costs Summary worksheet.
# # 2026 ISP: Regional Build Costs Summary
#
# ## What this is
#
# The `Regional Build Costs Summary` worksheet gives the [build cost](build-costs.md) of a selected technology in each place, already multiplied by its [locational cost factor](locational-cost-factors.md).
# AEMO's file has large-scale solar PV in Step Change selected.
# The cost of another technology or scenario is its cost in `Build costs` multiplied by its factor in `Locational Cost Factors`.
# The costs leave out the grid connection, system strength, and the reduction for auxiliary load that AEMO applies in [New Entrant Data Summary](new-entrant-data-summary.md) (`Regional Build Costs Summary!B3`).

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

# ### Build-cost selection
#
# The table is in `Regional Build Costs Summary!B9:C10`, and its title is in `B7:C7`.


regional_build_costs_summary_build_cost_selection = parse_table_set(
    "Regional Build Costs Summary",
    "Build-cost selection";
    title_range = "B7:C7",
    note_ranges = String[],
    table_range = "B9:C10",
)
show_table(regional_build_costs_summary_build_cost_selection)

# ### Regional build costs (\$/kW, real 2025 dollars) for the saved drop-down selection (B10:C10)
#
# The table is in `Regional Build Costs Summary!B12:AJ75`, its title is in `B2`, and its notes are in `B3:B4`.


regional_build_costs_summary_regional_build_costs = parse_table_set(
    "Regional Build Costs Summary",
    "Regional build costs (\$/kW, real 2025 dollars) for the saved drop-down selection (B10:C10)";
    title_range = "B2:B2",
    note_ranges = ["B3:B4"],
    table_range = "B12:AJ75",
)
show_table(regional_build_costs_summary_regional_build_costs)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
