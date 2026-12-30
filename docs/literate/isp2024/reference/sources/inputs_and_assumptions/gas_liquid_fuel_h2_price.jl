#src # NOTE: Purpose: Identify the source selection and meaning of the Gas, Liquid fuel, H2 price worksheet.
# # 2024 ISP: Gas, Liquid fuel, H2 price
#
# ## What this is
#
# The `Gas, Liquid fuel, H2 price` worksheet gives AEMO's price forecasts for natural gas, liquid fuel, hydrogen, and biomethane, in real 2023 dollars per GJ.
# The gas prices of generators include pipeline transport ([2023 IASR, p. 117](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=117)).
# One liquid fuel price applies to all stations.
# The gas prices of generators do not include the biomethane that AEMO assumes in the gas network, which [Fuel Price Summary](fuel-price-summary.md) adds.
# `Electrification alternatives`, in the hydrogen and biomethane tables, is a sensitivity and not one of the three scenarios ([2023 IASR, p. 67](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=67)).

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

# ### Consultant scenario mapping
#
# The table is in `Gas, Liquid fuel, H2 price!G4:L7`, and its title is in `G3:L3`.

gas_liquid_fuel_h2_price_mapping = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "consultant scenario mapping";
    title_range = "G3:L3",
    note_ranges = String[],
    table_range = "G4:L7",
    header_rows = 2,
)
show_table(gas_liquid_fuel_h2_price_mapping)

# ### Gas powered generation fuel costs (\$/GJ, real July 2023 dollars) — Step Change
#
# The table is in `Gas, Liquid fuel, H2 price!B10:AI59`, its title is in `B9`, and its notes are in `B2:B4` and `B7:E7`.

gas_liquid_fuel_h2_price_gas_powered_generation_step_change = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Gas powered generation fuel costs (\\\$/GJ, real July 2023 dollars) — Step Change";
    title_range = "B9:B9",
    note_ranges = ["B2:B4", "B7:E7"],
    table_range = "B10:AI59",
)
show_table(gas_liquid_fuel_h2_price_gas_powered_generation_step_change)

# ### Gas powered generation fuel costs (\$/GJ, real July 2023 dollars) — Progressive Change
#
# The table is in `Gas, Liquid fuel, H2 price!B62:AI111`, its title is in `B61`, and its notes are in `B2:B4` and `B7:E7`.

gas_liquid_fuel_h2_price_gas_powered_generation_progressive_change = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Gas powered generation fuel costs (\\\$/GJ, real July 2023 dollars) — Progressive Change";
    title_range = "B61:B61",
    note_ranges = ["B2:B4", "B7:E7"],
    table_range = "B62:AI111",
)
show_table(gas_liquid_fuel_h2_price_gas_powered_generation_progressive_change)

# ### Gas powered generation fuel costs (\$/GJ, real July 2023 dollars) — Green Energy Exports
#
# The table is in `Gas, Liquid fuel, H2 price!B114:AI163`, its title is in `B113`, and its notes are in `B2:B4` and `B7:E7`.

gas_liquid_fuel_h2_price_gas_powered_generation_green_energy_exports = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Gas powered generation fuel costs (\\\$/GJ, real July 2023 dollars) — Green Energy Exports";
    title_range = "B113:B113",
    note_ranges = ["B2:B4", "B7:E7"],
    table_range = "B114:AI163",
)
show_table(gas_liquid_fuel_h2_price_gas_powered_generation_green_energy_exports)

# ### Industrial fuel costs (\$/GJ, real July 2023 dollars) — Step Change
#
# The table is in `Gas, Liquid fuel, H2 price!B171:AI177`, its title is in `B170`, and its notes are in `B2:B4` and `B167:B168`.

gas_liquid_fuel_h2_price_industrial_step_change = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Industrial fuel costs (\\\$/GJ, real July 2023 dollars) — Step Change";
    title_range = "B170:B170",
    note_ranges = ["B2:B4", "B167:B168"],
    table_range = "B171:AI177",
)
show_table(gas_liquid_fuel_h2_price_industrial_step_change)

# ### Industrial fuel costs (\$/GJ, real July 2023 dollars) — Progressive Change
#
# The table is in `Gas, Liquid fuel, H2 price!B180:AI186`, its title is in `B179`, and its notes are in `B2:B4` and `B167:B168`.

gas_liquid_fuel_h2_price_industrial_progressive_change = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Industrial fuel costs (\\\$/GJ, real July 2023 dollars) — Progressive Change";
    title_range = "B179:B179",
    note_ranges = ["B2:B4", "B167:B168"],
    table_range = "B180:AI186",
)
show_table(gas_liquid_fuel_h2_price_industrial_progressive_change)

# ### Industrial fuel costs (\$/GJ, real July 2023 dollars) — Green Energy Exports
#
# The table is in `Gas, Liquid fuel, H2 price!B189:AI195`, its title is in `B188`, and its notes are in `B2:B4` and `B167:B168`.

gas_liquid_fuel_h2_price_industrial_green_energy_exports = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Industrial fuel costs (\\\$/GJ, real July 2023 dollars) — Green Energy Exports";
    title_range = "B188:B188",
    note_ranges = ["B2:B4", "B167:B168"],
    table_range = "B189:AI195",
)
show_table(gas_liquid_fuel_h2_price_industrial_green_energy_exports)

# ### Liquid fuel price (\$/GJ, real 2023 dollars) — All modelling scenarios
#
# The table is in `Gas, Liquid fuel, H2 price!B203:AI207`, its title is in `B202`, and its notes are in `B199:B200`.

gas_liquid_fuel_h2_price_liquid_fuel_all_modelling_scenarios = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Liquid fuel price (\\\$/GJ, real 2023 dollars) — All modelling scenarios";
    title_range = "B202:B202",
    note_ranges = ["B199:B200"],
    table_range = "B203:AI207",
)
show_table(gas_liquid_fuel_h2_price_liquid_fuel_all_modelling_scenarios)

# ### Hydrogen price (\$/GJ, real 2023 dollars)
#
# The table is in `Gas, Liquid fuel, H2 price!B214:AI218`, its title is in `B211`, and its notes are in `B212`.

gas_liquid_fuel_h2_price_hydrogen_price = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Hydrogen price (\\\$/GJ, real 2023 dollars)";
    title_range = "B211:B211",
    note_ranges = ["B212:B212"],
    table_range = "B214:AI218",
)
show_table(gas_liquid_fuel_h2_price_hydrogen_price)

# ### Biomethane price (\$/GJ, real 2023 dollars)
#
# The table is in `Gas, Liquid fuel, H2 price!B224:AI228`, its title is in `B221`, and its notes are in `B222`.

gas_liquid_fuel_h2_price_biomethane_price = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Biomethane price (\\\$/GJ, real 2023 dollars)";
    title_range = "B221:B221",
    note_ranges = ["B222:B222"],
    table_range = "B224:AI228",
)
show_table(gas_liquid_fuel_h2_price_biomethane_price)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
