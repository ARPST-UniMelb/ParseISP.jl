#src # NOTE: Purpose: Identify the source selection and meaning of the Financial parameters worksheet.
# # 2024 ISP: Financial parameters
#
# ## What this is
#
# `Financial parameters`. Financial parameters (discount rate, weighted average cost of capital, value of customer reliability, and value of emissions reductions) used during cost benefit analysis.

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
# Table set ranges: title `Financial parameters!B2:B2`; notes `Financial parameters!B3:B5`, `Financial parameters!B10:B10`; table `Financial parameters!B7:E9`.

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
# Table set ranges: title `Financial parameters!B12:B12`; notes `Financial parameters!B13:B14`, `Financial parameters!B19:B21`; table `Financial parameters!B16:G17`.

financial_parameters_value_of_customer_reliability = parse_table_set(
    "Financial parameters",
    "Value of customer reliability (VCR)";
    title_range = "B12:B12",
    note_ranges = ["B13:B14", "B19:B21"],
    table_range = "B16:G17",
)
show_table(financial_parameters_value_of_customer_reliability)

# ### Source notes 1
#
# Text source ranges: title `Financial parameters!B19:B19`; notes `Financial parameters!B20:B21`.

financial_parameters_text_01_title = read_source_range("Financial parameters", "B19:B19");
financial_parameters_text_01_notes =
    [read_source_range("Financial parameters", cell_range) for cell_range in ["B20:B21"]];

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
