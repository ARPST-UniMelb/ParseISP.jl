#src # NOTE: Purpose: Identify the source selection and meaning of the Financial parameters worksheet.
# # 2026 ISP: Financial parameters
#
# ## What this is
#
# `Financial parameters`. Financial parameters (discount rate, weighted average cost of capital, value of customer reliability, and value of emissions reductions) used during cost benefit analysis.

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
# Table set ranges: title `Financial parameters!B2:F2`; notes `Financial parameters!B3:F4`; table `Financial parameters!B6:F7`.


financial_parameters_discount_rate = parse_table_set(
    "Financial parameters",
    "Discount rate (%)";
    title_range = "B2:F2",
    note_ranges = ["B3:F4"],
    table_range = "B6:F7",
)
show_table(financial_parameters_discount_rate)

# ### Weighted Average Cost of Capital (WACC); column C contains note markers and lettered assumptions appear in B40:B41
#
# Table set ranges: title `Financial parameters!B10:F10`; notes `Financial parameters!B11:F11`, `Financial parameters!C13:C13`, `Financial parameters!B39:F41`; table `Financial parameters!B13:F38`.


financial_parameters_weighted_average_cost_of_capital = parse_table_set(
    "Financial parameters",
    "Weighted Average Cost of Capital (WACC); column C contains note markers and lettered assumptions appear in B40:B41";
    title_range = "B10:F10",
    note_ranges = ["B11:F11", "C13:C13", "B39:F41"],
    table_range = "B13:F38",
)
show_table(financial_parameters_weighted_average_cost_of_capital)

# ### Value of Customer Reliability (\$/MWh, real 2025)
#
# Table set ranges: title `Financial parameters!B43:G43`; notes `Financial parameters!B44:G45`, `Financial parameters!B49:G51`; table `Financial parameters!B47:G48`.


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
# Table set ranges: title `Financial parameters!B54:C54`; notes `Financial parameters!B55:C55`, `Financial parameters!B89:C90`; table `Financial parameters!B57:C88`.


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
