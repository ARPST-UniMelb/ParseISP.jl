```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/connection_cost.jl"
```

# 2024 ISP: Connection cost

## What this is

The `Connection cost` worksheet gives the cost of connecting a new project to the grid, in \$/kW, in addition to its [build cost](build-costs.md) (`Connection cost!B3`).


## How it is read

### Initial connection costs (\$/kW) — Connection Costs for Wind and Solar

AEMO adds the system strength cost in the last column to the connection cost.
A system strength cost of 0 means that AEMO includes this cost in the expansion cost of the REZ (`Connection cost!B56`).
Five offshore zones have no connection cost here, because it comes from AEMO's 2023 Transmission Expansion Options Report (`Connection cost!B54`).
The connection costs are those of FY2021–22 in real 2023 dollars, and [Connection Costs forecast](connection-costs-forecast.md) also gives later years.
Gippsland is an exception, because its row repeats the 2,000 MVA connection of the offshore zone Gippsland Coast, at \$340/kW.
The forecast gives Gippsland a 250 MVA connection of \$48.7 million, or \$195/kW.

The table is in `Connection cost!B7:I51`, its title is in `B6`, and its notes are in `B2:B4` and `B53:B56`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
connection_cost_wind_and_solar = parse_table_set(
    "Connection cost",
    "Initial connection costs (\\\$/kW) — Connection Costs for Wind and Solar";
    title_range = "B6:B6",
    note_ranges = ["B2:B4", "B53:B56"],
    table_range = "B7:I51",
)
show_table(connection_cost_wind_and_solar)
````

```@raw html
</details>
```

Initial connection costs (\$/kW) — Connection Costs for Wind and Solar: 44 rows × 8 columns [Connection cost!B7:I51] (showing first 10 of 44 rows)

| REZ names | Region | REZ network voltage (kV) | Connection capacity (MVA) | Feeder length (km) | Total cost (\$M)2 | \$/kW | System Strength connection cost (\$/kW)3 |
|:--|:--|--:|--:|--:|--:|--:|--:|
| Far North Queensland | QLD | 275 | 300 | 5 | 35 | 116.67 | 137 |
| North Queensland Clean Energy Hub | QLD | 275 | 300 | 10 | 48 | 160 | 137 |
| Northern Queensland | QLD | 275 | 300 | 5 | 35 | 116.67 | 137 |
| Isaac | QLD | 275 | 300 | 5 | 34 | 113.33 | 137 |
| Barcaldine | QLD | 275 | 300 | 10 | 45 | 150 | 0 |
| Fitzroy | QLD | 275 | 300 | 5 | 34 | 113.33 | 137 |
| Wide Bay | QLD | 275 | 300 | 5 | 34 | 113.33 | 0 |
| Darling Downs | QLD | 275 | 300 | 5 | 35 | 116.67 | 0 |
| Banana | QLD | 275 | 1800 | 100 | 414 | 230 | 137 |
| North West New South Wales | NSW | 330 | 400 | 10 | 54 | 135 | 0 |


### Initial connection costs (\$/kW) — Other generation - regional connection costs derived from connection voltage1 (\$/kW)

Pumped hydro has 0 because its build cost already includes the connection (`Connection cost!B69`).

The table is in `Connection cost!B59:Q64`, its title is in `B58`, and its notes are in `B2:B4` and `B66:B69`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
connection_cost_other_generation_regional = parse_table_set(
    "Connection cost",
    "Initial connection costs (\\\$/kW) — Other generation - regional connection costs derived from connection voltage1 (\\\$/kW)";
    title_range = "B58:B58",
    note_ranges = ["B2:B4", "B66:B69"],
    table_range = "B59:Q64",
)
show_table(connection_cost_other_generation_regional)
````

```@raw html
</details>
```

Initial connection costs (\$/kW) — Other generation - regional connection costs derived from connection voltage1 (\$/kW): 5 rows × 16 columns [Connection cost!B59:Q64]

| Region | CCGT2 | CCGT with CCS | Small OCGT2 | Large OCGT | Reciprocating engines | Hydrogen Reciprocating engines | Biomass | 1 hr Battery Storage | 2 hr Battery Storage | 4 hr Battery Storage | 8 hr Battery Storage | Pumped Hydro3 (8 hrs storage) | Pumped Hydro (24 hrs storage) | Pumped Hydro (48 hrs storage) | BOTN- Cethana |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| QLD | 110.4943 | 110.4943 | 110.4943 | 110.4943 | 110.4943 | 110.4943 | 110.4943 | 103.3657 | 103.3657 | 103.3657 | 103.3657 | 0 | 0 | 0 | 0 |
| NSW | 85.544 | 85.544 | 85.544 | 85.544 | 85.544 | 85.544 | 85.544 | 77.5242 | 77.5242 | 77.5242 | 77.5242 | 0 | 0 | 0 | 0 |
| VIC | 80.1975 | 80.1975 | 115.4844 | 115.4844 | 115.4844 | 115.4844 | 115.4844 | 106.93 | 106.93 | 106.93 | 106.93 | 0 | 0 | 0 | 0 |
| SA | 110.4943 | 110.4943 | 110.4943 | 110.4943 | 110.4943 | 110.4943 | 110.4943 | 103.3657 | 103.3657 | 103.3657 | 103.3657 | 0 | 0 | 0 | 0 |
| TAS | 115.4844 | 115.4844 | 115.4844 | 115.4844 | 115.4844 | 115.4844 | 115.4844 | 106.93 | 106.93 | 106.93 | 106.93 | 0 | 0 | 0 | 0 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
