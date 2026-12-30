```@meta
EditURL = "../../../../literate/isp2026/tutorials/reading_workbook_tables.jl"
```

# 2026 ISP: Reading inputs workbook tables

`ParseISP.read_isp2026_inputs_workbook` opens the 2026 ISP Inputs and Assumptions workbook once and reads tables from it into memory.
The function needs only the workbook, not a dataset build.

````julia
using ParseISP
using DataFrames
P = ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
````

## Open the workbook

`path` is the downloaded `2026-isp-inputs-and-assumptions-workbook.xlsm`.
The call in [Starter build](../../../editions/isp2026-tutorials.md#Starter-build) downloads it to `download_root`, and `ParseISP.download_assets(ISP26(); outdir = download_root)` does so without a build.

````julia
path = joinpath(download_root, "2026-isp-inputs-and-assumptions-workbook.xlsm")
wb = P.read_isp2026_inputs_workbook(path)
````

## List the tables

Each table has an ID, such as `:generator_maximum_capacity`.
By default, `wb.tables` contains only the tables that a ParseISP build uses.
To also read the tables that ParseISP documents but does not use, pass `tables = :all`.
[Source data](../reference/source-data.md#Inputs-and-assumptions-workbook) lists the worksheet and cell range of each table by ID.

````julia
ids = sort!(collect(keys(wb.tables)))
length(ids)
````

````
75
````

````julia
foreach(id -> println(repr(id)), ids)
````

````
:auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load
:auxiliary_new_entrant_auxiliary_load
:battery_storage_properties
:coal_minimum_stable_level
:data_centre_forecasts_data_centre_demand_accelerated_transition
:data_centre_forecasts_data_centre_demand_slower_growth
:data_centre_forecasts_data_centre_demand_step_change
:dsp_assumptions
:existing_pumped_hydro_storage_properties
:flow_path_augmentation_options
:gas_system_properties_gas_pipelines
:gas_system_properties_gas_processing_facilities
:gas_system_properties_gas_production_costs
:gas_system_properties_gas_reserves_and_resources_by_basin
:gas_system_properties_gas_storage_facilities
:gas_system_properties_pipeline_transmission_tariffs
:generator_emissions_intensity
:generator_fixed_opex
:generator_fuel_price
:generator_heat_rates
:generator_max_ramp_rates
:generator_maximum_capacity
:generator_reliability_long_duration
:generator_reliability_new_entrants
:generator_reliability_outage_rates
:generator_retirement
:generator_seasonal_ratings
:generator_variable_opex
:gpg_biomethane_emissions_factor
:gpg_minimum_stable_level
:hydro_inflow_barron_gorge
:hydro_inflow_blowering
:hydro_inflow_dartmouth
:hydro_inflow_eildon
:hydro_inflow_hume
:hydro_inflow_kareeya
:hydro_inflow_snowy_net
:hydro_inflow_tasmania
:hydrogen_demand_domestic_hydrogen_demand
:hydrogen_demand_export_and_commod_electricity_demand_for_green_steel
:hydrogen_demand_export_and_commod_hydrogen_demand_for_green_commodities
:hydrogen_monthly_profiles_hydrogen_monthly_consumption_profiles
:isp2026_ev_subregional_energy
:isp2026_ev_subregional_uptake
:isp2026_ev_v2g_capacity
:isp2026_ev_v2g_depth
:isp2026_fcev_subregional_uptake
:lead_time_and_project_life
:network_capability
:network_capability_committed_projects
:network_capability_uplift
:network_representation_regional_reference_nodes
:network_representation_sub_regional_flow_path_representation
:new_entrant_emissions_intensity
:new_entrant_fixed_opex
:new_entrant_fuel_price
:new_entrant_heat_rates
:new_entrant_locational_cost_factors
:new_entrant_maximum_capacity
:new_entrant_pumped_hydro_storage_properties
:new_entrant_variable_opex
:new_generator_max_ramp_rates
:new_gpg_minimum_stable_level
:other_hydrogen_assumptions_electrolyser_balance_of_plant
:other_hydrogen_assumptions_electrolyser_electricity_consumption_rate
:renewable_energy_zones
:rooftop_pv_capacity
:rooftop_pv_energy
:seasonal_ratings
:seasonal_ratings_new_generation_technology_seasonal_ratings
:summary_mapping_cer
:summary_mapping_named_assets
:summary_mapping_new_entrant_assets
:summary_mapping_new_entrant_electrolysers
:transmission_reliability

````

## Read one table

`wb[id]` returns a `NamedTuple` with three parts:

- `cells` contains the values of the table.
- `title` contains AEMO's title of the table.
- `notes` contains the text around the table, such as footnotes, sources, and scenario labels.

`notes` does not show which column each note came from.
When `notes` includes the year headers of the table, the `description` in the [source spec](#Find-the-source-spec) says which columns they refer to.

AEMO's notes explain what the values mean, so it helps to read them first.
The notes below, for example, say that these capacities are for calculating operational costs, and that the seasonal ratings give the limits for dispatch.

````julia
id = :generator_maximum_capacity
t = wb[id]
keys(t)
````

````
(:cells, :title, :notes)
````

````julia
println(t.title)
````

````
Existing, Committed, Anticipated, and Additional generators

````

````julia
foreach(println, t.notes)
````

````
Generator nameplate capacity
The maximum capacities of each existing and committed generating unit are based on January 2026 Generation Information. These values describe the nameplate capacity for the purpose of calculating operational costs.
The operation/dispatch generation limits for each power station are provided by the seasonal ratings, not the below nameplate capacities.
https://www.aemo.com.au/Electricity/National-Electricity-Market-NEM/Planning-and-forecasting/Generation-information
If there no indicative commissioning date is given from either the Generation Information update, project website, or policy websites, a default start date of 1 July 2027 is assumed.
Notes:
1. This table shows the current maximum capacities as of January 2026 Generation Information.
2. Commissioning dates for committed projects are based on Generation Information updates from the January 2026 release. For anticipated and publicly announced projects, commissioning dates are indicative only. Where no specific information is available, dates are sourced from project or policy websites. If no information can be identified, a default commissioning date of 1 July 2027 is applied.
3. For modelling runs where MarinusLink is built, certain generator capacities are adjusted upwards in Tasmania: 100 MW across the west coast, 150 MW for Tarraleah and 90 MW capacity for Gordon.
a) This is made available through upgrading assets and adapting hydropower operations to take advantage of the ‘head effect’ (the extra capacity and efficiency of generation when there is a greater altitude difference between the top of the storage and the power station).
b) This also includes 50 MW non scheduled generation. Source: Battery of the Nation - Unlocking Tasmania’s energy capacity.
4. For existing, committed and anticipated batteries, energy capacity provided here is before accounting for batttery degradation.
5. Generators and storages with the status of 'Additional policy-supported project' are not included in the Generation Information as an Existing, Committed, or Anticipated project. However, except for those just having NSW REZ Acess Rights, they are included in AEMO's modelling under the following policy frameworks:
a) 2020 amendment to the National Electricity (Victoria) Act 2005 (NEVA).
b) Victorian Renewable Energy Target auction (VRET2)
c) New South Wales Long-Term Energy Service Agreements (LTESAs)
e) Capacity Investment Scheme (CIS)
f) ARENA Large Scale Storage Funding Round
6. Additional policy-supported projects that only have NSW REZ Acess Rights are not included in the modelling.

