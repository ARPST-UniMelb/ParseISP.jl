#src # NOTE: Purpose: Identify the source selection and meaning of the Connection cost worksheet.
# # 2026 ISP: Connection cost
#
# ## What this is
#
# `Connection cost`. Cost to connect different generation technologies.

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
# Table set ranges: title `Connection cost!B6:J6`; notes `Connection cost!B2:B4`, `Connection cost!B58:J61`; table `Connection cost!B7:J57`.


connection_cost_wind_and_solar_connection_costs = parse_table_set(
    "Connection cost",
    "Initial connection costs (\$/kW), Wind and solar connection costs";
    title_range = "B6:J6",
    note_ranges = ["B2:B4", "B58:J61"],
    table_range = "B7:J57",
)
show_table(connection_cost_wind_and_solar_connection_costs)

# ### Initial other-generation regional connection costs (\$/kW) by region. Row 64 records table note markers by technology column (C/E: 2; G/H/N: 3).
#
# Table set ranges: title `Connection cost!B62:R62`; notes `Connection cost!B2:B4`, `Connection cost!B64:R64`, `Connection cost!B70:R73`; table `Connection cost!B63:R69`.


connection_cost_other_generation_regional_connection_costs = parse_table_set(
    "Connection cost",
    "Initial other-generation regional connection costs (\$/kW) by region. Row 64 records table note markers by technology column (C/E: 2; G/H/N: 3).";
    title_range = "B62:R62",
    note_ranges = ["B2:B4", "B64:R64", "B70:R73"],
    table_range = "B63:R69",
)
show_table(connection_cost_other_generation_regional_connection_costs)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
