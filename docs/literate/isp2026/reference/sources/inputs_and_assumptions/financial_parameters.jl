#src # NOTE: Purpose: Identify the source selection and meaning of the Financial parameters worksheet.
# # 2026 ISP: Financial parameters
#
# ## What this is
#
# The `Financial parameters` worksheet gives the discount rate, the weighted average cost of capital (WACC), the value of customer reliability (VCR), and the value of emissions reduction (VER) that AEMO uses in its cost-benefit analysis.
# The rates are before tax and in real terms ([2025 IASR, pp. 157–158](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=157)), and they are fractions, so 0.07 is 7%.
# AEMO uses the WACC of each technology to turn its capital cost into annual payments (`Financial parameters!B11`), and one discount rate to calculate present values (`B3`).
# `Demand.voll` is the VCR of each region ([Value of lost load](../../../../../editions/output-data-model.md#Value-of-lost-load)).
# The VER is in real 2025 dollars ([2025 IASR, p. 159](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=159)).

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

# ### Discount rate (%)
#
# The table is in `Financial parameters!B6:F7`, its title is in `B2:F2`, and its notes are in `B3:F4`.


financial_parameters_discount_rate = parse_table_set(
    "Financial parameters",
    "Discount rate (%)";
    title_range = "B2:F2",
    note_ranges = ["B3:F4"],
    table_range = "B6:F7",
)
show_table(financial_parameters_discount_rate)

# ### Weighted average cost of capital (WACC)
#
# The table is in `Financial parameters!B13:F38`, its title is in `B10:F10`, and its notes are in `B11:F11`, `C13`, and `B39:F41`.


financial_parameters_weighted_average_cost_of_capital = parse_table_set(
    "Financial parameters",
    "Weighted average cost of capital (WACC)";
    title_range = "B10:F10",
    note_ranges = ["B11:F11", "C13:C13", "B39:F41"],
    table_range = "B13:F38",
)
show_table(financial_parameters_weighted_average_cost_of_capital)

# ### Value of Customer Reliability (\$/MWh, real 2025)
#
# The table is in `Financial parameters!B47:G48`, its title is in `B43:G43`, and its notes are in `B44:G45` and `B49:G51`.


financial_parameters_value_of_customer_reliability = parse_table_set(
    "Financial parameters",
    "Value of Customer Reliability (\$/MWh, real 2025)";
    title_range = "B43:G43",
    note_ranges = ["B44:G45", "B49:G51"],
    table_range = "B47:G48",
)
show_table(financial_parameters_value_of_customer_reliability)

# ### Value of emissions reduction (\$/tonne CO2-e)
#
# The table is in `Financial parameters!B57:C88`, its title is in `B54:C54`, and its notes are in `B55:C55` and `B89:C90`.


financial_parameters_value_of_emissions_reduction = parse_table_set(
    "Financial parameters",
    "Value of emissions reduction (\$/tonne CO2-e)";
    title_range = "B54:C54",
    note_ranges = ["B55:C55", "B89:C90"],
    table_range = "B57:C88",
)
show_table(financial_parameters_value_of_emissions_reduction)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