````

````julia
size(t.cells)
````

````
(727, 9)
````

## Find the source spec

`P.source_spec(id, edition)` returns the source spec of a table, which gives its worksheet and cell range, so you can find the table in the workbook.
`description` is ParseISP's label for the table, and `t.title` is AEMO's own wording.

````julia
edition = 2026
spec = P.source_spec(id, edition)
````

`dump` prints every field of the spec, including the expected `columns`.

````julia
dump(spec)
````

````
ParseISP.XlsxSourceSpec
  id: Symbol generator_maximum_capacity
  edition: Int64 2026
  workbook: String "2026-isp-inputs-and-assumptions-workbook.xlsm"
  worksheet: String "Maximum capacity"
  cell_range: String "B10:J736"
  title_range: String "B9:J9"
  note_ranges: Array{String}((2,))
    1: String "B2:B6"
    2: String "B737:J750"
  description: String "Maximum capacity, Generator nameplate capacity — Existing, Committed, Anticipated, and Additional generators (nameplate capacity, MW; storage energy capacity, MWh; for operational-cost calculations)"
  columns: Array{ParseISP.ColumnSpec}((9,))
    1: ParseISP.ColumnSpec
      name: String "IASR ID"
      required: Bool true
      data_type: Nothing nothing
      unit: Nothing nothing
      description: String ""
    2: ParseISP.ColumnSpec
      name: String "Power Station"
      required: Bool true
      data_type: Nothing nothing
      unit: Nothing nothing
      description: String ""
    3: ParseISP.ColumnSpec
      name: String "Status5"
      required: Bool true
      data_type: Nothing nothing
      unit: Nothing nothing
      description: String ""
    4: ParseISP.ColumnSpec
      name: String "Technology"
      required: Bool true
      data_type: Nothing nothing
      unit: Nothing nothing
      description: String ""
    5: ParseISP.ColumnSpec
      name: String "Region"
      required: Bool true
      data_type: Nothing nothing
      unit: Nothing nothing
      description: String ""
    6: ParseISP.ColumnSpec
      name: String "Installed capacity (MW)"
      required: Bool true
      data_type: Nothing nothing
      unit: Nothing nothing
      description: String ""
    7: ParseISP.ColumnSpec
      name: String "Storage Capacity (MWh)"
      required: Bool true
      data_type: Nothing nothing
      unit: Nothing nothing
      description: String ""
    8: ParseISP.ColumnSpec
      name: String "Commissioning date"
      required: Bool true
      data_type: Nothing nothing
      unit: Nothing nothing
      description: String ""
    9: ParseISP.ColumnSpec
      name: String "Policy"
      required: Bool true
      data_type: Nothing nothing
      unit: Nothing nothing
      description: String ""
  source_family: Symbol generation
  consumer: Symbol read_isp2026_generator_maximum_capacity

