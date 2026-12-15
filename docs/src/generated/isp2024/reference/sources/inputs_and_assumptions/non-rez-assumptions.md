```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/non_rez_assumptions.jl"
```

# 2024 ISP: Non-REZ Assumptions

## What this is

`Non-REZ Assumptions`.


## How it is read

### Non-REZ Connection Assumptions

Text source ranges: title `Non-REZ Assumptions!B2:B2`; notes `Non-REZ Assumptions!B3:B3`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
non_rez_assumptions_text_01_title = read_source_range("Non-REZ Assumptions", "B2:B2");
non_rez_assumptions_text_01_notes =
    [read_source_range("Non-REZ Assumptions", cell_range) for cell_range in ["B3:B3"]];
````

```@raw html
</details>
```

### Candidates for connection of VRE outside REZs

Table set ranges: title `Non-REZ Assumptions!B7:B7`; notes `Non-REZ Assumptions!B2:B3`, `Non-REZ Assumptions!B19:B20`; table `Non-REZ Assumptions!B8:H11`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
non_rez_assumptions_candidates_for_connection_of_vre_outside_rezs = parse_table_set(
    "Non-REZ Assumptions",
    "Candidates for connection of VRE outside REZs";
    title_range = "B7:B7",
    note_ranges = ["B2:B3", "B19:B20"],
    table_range = "B8:H11",
    header_rows = 2,
)
show_table(non_rez_assumptions_candidates_for_connection_of_vre_outside_rezs)
````

```@raw html
</details>
```

Candidates for connection of VRE outside REZs: 2 rows × 7 columns [Non-REZ Assumptions!B8:H11]

| Region | Approximate location of connections | Resource Limit (MW) | Resource limit violation penalty factor (\$M/MW) | Land area (km2)1 | Land use limits in MW — Wind | Land use limits in MW — Solar |
|:--|:--|--:|--:|--:|--:|--:|
| New South Wales Non-REZ | Within 10 km of the 500 kV network between Mt Piper and west of Bayswater | 0 | 1 | 3357 | 699.375 | 1678.5 |
| Victoria Non-REZ | Within 10 km of the 500 kV network between Latrobe Valley and Cranbourne/South Morang | 0 | 1 | 1398 | 291.25 | 699 |


### Connection Costs for Wind and Solar outside REZs

Table set ranges: title `Non-REZ Assumptions!B14:B14`; notes `Non-REZ Assumptions!B2:B3`, `Non-REZ Assumptions!B19:B19`, `Non-REZ Assumptions!B21:B21`; table `Non-REZ Assumptions!B15:I17`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
non_rez_assumptions_connection_costs_for_wind_and_solar_outside_rezs = parse_table_set(
    "Non-REZ Assumptions",
    "Connection Costs for Wind and Solar outside REZs";
    title_range = "B14:B14",
    note_ranges = ["B2:B3", "B19:B19", "B21:B21"],
    table_range = "B15:I17",
)
show_table(non_rez_assumptions_connection_costs_for_wind_and_solar_outside_rezs)
````

```@raw html
</details>
```

Connection Costs for Wind and Solar outside REZs: 2 rows × 8 columns [Non-REZ Assumptions!B15:I17]

| Non-REZ name | Region | Network voltage (kV) | Connection capacity (MVA) | Feeder length (km) | Total cost (\$M) | \$/kW | System strength connection costs (\$/kW)2 |
|:--|:--|--:|--:|--:|--:|--:|--:|
| New South Wales Non-REZ | NSW | 500 | 600 | 20 | 138 | 230 | 137 |
| Victoria Non-REZ | VIC | 500 | 600 | 20 | 126 | 210 | 137 |


### Source notes 2

Text source ranges: title `Non-REZ Assumptions!B19:B19`; notes `Non-REZ Assumptions!B20:B21`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
non_rez_assumptions_text_02_title = read_source_range("Non-REZ Assumptions", "B19:B19");
non_rez_assumptions_text_02_notes =
    [read_source_range("Non-REZ Assumptions", cell_range) for cell_range in ["B20:B21"]];
````

```@raw html
</details>
```

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
