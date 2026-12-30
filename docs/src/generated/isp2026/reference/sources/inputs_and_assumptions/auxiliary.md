```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/auxiliary.jl"
```

# 2026 ISP: Auxiliary

## What this is

The `Auxiliary` worksheet gives the auxiliary load of each generator, which is the electricity that a power station uses on site.
The rates are a percentage of the electricity generated, and [Generator auxiliary load](../../output-tables.md#Generator-auxiliary-load) shows how to calculate the power that is left to meet demand.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using ParseISP

````

```@raw html
</details>
```

## How it is read

### Existing, committed, anticipated, and additional generators auxiliary load (% of generation)

The table is in `Auxiliary!B6:E732`, its title is in `B5:E5`, and its notes are in `B3` and `B733:E736`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load =
    parse_table_set(
        "Auxiliary",
        "Existing, committed, anticipated, and additional generators auxiliary load (% of generation)";
        title_range = "B5:E5",
        note_ranges = ["B3:B3", "B733:E736"],
        table_range = "B6:E732",
    )
show_table(
    auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load,
)
````

```@raw html
</details>
```

Existing, committed, anticipated, and additional generators auxiliary load (% of generation): 726 rows × 4 columns [Auxiliary!B6:E732] (showing first 10 of 726 rows)

| IASR ID | Power Station | Technology | Auxiliary load (% of generation) |
|:--|:--|:--|--:|
| BW01 | Bayswater | Steam Sub Critical | 5.7918 |
| BW02 | Bayswater | Steam Sub Critical | 5.7918 |
| BW03 | Bayswater | Steam Sub Critical | 5.7918 |
| BW04 | Bayswater | Steam Sub Critical | 5.7918 |
| CALL_B_1 | Callide B | Steam Sub Critical | 6.671 |
| CALL_B_2 | Callide B | Steam Sub Critical | 6.671 |
| CPP_3 | Callide C | Steam Super Critical | 6.671 |
| CPP_4 | Callide C | Steam Super Critical | 6.671 |
| ER01 | Eraring | Steam Sub Critical | 5.7918 |
| ER02 | Eraring | Steam Sub Critical | 5.7918 |


> "Auxiliary load values are averaged by technology and then applied uniformly across all assets of the same technology." (`Auxiliary!B734`)

The next table gives the range of these rates by technology.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rates = ParseISP.read_isp2026_generator_auxiliary_load(
    ParseISP.read_isp2026_inputs_workbook(workbook_path),
)
RATE = "Auxiliary load (% of generation)"
rate_range = combine(
    groupby(dropmissing(rates, ["Technology", RATE]), "Technology"),
    nrow => "Units",
    RATE => (values -> round(minimum(values); digits = 2)) => "Lowest (%)",
    RATE => (values -> round(maximum(values); digits = 2)) => "Highest (%)",
)
rate_range
````

```@raw html
</details>
```

| Technology | Units | Lowest (%) | Highest (%) |
|:--|--:|--:|--:|
| Steam Sub Critical | 38 | 5.79 | 8.37 |
| Steam Super Critical | 6 | 6.67 | 6.67 |
| Reciprocating engine | 18 | 0.77 | 1.0 |
| OCGT (small GT) | 71 | 0.77 | 0.82 |
| OCGT (large GT) | 24 | 0.82 | 0.82 |
| CCGT - Gas Turbine | 10 | 1.84 | 1.84 |
| CCGT - Steam Turbine | 11 | 1.84 | 5.0 |
| CCGT | 3 | 1.84 | 1.84 |
| Hydro | 99 | 0.65 | 0.65 |
| Pumped Hydro (48hrs storage) | 4 | 0.65 | 0.65 |
| Pumped Hydro (10hrs storage) | 5 | 0.54 | 0.65 |
| Large scale Solar PV | 162 | 0.37 | 0.37 |
| Wind | 114 | 0.89 | 0.89 |
| Biomass | 2 | 5.0 | 5.0 |
| Pumped Hydro (1wk storage) | 6 | 0.54 | 0.54 |
| Battery storage (1hr storage) | 14 | 1.75 | 1.75 |
| Battery storage (2hrs storage) | 81 | 1.75 | 1.75 |
| Battery storage (4hrs storage) | 46 | 1.75 | 1.75 |
| Battery storage (8hrs storage) | 11 | 1.75 | 1.75 |
| Pumped Hydro (24hrs storage) | 1 | 0.54 | 0.54 |


The rates differ within five technologies, although the note says that they are uniform.
`Steam Sub Critical` units, for example, have 5.79% in NSW, 6.67% in QLD, and 8.37% in VIC.

### New entrant auxiliary load

[Battery auxiliary load](storage-properties.md#Battery-auxiliary-load) explains how AEMO uses the rates of batteries.
AEMO's PLEXOS models give electrolysers no auxiliary load, so the 5% of `Alkaline Electrolyser` is not an additional load ([Electrolysers and arc furnaces](../../../../../editions/output-data-model.md#Electrolysers-and-arc-furnaces)).

The table is in `Auxiliary!G6:H27`, its title is in `G5:H5`, and its notes are in `B3` and `G28:H29`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
auxiliary_new_entrant_auxiliary_load = parse_table_set(
    "Auxiliary",
    "New entrant auxiliary load";
    title_range = "G5:H5",
    note_ranges = ["B3:B3", "G28:H29"],
    table_range = "G6:H27",
)
show_table(auxiliary_new_entrant_auxiliary_load; max_rows = 21)
````

```@raw html
</details>
```

New entrant auxiliary load: 21 rows × 2 columns [Auxiliary!G6:H27]

| Generator | Auxiliary load (% of generation) |
|:--|--:|
| OCGT (small GT) | 1.5 |
| OCGT (large GT) | 1.1 |
| CCGT | 2.5 |
| CCGT with CCS | 9.2 |
| Biomass | 7.3 |
| Large scale Solar PV | 2.9 |
| Solar Thermal (16hrs storage) | 6.7 |
| Battery storage (1hr storage) | 0.85 |
| Battery storage (2hrs storage) | 0.95 |
| Battery storage (4hrs storage) | 1.2 |
| Battery storage (8hrs storage) | 1.75 |
| Wind | 3 |
| Wind - offshore (fixed) | 4 |
| Wind - offshore (floating) | 4 |
| Pumped Hydro (10hrs storage) | 1 |
| Pumped Hydro (24hrs storage) | 1 |
| Pumped Hydro (48hrs storage) | 1 |
| Distributed Resources Solar | 2.9 |
| Distributed Resources Batteries | 0.95 |
| Alkaline Electrolyser | 5 |
| BOTN - Cethana | 1 |


## How ParseISP uses it

ParseISP writes the rates to `Generator.aux`.
Named thermal and hydro units have their own rate, and new thermal units have the new-entrant rate of their technology.
The wind and utility-scale solar rows have the new-entrant rates too, although they also contain existing farms ([Wind and utility-scale solar](../../output-tables.md#Wind-and-utility-scale-solar)).

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
