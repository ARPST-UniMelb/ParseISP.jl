```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/ev_v2g.jl"
```

# 2024 ISP: EV V2G

## What this is

`EV V2G`. Vehicle to Grid battery characteristics.


## How it is read

### Distributed Energy Resources: Vehicle to Grid battery characteristics

Table set ranges: title `EV V2G!B2:B2`; notes `EV V2G!B3:B6`; table `EV V2G!B8:C9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
ev_v2g_battery_characteristics = parse_table_set(
    "EV V2G",
    "Distributed Energy Resources: Vehicle to Grid battery characteristics";
    title_range = "B2:B2",
    note_ranges = ["B3:B6"],
    table_range = "B8:C9",
)
show_table(ev_v2g_battery_characteristics)
````

```@raw html
</details>
```

Distributed Energy Resources: Vehicle to Grid battery characteristics: 1 rows × 2 columns [EV V2G!B8:C9]

| Depth | Max available energy storage for charge / discharge (MWh) |
|:--|:--|
| Capacity | Total capacity of all batteries assumed to be participating in V2G (MW) |


### Consultant forecast mapping

Table set ranges: title `EV V2G!B11:B11`; notes none; table `EV V2G!B12:E13`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
ev_v2g_consultant_forecast_mapping = parse_table_set(
    "EV V2G",
    "Consultant forecast mapping";
    title_range = "B11:B11",
    note_ranges = String[],
    table_range = "B12:E13",
)
show_table(ev_v2g_consultant_forecast_mapping)
````

```@raw html
</details>
```

Consultant forecast mapping: 1 rows × 4 columns [EV V2G!B12:E13]

| Value 1 | Progressive Change | Step Change | Green Energy Exports |
|:--|:--|:--|:--|
| Consultant's scenario name | Progressive Change | Step Change | Hydrogen Export |


### Vehicle to grid (Capacity and depth)

Table set ranges: title `EV V2G!B15:B15`; notes `EV V2G!B3:B6`; table `EV V2G!B18:F468`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
ev_v2g_vehicle_to_grid = parse_table_set(
    "EV V2G",
    "Vehicle to grid (Capacity and depth)";
    title_range = "B15:B15",
    note_ranges = ["B3:B6"],
    table_range = "B18:F468",
)
show_table(ev_v2g_vehicle_to_grid)
````

```@raw html
</details>
```

Vehicle to grid (Capacity and depth): 450 rows × 5 columns [EV V2G!B18:F468] (showing first 10 of 450 rows)

| FYE | Region | Scenario | V2G_capacity (MW) | V2G_depth (MWh) |
|--:|:--|:--|--:|--:|
| 2023 | NSW | Progressive Change | 0 | 0 |
| 2023 | NSW | Step Change | 0 | 0 |
| 2023 | NSW | Green Energy Exports | 0 | 0 |
| 2023 | QLD | Progressive Change | 0 | 0 |
| 2023 | QLD | Step Change | 0 | 0 |
| 2023 | QLD | Green Energy Exports | 0 | 0 |
| 2023 | SA | Progressive Change | 0 | 0 |
| 2023 | SA | Step Change | 0 | 0 |
| 2023 | SA | Green Energy Exports | 0 | 0 |
| 2023 | TAS | Progressive Change | 0 | 0 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
