#src # NOTE: Purpose: Identify the source selection and meaning of the Financial parameters worksheet.
# # 2024 ISP: Financial parameters
#
# ## What this is
#
# The `Financial parameters` worksheet gives the discount rate, the weighted average cost of capital (WACC), and the value of customer reliability (VCR) that AEMO uses in its cost-benefit analysis.
# The rates are before tax and in real terms (`Financial parameters!B5`), and they are fractions, so 0.07 is 7%.
# AEMO uses the WACC to turn capital costs into annual payments, and the discount rate to calculate present values ([2023 IASR, p. 123](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=123)).
# `Demand.voll` is the VCR of each region ([Demand](../../../../../editions/isp2024.md#Demand)).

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

# ### Discount rate
#
# The table is in `Financial parameters!B7:E9`, its title is in `B2`, and its notes are in `B3:B5` and `B10`.

financial_parameters_discount_rate = parse_table_set(
    "Financial parameters",
    "Discount rate";
    title_range = "B2:B2",
    note_ranges = ["B3:B5", "B10:B10"],
    table_range = "B7:E9",
)
show_table(financial_parameters_discount_rate)

# ### Value of customer reliability (VCR)
#
# The table is in `Financial parameters!B16:G17`, its title is in `B12`, and its notes are in `B13:B14` and `B19:B21`.

financial_parameters_value_of_customer_reliability = parse_table_set(
    "Financial parameters",
    "Value of customer reliability (VCR)";
    title_range = "B12:B12",
    note_ranges = ["B13:B14", "B19:B21"],
    table_range = "B16:G17",
)
show_table(financial_parameters_value_of_customer_reliability)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
