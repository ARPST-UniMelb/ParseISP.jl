#src # NOTE: Purpose: Identify the source selection and meaning of the Reserves worksheet.
# # 2024 ISP: Reserves
#
# ## What this is
#
# `Reserves`. Minimum reserve levels for reliable regional supply.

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

# ### Initial regional reserve
#
# Table set ranges: title `Reserves!B2:B2`; notes `Reserves!B3:B6`, `Reserves!B14:B14`; table `Reserves!B8:C13`.

reserves_initial_regional_reserve = parse_table_set(
    "Reserves",
    "Initial regional reserve";
    title_range = "B2:B2",
    note_ranges = ["B3:B6", "B14:B14"],
    table_range = "B8:C13",
)
show_table(reserves_initial_regional_reserve)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
