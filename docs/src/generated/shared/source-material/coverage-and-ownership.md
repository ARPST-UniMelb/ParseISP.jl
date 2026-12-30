```@meta
EditURL = "../../../../literate/shared/source_material/coverage_and_ownership.jl"
```

# 2024 ISP: Sources, parameters, and mappings

The tables cover the 2024 ISP: the sources that ParseISP reads, the parameters and mappings that it adds, and the subject pages that explain them.
[2026 ISP: Source data](../../isp2026/reference/source-data.md) and [2026 ISP: Parameters and mappings](../../isp2026/reference/parameters-and-mappings.md) describe the 2026 ISP.
[Trace coverage](../../../editions/trace-coverage.md) describes the time-series traces.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())

include(joinpath(working_directory, "docs", "utils", "page_registry.jl"))
include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

coverage = ParseISPDocUtils.coverage_document(working_directory)
source_reads = ParseISPDocUtils.coverage_table(coverage, "source_read")
parameter_families = ParseISPDocUtils.coverage_table(coverage, "parameter_family")
mapping_families = ParseISPDocUtils.coverage_table(coverage, "mapping_family")
registry_path = joinpath(working_directory, "docs", "config", "page-registry.toml")
registry_pages = load_page_registry(registry_path; check_generated_outputs = false)
page_titles = Dict(page.id => page.title for page in registry_pages)

length(unique(source_reads.id)) == nrow(source_reads) ||
    error("source-read IDs must be unique")
length(unique(parameter_families.id)) == nrow(parameter_families) ||
    error("parameter-family IDs must be unique")
length(unique(mapping_families.id)) == nrow(mapping_families) ||
    error("mapping-family IDs must be unique")
all(source_reads.status .== "active") || error("the source map contains an inactive entry")
all(.!isempty.(source_reads.owner)) || error("every source selection requires a subject page")
````

```@raw html
</details>
```

## Types of source

The table counts the selections of each type.
A selection is one range, table, or file that ParseISP reads for one purpose.
The type "Excluded trace material" is AEMO's trace files, such as demand, solar, and wind, which [Trace coverage](../../../editions/trace-coverage.md) describes.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
source_classifications = combine(groupby(source_reads, :classification), nrow => :items)
sort!(source_classifications, :classification)
source_classifications.classification =
    ParseISPDocUtils.friendly_classification.(source_classifications.classification)
rename(source_classifications, ["Source type", "Selections"])
````

```@raw html
</details>
```

| Source type | Selections |
|:--|--:|
| AEMO raw source | 79 |
| Excluded trace material | 7 |
| Parsed representation | 1 |
| ParseISP-generated intermediate | 8 |
| User input | 1 |


## Selections on each page

The table counts the selections that each page covers, and a range that ParseISP reads for two purposes counts twice.
Demand-side participation has one selection for each scenario, region, and season, because the 2024 ISP worksheet has a separate block for each combination.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
source_owner_summary =
    combine(groupby(source_reads, [:owner, :classification]), nrow => :items)
sort!(source_owner_summary, [:owner, :classification])
source_owner_summary.classification =
    ParseISPDocUtils.friendly_classification.(source_owner_summary.classification)
source_owner_summary.owner =
    [get(page_titles, owner, owner) for owner in source_owner_summary.owner]
rename!(source_owner_summary, :owner => :subject_page, :classification => :source_type)
rename(source_owner_summary, ["Subject page", "Source type", "Selections"])
````

```@raw html
</details>
```

| Subject page | Source type | Selections |
|:--|:--|--:|
| 2024 ISP: Build-out defaults | User input | 1 |
| 2024 ISP: Source data | Excluded trace material | 7 |
| 2024 ISP: Sources, parameters, and mappings | Parsed representation | 1 |
| Demand-side participation | AEMO raw source | 30 |
| Electric vehicles | AEMO raw source | 9 |
| Existing generation and storage | AEMO raw source | 19 |
| Generation and storage outlook | AEMO raw source | 4 |
| Generation and storage outlook | ParseISP-generated intermediate | 8 |
| Generator operating assumptions | AEMO raw source | 5 |
| Generator reliability and retirement | AEMO raw source | 4 |
| Hydro inflows and energy constraints | AEMO raw source | 3 |
| Network and transmission assumptions | AEMO raw source | 3 |
| Renewable energy zones | AEMO raw source | 2 |


## Files that ParseISP prepares

