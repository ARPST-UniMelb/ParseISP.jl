#src # NOTE: Purpose: Identify the source selection and meaning of the Connection cost worksheet.
# # 2024 ISP: Connection cost
#
# ## What this is
#
# The `Connection cost` worksheet gives the cost of connecting a new project to the grid, in \$/kW, in addition to its [build cost](build-costs.md) (`Connection cost!B3`).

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

# ### Initial connection costs (\$/kW) — Connection Costs for Wind and Solar
#
# AEMO adds the system strength cost in the last column to the connection cost.
# A system strength cost of 0 means that AEMO includes this cost in the expansion cost of the REZ (`Connection cost!B56`).
# Five offshore zones have no connection cost here, because it comes from AEMO's 2023 Transmission Expansion Options Report (`Connection cost!B54`).
# The connection costs are those of FY2021–22 in real 2023 dollars, and [Connection Costs forecast](connection-costs-forecast.md) also gives later years.
# Gippsland is an exception, because its row repeats the 2,000 MVA connection of the offshore zone Gippsland Coast, at \$340/kW.
# The forecast gives Gippsland a 250 MVA connection of \$48.7 million, or \$195/kW.
#
# The table is in `Connection cost!B7:I51`, its title is in `B6`, and its notes are in `B2:B4` and `B53:B56`.

connection_cost_wind_and_solar = parse_table_set(
    "Connection cost",
    "Initial connection costs (\\\$/kW) — Connection Costs for Wind and Solar";
    title_range = "B6:B6",
    note_ranges = ["B2:B4", "B53:B56"],
    table_range = "B7:I51",
)
show_table(connection_cost_wind_and_solar)

# ### Initial connection costs (\$/kW) — Other generation - regional connection costs derived from connection voltage1 (\$/kW)
#
# Pumped hydro has 0 because its build cost already includes the connection (`Connection cost!B69`).
#
# The table is in `Connection cost!B59:Q64`, its title is in `B58`, and its notes are in `B2:B4` and `B66:B69`.

connection_cost_other_generation_regional = parse_table_set(
    "Connection cost",
    "Initial connection costs (\\\$/kW) — Other generation - regional connection costs derived from connection voltage1 (\\\$/kW)";
    title_range = "B58:B58",
    note_ranges = ["B2:B4", "B66:B69"],
    table_range = "B59:Q64",
)
show_table(connection_cost_other_generation_regional)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
