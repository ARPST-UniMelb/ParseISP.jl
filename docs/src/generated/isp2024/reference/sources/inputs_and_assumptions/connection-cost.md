```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/connection_cost.jl"
```

# 2024 ISP: Connection cost

## What this is

`Connection cost`. Cost to connect different generation technologies.


## How it is read

### Initial connection costs (\$/kW)

Text source ranges: title `Connection cost!B2:B2`; notes `Connection cost!B3:B4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
connection_cost_text_01_title = read_source_range("Connection cost", "B2:B2");
connection_cost_text_01_notes =
    [read_source_range("Connection cost", cell_range) for cell_range in ["B3:B4"]];
````

```@raw html
</details>
```

### Initial connection costs (\$/kW) — Connection Costs for Wind and Solar

Table set ranges: title `Connection cost!B6:B6`; notes `Connection cost!B2:B4`, `Connection cost!B53:B56`; table `Connection cost!B7:I51`.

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


### Source notes 2

Text source ranges: title `Connection cost!B53:B53`; notes `Connection cost!B54:B56`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
connection_cost_text_02_title = read_source_range("Connection cost", "B53:B53");
connection_cost_text_02_notes =
    [read_source_range("Connection cost", cell_range) for cell_range in ["B54:B56"]];
````

```@raw html
</details>
```

### Initial connection costs (\$/kW) — Other generation - regional connection costs derived from connection voltage1 (\$/kW)

Table set ranges: title `Connection cost!B58:B58`; notes `Connection cost!B2:B4`, `Connection cost!B66:B69`; table `Connection cost!B59:Q64`.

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


### Source notes 3

Text source ranges: title `Connection cost!B66:B66`; notes `Connection cost!B67:B69`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
connection_cost_text_03_title = read_source_range("Connection cost", "B66:B66");
connection_cost_text_03_notes =
    [read_source_range("Connection cost", cell_range) for cell_range in ["B67:B69"]];
````

```@raw html
</details>
```

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
