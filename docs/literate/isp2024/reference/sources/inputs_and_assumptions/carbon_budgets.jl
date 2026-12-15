#src # NOTE: Purpose: Identify the source selection and meaning of the Carbon Budgets worksheet.
# # 2024 ISP: Carbon Budgets
#
# ## What this is
#
# `Carbon Budgets`. Global mean temperature increases by 2100 aligned with each scenario, and cumulative carbon budgets over the period to 2050.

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

# ### Cumulative NEM-wide carbon budgets
#
# Table set ranges: title `Carbon Budgets!B2:B2`; notes `Carbon Budgets!B3:B5`, `Carbon Budgets!B11:B14`; table `Carbon Budgets!B7:E10`.

carbon_budgets_cumulative_nem_wide = parse_table_set(
    "Carbon Budgets",
    "Cumulative NEM-wide carbon budgets";
    title_range = "B2:B2",
    note_ranges = ["B3:B5", "B11:B14"],
    table_range = "B7:E10",
)
show_table(carbon_budgets_cumulative_nem_wide)

# ### Cumulative state-based carbon budgets
#
# Table set ranges: title `Carbon Budgets!B16:B16`; notes `Carbon Budgets!B17:B19`, `Carbon Budgets!B26:B27`; table `Carbon Budgets!B21:E25`.

carbon_budgets_cumulative_state_based = parse_table_set(
    "Carbon Budgets",
    "Cumulative state-based carbon budgets";
    title_range = "B16:B16",
    note_ranges = ["B17:B19", "B26:B27"],
    table_range = "B21:E25",
)
show_table(carbon_budgets_cumulative_state_based)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
