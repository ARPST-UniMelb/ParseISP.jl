#src # NOTE: Purpose: Identify the source selection and meaning of the Build costs worksheet.
# # 2026 ISP: Build costs
#
# ## What this is
#
# The `Build costs` worksheet gives the capital cost of each new-entrant technology in each financial year, in \$/kW and real 2025 dollars.
# The costs are overnight costs in low-cost zones (`Locational Cost Factors!B6`), and the cost in another place also needs its factor from [Locational Cost Factors](locational-cost-factors.md) (`Build costs!B5`).
# They leave out the cost of the grid connection where [Connection cost](connection-cost.md) gives it (`Build costs!B3`).
# They also leave out the network upgrades of a REZ and the extra cost of building more than its resource limit, which [Build limits - REZs](build-limits-rezs.md) gives (`Build costs!B6`).
# AEMO adds a [first-of-a-kind premium](first-of-a-kind-premium.md) to four emerging technologies, and the cost of a [hydrogen pipeline](build-cost-hydrogen-pipeline.md) to electrolysers (`Build costs!B76`).
# Each row names a GenCost scenario and the ISP scenario that uses its costs, except BOTN - Cethana, whose cost comes from Hydro Tasmania.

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

# ### New entrant capital-cost projections (\$/kW, real 2025 dollars)
#
# The table is in `Build costs!B9:AJ73`, its title is in `B2:AJ2`, and its notes are in `B3:AJ7`, `F9:AI10`, `B10`, `B73`, and `B74:AJ77`.


build_costs_new_entrant_capital_cost_projections = parse_table_set(
    "Build costs",
    "New entrant capital-cost projections (\$/kW, real 2025 dollars)";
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
