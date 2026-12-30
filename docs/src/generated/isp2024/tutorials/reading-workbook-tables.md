```@meta
EditURL = "../../../../literate/isp2024/tutorials/reading_workbook_tables.jl"
```

# 2024 ISP: Reading inputs workbook tables

`ParseISP.read_isp2024_inputs_workbook` opens the 2024 ISP Inputs and Assumptions workbook once and reads tables from it into memory.
The function needs only the workbook, not a dataset build.

````julia
using ParseISP
using DataFrames
P = ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")
````

## Open the workbook

`path` is the downloaded `2024-isp-inputs-and-assumptions-workbook.xlsx`.
The call in [Build workflow](../../../editions/isp2024.md#Build-workflow) downloads it to `download_root`, and `ParseISP.download_assets(ISP24(); outdir = download_root)` does so without a build.

````julia
path = joinpath(download_root, "2024-isp-inputs-and-assumptions-workbook.xlsx")
wb = P.read_isp2024_inputs_workbook(path)
````

## List the tables

Each table has an ID, such as `:maximum_capacity_additional`.
By default, `wb.tables` contains only the tables that a ParseISP build uses.
To also read the tables that ParseISP documents but does not use, pass `tables = :all`.
[Source data](../reference/source-data.md#Inputs-and-assumptions-workbook) lists the worksheet and cell range of each table, with its ID written as words, such as `Maximum Capacity Additional`.

````julia
ids = sort!(collect(keys(wb.tables)))
length(ids)
````

````
76
````

````julia
foreach(id -> println(repr(id)), ids)
````

````
:additional_generator_summary
:anticipated_generator_maximum_capacity
:anticipated_generator_summary
:bess_maximum_capacity
:bess_storage_properties
:ccgt_unit_maximum_capacity
:coal_minimum_stable_generation
:committed_generator_maximum_capacity
:committed_generator_summary
:committed_generators
:dsp_green_energy_exports_nsw_summer
:dsp_green_energy_exports_nsw_winter
:dsp_green_energy_exports_qld_summer
:dsp_green_energy_exports_qld_winter
:dsp_green_energy_exports_sa_summer
:dsp_green_energy_exports_sa_winter
:dsp_green_energy_exports_tas_summer
:dsp_green_energy_exports_tas_winter
:dsp_green_energy_exports_vic_summer
:dsp_green_energy_exports_vic_winter
:dsp_progressive_change_nsw_summer
:dsp_progressive_change_nsw_winter
:dsp_progressive_change_qld_summer
:dsp_progressive_change_qld_winter
:dsp_progressive_change_sa_summer
:dsp_progressive_change_sa_winter
:dsp_progressive_change_tas_summer
:dsp_progressive_change_tas_winter
:dsp_progressive_change_vic_summer
:dsp_progressive_change_vic_winter
:dsp_step_change_nsw_summer
:dsp_step_change_nsw_winter
:dsp_step_change_qld_summer
:dsp_step_change_qld_winter
:dsp_step_change_sa_summer
:dsp_step_change_sa_winter
:dsp_step_change_tas_summer
:dsp_step_change_tas_winter
:dsp_step_change_vic_summer
:dsp_step_change_vic_winter
:ev_subregional_demand_allocation
:existing_generator_maximum_capacity
:existing_generator_reliability
:existing_generator_summary
:existing_generators
:flow_path_augmentation_options
:generator_emissions_intensity
:generator_maximum_ramp_rates
:generator_minimum_up_down_times
:generator_retirements
:gpg_min_stable_level_new_entrant_minimum_stable_levels
:gpg_minimum_stable_generation
:hydro_climate_factor_median_north_queensland
:hydro_climate_factor_median_south_qld_nsw_vic
:hydro_climate_factor_median_tasmania
:hydro_scheme_inflows
:max_ramp_rates_new_entrant_maximum_ramp_rates
:maximum_capacity_additional
:maximum_capacity_new_technologies
:network_capability
:network_capability_committed_and_anticipated_project_timing
:network_capability_notional_transfer_capability_uplift
:network_representation_regional_reference_nodes
:network_representation_sub_regional_flow_path_representation
:new_entrant_data_summary_generators
:new_generator_reliability
:pumped_storage_properties
:renewable_energy_zones
:seasonal_ratings_additional_projects
:seasonal_ratings_anticipated_projects
:seasonal_ratings_committed_generators
:seasonal_ratings_existing_committed_and_anticipated_batteries
:seasonal_ratings_existing_generators
:seasonal_ratings_new_generation_technologies
:summary_mapping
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
The notes below, for example, say that these projects are not in AEMO's February 2024 Generation Information as existing, committed, or anticipated projects, and that AEMO includes them in its modelling under policy frameworks.

````julia
id = :maximum_capacity_additional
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
Additional projects 5

````

````julia
foreach(println, t.notes)
````

````
Generator nameplate capacity
5. These projects are not included in the February 2024 Generation Information as an Existing, Committed, or Anticipated project. However they are included in AEMO's modelling under the following policy frameworks:
a) 2020 amendment to the National Electricity (Victoria) Act 2005 (NEVA).
b) Victorian Renewable Energy Target auction (VRET2)
c) New South Wales Long-Term Energy Service Agreements (LTESAs)
d) Queensland Energy and Jobs Plan
e) South Australia – Hydrogen Jobs Plan
f) Kogan Gas is assumed to be hydrogen based gas turbines that can accomodate 100% H2
g) Capacity Investment Scheme (CIS)

````

````julia
size(t.cells)
````

````
(14, 6)
````

## Find the source spec

`P.source_spec(id, edition)` returns the source spec of a table, which gives its worksheet and cell range, so you can find the table in the workbook.
`description` is ParseISP's label for the table, and `t.title` is AEMO's own wording.

````julia
edition = 2024
spec = P.source_spec(id, edition)
````

`dump` prints every field of the spec.

````julia
dump(spec)
````

````
ParseISP.XlsxSourceSpec
  id: Symbol maximum_capacity_additional
  edition: Int64 2024
  workbook: String "2024-isp-inputs-and-assumptions-workbook.xlsx"
  worksheet: String "Maximum capacity"
  cell_range: String "W8:AB21"
  title_range: String "W7:AB7"
  note_ranges: Array{String}((2,))
    1: String "B2:B2"
    2: String "W22:AB22"
  description: String "Maximum capacity, Generator nameplate capacity — Additional projects"
  columns: Array{ParseISP.ColumnSpec}((0,))
  source_family: Symbol inputs_and_assumptions
  consumer: Symbol additional_storage_assets

````

````julia
println(spec.description)
````

````
Maximum capacity, Generator nameplate capacity — Additional projects

````

`consumer` names the part of ParseISP that uses the table.
It is `nothing` for a table that ParseISP documents but does not use.

## Get a DataFrame

`P.read_xlsx_with_header` uses the first row of `cells` as the column names.

````julia
df = P.read_xlsx_with_header(wb, spec)
first(df, 5)
````

| Policy | Project | Region | Installed capacity (MW) | Energy (MWh) | Indicative commissioning date |
|:--|:--|:--|--:|--:|:--|
| LTESA Round 1 | Coppabella Wind Farm | NSW | 289.8 | missing | 2025-07-01 |
| VRET2 | Derby Solar Project BESS | VIC | 85 | 100 | 2025-07-01 |
| VRET2 | Fulham Solar Farm BESS | VIC | 64.8 | 116 | 2025-07-01 |
| VRET2 | Fulham Solar Farm | VIC | 100.8 | missing | 2025-07-01 |
| LTESA Round 1 | Goulburn River BESS | NSW | 49 | 392 | 2025-07-01 |
