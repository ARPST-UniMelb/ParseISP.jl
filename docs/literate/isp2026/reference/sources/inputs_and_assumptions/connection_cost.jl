#src # NOTE: Purpose: Identify the source selection and meaning of the Connection cost worksheet.
# # 2026 ISP: Connection cost
#
# ## What this is
#
# The `Connection cost` worksheet gives the cost of connecting a new project to the grid, in \$/kW, in addition to its [build cost](build-costs.md) (`Connection cost!B3`).
# The costs are those of Step Change in FY2025–26, in real 2025 dollars, and [Connection cost forecasts](connection-cost-forecasts.md) gives the other scenarios and years.
# They leave out system strength, which [Power System Security](power-system-security.md) gives in \$/kW (`Connection cost!B60`).
# In [New Entrant Data Summary](new-entrant-data-summary.md), AEMO also multiplies the connection cost by the [locational cost factor](locational-cost-factors.md) of the technology.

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

# ### Initial connection costs (\$/kW), Wind and solar connection costs
#
# Five offshore zones have `-` instead of a cost, because the build cost of offshore wind already includes the connection (`Connection cost!B61`).
#
# The table is in `Connection cost!B7:J57`, its title is in `B6:J6`, and its notes are in `B2:B4` and `B58:J61`.


connection_cost_wind_and_solar_connection_costs = parse_table_set(
    "Connection cost",
    "Initial connection costs (\$/kW), Wind and solar connection costs";
    title_range = "B6:J6",
    note_ranges = ["B2:B4", "B58:J61"],
    table_range = "B7:J57",
)
show_table(connection_cost_wind_and_solar_connection_costs)

# ### Connection costs of other generation by region (\$/kW)
#
# The row `Table Note Number` contains the numbers of AEMO's notes, and not costs.
# Distributed resources solar and batteries are mid-scale projects (`Connection cost!B73`).
#
# The table is in `Connection cost!B63:R69`, its title is in `B62:R62`, and its notes are in `B2:B4`, `B64:R64`, and `B70:R73`.


connection_cost_other_generation_regional_connection_costs = parse_table_set(
    "Connection cost",
    "Connection costs of other generation by region (\$/kW)";
    title_range = "B62:R62",
    note_ranges = ["B2:B4", "B64:R64", "B70:R73"],
    table_range = "B63:R69",
)
show_table(connection_cost_other_generation_regional_connection_costs)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
