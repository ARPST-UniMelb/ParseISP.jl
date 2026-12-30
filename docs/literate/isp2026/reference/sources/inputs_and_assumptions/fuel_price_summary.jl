#src # NOTE: Purpose: Identify the source selection and meaning of the Fuel Price Summary worksheet.
# # 2026 ISP: Fuel Price Summary
#
# ## What this is
#
# The `Fuel Price Summary` worksheet gives the fuel price of each generator in one scenario, calculated from AEMO's price forecasts, in real June 2025 dollars per GJ.
# The published workbook selects Step Change (`Fuel Price Summary!C7`), and [Coal and Biomass price](coal-and-biomass-price.md) and [Gas, Liquid fuel, H2 price](gas-liquid-fuel-h2-price.md) give the prices of all scenarios.
# The prices of gas generators already include the biomethane that AEMO assumes in the gas network, so blending it again counts it twice.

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
# The table is in `Fuel Price Summary!B7:C9`, and its notes are in `B2:C3`.

fuel_price_summary_scenario_selection = parse_table_set(
    "Fuel Price Summary",
    "Fuel-price scenario selection";
    title_range = nothing,
    note_ranges = ["B2:C3"],
    table_range = "B7:C9",
    column_names = ["Mapping field", "Workbook selection"],
)
show_table(fuel_price_summary_scenario_selection)

# ### Price scenarios of each ISP scenario
#
# The table is in `Fuel Price Summary!H7:U9`.

fuel_price_summary_consultant_scenario_mapping = parse_table_set(
    "Fuel Price Summary",
    "Price scenarios of each ISP scenario";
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
# The table is in `Fuel Price Summary!B12:AK738`, and its title is in `B11:AK11`.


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
# The table is in `Fuel Price Summary!B744:AK1268`, and its title is in `B743:AK743`.


fuel_price_summary_new_entrant_fuel_prices = parse_table_set(
    "Fuel Price Summary",
    "New entrant fuel prices";
    title_range = "B743:AK743",
    note_ranges = String[],
    table_range = "B744:AK1268",
)
show_table(fuel_price_summary_new_entrant_fuel_prices)


# ## How ParseISP uses it
#
# ParseISP writes the price of FY2025–26 to `Generator.cfuel` and uses it in `Generator.cvar`.
# Both columns have one value for all scenarios and years, and [Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs) shows how to get the price of another scenario or year.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
