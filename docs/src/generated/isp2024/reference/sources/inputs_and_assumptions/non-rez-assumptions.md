```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/non_rez_assumptions.jl"
```

# 2024 ISP: Non-REZ Assumptions

## What this is

The `Non-REZ Assumptions` worksheet gives how much wind and solar AEMO's model can build in two areas that are not renewable energy zones (REZs), and what the connection costs.
Both areas are close to existing 500 kV lines, so new farms there can avoid an expansion of the network, but the land is sensitive or the wind and sun are weaker (`Non-REZ Assumptions!B3`).
The resource limit is 0, so AEMO adds a penalty of \$1 million for every MW, up to the land use limit, which is the same in every scenario (`Non-REZ Assumptions!B20`).
AEMO adds the system strength cost in the last column to the connection cost, which gives \$367/kW in NSW and \$347/kW in VIC.
For the same connections, [Connection Costs forecast](connection-costs-forecast.md) gives higher costs in FY2021–22: \$148 million in NSW and \$134 million in VIC.


## How it is read

### Candidates for connection of VRE outside REZs

The table is in `Non-REZ Assumptions!B8:H11`, its title is in `B7`, and its notes are in `B2:B3` and `B19:B20`.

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

The table is in `Non-REZ Assumptions!B15:I17`, its title is in `B14`, and its notes are in `B2:B3`, `B19`, and `B21`.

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


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
