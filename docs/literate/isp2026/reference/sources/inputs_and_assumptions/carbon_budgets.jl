#src # NOTE: Purpose: Identify the source selection and meaning of the Carbon Budgets worksheet.
# # 2026 ISP: Carbon Budgets
#
# ## What this is
#
# The `Carbon Budgets` worksheet gives the total emissions, in Mt CO₂-e, that AEMO allows from the NEM in each scenario, and from the electricity sector of NSW, QLD, SA, and VIC.
# It also gives the global warming by 2100 that each scenario assumes.
# The 2030 budget and the long-term budget of a scenario apply at the same time, and the long-term budget also covers the years to FY2029–30, so the two are not added.
# The row for 2035 is an emissions limit for FY2034–35 alone, in Mt CO₂-e, although its label says reduction target.
# The 2030 budgets replace the 418 Mt CO₂-e that the 2025 IASR gives for every scenario ([p. 51](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=51)), and AEMO's 2026 ISP PLEXOS models use them.
# The percentages in the second table are reductions from 2005 levels in the whole economy of each state (`Carbon Budgets!B13`), and the third table converts them to budgets for its electricity sector (`B23`).
# `SA1` and `VIC1` are SA and VIC with a footnote number, because their targets are for calendar years (`B21`).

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

# ### NEM-wide carbon budgets
#
# The table is in `Carbon Budgets!B5:E9`, its title is in `B2:E2`, and its notes are in `B3:E3`.


carbon_budgets_nem_wide_carbon_budgets = parse_table_set(
    "Carbon Budgets",
    "NEM-wide carbon budgets";
    title_range = "B2:E2",
    note_ranges = ["B3:E3"],
    table_range = "B5:E9",
)
show_table(carbon_budgets_nem_wide_carbon_budgets)

# ### State carbon targets
#
# The table is in `Carbon Budgets!B15:G19`, its title is in `B12:G12`, and its notes are in `B13:G13` and `B20:G21`.


carbon_budgets_state_carbon_targets = parse_table_set(
    "Carbon Budgets",
    "State carbon targets";
    title_range = "B12:G12",
    note_ranges = ["B13:G13", "B20:G21"],
    table_range = "B15:G19",
)
show_table(carbon_budgets_state_carbon_targets)

# ### Converted state carbon budgets
#
# The table is in `Carbon Budgets!B25:D29`, its title is in `B12:G12`, and its notes are in `B23:D23` and `B30:D31`.


carbon_budgets_converted_state_carbon_budgets = parse_table_set(
    "Carbon Budgets",
    "Converted state carbon budgets";
    title_range = "B12:G12",
    note_ranges = ["B23:D23", "B30:D31"],
    table_range = "B25:D29",
)
show_table(carbon_budgets_converted_state_carbon_budgets)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
