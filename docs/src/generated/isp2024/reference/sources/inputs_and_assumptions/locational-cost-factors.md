```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/locational_cost_factors.jl"
```

# 2024 ISP: Locational Cost Factors

## What this is

`Locational Cost Factors`. Locational cost factors provide an indication of the variation in new entrants generators cost based on the shift in labour, equipment and shipping/delivery cost between regions.


## How it is read

### Locational cost factors

Text source ranges: title `Locational Cost Factors!B2:B2`; notes `Locational Cost Factors!B3:B8`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
locational_cost_factors_text_01_title =
    read_source_range("Locational Cost Factors", "B2:B2");
locational_cost_factors_text_01_notes =
    [read_source_range("Locational Cost Factors", cell_range) for cell_range in ["B3:B8"]];
````

```@raw html
</details>
```

### Locational cost factors

Table set ranges: title `Locational Cost Factors!B10:B10`; notes `Locational Cost Factors!B27:B30`; table `Locational Cost Factors!B11:G26`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
locational_cost_factors = parse_table_set(
    "Locational Cost Factors",
    "Locational cost factors";
    title_range = "B10:B10",
    note_ranges = ["B27:B30"],
    table_range = "B11:G26",
)
show_table(locational_cost_factors)
````

```@raw html
</details>
```

Locational cost factors: 15 rows × 6 columns [Locational Cost Factors!B11:G26] (showing first 10 of 15 rows)

| Cost zones | Equipment costs | Fuel connection costs | Cost of land and development 2 | Installation costs | O&M costs 3 |
|:--|--:|--:|--:|--:|--:|
| NSW Low | 1 | 1 | 1 | 1 | 1 |
| NSW Medium | 1.05 | 1.07 | 0.79 | 1.1 | 1.08 |
| NSW High | 1.1 | 1.16 | 0.21 | 1.2 | 1.17 |
| QLD Low | 1 | 1 | 1 | 1 | 1 |
| QLD Medium | 1.05 | 1.1 | 0.49 | 1.15 | 1.12 |
| QLD High | 1.1 | 1.21 | 0.21 | 1.31 | 1.25 |
| SA Low | 1 | 1 | 1 | 1 | 1 |
| SA Medium | 1.05 | 1.1 | 0.33 | 1.15 | 1.12 |
| SA High | 1.1 | 1.2 | 0.17 | 1.29 | 1.24 |
| TAS Low | 1 | 1 | 1 | 1 | 1 |


### Layout artifact

Source block: role `helper`; range `Locational Cost Factors!H13:H13`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
locational_cost_factors_layout_artifact =
    read_source_range("Locational Cost Factors", "H13:H13");
````

```@raw html
</details>
```

### Technology cost breakdown ratios

Table set ranges: title `Locational Cost Factors!B32:B32`; notes `Locational Cost Factors!B49:B50`; table `Locational Cost Factors!B33:F48`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
locational_cost_factors_technology_cost_breakdown_ratios = parse_table_set(
    "Locational Cost Factors",
    "Technology cost breakdown ratios";
    title_range = "B32:B32",
    note_ranges = ["B49:B50"],
    table_range = "B33:F48",
)
show_table(locational_cost_factors_technology_cost_breakdown_ratios)
````

```@raw html
</details>
```

Technology cost breakdown ratios: 15 rows × 5 columns [Locational Cost Factors!B33:F48] (showing first 10 of 15 rows)

| Technology | Equipment costs | Fuel connection costs | Cost of land and development | Installation costs |
|:--|--:|--:|--:|--:|
| OCGT (small GT) | 0.61 | 0.05 | 0.08 | 0.26 |
| OCGT (large GT) | 0.59 | 0.09 | 0.08 | 0.25 |
| CCGT | 0.62 | 0.03 | 0.08 | 0.27 |
| CCGT with CCS | 0.63 | 0.02 | 0.08 | 0.27 |
| Hydrogen reciprocating engines | 0.55 | 0 | 0.08 | 0.37 |
| Biomass | 0.55 | 0 | 0.08 | 0.37 |
| Battery storage (1hr storage) | 0.82 | 0 | 0.05 | 0.13 |
| Battery storage (2hrs storage) | 0.83 | 0 | 0.04 | 0.13 |
| Battery storage (4hrs storage) | 0.85 | 0 | 0.02 | 0.13 |
| Battery Storage (8hrs storage) | 0.85 | 0 | 0.01 | 0.13 |


