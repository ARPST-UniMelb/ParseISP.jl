```@meta
EditURL = "../../../../literate/isp2024/tutorials/reading_workbook_tables.jl"
```

# 2024 ISP: Reading inputs workbook tables

`ParseISP.read_isp2024_inputs_workbook` opens the 2024 ISP Inputs and Assumptions workbook once and reads each table ParseISP knows into memory. This page lists the tables, reads one, finds its source spec, and turns it into a `DataFrame`.

````julia
using ParseISP
using DataFrames
P = ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")
````

## Open the workbook

`path` is the downloaded `2024-isp-inputs-and-assumptions-workbook.xlsx`, by default in `data/ISP24/pisp-downloads/`.

````julia
path = joinpath(download_root, "2024-isp-inputs-and-assumptions-workbook.xlsx")
wb = P.read_isp2024_inputs_workbook(path)
````

## List the tables

`wb.tables` maps each source id to one table. By default the reader keeps only the tables a ParseISP builder uses. `tables = :all` also reads the tables that are catalogued for documentation only.

````julia
ids = sort!(collect(keys(wb.tables)))
length(ids)
````

````
73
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

`wb[id]` returns a `NamedTuple` with three parts. `cells` holds the cell values, `title` holds the title text from the workbook, and `notes` holds associated workbook text: notes, footnotes, sources, qualifications and contextual headings such as scenario or section labels. Notes may include the table's own year headers to interpret an annotation; the source spec's description states the column relationship. Note strings omit empty cells and do not preserve their positions. An unknown id throws an error that suggests `tables = :all`.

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

`P.source_spec(id, edition)` returns the spec that tells the reader where the table is. All spec fields are written in ParseISP's source, not read from the workbook. `description` is a label that ParseISP writes. `t.title` is AEMO's own wording.

````julia
edition = 2024
spec = P.source_spec(id, edition)
````

`dump` prints every field of the spec. This 2024 ISP spec lists no expected `columns`.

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

`consumer` names the ParseISP reader that uses the table. It is `nothing` for a table that is catalogued for documentation only.

## Get a DataFrame

`P.read_xlsx_with_header` takes the first row of `cells` as the column names.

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
