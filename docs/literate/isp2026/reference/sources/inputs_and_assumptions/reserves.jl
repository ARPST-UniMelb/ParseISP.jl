#src # NOTE: Purpose: Identify the source selection and meaning of the Reserves worksheet.
# # 2026 ISP: Reserves
#
# ## What this is
#
# `Reserves`. Minimum reserve levels for reliable regional supply.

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
# Table set ranges: title `Reserves!B2:C2`; notes `Reserves!B3:C6`, `Reserves!B14:C14`; table `Reserves!B8:C13`.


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