````

````julia
println(spec.description)
````

````
Maximum capacity, Generator nameplate capacity — Existing, Committed, Anticipated, and Additional generators (nameplate capacity, MW; storage energy capacity, MWh; for operational-cost calculations)

````

`consumer` names the part of ParseISP that uses the table.
It is `nothing` for a table that ParseISP documents but does not use.

## Get a DataFrame

`P.read_xlsx_with_header` uses the first row of `cells` as the column names.

````julia
df = P.read_xlsx_with_header(wb, spec)
first(df, 5)
````

| IASR ID | Power Station | Status5 | Technology | Region | Installed capacity (MW) | Storage Capacity (MWh) | Commissioning date | Policy |
|:--|:--|:--|:--|:--|--:|:--|:--|:--|
| BW01 | Bayswater | Existing | Steam Sub Critical | NSW | 660 | missing | missing | missing |
| BW02 | Bayswater | Existing | Steam Sub Critical | NSW | 685 | missing | missing | missing |
| BW03 | Bayswater | Existing | Steam Sub Critical | NSW | 685 | missing | missing | missing |
| BW04 | Bayswater | Existing | Steam Sub Critical | NSW | 685 | missing | missing | missing |
| CALL_B_1 | Callide B | Existing | Steam Sub Critical | QLD | 350 | missing | missing | missing |