ParseISP prepares these files from the workbooks of AEMO's generation and storage outlook, and then builds the capacity and storage schedules from them.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
auxiliary_reads = select(
    filter(:classification => ==("pisp_generated_intermediate"), source_reads),
    :artefact,
    :worksheet,
    :owner,
    :notes,
)
auxiliary_reads.owner = [get(page_titles, owner, owner) for owner in auxiliary_reads.owner]
rename!(auxiliary_reads, :artefact => :file, :owner => :subject_page)
unique!(auxiliary_reads)
rename(auxiliary_reads, ["File", "Worksheet", "Subject page", "Use"])
````

```@raw html
</details>
```

| File | Worksheet | Subject page | Use |
|:--|:--|:--|:--|
| Auxiliary/CapacityOutlook2024.parquet | CapacityOutlook | Generation and storage outlook | Capacity of solar in each subregion and financial year. |
| Auxiliary/REZCapacityOutlook2024.parquet | REZ Generation Capacity | Generation and storage outlook | Capacity of solar in each renewable energy zone. |
| Auxiliary/CapacityOutlook2024.parquet | CapacityOutlook | Generation and storage outlook | Capacity of wind in each subregion and financial year. |
| Auxiliary/REZCapacityOutlook2024.parquet | REZ Generation Capacity | Generation and storage outlook | Capacity of wind in each renewable energy zone. |
| Auxiliary/StorageCapacityOutlook2024.parquet | Storage Capacity | Generation and storage outlook | Power of coordinated customer storage. |
| Auxiliary/StorageEnergyOutlook2024.parquet | Storage Energy | Generation and storage outlook | Energy of coordinated customer storage. |


## Parameter files

The table pairs each 2024 ISP parameter file with the subject page that explains it.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
parameter_owners = select(parameter_families, :source_path, :family, :owner, :notes)
parameter_owners.owner =
    [get(page_titles, owner, owner) for owner in parameter_owners.owner]
rename!(parameter_owners, :owner => :subject_page)
rename(parameter_owners, ["Package file", "Parameter family", "Subject page", "Use"])
````

```@raw html
</details>
```

| Package file | Parameter family | Subject page | Use |
|:--|:--|:--|:--|
| src/parameters/general2024ISP.jl | scenario, geography, bus, area, source labels, and weather-year identifiers | 2024 ISP: Parameters and mappings | Package identifiers used across the 2024 ISP build. |
| src/parameters/ess2024ISP.jl | battery and pumped-hydro defaults | Existing generation and storage | Static storage records that supplement or normalise source data. |
| src/parameters/gens2024ISP.jl | generator unit, fuel-type, and trace-file mappings | Existing generation and storage | Generation identifiers and source-file naming conventions. |
| src/parameters/hydro2024ISP.jl | hydro files, constraints, weather years, dam shares, and groupings | Hydro inflows and energy constraints | Hydro source-file and allocation conventions. |
| src/parameters/vre2024ISP.jl | trace file of each named wind and solar farm | Existing generation and storage | Trace names from the generator ratings in AEMO's PLEXOS models. |
| src/parameters/reftrace2024ISP.jl | historical year of each financial year in reference trace 4006 | 2024 ISP: Parameters and mappings | Sequence from Table 1 of the 2024 ISP PLEXOS Model Instructions. |
| src/parameters/buildout2024ISP.jl | generator and storage build-out templates | 2024 ISP: Build-out defaults | Complete default records used when a user requests optional build-outs. |


## Mappings and default values

The table lists the mappings, such as EV scenario names to scenario IDs, and the default values, such as the inertia of each technology, that ParseISP uses for the 2024 ISP.
Most of them have one of two source types:

- **ParseISP package convention:** ParseISP defines the names or values.
- **Parsed representation:** a build creates the mapping from the source files.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
mapping_owners = select(mapping_families, :family, :classification, :owner, :source_path)
mapping_owners.classification =
    ParseISPDocUtils.friendly_classification.(mapping_owners.classification)
mapping_owners.owner = [get(page_titles, owner, owner) for owner in mapping_owners.owner]
rename!(mapping_owners, :classification => :source_type, :owner => :subject_page)
rename(mapping_owners, ["Mapping", "Source type", "Subject page", "Package file"])
````

```@raw html
</details>
```

