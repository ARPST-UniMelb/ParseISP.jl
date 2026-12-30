#src # NOTE: Purpose: Identify the source selection and meaning of the New Electrolyser Data Summary worksheet.
# # 2026 ISP: New Electrolyser Data Summary
#
# ## What this is
#
# The `New Electrolyser Data Summary` worksheet summarises the location, technical data, and costs of each new entrant electrolyser, calculated from other worksheets.
# The build cost, the fixed operating cost (`FOM`), and the connection cost already include the factor in the column `Locational Cost Factors`, so multiplying them by it again counts it twice.
# The build cost is also reduced by the 5% auxiliary load, so it is lower than the cost in [Build costs](build-costs.md) multiplied by the factor.
# The build cost and the pipeline cost are for Step Change in FY2025–26, and the connection cost does not depend on the scenario or the year, although its header names both.
# The balance of plant, the WACC, and the minimum utilisation factor are fractions although their headers say `%`, so 0.054 is 5.4%.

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

# ### Generator Summary - New Entrants Electrolyser
#
# The table is in `New Electrolyser Data Summary!B5:AQ67`, its title is in `B2:AQ2`, and its notes are in `B5:AQ7`.


new_electrolyser_data_summary_new_electrolyser_data_summary = parse_table_set(
    "New Electrolyser Data Summary",
    "Generator Summary - New Entrants Electrolyser; scenario-dependent columns use row 6 scenario labels and row 7 financial-year headers";
    title_range = "B2:AQ2",
    note_ranges = ["B5:AQ7"],
    table_range = "B5:AQ67",
    header_rows = 3,
)
show_table(new_electrolyser_data_summary_new_electrolyser_data_summary)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
