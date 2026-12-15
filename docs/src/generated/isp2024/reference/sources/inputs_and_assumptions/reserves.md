```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/reserves.jl"
```

# 2024 ISP: Reserves

## What this is

`Reserves`. Minimum reserve levels for reliable regional supply.


## How it is read

### Initial regional reserve

Table set ranges: title `Reserves!B2:B2`; notes `Reserves!B3:B6`, `Reserves!B14:B14`; table `Reserves!B8:C13`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
reserves_initial_regional_reserve = parse_table_set(
    "Reserves",
    "Initial regional reserve";
    title_range = "B2:B2",
    note_ranges = ["B3:B6", "B14:B14"],
    table_range = "B8:C13",
)
show_table(reserves_initial_regional_reserve)
````

```@raw html
</details>
```

Initial regional reserve: 5 rows × 2 columns [Reserves!B8:C13]

| Region | Initial regional reserve requirements (MW) |
|:--|--:|
| NSW | 705 |
| QLD | 710 |
| SA | 195 |
| TAS | 140 |
| VIC | 550 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
