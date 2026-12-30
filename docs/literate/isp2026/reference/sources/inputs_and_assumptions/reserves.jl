#src # NOTE: Purpose: Identify the source selection and meaning of the Reserves worksheet.
# # 2026 ISP: Reserves
#
# ## What this is
#
# The `Reserves` worksheet gives the minimum firm capacity above the 10% POE maximum demand that each region needs in AEMO's capacity outlook model ([2025 ISP Methodology, p. 44](../../../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=44)).
# A region can also use firm capacity of its neighbours, within the limits of the interconnectors (`Reserves!B3`).
# Each value is the summer peak rating of the largest unit in the region in FY2025–26 (`Reserves!B14`).
# AEMO can change the value for each year after its time-sequential modelling, so that the region meets the reliability standard (`Reserves!B6`).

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

# ### Initial regional reserve requirements (MW)
#
# The table is in `Reserves!B8:C13`, its title is in `B2:C2`, and its notes are in `B3:C6` and `B14:C14`.


reserves_initial_regional_reserves = parse_table_set(
    "Reserves",
    "Initial regional reserve requirements (MW)";
    title_range = "B2:C2",
    note_ranges = ["B3:C6", "B14:C14"],
    table_range = "B8:C13",
)
show_table(reserves_initial_regional_reserves)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