### Technology-specific locational cost factors

Table set ranges: title `Locational Cost Factors!B54:B54`; notes `Locational Cost Factors!B6:B6`, `Locational Cost Factors!B83:B84`; table `Locational Cost Factors!B55:U82`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
locational_cost_factors_technology_specific = parse_table_set(
    "Locational Cost Factors",
    "Technology-specific locational cost factors";
    title_range = "B54:B54",
    note_ranges = ["B6:B6", "B83:B84"],
    table_range = "B55:U82",
)
show_table(locational_cost_factors_technology_specific)
````

```@raw html
</details>
```

Technology-specific locational cost factors: 27 rows × 20 columns [Locational Cost Factors!B55:U82] (showing first 10 of 27 rows)

| Cost zones / Sub-region | OCGT (small GT) | OCGT (large GT) | CCGT | CCGT with CCS | Biomass | Battery storage (1hr storage) | Battery storage (2hrs storage) | Battery storage (4hrs storage) | Battery Storage (8hrs storage) | Large scale Solar PV | Solar Thermal (15hrs storage) | Wind | Wind - Offshore (fixed) | Wind - offshore (floating) | Hydrogen reciprocating engines | Pumped Hydro (8hrs storage) | Pumped Hydro (24hrs storage) | Pumped Hydro (48hrs storage) | BOTN - Cethana |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|:--|:--|:--|:--|
| NSW Low | 1 | 1.01 | 1 | 1 | 1 | 1 | 1 | 1 | 0.99 | 1.01 | 1 | 0.99 | 1 | 1 | 1 | missing | missing | missing | missing |
| NSW Medium | 1.0432 | 1.054 | 1.0433 | 1.0431 | 1.0477 | 1.0435 | 1.0461 | 1.0513 | 1.0434 | 1.0639 | 1.0599 | 1.0463 | 1.0593 | 1.0593 | 1.0477 | missing | missing | missing | missing |
| NSW High | 1.0578 | 1.0702 | 1.0576 | 1.057 | 1.0658 | 1.0685 | 1.0774 | 1.0952 | 1.0931 | 1.0956 | 1.1161 | 1.0952 | 1.1112 | 1.1112 | 1.0658 | missing | missing | missing | missing |
| QLD Low | 1 | 1.01 | 1 | 1 | 1 | 1 | 1 | 1 | 0.99 | 1.01 | 1 | 0.99 | 1 | 1 | 1 | missing | missing | missing | missing |
| QLD Medium | 1.0337 | 1.0452 | 1.0337 | 1.0332 | 1.0422 | 1.035 | 1.0406 | 1.0518 | 1.0469 | 1.0649 | 1.0694 | 1.0523 | 1.0678 | 1.0678 | 1.0422 | missing | missing | missing | missing |
| QLD High | 1.0889 | 1.1022 | 1.0888 | 1.0877 | 1.1065 | 1.0828 | 1.0917 | 1.1095 | 1.1074 | 1.1374 | 1.1436 | 1.1216 | 1.1431 | 1.1431 | 1.1065 | missing | missing | missing | missing |
| SA Low | 1 | 1.01 | 1 | 1 | 1 | 1 | 1 | 1 | 0.99 | 1.01 | 1 | 0.99 | 1 | 1 | 1 | missing | missing | missing | missing |
| SA Medium | 1.0209 | 1.0324 | 1.0209 | 1.0204 | 1.0294 | 1.027 | 1.0342 | 1.0486 | 1.0453 | 1.0553 | 1.0678 | 1.0491 | 1.0646 | 1.0646 | 1.0294 | missing | missing | missing | missing |
| SA High | 1.08 | 1.0931 | 1.0799 | 1.0789 | 1.0959 | 1.0782 | 1.0875 | 1.1061 | 1.1044 | 1.1274 | 1.1382 | 1.116 | 1.1365 | 1.1365 | 1.0959 | missing | missing | missing | missing |
| TAS Low | 1 | 1.01 | 1 | 1 | 1 | 1 | 1 | 1 | 0.99 | 1.01 | 1 | 0.99 | 1 | 1 | 1 | missing | missing | missing | missing |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