| Mapping | Source type | Subject page | Package file |
|:--|:--|:--|:--|
| fixed source-download keys and metadata | ParseISP package convention | 2024 ISP: Source data | src/scrappers/ParseISP-scrapper-2024files.jl |
| user build-out technology labels | ParseISP package convention | 2024 ISP: Build-out defaults | src/parameters/buildout2024ISP.jl |
| battery duration labels | ParseISP package convention | 2024 ISP: Build-out defaults | src/parsers/ParseISP-2024buildout.jl |
| month labels to calendar months | Parsed representation | Hydro inflows and energy constraints | src/parsers/ParseISP-2024hydro.jl |
| named interconnector reliability rows | Parsed representation | Network and transmission assumptions | src/parsers/ParseISP-2024network.jl |
| month labels to calendar months | Parsed representation | Existing generation and storage | src/parsers/ParseISP-2024hydro.jl |
| generator-unit aliases | ParseISP package convention | Existing generation and storage | src/parsers/ParseISP-2024generation.jl |
| technology emissions fallbacks | ParseISP package convention | Existing generation and storage | src/parsers/ParseISP-2024generation.jl |
| technology cost-curve slopes | ParseISP package convention | Existing generation and storage | src/parsers/ParseISP-output-generator.jl |
| technology inertia constants | ParseISP package convention | Existing generation and storage | src/parsers/ParseISP-output-generator.jl |
| scenario to candidate development path for solar | ParseISP package convention | Renewable energy zones | src/parsers/ParseISP-2024vre.jl |
| scenario to candidate development path for wind | ParseISP package convention | Renewable energy zones | src/parsers/ParseISP-2024vre.jl |
| DSP price-band identifiers | ParseISP package convention | Demand-side participation | src/parsers/ParseISP-2024demand.jl |
| DSP ranges by scenario, region, and season | ParseISP package convention | Demand-side participation | src/source_specs/ParseISP-2024demand.jl |
| inflow files to generator groups | Parsed representation | Hydro inflows and energy constraints | src/parsers/ParseISP-2024hydroschedule.jl |
| hydro scheme groups | ParseISP package convention | Hydro inflows and energy constraints | src/parsers/ParseISP-2024hydroschedule.jl |
| EV number worksheet to output field | ParseISP package convention | Electric vehicles | src/parsers/ParseISP-2024ev.jl |
| EV state name to NEM code | ParseISP package convention | Electric vehicles | src/parsers/ParseISP-2024ev.jl |
| EV scenario name to package ID | ParseISP package convention | Electric vehicles | src/parsers/ParseISP-2024ev.jl |
| EV vehicle types to demand categories | ParseISP package convention | Electric vehicles | src/parsers/ParseISP-2024ev.jl |
| output table aliases | ParseISP package convention | 2024 ISP: Output tables | src/utils/writing/ParseISPutils-writing.jl |
| schema declarations to Julia types | ParseISP package convention | 2024 ISP: Output tables | src/utils/mappers/ParseISPutils-mappers.jl |
| scenario IDs to optional build-out names | User input | 2024 ISP: Build-out defaults | src/parsers/ParseISP-2024buildout.jl |
| solar source rows to generated IDs | Parsed representation | Existing generation and storage | src/parsers/ParseISP-2024vre.jl |
| solar source names to trace names | Parsed representation | Existing generation and storage | src/parsers/ParseISP-2024vre.jl |
| wind source rows to generated IDs | Parsed representation | Existing generation and storage | src/parsers/ParseISP-2024vre.jl |
| storage source rows to generated IDs | Parsed representation | Existing generation and storage | src/parsers/ParseISP-2024storage.jl |
| hydro generator IDs to row numbers | Parsed representation | Hydro inflows and energy constraints | src/parsers/ParseISP-2024hydroschedule.jl |
| bus IDs to demand records | Parsed representation | Demand and distributed resources | src/parsers/ParseISP-output-der.jl |
| EV worksheet tables by source name | Parsed representation | Electric vehicles | src/parsers/ParseISP-2024ev.jl |
| EV output tables by vehicle number field | Parsed representation | Electric vehicles | src/parsers/ParseISP-2024ev.jl |
| bus names to bus IDs | Parsed representation | Electric vehicles | src/parsers/ParseISP-2024ev.jl |
| bus IDs to demand records | Parsed representation | Electric vehicles | src/parsers/ParseISP-2024ev.jl |
| demand and DER relationship lookups | Parsed representation | Electric vehicles | src/parsers/ParseISP-2024ev.jl |
| trace years to processed trace tables | Excluded trace material | 2024 ISP: Source data | src/scrappers/ParseISP-scrapper-build.jl |
