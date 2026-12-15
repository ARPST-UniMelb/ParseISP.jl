```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/reserves.jl"
```

# 2026 ISP: Reserves

## What this is

`Reserves`. Minimum reserve levels for reliable regional supply.


## How it is read

### Initial regional reserve requirements (MW)

Table set ranges: title `Reserves!B2:C2`; notes `Reserves!B3:C6`, `Reserves!B14:C14`; table `Reserves!B8:C13`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
reserves_initial_regional_reserves = parse_table_set(
    "Reserves",
    "Initial regional reserve requirements (MW)";
    title_range = "B2:C2",
    note_ranges = ["B3:C6", "B14:C14"],
    table_range = "B8:C13",
)
show_table(reserves_initial_regional_reserves)
````

```@raw html
</details>
```

Initial regional reserve requirements (MW): 5 rows × 2 columns [Reserves!B8:C13]

| Region | Initial regional reserve requirements (MW) |
|:--|--:|
| NSW | 705 |
| QLD | 715 |
| SA | 251 |
| TAS | 141 |
| VIC | 600 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
