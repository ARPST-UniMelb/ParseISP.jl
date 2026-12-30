#src # NOTE: Purpose: Identify the source selection and meaning of the Economic Growth Forecasts worksheet.
# # 2024 ISP: Economic Growth Forecasts
#
# ## What this is
#
# The `Economic Growth Forecasts` worksheet gives forecasts of Gross State Product (GSP) and Household Disposable Income (HDI), in real FY2022–23 dollars.
# AEMO uses them as an input to its demand forecasts ([2023 IASR, p. 72](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=72)), so the demand schedule already includes their effect.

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

# ### Consultant forecast mapping
#
# The table is in `Economic Growth Forecasts!B8:E9`, and its title is in `B7`.

economic_growth_forecasts_consultant_forecast_mapping = parse_table_set(
    "Economic Growth Forecasts",
    "Consultant forecast mapping";
    title_range = "B7:B7",
    note_ranges = String[],
    table_range = "B8:E9",
)
show_table(economic_growth_forecasts_consultant_forecast_mapping)

# ### Gross State Product (\$ millions, real 2022-23) — Progressive Change
#
# The table is in `Economic Growth Forecasts!B14:AG19`, its title is in `B13`, and its notes are in `B3:B5` and `B11`.

economic_growth_forecasts_gross_state_product_progressive_change = parse_table_set(
    "Economic Growth Forecasts",
    "Gross State Product (\\\$ millions, real 2022-23) — Progressive Change";
    title_range = "B13:B13",
    note_ranges = ["B3:B5", "B11:B11"],
    table_range = "B14:AG19",
)
show_table(economic_growth_forecasts_gross_state_product_progressive_change)

# ### Gross State Product (\$ millions, real 2022-23) — Step Change
#
# The table is in `Economic Growth Forecasts!B22:AG27`, its title is in `B21`, and its notes are in `B3:B5` and `B11`.

economic_growth_forecasts_gross_state_product_step_change = parse_table_set(
    "Economic Growth Forecasts",
    "Gross State Product (\\\$ millions, real 2022-23) — Step Change";
    title_range = "B21:B21",
    note_ranges = ["B3:B5", "B11:B11"],
    table_range = "B22:AG27",
)
show_table(economic_growth_forecasts_gross_state_product_step_change)

# ### Gross State Product (\$ millions, real 2022-23) — Green Energy Exports
#
# The table is in `Economic Growth Forecasts!B30:AG35`, its title is in `B29`, and its notes are in `B3:B5` and `B11`.

economic_growth_forecasts_gross_state_product_green_energy_exports = parse_table_set(
    "Economic Growth Forecasts",
    "Gross State Product (\\\$ millions, real 2022-23) — Green Energy Exports";
    title_range = "B29:B29",
    note_ranges = ["B3:B5", "B11:B11"],
    table_range = "B30:AG35",
)
show_table(economic_growth_forecasts_gross_state_product_green_energy_exports)

# ### Household Disposable Income (\$ millions, real 2022-23) — Progressive Change
#
# The table is in `Economic Growth Forecasts!B40:AG45`, its title is in `B39`, and its notes are in `B3:B5` and `B37`.

economic_growth_forecasts_household_disposable_income_progressive_change = parse_table_set(
    "Economic Growth Forecasts",
    "Household Disposable Income (\\\$ millions, real 2022-23) — Progressive Change";
    title_range = "B39:B39",
    note_ranges = ["B3:B5", "B37:B37"],
    table_range = "B40:AG45",
)
show_table(economic_growth_forecasts_household_disposable_income_progressive_change)

# ### Household Disposable Income (\$ millions, real 2022-23) — Step Change
#
# The table is in `Economic Growth Forecasts!B48:AG53`, its title is in `B47`, and its notes are in `B3:B5` and `B37`.

economic_growth_forecasts_household_disposable_income_step_change = parse_table_set(
    "Economic Growth Forecasts",
    "Household Disposable Income (\\\$ millions, real 2022-23) — Step Change";
    title_range = "B47:B47",
    note_ranges = ["B3:B5", "B37:B37"],
    table_range = "B48:AG53",
)
show_table(economic_growth_forecasts_household_disposable_income_step_change)

# ### Household Disposable Income (\$ millions, real 2022-23) — Green Energy Exports
#
# The table is in `Economic Growth Forecasts!B56:AG61`, its title is in `B55`, and its notes are in `B3:B5` and `B37`.

economic_growth_forecasts_household_disposable_income_green_energy_exports =
    parse_table_set(
        "Economic Growth Forecasts",
        "Household Disposable Income (\\\$ millions, real 2022-23) — Green Energy Exports";
        title_range = "B55:B55",
        note_ranges = ["B3:B5", "B37:B37"],
        table_range = "B56:AG61",
    )
show_table(economic_growth_forecasts_household_disposable_income_green_energy_exports)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
