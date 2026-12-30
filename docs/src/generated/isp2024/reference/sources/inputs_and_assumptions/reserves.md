```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/reserves.jl"
```

# 2024 ISP: Reserves

## What this is

The `Reserves` worksheet gives the minimum firm capacity above the 10% POE maximum demand that each region needs in AEMO's capacity outlook model ([2023 ISP Methodology, p. 44](../../../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=44)).
A region can also use firm capacity of its neighbours, within the limits of the interconnectors (`Reserves!B3`).
Each value is the summer peak rating of the largest unit in the region in FY2023–24 (`Reserves!B14`).
AEMO can change the value for each year after its time-sequential modelling, so that the region meets the reliability standard (`Reserves!B6`).


## How it is read

### Initial regional reserve

The table is in `Reserves!B8:C13`, its title is in `B2`, and its notes are in `B3:B6` and `B14`.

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
