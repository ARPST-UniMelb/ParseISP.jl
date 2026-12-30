#src # NOTE: Purpose: Identify the source selection and meaning of the Carbon Budgets worksheet.
# # 2024 ISP: Carbon Budgets
#
# ## What this is
#
# The `Carbon Budgets` worksheet gives the total emissions, in Mt CO₂-e, that AEMO allows from the NEM in each scenario, and from the electricity sector of NSW, QLD, SA, and VIC.
# It also gives the global warming by 2100 that each scenario assumes.
# The 2030 budget and the long-term budget of a scenario apply at the same time, and the long-term budget also covers the years to FY2029–30, so the two are not added.
# AEMO calculates the state budgets from targets for the whole economy of each state (`Carbon Budgets!B18`).
# `VIC1` is VIC with a footnote number.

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
# The table is in `Carbon Budgets!B7:E10`, its title is in `B2`, and its notes are in `B3:B5` and `B11:B14`.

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
# The table is in `Carbon Budgets!B21:E25`, its title is in `B16`, and its notes are in `B17:B19` and `B26:B27`.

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
