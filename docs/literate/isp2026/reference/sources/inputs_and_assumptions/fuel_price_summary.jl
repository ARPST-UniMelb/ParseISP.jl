#src # NOTE: Purpose: Identify the source selection and meaning of the Fuel Price Summary worksheet.
# # 2026 ISP: Fuel Price Summary
#
# ## What this is
#
# `Fuel Price Summary`. Summary (calculated) of generator fuel costs.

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

# ### Fuel-price scenario selection
#
# Records the workbook scenario selected for gas and coal/biomass prices.
#
# Table set ranges: title none; notes `Fuel Price Summary!B2:C3`; table `Fuel Price Summary!B7:C9`.

fuel_price_summary_scenario_selection = parse_table_set(
    "Fuel Price Summary",
    "Fuel-price scenario selection";
    title_range = nothing,
    note_ranges = ["B2:C3"],
    table_range = "B7:C9",
    column_names = ["Mapping field", "Workbook selection"],
)
show_table(fuel_price_summary_scenario_selection)

# ### mapping from ISP scenarios to gas and coal and biomass price scenarios
#
# Maps workbook scenarios to the gas and coal/biomass price scenarios.
#
# Table set ranges: title none; notes none; table `Fuel Price Summary!H7:U9`.

fuel_price_summary_consultant_scenario_mapping = parse_table_set(
    "Fuel Price Summary",
    "mapping from ISP scenarios to gas and coal and biomass price scenarios";
    title_range = nothing,
    note_ranges = String[],
    table_range = "H7:U9",
    column_names = [
        "Consultant mapping field",
        "Step Change",
        "Slower Growth",
        "Accelerated Transition",
    ],
)
show_table(fuel_price_summary_consultant_scenario_mapping)

# ### Existing generator fuel prices
#
# Table set ranges: title `Fuel Price Summary!B11:AK11`; notes none; table `Fuel Price Summary!B12:AK738`.


fuel_price_summary_existing_generator_fuel_prices = parse_table_set(
    "Fuel Price Summary",
    "Existing generator fuel prices";
    title_range = "B11:AK11",
    note_ranges = String[],
    table_range = "B12:AK738",
)
show_table(fuel_price_summary_existing_generator_fuel_prices)

# ### New entrant fuel prices
#
# Table set ranges: title `Fuel Price Summary!B743:AK743`; notes none; table `Fuel Price Summary!B744:AK1268`.


fuel_price_summary_new_entrant_fuel_prices = parse_table_set(
    "Fuel Price Summary",
    "New entrant fuel prices";
    title_range = "B743:AK743",
    note_ranges = String[],
    table_range = "B744:AK1268",
)
show_table(fuel_price_summary_new_entrant_fuel_prices)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
