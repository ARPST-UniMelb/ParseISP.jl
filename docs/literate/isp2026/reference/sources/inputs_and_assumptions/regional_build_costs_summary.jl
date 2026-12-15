#src # NOTE: Purpose: Identify the source selection and meaning of the Regional Build Costs Summary worksheet.
# # 2026 ISP: Regional Build Costs Summary
#
# ## What this is
#
# `Regional Build Costs Summary`. Summary (calculated) of regional build costs for a selectable scenario / technology.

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
# Records the scenario and technology controls used by the regional build-cost summary.
#
# Table set ranges: title `Regional Build Costs Summary!B7:C7`; notes none; table `Regional Build Costs Summary!B9:C10`.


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
# Summarises regional build costs after locational cost factors are applied.
#
# Table set ranges: title `Regional Build Costs Summary!B2:B2`; notes `Regional Build Costs Summary!B3:B4`; table `Regional Build Costs Summary!B12:AJ75`.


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
