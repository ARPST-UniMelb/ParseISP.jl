#src # NOTE: Purpose: Identify the source selection and meaning of the Gas, Liquid fuel, H2 price worksheet.
# # 2026 ISP: Gas, Liquid fuel, H2 price
#
# ## What this is
#
# The `Gas, Liquid fuel, H2 price` worksheet gives AEMO's price forecasts for natural gas, liquid fuel, hydrogen, and biomethane, in real 2025 dollars per GJ.
# The gas prices of generators include pipeline transport ([2025 IASR, p. 149](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=149)).
# The gas prices of generators do not include the biomethane that AEMO assumes in the gas network, which [Fuel Price Summary](fuel-price-summary.md) adds at the `Biomethane (Waste)` price (`Gas, Liquid fuel, H2 price!B452`).
# The hydrogen price includes delivery, but not the cost of the distribution network (`B434`).
# The secondary liquid-fuel prices are for gas generators that can burn liquid fuel now or in the future (`B306`).
# [`Generator.fuel_backup`](../../output-tables.md#Generator-gas-consumption) lists `Liquid Fuel` for the units that can burn it in AEMO's PLEXOS models.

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

# ### Gas Price (\$/GJ, real Jun 2025 dollars) — Existing gas-powered generation fuel costs
#
# The table is in `Gas, Liquid fuel, H2 price!B9:AG129`, its title is in `B7:AG7`, and its notes are in `B2:AG3`.


gas_liquid_fuel_h2_price_existing_gpg_fuel_costs = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Gas Price (\$/GJ, real Jun 2025 dollars) — Existing gas-powered generation fuel costs";
    title_range = "B7:AG7",
    note_ranges = ["B2:AG3"],
    table_range = "B9:AG129",
)
show_table(gas_liquid_fuel_h2_price_existing_gpg_fuel_costs)

# ### Gas Price (\$/GJ, real Jun 2025 dollars) — New entrant gas-powered generation fuel costs
#
# The table is in `Gas, Liquid fuel, H2 price!B134:AG224`, its title is in `B132:AG132`, and its notes are in `B2:AG3`.


gas_liquid_fuel_h2_price_new_entrant_gpg_fuel_costs = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Gas Price (\$/GJ, real Jun 2025 dollars) — New entrant gas-powered generation fuel costs";
    title_range = "B132:AG132",
    note_ranges = ["B2:AG3"],
    table_range = "B134:AG224",
)
show_table(gas_liquid_fuel_h2_price_new_entrant_gpg_fuel_costs)

# ### Industrial fuel costs
#
# The table is in `Gas, Liquid fuel, H2 price!B231:AG249`, its title is in `B228:AG228`, and its notes are in `B229:AG229`.


gas_liquid_fuel_h2_price_industrial_fuel_costs = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Industrial fuel costs";
    title_range = "B228:AG228",
    note_ranges = ["B229:AG229"],
    table_range = "B231:AG249",
)
show_table(gas_liquid_fuel_h2_price_industrial_fuel_costs)

# ### Residential and commercial fuel costs
#
# The table is in `Gas, Liquid fuel, H2 price!B256:AG274`, its title is in `B253:AG253`, and its notes are in `B254:AG254`.


gas_liquid_fuel_h2_price_residential_and_commercial_fuel_costs = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Residential and commercial fuel costs";
    title_range = "B253:AG253",
    note_ranges = ["B254:AG254"],
    table_range = "B256:AG274",
)
show_table(gas_liquid_fuel_h2_price_residential_and_commercial_fuel_costs)

# ### Liquid fuel prices
#
# The table is in `Gas, Liquid fuel, H2 price!B281:AG302`, its title is in `B278:AG278`, and its notes are in `B279:AG279`.


gas_liquid_fuel_h2_price_liquid_fuel_prices = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Liquid fuel prices";
    title_range = "B278:AG278",
    note_ranges = ["B279:AG279"],
    table_range = "B281:AG302",
)
show_table(gas_liquid_fuel_h2_price_liquid_fuel_prices)

# ### GPG secondary liquid-fuel prices
#
# The table is in `Gas, Liquid fuel, H2 price!B309:AG429`, its title is in `B305:AG305`, and its notes are in `B306:AG307`.


gas_liquid_fuel_h2_price_gpg_secondary_liquid_fuel_prices = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "GPG secondary liquid-fuel prices";
    title_range = "B305:AG305",
    note_ranges = ["B306:AG307"],
    table_range = "B309:AG429",
)
show_table(gas_liquid_fuel_h2_price_gpg_secondary_liquid_fuel_prices)

# ### Hydrogen prices
#
# The table is in `Gas, Liquid fuel, H2 price!B435:AG438`, its title is in `B433:AG433`, and its notes are in `B434:AG434`.


gas_liquid_fuel_h2_price_hydrogen_prices = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Hydrogen prices";
    title_range = "B433:AG433",
    note_ranges = ["B434:AG434"],
    table_range = "B435:AG438",
)
show_table(gas_liquid_fuel_h2_price_hydrogen_prices)

# ### Biomethane prices
#
# The table is in `Gas, Liquid fuel, H2 price!B442:AG451`, its title is in `B440:AG440`, and its notes are in `B441:AG441` and `B452:AG452`.


gas_liquid_fuel_h2_price_biomethane_prices = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Biomethane prices";
    title_range = "B440:AG440",
    note_ranges = ["B441:AG441", "B452:AG452"],
    table_range = "B442:AG451",
)
show_table(gas_liquid_fuel_h2_price_biomethane_prices)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
