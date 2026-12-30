#src # NOTE: Purpose: Identify the source selection and meaning of the Non-REZ Assumptions worksheet.
# # 2024 ISP: Non-REZ Assumptions
#
# ## What this is
#
# The `Non-REZ Assumptions` worksheet gives how much wind and solar AEMO's model can build in two areas that are not renewable energy zones (REZs), and what the connection costs.
# Both areas are close to existing 500 kV lines, so new farms there can avoid an expansion of the network, but the land is sensitive or the wind and sun are weaker (`Non-REZ Assumptions!B3`).
# The resource limit is 0, so AEMO adds a penalty of \$1 million for every MW, up to the land use limit, which is the same in every scenario (`Non-REZ Assumptions!B20`).
# AEMO adds the system strength cost in the last column to the connection cost, which gives \$367/kW in NSW and \$347/kW in VIC.
# For the same connections, [Connection Costs forecast](connection-costs-forecast.md) gives higher costs in FY2021–22: \$148 million in NSW and \$134 million in VIC.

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

# ### Candidates for connection of VRE outside REZs
#
# The table is in `Non-REZ Assumptions!B8:H11`, its title is in `B7`, and its notes are in `B2:B3` and `B19:B20`.

non_rez_assumptions_candidates_for_connection_of_vre_outside_rezs = parse_table_set(
    "Non-REZ Assumptions",
    "Candidates for connection of VRE outside REZs";
    title_range = "B7:B7",
    note_ranges = ["B2:B3", "B19:B20"],
    table_range = "B8:H11",
    header_rows = 2,
)
show_table(non_rez_assumptions_candidates_for_connection_of_vre_outside_rezs)

# ### Connection Costs for Wind and Solar outside REZs
#
# The table is in `Non-REZ Assumptions!B15:I17`, its title is in `B14`, and its notes are in `B2:B3`, `B19`, and `B21`.

non_rez_assumptions_connection_costs_for_wind_and_solar_outside_rezs = parse_table_set(
    "Non-REZ Assumptions",
    "Connection Costs for Wind and Solar outside REZs";
    title_range = "B14:B14",
    note_ranges = ["B2:B3", "B19:B19", "B21:B21"],
    table_range = "B15:I17",
)
show_table(non_rez_assumptions_connection_costs_for_wind_and_solar_outside_rezs)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
