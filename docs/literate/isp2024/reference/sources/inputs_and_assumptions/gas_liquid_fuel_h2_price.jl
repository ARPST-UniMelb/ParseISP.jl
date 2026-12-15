#src # NOTE: Purpose: Identify the source selection and meaning of the Gas, Liquid fuel, H2 price worksheet.
# # 2024 ISP: Gas, Liquid fuel, H2 price
#
# ## What this is
#
# `Gas, Liquid fuel, H2 price`. Fuel price for each gas and liquid fuel generator.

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

# ### Gas-price description
#
# Text source ranges: title `Gas, Liquid fuel, H2 price!B2:B2`; notes `Gas, Liquid fuel, H2 price!B3:E4`.

gas_liquid_fuel_h2_price_description_title =
    read_source_range("Gas, Liquid fuel, H2 price", "B2:B2");
gas_liquid_fuel_h2_price_description_notes = [
    read_source_range("Gas, Liquid fuel, H2 price", cell_range) for cell_range in ["B3:E4"]
];

# ### Consultant scenario mapping
#
# Table set ranges: title `Gas, Liquid fuel, H2 price!G3:L3`; notes none; table `Gas, Liquid fuel, H2 price!G4:L7`.

gas_liquid_fuel_h2_price_mapping = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "consultant scenario mapping";
    title_range = "G3:L3",
    note_ranges = String[],
    table_range = "G4:L7",
    header_rows = 2,
)
show_table(gas_liquid_fuel_h2_price_mapping)

# ### Gas powered generation fuel costs
#
# Text source ranges: title `Gas, Liquid fuel, H2 price!B7:E7`; notes none.

gas_liquid_fuel_h2_price_gpg_title_title =
    read_source_range("Gas, Liquid fuel, H2 price", "B7:E7");

# ### Gas powered generation fuel costs (\$/GJ, real July 2023 dollars) — Step Change
#
# Table set ranges: title `Gas, Liquid fuel, H2 price!B9:B9`; notes `Gas, Liquid fuel, H2 price!B2:B4`, `Gas, Liquid fuel, H2 price!B7:E7`; table `Gas, Liquid fuel, H2 price!B10:AI59`.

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
# Table set ranges: title `Gas, Liquid fuel, H2 price!B61:B61`; notes `Gas, Liquid fuel, H2 price!B2:B4`, `Gas, Liquid fuel, H2 price!B7:E7`; table `Gas, Liquid fuel, H2 price!B62:AI111`.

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
# Table set ranges: title `Gas, Liquid fuel, H2 price!B113:B113`; notes `Gas, Liquid fuel, H2 price!B2:B4`, `Gas, Liquid fuel, H2 price!B7:E7`; table `Gas, Liquid fuel, H2 price!B114:AI163`.

gas_liquid_fuel_h2_price_gas_powered_generation_green_energy_exports = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Gas powered generation fuel costs (\\\$/GJ, real July 2023 dollars) — Green Energy Exports";
    title_range = "B113:B113",
    note_ranges = ["B2:B4", "B7:E7"],
    table_range = "B114:AI163",
)
show_table(gas_liquid_fuel_h2_price_gas_powered_generation_green_energy_exports)

# ### Industrial fuel costs
#
# Text source ranges: title `Gas, Liquid fuel, H2 price!B167:B167`; notes `Gas, Liquid fuel, H2 price!B168:B168`.

gas_liquid_fuel_h2_price_text_01_title =
    read_source_range("Gas, Liquid fuel, H2 price", "B167:B167");
gas_liquid_fuel_h2_price_text_01_notes = [
    read_source_range("Gas, Liquid fuel, H2 price", cell_range) for
    cell_range in ["B168:B168"]
];

# ### Industrial fuel costs (\$/GJ, real July 2023 dollars) — Step Change
#
# Table set ranges: title `Gas, Liquid fuel, H2 price!B170:B170`; notes `Gas, Liquid fuel, H2 price!B2:B4`, `Gas, Liquid fuel, H2 price!B167:B168`; table `Gas, Liquid fuel, H2 price!B171:AI177`.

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
# Table set ranges: title `Gas, Liquid fuel, H2 price!B179:B179`; notes `Gas, Liquid fuel, H2 price!B2:B4`, `Gas, Liquid fuel, H2 price!B167:B168`; table `Gas, Liquid fuel, H2 price!B180:AI186`.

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
# Table set ranges: title `Gas, Liquid fuel, H2 price!B188:B188`; notes `Gas, Liquid fuel, H2 price!B2:B4`, `Gas, Liquid fuel, H2 price!B167:B168`; table `Gas, Liquid fuel, H2 price!B189:AI195`.

gas_liquid_fuel_h2_price_industrial_green_energy_exports = parse_table_set(
    "Gas, Liquid fuel, H2 price",
    "Industrial fuel costs (\\\$/GJ, real July 2023 dollars) — Green Energy Exports";
    title_range = "B188:B188",
    note_ranges = ["B2:B4", "B167:B168"],
    table_range = "B189:AI195",
)
show_table(gas_liquid_fuel_h2_price_industrial_green_energy_exports)

# ### Liquid fuel price (\$/GJ, real 2023 dollars)
#
# Text source ranges: title `Gas, Liquid fuel, H2 price!B199:B199`; notes `Gas, Liquid fuel, H2 price!B200:B200`.

gas_liquid_fuel_h2_price_text_02_title =
    read_source_range("Gas, Liquid fuel, H2 price", "B199:B199");
gas_liquid_fuel_h2_price_text_02_notes = [
    read_source_range("Gas, Liquid fuel, H2 price", cell_range) for
    cell_range in ["B200:B200"]
];

# ### Liquid fuel price (\$/GJ, real 2023 dollars) — All modelling scenarios
#
# Table set ranges: title `Gas, Liquid fuel, H2 price!B202:B202`; notes `Gas, Liquid fuel, H2 price!B199:B200`; table `Gas, Liquid fuel, H2 price!B203:AI207`.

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
# Table set ranges: title `Gas, Liquid fuel, H2 price!B211:B211`; notes `Gas, Liquid fuel, H2 price!B212:B212`; table `Gas, Liquid fuel, H2 price!B214:AI218`.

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
# Table set ranges: title `Gas, Liquid fuel, H2 price!B221:B221`; notes `Gas, Liquid fuel, H2 price!B222:B222`; table `Gas, Liquid fuel, H2 price!B224:AI228`.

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
