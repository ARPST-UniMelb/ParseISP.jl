#src # NOTE: Purpose: Identify the source selection and meaning of the Build costs worksheet.
# # 2026 ISP: Build costs
#
# ## What this is
#
# `Build costs`. Capital Cost projections for new entrant generators.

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

# ### New entrant capital-cost projections (\$/kW, real 2025 dollars); F9:AI9 indices align with F10:AI10 financial-year headings; Technology¹ points to the BOTN (Cethana) note; unlabelled AJ values are retained
#
# Table set ranges: title `Build costs!B2:AJ2`; notes `Build costs!B3:AJ7`, `Build costs!F9:AI10`, `Build costs!B10:B10`, `Build costs!B73:B73`, `Build costs!B74:AJ77`; table `Build costs!B9:AJ73`.


build_costs_new_entrant_capital_cost_projections = parse_table_set(
    "Build costs",
    "New entrant capital-cost projections (\$/kW, real 2025 dollars); F9:AI9 indices align with F10:AI10 financial-year headings; Technology¹ points to the BOTN (Cethana) note; unlabelled AJ values are retained";
    title_range = "B2:AJ2",
    note_ranges = ["B3:AJ7", "F9:AI10", "B10:B10", "B73:B73", "B74:AJ77"],
    table_range = "B9:AJ73",
    header_rows = 2,
)
show_table(build_costs_new_entrant_capital_cost_projections)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
