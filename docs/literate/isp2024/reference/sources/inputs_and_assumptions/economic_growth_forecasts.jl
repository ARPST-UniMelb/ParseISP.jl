#src # NOTE: Purpose: Identify the source selection and meaning of the Economic Growth Forecasts worksheet.
# # 2024 ISP: Economic Growth Forecasts
#
# ## What this is
#
# `Economic Growth Forecasts`. Forecasts of Gross State Product (GSP) and Household Disposable Income (HDI).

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

# ### Economic Growth Forecasts
#
# Text source ranges: title `Economic Growth Forecasts!B2:L2`; notes `Economic Growth Forecasts!B3:B5`.

economic_growth_forecasts_text_01_title =
    read_source_range("Economic Growth Forecasts", "B2:L2");
economic_growth_forecasts_text_01_notes =
    [read_source_range("Economic Growth Forecasts", cell_range) for cell_range in ["B3:B5"]];

# ### Consultant forecast mapping
#
# Table set ranges: title `Economic Growth Forecasts!B7:B7`; notes none; table `Economic Growth Forecasts!B8:E9`.

economic_growth_forecasts_consultant_forecast_mapping = parse_table_set(
    "Economic Growth Forecasts",
    "Consultant forecast mapping";
    title_range = "B7:B7",
    note_ranges = String[],
    table_range = "B8:E9",
)
show_table(economic_growth_forecasts_consultant_forecast_mapping)

# ### Gross State Product ($ millions, real 2022-23)
#
# Text source ranges: title `Economic Growth Forecasts!B11:B11`; notes none.

economic_growth_forecasts_text_02_title =
    read_source_range("Economic Growth Forecasts", "B11:B11");

# ### Gross State Product (\$ millions, real 2022-23) — Progressive Change
#
# Table set ranges: title `Economic Growth Forecasts!B13:B13`; notes `Economic Growth Forecasts!B3:B5`, `Economic Growth Forecasts!B11:B11`; table `Economic Growth Forecasts!B14:AG19`.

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
# Table set ranges: title `Economic Growth Forecasts!B21:B21`; notes `Economic Growth Forecasts!B3:B5`, `Economic Growth Forecasts!B11:B11`; table `Economic Growth Forecasts!B22:AG27`.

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
# Table set ranges: title `Economic Growth Forecasts!B29:B29`; notes `Economic Growth Forecasts!B3:B5`, `Economic Growth Forecasts!B11:B11`; table `Economic Growth Forecasts!B30:AG35`.

economic_growth_forecasts_gross_state_product_green_energy_exports = parse_table_set(
    "Economic Growth Forecasts",
    "Gross State Product (\\\$ millions, real 2022-23) — Green Energy Exports";
    title_range = "B29:B29",
    note_ranges = ["B3:B5", "B11:B11"],
    table_range = "B30:AG35",
)
show_table(economic_growth_forecasts_gross_state_product_green_energy_exports)

# ### Household Disposable Income ($ millions, real 2022-23)
#
# Text source ranges: title `Economic Growth Forecasts!B37:B37`; notes none.

economic_growth_forecasts_text_03_title =
    read_source_range("Economic Growth Forecasts", "B37:B37");

# ### Household Disposable Income (\$ millions, real 2022-23) — Progressive Change
#
# Table set ranges: title `Economic Growth Forecasts!B39:B39`; notes `Economic Growth Forecasts!B3:B5`, `Economic Growth Forecasts!B37:B37`; table `Economic Growth Forecasts!B40:AG45`.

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
# Table set ranges: title `Economic Growth Forecasts!B47:B47`; notes `Economic Growth Forecasts!B3:B5`, `Economic Growth Forecasts!B37:B37`; table `Economic Growth Forecasts!B48:AG53`.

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
# Table set ranges: title `Economic Growth Forecasts!B55:B55`; notes `Economic Growth Forecasts!B3:B5`, `Economic Growth Forecasts!B37:B37`; table `Economic Growth Forecasts!B56:AG61`.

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
