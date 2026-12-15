```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/auxiliary.jl"
```

# 2024 ISP: Auxiliary

## What this is

`Auxiliary`. Auxiliary (self) load for each generator or generator class.


## How it is read

### Overview

Text source ranges: title `Auxiliary!B2:B2`; notes `Auxiliary!B3:D4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
auxiliary_overview_title = read_source_range("Auxiliary", "B2:B2");
auxiliary_overview_notes =
    [read_source_range("Auxiliary", cell_range) for cell_range in ["B3:D4"]];
````

```@raw html
</details>
```

### Existing, committed, anticipated, and additional generators auxiliary load

Table set ranges: title `Auxiliary!B7:C7`; notes `Auxiliary!B3:B4`, `Auxiliary!B21:C23`; table `Auxiliary!B8:C20`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load =
    parse_table_set(
        "Auxiliary",
        "existing, committed, anticipated, and additional generators auxiliary load";
        title_range = "B7:C7",
        note_ranges = ["B3:B4", "B21:C23"],
        table_range = "B8:C20",
    )
show_table(
    auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load,
)
````

```@raw html
</details>
```

existing, committed, anticipated, and additional generators auxiliary load: 12 rows × 2 columns [Auxiliary!B8:C20] (showing first 10 of 12 rows)

| Fuel/Technology type | Auxiliary load (% of nameplate capacity) |
|:--|--:|
| Black Coal QLD | 6.671 |
| Black Coal NSW | 5.4639 |
| Brown Coal VIC | 8.2146 |
| Hydro | 0.3427 |
| Gas-powered steam turbine | 5.0021 |
| CCGT | 1.7476 |
| OCGT | 0.6143 |
| Liquid Fuel | 0.6699 |
| Solar | 0.0175 |
| Wind | 0.0698 |


### New entrant auxiliary load

Table set ranges: title `Auxiliary!E7:F7`; notes `Auxiliary!B3:B4`, `Auxiliary!E28:F32`; table `Auxiliary!E8:F27`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
auxiliary_new_entrant_auxiliary_load = parse_table_set(
    "Auxiliary",
    "new entrant auxiliary load";
    title_range = "E7:F7",
    note_ranges = ["B3:B4", "E28:F32"],
    table_range = "E8:F27",
)
show_table(auxiliary_new_entrant_auxiliary_load)
````

```@raw html
</details>
```

new entrant auxiliary load: 19 rows × 2 columns [Auxiliary!E8:F27] (showing first 10 of 19 rows)

| Generator | Auxiliary load (% of nameplate capacity) |
|:--|--:|
| OCGT (small GT) | 1.7 |
| OCGT (large GT) | 1.1 |
| CCGT | 2.5 |
| CCGT with CCS | 9.2 |
| Biomass | 7.3 |
| Large scale Solar PV | 0.0175 |
| Solar Thermal (15hrs storage) | 10 |
| Battery storage (1hr storage) | 0 |
| Battery storage (2hrs storage) | 0 |
| Battery storage (4hrs storage) | 0 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
