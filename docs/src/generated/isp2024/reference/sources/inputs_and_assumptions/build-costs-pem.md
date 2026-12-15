```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/build_costs_pem.jl"
```

# 2024 ISP: Build Costs - PEM

## What this is

`Build Costs - PEM`.


## How it is read

### Overview

Text source ranges: title `Build Costs - PEM!B2:E2`; notes `Build Costs - PEM!B3:E3`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_costs_pem_overview_title = read_source_range("Build Costs - PEM", "B2:E2");
build_costs_pem_overview_notes =
    [read_source_range("Build Costs - PEM", cell_range) for cell_range in ["B3:E3"]];
````

```@raw html
</details>
```

### Scenario mapping

Table set ranges: title `Build Costs - PEM!N2:Q2`; notes none; table `Build Costs - PEM!N3:Q4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_costs_pem_scenario_mapping = parse_table_set(
    "Build Costs - PEM",
    "scenario mapping";
    title_range = "N2:Q2",
    note_ranges = String[],
    table_range = "N3:Q4",
)
show_table(build_costs_pem_scenario_mapping)
````

```@raw html
</details>
```

scenario mapping: 1 rows × 4 columns [Build Costs - PEM!N3:Q4]

| Value 1 | Green Energy Exports | Step Change | Progressive Change |
|:--|:--|:--|:--|
| GenCost scenario | Global NZE by 2050 | Global NZE post 2050 | Current Policies |


### Capital cost projections (\$/kW), real 2023 dollars — Build cost (\$/kW)

Table set ranges: title `Build Costs - PEM!B6:AJ6`; notes `Build Costs - PEM!B2:B3`; table `Build Costs - PEM!B7:AJ10`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_costs_pem_build_cost = parse_table_set(
    "Build Costs - PEM",
    "Capital cost projections (\\\$/kW), real 2023 dollars — Build cost (\\\$/kW)";
    title_range = "B6:AJ6",
    note_ranges = ["B2:B3"],
    table_range = "B7:AJ10",
)
show_table(build_costs_pem_build_cost)
````

```@raw html
</details>
```

Capital cost projections (\$/kW), real 2023 dollars — Build cost (\$/kW): 3 rows × 35 columns [Build Costs - PEM!B7:AJ10]

| Value 1 | Scenario | GenCost scenario | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Electrolysers - Proton Exchange Membrane | Progressive Change | Current Policies | 3214.3158 | 2804.7739 | 2513.9243 | 2273.3318 | 2056.2639 | 1859.5127 | 1682.0089 | 1521.6139 | 1376.1891 | 1244.6652 | 1124.9036 | 1017.9736 | 920.6673 | 831.9154 | 752.7872 | 681.1441 | 615.9168 | 557.1053 | 503.6403 | 491.878 | 480.1157 | 452.3139 | 438.413 | 425.5814 | 405.2647 | 383.8787 | 367.8392 | 350.7304 | 331.483 | 331.483 | 327.2058 | 327.2058 |
| Electrolysers - Proton Exchange Membrane | Step Change | Global NZE post 2050 | 3214.3158 | 2804.7739 | 2513.9243 | 2259.4309 | 2030.6007 | 1825.2951 | 1640.3062 | 1474.5647 | 1324.8627 | 1191.2002 | 1070.3693 | 962.37 | 865.0637 | 777.3811 | 698.2529 | 627.6791 | 564.5904 | 506.8482 | 455.5218 | 434.1358 | 417.027 | 398.8489 | 382.8094 | 368.9085 | 357.1462 | 345.3839 | 334.6909 | 317.5821 | 299.404 | 299.404 | 295.1268 | 295.1268 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | Global NZE by 2050 | 3214.3158 | 2804.7739 | 2513.9243 | 2199.5501 | 1923.6707 | 1683.0782 | 1472.4261 | 1288.5065 | 1127.0422 | 985.8946 | 862.9251 | 754.9258 | 660.8274 | 577.422 | 505.7789 | 442.6902 | 387.0866 | 337.8988 | 296.1961 | 272.6715 | 253.4241 | 239.5232 | 226.6916 | 215.9986 | 207.4442 | 196.7512 | 188.1968 | 179.6424 | 166.8108 | 166.8108 | 161.4643 | 161.4643 |


### Formula helpers

Source block: role `helper`; range `Build Costs - PEM!A6:A11`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_costs_pem_formula_helpers = read_source_range("Build Costs - PEM", "A6:A11");
````

```@raw html
</details>
```

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
