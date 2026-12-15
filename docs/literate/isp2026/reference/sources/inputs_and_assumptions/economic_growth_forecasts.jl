#src # NOTE: Purpose: Identify the source selection and meaning of the Economic Growth Forecasts worksheet.
# # 2026 ISP: Economic Growth Forecasts
#
# ## What this is
#
# `Economic Growth Forecasts`. Forecasts of Gross State Product (GSP) and Household Disposable Income (HDI).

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

# ### Consultant forecast mapping
#
# Maps ISP scenarios to the consultant economic-growth scenarios.
#
# Table set ranges: title `Economic Growth Forecasts!B5:E5`; notes `Economic Growth Forecasts!B8:E8`; table `Economic Growth Forecasts!B6:E7`.


economic_growth_forecasts_consultant_forecast_mapping = parse_table_set(
    "Economic Growth Forecasts",
    "Consultant forecast mapping";
    title_range = "B5:E5",
    note_ranges = ["B8:E8"],
    table_range = "B6:E7",
)
show_table(economic_growth_forecasts_consultant_forecast_mapping)

# ### Gross State Product (\$ millions, real 2024-25) — Slower Growth
#
# Table set ranges: title `Economic Growth Forecasts!B12:AG12`; notes `Economic Growth Forecasts!B3:B3`, `Economic Growth Forecasts!B10:B10`; table `Economic Growth Forecasts!B13:AG19`.


economic_growth_forecasts_gross_state_product_slower_growth = parse_table_set(
    "Economic Growth Forecasts",
    "Gross State Product (\$ millions, real 2024-25) — Slower Growth";
    title_range = "B12:AG12",
    note_ranges = ["B3:B3", "B10:B10"],
    table_range = "B13:AG19",
)
show_table(economic_growth_forecasts_gross_state_product_slower_growth)

# ### Gross State Product (\$ millions, real 2024-25) — Step Change
#
# Table set ranges: title `Economic Growth Forecasts!B21:AG21`; notes `Economic Growth Forecasts!B3:B3`, `Economic Growth Forecasts!B10:B10`; table `Economic Growth Forecasts!B22:AG28`.


economic_growth_forecasts_gross_state_product_step_change = parse_table_set(
    "Economic Growth Forecasts",
    "Gross State Product (\$ millions, real 2024-25) — Step Change";
    title_range = "B21:AG21",
    note_ranges = ["B3:B3", "B10:B10"],
    table_range = "B22:AG28",
)
show_table(economic_growth_forecasts_gross_state_product_step_change)

# ### Gross State Product (\$ millions, real 2024-25) — Accelerated Transition
#
# Table set ranges: title `Economic Growth Forecasts!B30:AG30`; notes `Economic Growth Forecasts!B3:B3`, `Economic Growth Forecasts!B10:B10`; table `Economic Growth Forecasts!B31:AG37`.


economic_growth_forecasts_gross_state_product_accelerated_transition = parse_table_set(
    "Economic Growth Forecasts",
    "Gross State Product (\$ millions, real 2024-25) — Accelerated Transition";
    title_range = "B30:AG30",
    note_ranges = ["B3:B3", "B10:B10"],
    table_range = "B31:AG37",
)
show_table(economic_growth_forecasts_gross_state_product_accelerated_transition)

# ### Household Disposable Income (\$ millions, real 2024-25) — Slower Growth
#
# Table set ranges: title `Economic Growth Forecasts!B41:AG41`; notes `Economic Growth Forecasts!B3:B3`, `Economic Growth Forecasts!B39:B39`; table `Economic Growth Forecasts!B42:AG48`.


economic_growth_forecasts_household_disposable_income_slower_growth = parse_table_set(
    "Economic Growth Forecasts",
    "Household Disposable Income (\$ millions, real 2024-25) — Slower Growth";
    title_range = "B41:AG41",
    note_ranges = ["B3:B3", "B39:B39"],
    table_range = "B42:AG48",
)
show_table(economic_growth_forecasts_household_disposable_income_slower_growth)

# ### Household Disposable Income (\$ millions, real 2024-25) — Step Change
#
# Table set ranges: title `Economic Growth Forecasts!B50:AG50`; notes `Economic Growth Forecasts!B3:B3`, `Economic Growth Forecasts!B39:B39`; table `Economic Growth Forecasts!B51:AG57`.


economic_growth_forecasts_household_disposable_income_step_change = parse_table_set(
    "Economic Growth Forecasts",
    "Household Disposable Income (\$ millions, real 2024-25) — Step Change";
    title_range = "B50:AG50",
    note_ranges = ["B3:B3", "B39:B39"],
    table_range = "B51:AG57",
)
show_table(economic_growth_forecasts_household_disposable_income_step_change)

# ### Household Disposable Income (\$ millions, real 2024-25) — Accelerated Transition
#
# Table set ranges: title `Economic Growth Forecasts!B59:AG59`; notes `Economic Growth Forecasts!B3:B3`, `Economic Growth Forecasts!B39:B39`; table `Economic Growth Forecasts!B60:AG66`.


economic_growth_forecasts_household_disposable_income_accelerated_transition =
    parse_table_set(
        "Economic Growth Forecasts",
        "Household Disposable Income (\$ millions, real 2024-25) — Accelerated Transition";
        title_range = "B59:AG59",
        note_ranges = ["B3:B3", "B39:B39"],
        table_range = "B60:AG66",
    )
show_table(economic_growth_forecasts_household_disposable_income_accelerated_transition)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
